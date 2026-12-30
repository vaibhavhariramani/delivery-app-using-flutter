import 'dart:async';

import 'package:get/get.dart';

import '../../../../models/delivery_order.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/orders_service.dart';
import '../../../../services/rider_service.dart';
import '../../../../services/shops_service.dart';
import '../../../../utils/distance.dart';

/// One list from several feeds, each order once, oldest first.
List<DeliveryOrder> mergeOrders(Iterable<List<DeliveryOrder>> feeds) {
  final DateTime epoch = DateTime.fromMillisecondsSinceEpoch(0);
  final Map<String, DeliveryOrder> byId = {
    for (final feed in feeds)
      for (final order in feed) order.id: order,
  };
  return byId.values.toList()
    ..sort((a, b) => (a.placedAt ?? epoch).compareTo(b.placedAt ?? epoch));
}

class HomeController extends GetxController {
  final RiderService _riderService = RiderService.to;
  final OrdersService _ordersService = OrdersService.to;
  final ShopsService _shopsService = ShopsService.to;
  final AuthService authService = AuthService.to;
  RiderService get riderService => _riderService;

  final RxInt tabIndex = 0.obs;

  final RxList<DeliveryOrder> activeOrders = <DeliveryOrder>[].obs;
  final RxList<DeliveryOrder> availableOrders = <DeliveryOrder>[].obs;
  final RxBool isLoadingAvailable = true.obs;
  final RxnString toggleError = RxnString();
  final RxnString availableError = RxnString();

  static const String _marketplace = '';
  final Map<String, StreamSubscription<List<DeliveryOrder>>> _feedSubs = {};
  final Map<String, List<DeliveryOrder>> _feeds = {};
  final Set<String> _failedFeeds = {};

  /// Whether a platform admin has approved this rider yet.
  bool get isApproved => authService.rider.value?.approved ?? false;

  bool get isSuspended => authService.rider.value?.suspended ?? false;

  /// Whether there is anywhere this rider can take jobs from.
  bool get canWork => isApproved || (!isSuspended && _shopsService.shops.isNotEmpty);

  /// Still finding out which shops they ride for.
  bool get isLoadingShops => !_shopsService.isLoaded.value;

  /// shopId -> ShopLocation, populated on demand so the same shop isn't
  /// re-fetched for every order card in the available-orders feed.
  final RxMap<String, ShopLocation> shopCache = <String, ShopLocation>{}.obs;

  @override
  void onInit() {
    super.onInit();
    activeOrders.bindStream(_ordersService.myActiveOrders());
    ever(activeOrders, (List<DeliveryOrder> orders) {
      for (final order in orders) {
        _ensureShopCached(order.shopId);
      }
    });
    _syncFeeds();
    ever(authService.rider, (_) => _syncFeeds());
    ever(_shopsService.shops, (_) => _syncFeeds());
  }

  /// Every shop's open jobs for an approved rider, plus those of the shops
  /// they ride for. Starts and stops listeners as either changes.
  void _syncFeeds() {
    final Set<String> wanted = {
      if (isApproved) _marketplace,
      if (!isSuspended) ..._shopsService.shops.map((shop) => shop.shopId),
    };
    for (final String key in _feedSubs.keys.toSet().difference(wanted)) {
      _feedSubs.remove(key)?.cancel();
      _feeds.remove(key);
      _failedFeeds.remove(key);
    }
    for (final String key in wanted.difference(_feedSubs.keys.toSet())) {
      _feedSubs[key] = _ordersService
          .availableOrders(shopId: key == _marketplace ? null : key)
          .listen((orders) {
        _feeds[key] = orders;
        _failedFeeds.remove(key);
        _showFeeds();
        for (final order in orders) {
          _ensureShopCached(order.shopId);
        }
      }, onError: (Object _) {
        _feeds.remove(key);
        _failedFeeds.add(key);
        _showFeeds();
      });
    }
    _showFeeds();
  }

  void _showFeeds() {
    availableOrders.value = mergeOrders(_feeds.values);
    availableError.value = _failedFeeds.isNotEmpty && availableOrders.isEmpty
        ? 'Could not load deliveries.'
        : null;
    isLoadingAvailable.value =
        availableOrders.isEmpty && _feeds.length + _failedFeeds.length < _feedSubs.length;
  }

  void _stopFeeds() {
    for (final sub in _feedSubs.values) {
      sub.cancel();
    }
    _feedSubs.clear();
    _feeds.clear();
    _failedFeeds.clear();
  }

  void retryAvailable() {
    _stopFeeds();
    _syncFeeds();
  }

  @override
  void onClose() {
    _stopFeeds();
    super.onClose();
  }

  Future<void> _ensureShopCached(String shopId) async {
    if (shopCache.containsKey(shopId)) return;
    final shop = await _ordersService.shop(shopId);
    if (shop != null) shopCache[shopId] = shop;
  }

  /// Distance in km from the rider's last known location to a shop, or
  /// null if either location isn't known yet. Display-only — see
  /// docs/architecture/DELIVERY_RADIUS.md for where the real check happens.
  double? distanceToShopKm(String shopId) {
    final riderLat = _riderService.status.value.latitude;
    final riderLon = _riderService.status.value.longitude;
    final shop = shopCache[shopId];
    if (riderLat == null || riderLon == null || shop?.latitude == null || shop?.longitude == null) {
      return null;
    }
    return haversineKm(riderLat, riderLon, shop!.latitude!, shop.longitude!);
  }

  Future<void> toggleOnline(bool goOnline) async {
    toggleError.value = null;
    if (goOnline) {
      final error = await _riderService.goOnline();
      if (error != null) toggleError.value = error;
    } else {
      await _riderService.goOffline();
    }
  }
}
