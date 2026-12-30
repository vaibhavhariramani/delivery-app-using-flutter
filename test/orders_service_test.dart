import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_bazaar_delivery/app/modules/home/controllers/home_controller.dart';
import 'package:local_bazaar_delivery/app/modules/shops/shop_widgets.dart';
import 'package:local_bazaar_delivery/constants/order_status.dart';
import 'package:local_bazaar_delivery/models/delivery_order.dart';
import 'package:local_bazaar_delivery/models/rider.dart';
import 'package:local_bazaar_delivery/services/auth_service.dart';
import 'package:local_bazaar_delivery/services/orders_service.dart';
import 'package:local_bazaar_delivery/services/shops_service.dart';
import 'package:local_bazaar_delivery/utils/distance.dart';

Map<String, dynamic> order(String status, {String? riderId, int placedAtMs = 1000}) => <String, dynamic>{
      'shopId': 's1',
      'status': status,
      'name': 'Asha',
      'phone': '+91-9876543210',
      'address': '12 MG Road',
      'latitude': 12.97,
      'longitude': 77.59,
      'total': 250,
      'deliveryCharges': '30',
      'currencyType': 'INR',
      'riderId': riderId,
      'dateOfOrder': Timestamp.fromMillisecondsSinceEpoch(placedAtMs),
    };

void main() {
  late FakeFirebaseFirestore db;
  late OrdersService service;

  setUp(() {
    db = FakeFirebaseFirestore();
    service = OrdersService(firestore: db, currentRiderUid: () => 'rider-1');
  });

  group('DeliveryOrder.fromDoc', () {
    test('maps the shared OnlineOrders fields', () async {
      await db.collection('OnlineOrders').doc('o1').set(order(OrderStatus.readyForPickup));
      final DeliveryOrder o = DeliveryOrder.fromDoc(await db.collection('OnlineOrders').doc('o1').get());
      expect(o.id, 'o1');
      expect(o.customerName, 'Asha');
      expect(o.total, 250);
      expect(o.deliveryCharges, 30); // stored as a string by the customer app
      expect(o.riderId, isNull);
      expect(o.placedAt, DateTime.fromMillisecondsSinceEpoch(1000));
    });

    test('tolerates a nearly empty document', () async {
      await db.collection('OnlineOrders').doc('o2').set(<String, dynamic>{'status': 'placed'});
      final DeliveryOrder o = DeliveryOrder.fromDoc(await db.collection('OnlineOrders').doc('o2').get());
      expect(o.total, 0);
      expect(o.deliveryCharges, 0);
      expect(o.customerLatitude, isNull);
    });
  });

  test('ShopLocation parses string coordinates from Shops', () async {
    await db.collection('Shops').doc('s1').set(<String, dynamic>{
      'name': 'Fresh Mart',
      'latitude': '12.9716',
      'longitude': 'not-a-number',
    });
    final ShopLocation? shop = await service.shop('s1');
    expect(shop!.name, 'Fresh Mart');
    expect(shop.latitude, closeTo(12.9716, 1e-9));
    expect(shop.longitude, isNull);
    expect(await service.shop('missing'), isNull);
  });

  test('available feed shows only unassigned ready-for-pickup orders, oldest first', () async {
    final CollectionReference<Map<String, dynamic>> orders = db.collection('OnlineOrders');
    await orders.doc('new').set(order(OrderStatus.readyForPickup, placedAtMs: 3000));
    await orders.doc('old').set(order(OrderStatus.readyForPickup, placedAtMs: 1000));
    await orders.doc('taken').set(order(OrderStatus.readyForPickup, riderId: 'rider-2'));
    await orders.doc('cooking').set(order(OrderStatus.preparing));

    final List<DeliveryOrder> feed = await service.availableOrders().first;
    expect(feed.map((DeliveryOrder o) => o.id), <String>['old', 'new']);
  });

  test('active orders are this rider\'s in-progress deliveries only', () async {
    final CollectionReference<Map<String, dynamic>> orders = db.collection('OnlineOrders');
    await orders.doc('a').set(order(OrderStatus.riderAssigned, riderId: 'rider-1'));
    await orders.doc('b').set(order(OrderStatus.outForDelivery, riderId: 'rider-1'));
    await orders.doc('done').set(order(OrderStatus.delivered, riderId: 'rider-1'));
    await orders.doc('other').set(order(OrderStatus.pickedUp, riderId: 'rider-2'));

    final List<DeliveryOrder> active = await service.myActiveOrders().first;
    expect(active.map((DeliveryOrder o) => o.id).toSet(), <String>{'a', 'b'});
  });

  test('signed-out rider sees no active orders or history', () async {
    final OrdersService signedOut = OrdersService(firestore: db, currentRiderUid: () => null);
    expect(await signedOut.myActiveOrders().first, isEmpty);
    expect(await signedOut.myHistory().first, isEmpty);
  });

  test('pickup -> out for delivery -> delivered updates status and credits the rider', () async {
    await db.collection('OnlineOrders').doc('o1').set(order(OrderStatus.riderAssigned, riderId: 'rider-1'));

    await service.markPickedUp('o1');
    expect((await db.collection('OnlineOrders').doc('o1').get())['status'], OrderStatus.pickedUp);

    await service.markOutForDelivery('o1');
    expect((await db.collection('OnlineOrders').doc('o1').get())['status'], OrderStatus.outForDelivery);

    await service.markDelivered('o1', earningAmount: 30);
    await db.collection('OnlineOrders').doc('o2').set(order(OrderStatus.outForDelivery, riderId: 'rider-1'));
    await service.markDelivered('o2', earningAmount: 25);

    final Map<String, dynamic> o1 = (await db.collection('OnlineOrders').doc('o1').get()).data()!;
    expect(o1['status'], OrderStatus.delivered);
    expect(o1['deliveredAt'], isA<Timestamp>());
    final Map<String, dynamic> rider = (await db.collection('Riders').doc('rider-1').get()).data()!;
    expect(rider['totalEarnings'], 55);
    expect(rider['completedDeliveries'], 2);

    final List<DeliveryOrder> history = await service.myHistory().first;
    expect(history.map((DeliveryOrder o) => o.id).toSet(), <String>{'o1', 'o2'});
  });

  test('a rider is unapproved unless the admin panel says so', () {
    expect(Rider.fromMap('r', <String, dynamic>{'userType': 'RIDER'}).approved, isFalse);
    expect(Rider.fromMap('r', <String, dynamic>{'riderApproved': true}).approved, isTrue);
  });

  test('suspended means approval was switched off, not never given', () {
    expect(Rider.fromMap('r', <String, dynamic>{}).suspended, isFalse);
    expect(Rider.fromMap('r', <String, dynamic>{'riderApproved': true}).suspended, isFalse);
    expect(Rider.fromMap('r', <String, dynamic>{'riderApproved': false}).suspended, isTrue);
  });

  test('a shop feed has only that shop, and merged feeds list an order once', () async {
    final CollectionReference<Map<String, dynamic>> orders = db.collection('OnlineOrders');
    await orders.doc('mine').set(order(OrderStatus.readyForPickup, placedAtMs: 2000));
    await orders.doc('other').set(<String, dynamic>{
      ...order(OrderStatus.readyForPickup, placedAtMs: 1000),
      'shopId': 's2',
    });
    final List<DeliveryOrder> shop = await service.availableOrders(shopId: 's1').first;
    expect(shop.map((DeliveryOrder o) => o.id), <String>['mine']);
    final List<DeliveryOrder> all = await service.availableOrders().first;
    expect(mergeOrders(<List<DeliveryOrder>>[shop, all]).map((DeliveryOrder o) => o.id),
        <String>['other', 'mine']);
  });

  test('a rider sees their own shops and open invitations', () async {
    await db.collection('ShopRiders').doc('s1_rider-1').set(
        <String, dynamic>{'shopId': 's1', 'shopName': 'Fresh Mart', 'riderId': 'rider-1'});
    await db.collection('ShopRiders').doc('s1_rider-2').set(
        <String, dynamic>{'shopId': 's1', 'shopName': 'Fresh Mart', 'riderId': 'rider-2'});
    final shops = await riderShops(db, 'rider-1').first;
    expect(shops.single.id, 's1_rider-1');
    expect(shops.single.shopName, 'Fresh Mart');

    Future<void> invite(String id, String email, String status, Duration left) =>
        db.collection('RiderInvites').doc(id).set(<String, dynamic>{
          'email': email,
          'status': status,
          'shopName': id,
          'expiresAt': Timestamp.fromDate(DateTime.now().add(left)),
        });
    await invite('open', 'a@example.com', 'pending', const Duration(days: 1));
    await invite('old', 'a@example.com', 'pending', const Duration(days: -1));
    await invite('no', 'a@example.com', 'declined', const Duration(days: 1));
    await invite('else', 'b@example.com', 'pending', const Duration(days: 1));
    expect((await pendingInvites(db, 'a@example.com').first).map((i) => i.id), <String>['open']);
  });

  testWidgets('a wrong code keeps the dialog open with the reason', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: JoinShopDialog(onJoin: (String code) async => 'Not valid: $code')),
    ));
    await tester.tap(find.text('Join'));
    await tester.pump();
    expect(find.text('Enter the code from the shop.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ABCD');
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.text('Not valid: ABCD'), findsOneWidget);
  });

  test('deleting an account removes only that rider\'s data', () async {
    for (final String uid in <String>['rider-1', 'rider-2']) {
      await db.collection('Users').doc(uid).set(<String, dynamic>{'userType': 'RIDER'});
      await db.collection('Riders').doc(uid).set(<String, dynamic>{'isOnline': true});
      await db.collection('ShopRiders').doc(uid).set(<String, dynamic>{'riderId': uid});
    }
    await deleteRiderData(db, 'rider-1');
    for (final String collection in <String>['Users', 'Riders', 'ShopRiders']) {
      expect((await db.collection(collection).doc('rider-1').get()).exists, isFalse);
      expect((await db.collection(collection).doc('rider-2').get()).exists, isTrue);
    }
  });

  test('account deletion needs a recent sign-in', () {
    final DateTime now = DateTime(2026, 1, 1, 12);
    expect(signedInRecently(now.subtract(const Duration(minutes: 1)), now: now), isTrue);
    expect(signedInRecently(now.subtract(const Duration(minutes: 10)), now: now), isFalse);
    expect(signedInRecently(null), isFalse);
  });

  test('haversineKm gives sane distances', () {
    expect(haversineKm(12.97, 77.59, 12.97, 77.59), 0);
    // Bengaluru -> Mysuru is roughly 128 km as the crow flies.
    expect(haversineKm(12.9716, 77.5946, 12.2958, 76.6394), closeTo(128, 5));
  });
}
