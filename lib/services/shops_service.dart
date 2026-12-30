import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';

import '../models/rider.dart';
import '../models/shop_link.dart';
import 'auth_service.dart';

/// The shops this rider delivers for, and invitations from new ones.
///
/// Joining goes through the `respondToShopInvite` Cloud Function; the
/// Firestore rules let nobody add a rider to a shop from an app.
class ShopsService extends GetxService {
  static ShopsService get to => Get.find<ShopsService>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _auth = AuthService.to;

  final RxList<RiderShop> shops = <RiderShop>[].obs;
  final RxList<ShopInvite> invites = <ShopInvite>[].obs;

  /// False until the rider's shops have been read once.
  final RxBool isLoaded = false.obs;

  StreamSubscription<List<RiderShop>>? _shopsSub;
  StreamSubscription<List<ShopInvite>>? _invitesSub;
  String? _watchedUid;

  @override
  void onInit() {
    super.onInit();
    _watch(_auth.rider.value);
    ever(_auth.rider, _watch);
  }

  void _watch(Rider? rider) {
    if (rider?.uid == _watchedUid) return;
    _watchedUid = rider?.uid;
    _shopsSub?.cancel();
    _invitesSub?.cancel();
    shops.clear();
    invites.clear();
    isLoaded.value = false;
    if (rider == null) return;
    _shopsSub = riderShops(_firestore, rider.uid).listen((list) {
      shops.assignAll(list);
      isLoaded.value = true;
    }, onError: (Object e) {
      Get.log('Could not load your shops: $e');
      isLoaded.value = true;
    });
    // Only a confirmed address proves an invitation is theirs. Riders without
    // one join with the code instead.
    final user = _auth.firebaseUser.value;
    final String email = (user?.email ?? '').toLowerCase();
    if (email.isEmpty || user?.emailVerified != true) return;
    _invitesSub = pendingInvites(_firestore, email).listen(invites.assignAll,
        onError: (Object e) => Get.log('Could not load invitations: $e'));
  }

  Future<String?> joinWithCode(String code) => _respond({'code': code});

  Future<String?> answer(ShopInvite invite, {required bool accept}) =>
      _respond({'inviteId': invite.id, 'accept': accept});

  /// Returns null on success, or a message for the rider.
  Future<String?> _respond(Map<String, dynamic> data) async {
    try {
      await FirebaseFunctions.instance.httpsCallable('respondToShopInvite').call(data);
      return null;
    } on FirebaseFunctionsException catch (e) {
      const Set<String> ours = {'invalid-argument', 'not-found', 'permission-denied'};
      return ours.contains(e.code) && e.message != null
          ? e.message
          : 'Could not answer the invitation. Please try again.';
    } catch (_) {
      return 'Could not answer the invitation. Please try again.';
    }
  }

  Future<bool> leave(RiderShop shop) async {
    try {
      await _firestore.collection('ShopRiders').doc(shop.id).delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    _shopsSub?.cancel();
    _invitesSub?.cancel();
    super.onClose();
  }
}

Stream<List<RiderShop>> riderShops(FirebaseFirestore firestore, String uid) => firestore
    .collection('ShopRiders')
    .where('riderId', isEqualTo: uid)
    .snapshots()
    .map((snap) => snap.docs.map(RiderShop.fromDoc).toList()
      ..sort((a, b) => a.shopName.toLowerCase().compareTo(b.shopName.toLowerCase())));

Stream<List<ShopInvite>> pendingInvites(FirebaseFirestore firestore, String email) => firestore
    .collection('RiderInvites')
    .where('email', isEqualTo: email)
    .where('status', isEqualTo: 'pending')
    .snapshots()
    .map((snap) =>
        snap.docs.map(ShopInvite.fromDoc).where((invite) => !invite.isExpired()).toList());
