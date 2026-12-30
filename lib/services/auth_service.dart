import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/rider.dart';

/// Rider accounts used to be provisioned by platform/shop staff only (via
/// the Users collection, userType: 'RIDER') - there was no self-
/// registration screen. That changed: a brand-new Google or email account
/// now goes through an in-app onboarding flow (phone, location, working
/// hours, delivery preference, terms agreement) that ends by writing its
/// own `Users/{uid}` doc with `userType: 'RIDER'` - see
/// `completeOnboarding`. A platform admin then approves the rider in the
/// admin panel (`riderApproved`), which the rider can't set themselves;
/// until then they see no open jobs, except those of shops whose invitation
/// they accepted (see ShopsService). Whichever provider proves identity (Google or email/password),
/// `_loadRiderProfile` is still the one place that decides what a signed-in
/// Firebase user actually is:
///   - no `Users/{uid}` doc at all -> brand new account, [needsOnboarding]
///   - doc exists but not `userType: 'RIDER'` -> an existing non-rider
///     account (customer/admin) trying to sign into the rider app -
///     rejected and signed back out, not silently converted
///   - doc exists with `userType: 'RIDER'` -> normal sign-in
/// User-facing message for a failed email/password sign-in, by Firebase
/// Auth error code.
String signInErrorMessage(String code) {
  switch (code) {
    case 'user-not-found':
    case 'invalid-credential':
    case 'wrong-password':
      return 'Incorrect email or password.';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a few minutes and try again.';
    case 'network-request-failed':
      return 'No internet connection. Check your network and try again.';
    default:
      return 'Sign in failed ($code). Please try again.';
  }
}

/// User-facing message for a failed email/password sign-up.
String signUpErrorMessage(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'An account already exists for this email.';
    case 'weak-password':
      return 'Choose a stronger password (at least 6 characters).';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'network-request-failed':
      return 'No internet connection. Check your network and try again.';
    default:
      return 'Could not create your account ($code).';
  }
}

/// Firebase only deletes a sign-in used within the last few minutes. Kept a
/// little under its 5-minute limit so the check can't pass and then expire.
bool signedInRecently(DateTime? lastSignIn, {DateTime? now}) {
  if (lastSignIn == null) return false;
  return (now ?? DateTime.now()).difference(lastSignIn) < const Duration(minutes: 4);
}

/// Everything stored about a rider. `Riders/{uid}` can only be written while
/// the profile still says they are one, so it is cleared together with it.
Future<void> deleteRiderData(FirebaseFirestore firestore, String uid) async {
  final shops =
      await firestore.collection('ShopRiders').where('riderId', isEqualTo: uid).get();
  final WriteBatch batch = firestore.batch();
  for (final shop in shops.docs) {
    batch.delete(shop.reference);
  }
  batch.delete(firestore.collection('Riders').doc(uid));
  batch.delete(firestore.collection('Users').doc(uid));
  return batch.commit();
}

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleSignInInitialized = false;

  final Rx<User?> firebaseUser = Rx<User?>(null);
  final Rx<Rider?> rider = Rx<Rider?>(null);
  final RxBool isLoading = false.obs;

  /// True once a signed-in Firebase user has no matching `Users/{uid}` doc
  /// yet - the router sends them to onboarding instead of signing them out.
  final RxBool needsOnboarding = false.obs;

  /// False until the very first auth-state event (and, if signed in, the
  /// rider-profile load it triggers) has been fully handled. The splash
  /// screen waits on this instead of a fixed delay — the original Delivery
  /// app used a hardcoded 4-second Timer before deciding where to route,
  /// which is both slower than necessary on a fast connection and a race
  /// condition on a slow one.
  final RxBool isReady = false.obs;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  bool get isLoggedIn => firebaseUser.value != null && rider.value != null;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _onAuthChanged);
  }

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      _profileSub?.cancel();
      rider.value = null;
      needsOnboarding.value = false;
      isReady.value = true;
      return;
    }
    try {
      await _loadRiderProfile(user.uid);
    } catch (e) {
      // Offline with nothing cached: fall through to the sign-in screen
      // rather than leaving the splash screen up for good.
      Get.log('Could not load the rider profile: $e');
    }
    isReady.value = true;
  }

  Future<void> _loadRiderProfile(String uid) async {
    final snap = await _firestore.collection('Users').doc(uid).get();
    final data = snap.data();
    if (data == null) {
      rider.value = null;
      needsOnboarding.value = true;
      return;
    }
    if (data['userType'] != 'RIDER') {
      // Signed in with Firebase Auth but not a rider account - fail closed
      // rather than showing the rider UI to whoever this is.
      rider.value = null;
      needsOnboarding.value = false;
      await _auth.signOut();
      return;
    }
    needsOnboarding.value = false;
    rider.value = Rider.fromMap(uid, data);
    _watchProfile(uid);
  }

  /// Keeps [rider] current, so an approval in the admin panel shows up
  /// without signing in again.
  void _watchProfile(String uid) {
    _profileSub?.cancel();
    _profileSub = _firestore.collection('Users').doc(uid).snapshots().listen((snap) {
      final data = snap.data();
      if (data != null && data['userType'] == 'RIDER' && _auth.currentUser?.uid == uid) {
        rider.value = Rider.fromMap(uid, data);
      }
    }, onError: (_) {});
  }

  /// Returns null on success (including "needs onboarding" - check
  /// [needsOnboarding] to tell the two apart) or a user-facing error
  /// message on failure.
  Future<String?> login({required String email, required String password}) async {
    isLoading.value = true;
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) return 'Sign in failed. Please try again.';
      await _loadRiderProfile(uid);
      if (rider.value == null && !needsOnboarding.value) {
        return 'This account is not registered as a delivery rider.';
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return signInErrorMessage(e.code);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Creates a brand-new email/password account. Does not touch Firestore -
  /// the account has no `Users/{uid}` doc yet, so the auth-state listener
  /// sets [needsOnboarding] and the caller routes to onboarding.
  Future<String?> registerWithEmail({required String email, required String password}) async {
    isLoading.value = true;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user == null) return 'Could not create your account. Please try again.';
      return null;
    } on FirebaseAuthException catch (e) {
      return signUpErrorMessage(e.code);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized || kIsWeb) return;
    // Mirrors Multi-Store-Client-App's UserService: GoogleService-Info.plist
    // isn't bundled as an Xcode resource in this project, so the native SDK
    // can't auto-discover GIDClientID from it - it must come from Dart.
    // Pulling it from the already-initialized Firebase app (rather than
    // hardcoding it) guarantees it matches whichever Firebase project
    // firebase_options.dart actually points at.
    await _googleSignIn.initialize(clientId: Firebase.app().options.iosClientId);
    _googleSignInInitialized = true;
  }

  /// Returns null on success (including "needs onboarding"), or a
  /// user-facing error message on failure. A cancelled sign-in (user closed
  /// the picker) returns null without an error - that's not a failure worth
  /// surfacing.
  Future<String?> loginWithGoogle() async {
    isLoading.value = true;
    try {
      UserCredential credential;
      if (kIsWeb) {
        try {
          credential = await _auth.signInWithPopup(GoogleAuthProvider());
        } on FirebaseAuthException catch (e) {
          return _messageForAuthError(e);
        }
      } else {
        await _ensureGoogleSignInInitialized();
        GoogleSignInAccount googleAccount;
        try {
          googleAccount = await _googleSignIn.authenticate();
        } on GoogleSignInException catch (e) {
          if (e.code == GoogleSignInExceptionCode.canceled) return null;
          return e.description ?? 'Google sign-in failed.';
        }
        final authCredential = GoogleAuthProvider.credential(
          idToken: googleAccount.authentication.idToken,
        );
        try {
          credential = await _auth.signInWithCredential(authCredential);
        } on FirebaseAuthException catch (e) {
          return _messageForAuthError(e);
        }
      }

      final uid = credential.user?.uid;
      if (uid == null) return 'Sign in failed. Please try again.';
      await _loadRiderProfile(uid);
      if (rider.value == null && !needsOnboarding.value) {
        return 'This Google account is not registered as a delivery rider.';
      }
      return null;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  static AppleAuthProvider get _apple => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  bool get _usesApple =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'apple.com') ?? false;

  /// Sign in with Apple, on iPhone. Like any other new account, a new Apple
  /// account goes through onboarding and then waits for a platform admin to
  /// approve the rider. Returns null on success (including "needs
  /// onboarding") or when the rider cancels, else a user-facing message.
  Future<String?> loginWithApple() async {
    isLoading.value = true;
    try {
      final UserCredential credential;
      try {
        credential = await _auth.signInWithProvider(_apple);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'canceled' || e.code == 'web-context-canceled') return null;
        return _messageForAuthError(e);
      }
      final uid = credential.user?.uid;
      if (uid == null) return 'Sign in failed. Please try again.';
      await _loadRiderProfile(uid);
      if (rider.value == null && !needsOnboarding.value) {
        return 'This Apple ID is not registered as a delivery rider.';
      }
      return null;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  String _messageForAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'popup-closed-by-user':
      case 'canceled':
        return 'Sign in was cancelled.';
      default:
        return 'Sign in failed (${e.code}). Please try again.';
    }
  }

  /// Finishes onboarding for the currently-signed-in Firebase user: writes
  /// their `Users/{uid}` profile (making them a rider) with everything
  /// collected during the flow, then reloads the profile so [rider] and
  /// [needsOnboarding] update and the router can move on to Home.
  ///
  /// Times are plain minutes-since-midnight rather than `TimeOfDay` so this
  /// service doesn't need a Flutter UI import - the onboarding controller
  /// converts before calling this.
  Future<String?> completeOnboarding({
    required String fullName,
    required String phone,
    required double latitude,
    required double longitude,
    required String areaLabel,
    required List<int> workingDays,
    required int startTimeMinutes,
    required int endTimeMinutes,
    required bool anyNearbyDelivery,
    required List<String> preferredShopIds,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return 'You are not signed in.';
    try {
      await _firestore.collection('Users').doc(user.uid).set({
        'userType': 'RIDER',
        'fullname': fullName,
        'phone': phone,
        'email': user.email ?? '',
        'photoUrl': user.photoURL,
        'onboarding': {
          'latitude': latitude,
          'longitude': longitude,
          'areaLabel': areaLabel,
          'workingDays': workingDays,
          'startTimeMinutes': startTimeMinutes,
          'endTimeMinutes': endTimeMinutes,
          'anyNearbyDelivery': anyNearbyDelivery,
          'preferredShopIds': preferredShopIds,
          'agreedToTermsAt': FieldValue.serverTimestamp(),
          'selfOnboarded': true,
        },
      }, SetOptions(merge: true));
      await _loadRiderProfile(user.uid);
      if (rider.value == null) return 'Could not finish setting up your account. Please try again.';
      return null;
    } catch (_) {
      return 'Could not save your details. Please try again.';
    }
  }

  Future<void> logout() async {
    _profileSub?.cancel();
    if (!kIsWeb) {
      try {
        // Otherwise the next Google sign-in silently reuses this account.
        await _ensureGoogleSignInInitialized();
        await _googleSignIn.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  /// Deletes the signed-in rider's account: their profile, their rider data
  /// (location, vehicle, earnings totals), then the sign-in itself.
  ///
  /// Returns false, without deleting anything, when the last sign-in is too
  /// old for Firebase to allow it; the rider then signs in again and retries.
  Future<bool> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) return false;
    if (_usesApple && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // Apple asks the rider to confirm, which also counts as a fresh
      // sign-in, and its access is revoked as Apple requires.
      try {
        final result = await user.reauthenticateWithProvider(_apple);
        final code = result.additionalUserInfo?.authorizationCode;
        if (code != null) await _auth.revokeTokenWithAuthorizationCode(code);
      } on FirebaseAuthException catch (e) {
        Get.log('Apple re-authentication failed: ${e.code}');
        return false;
      }
    } else if (!signedInRecently(user.metadata.lastSignInTime)) {
      return false;
    }
    _profileSub?.cancel();
    await deleteRiderData(_firestore, user.uid);
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      // The data is already gone; signing out still leaves nothing stored.
      Get.log('Auth user delete failed: ${e.code}');
    }
    await logout();
    return true;
  }
}
