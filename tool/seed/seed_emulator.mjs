// Seeds the local Firebase Emulator Suite with a demo rider, three shops
// and a realistic mix of orders, so the app has something to show.
//
// It only ever talks to the emulators: the two *_EMULATOR_HOST variables are
// set below before firebase-admin starts, and the project id starts with
// "demo-", which the Firebase tools treat as offline-only.
//
//   firebase emulators:start --project demo-local-bazaar   (terminal 1)
//   cd tool/seed && npm install && npm run seed            (terminal 2)
//
// Demo sign-in: rider@example.com / demo1234

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= '127.0.0.1:9099';

const { initializeApp } = await import('firebase-admin/app');
const { getAuth } = await import('firebase-admin/auth');
const { getFirestore, Timestamp } = await import('firebase-admin/firestore');

initializeApp({ projectId: 'demo-local-bazaar' });
const auth = getAuth();
const db = getFirestore();

const RIDER = { email: 'rider@example.com', password: 'demo1234', name: 'Arjun Meena', phone: '+91 98290 41234' };

// Jaipur, Rajasthan. The rider waits near Vaishali Nagar.
const riderLocation = { latitude: 26.9124, longitude: 75.7466 };

const shops = [
  { id: 'shop-sharma-kirana', name: 'Sharma Kirana Store', phone_number: '+91 141 235 1180', address: 'Shop 4, Amrapali Marg, Vaishali Nagar, Jaipur', latitude: 26.9139, longitude: 75.7431 },
  { id: 'shop-green-basket', name: 'Green Basket Fruits & Veg', phone_number: '+91 141 278 0045', address: 'Queens Road, near Gandhi Path, Jaipur', latitude: 26.9008, longitude: 75.7509 },
  { id: 'shop-jain-medicos', name: 'Jain Medicos', phone_number: '+91 141 236 9912', address: 'Chitrakoot Sector 2, Jaipur', latitude: 26.8995, longitude: 75.7392 },
];

const minutesAgo = (m) => Timestamp.fromDate(new Date(Date.now() - m * 60_000));
const daysAgo = (d, h = 0) => Timestamp.fromDate(new Date(Date.now() - (d * 24 + h) * 3_600_000));

async function upsertRider() {
  let user;
  try {
    user = await auth.getUserByEmail(RIDER.email);
  } catch {
    user = await auth.createUser({ email: RIDER.email, password: RIDER.password, displayName: RIDER.name });
  }
  await db.collection('Users').doc(user.uid).set({
    userType: 'RIDER',
    fullname: RIDER.name,
    email: RIDER.email,
    phone: RIDER.phone,
    riderApproved: true,
  });
  return user.uid;
}

function order(id, shop, fields) {
  return {
    id,
    data: {
      shopId: shop.id,
      currencyType: '₹',
      dateOfOrder: minutesAgo(12),
      ...fields,
    },
  };
}

async function main() {
  const uid = await upsertRider();

  for (const s of shops) {
    const { id, ...rest } = s;
    await db.collection('Shops').doc(id).set(rest);
  }

  const [kirana, greens, medicos] = shops;
  const orders = [
    // Ready for pickup, nobody has claimed them yet.
    order('LB-24117', kirana, { status: 'ready_for_pickup', name: 'Priya Sharma', phone: '+91 99280 11223', address: 'B-14, Gandhi Path West, Vaishali Nagar', latitude: 26.9071, longitude: 75.7360, total: 642, deliveryCharges: 35, dateOfOrder: minutesAgo(6) }),
    order('LB-24118', greens, { status: 'ready_for_pickup', name: 'Rahul Verma', phone: '+91 98870 55410', address: '22, Hanuman Nagar Extension, Khatipura', latitude: 26.9205, longitude: 75.7605, total: 318, deliveryCharges: 30, dateOfOrder: minutesAgo(9) }),
    order('LB-24119', medicos, { status: 'ready_for_pickup', name: 'Ananya Gupta', phone: '+91 94140 87765', address: 'Flat 302, Shree Residency, Nirman Nagar', latitude: 26.8915, longitude: 75.7468, total: 1185, deliveryCharges: 45, dateOfOrder: minutesAgo(14) }),
    order('LB-24120', kirana, { status: 'ready_for_pickup', name: 'Mohit Saini', phone: '+91 97830 22019', address: '7, Bhrigu Path, Mansarovar', latitude: 26.8702, longitude: 75.7625, total: 476, deliveryCharges: 50, dateOfOrder: minutesAgo(21) }),
    // This rider's active delivery.
    order('LB-24112', greens, { status: 'picked_up', riderId: uid, name: 'Kavita Joshi', phone: '+91 98292 64410', address: 'C-9, Shanti Nagar, Durgapura', latitude: 26.8515, longitude: 75.7942, total: 289, deliveryCharges: 40, dateOfOrder: minutesAgo(34) }),
  ];
  // Completed deliveries for the earnings tab.
  const history = [
    ['LB-24071', kirana, 'Sunita Agarwal', 'A-52, Vaishali Marg, Vaishali Nagar', 26.9102, 75.7398, 512, 35, daysAgo(0, 3)],
    ['LB-24063', medicos, 'Vikram Singh Rathore', '118, Sirsi Road, Panchyawala', 26.9301, 75.7254, 860, 45, daysAgo(0, 5)],
    ['LB-24050', greens, 'Neha Khandelwal', '3, Kanti Nagar, Ajmer Road', 26.9076, 75.7701, 240, 30, daysAgo(1, 2)],
    ['LB-24041', kirana, 'Imran Qureshi', '61, Ganesh Nagar, Chitrakoot', 26.8968, 75.7354, 1320, 50, daysAgo(1, 6)],
    ['LB-24022', greens, 'Pooja Mathur', 'D-7, Bais Godam Circle', 26.9056, 75.7889, 375, 30, daysAgo(2, 4)],
    ['LB-24010', medicos, 'Deepak Choudhary', '14, Mahaveer Nagar, Tonk Road', 26.8622, 75.8013, 690, 40, daysAgo(3, 1)],
  ];
  for (const [id, shop, name, address, latitude, longitude, total, fee, at] of history) {
    orders.push(order(id, shop, { status: 'delivered', riderId: uid, name, phone: '+91 90000 00000', address, latitude, longitude, total, deliveryCharges: fee, dateOfOrder: at, deliveredAt: at, DateOfDelivery: at }));
  }
  // Clear earlier runs, then write with auto ids like the real apps do.
  const old = await db.collection('OnlineOrders').get();
  await Promise.all(old.docs.map((d) => d.ref.delete()));
  for (const o of orders) await db.collection('OnlineOrders').add({ ...o.data, orderNumber: o.id });

  const earned = history.reduce((sum, h) => sum + h[7], 0);
  await db.collection('Riders').doc(uid).set({
    isOnline: true,
    vehicleType: 'Bike',
    location: riderLocation,
    locationUpdatedAt: Timestamp.now(),
    totalEarnings: earned,
    completedDeliveries: history.length,
  });

  console.log(`Seeded rider ${RIDER.email} / ${RIDER.password}, ${shops.length} shops and ${orders.length} orders.`);
}

await main();
