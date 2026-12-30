import 'package:cloud_firestore/cloud_firestore.dart';

/// A shop this rider delivers for, from `ShopRiders/{shopId}_{uid}`. They see
/// that shop's open orders without platform approval.
class RiderShop {
  final String id;
  final String shopId;
  final String shopName;

  const RiderShop({required this.id, required this.shopId, required this.shopName});

  factory RiderShop.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return RiderShop(
      id: doc.id,
      shopId: (data['shopId'] ?? '').toString(),
      shopName: (data['shopName'] ?? 'Shop').toString(),
    );
  }
}

/// A shop's invitation to this rider, from `RiderInvites/{id}`.
class ShopInvite {
  final String id;
  final String shopName;
  final DateTime? expiresAt;

  const ShopInvite({required this.id, required this.shopName, this.expiresAt});

  factory ShopInvite.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return ShopInvite(
      id: doc.id,
      shopName: (data['shopName'] ?? 'Shop').toString(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
    );
  }

  bool isExpired([DateTime? now]) =>
      expiresAt != null && !expiresAt!.isAfter(now ?? DateTime.now());
}
