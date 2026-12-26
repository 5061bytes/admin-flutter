import 'package:karrgo_admin_f/core/lan/lan_keys.dart';

typedef Ride = ({
  String id,
  String route,
  String driver,
  String vehicle,
  String status,
  int fare,
  String time,
});
typedef Driver = ({
  String name,
  String number,
  String type,
  String approval,
  bool onDuty,
});
typedef DriverDetails = ({
  String phone,
  String licence,
  String bank,
  String ifsc,
});
typedef Customer = ({
  String name,
  String id,
  String phone,
  String joined,
  int rides,
});

typedef Review = ({
  String id,
  bool aboutDriver,
  String subject,
  String author,
  String ride,
  int rating,
  String content,
  String date,
  bool reviewed,
});

const driverRatings = <String, (double, int, int)>{
  'TN 76 AX 2048': (4.8, 126, 34),
  'TN 76 BR 7190': (4.2, 88, 21),
  'TN 76 CV 3812': (0, 0, 0),
  'TN 76 DS 1640': (3.7, 42, 12),
  'TN 76 EK 7721': (4.9, 17, 5),
  'TN 76 BT 9618': (2.1, 23, 9),
  'TN 76 FM 2140': (0, 0, 0),
};

const customerRatings = <String, (double, int, int)>{
  'KR-C0241': (4.7, 12, 5),
  'KR-C0240': (4.0, 7, 3),
  'KR-C0239': (0, 0, 0),
  'KR-C0238': (3.5, 9, 4),
  'KR-C0237': (0, 0, 0),
  'KR-C0236': (4.9, 19, 8),
};

const sampleReviews = <Review>[
  (
    id: 'RV-1001',
    aboutDriver: true,
    subject: 'Arun Kumar',
    author: 'Anitha Selvi',
    ride: 'KR-1048',
    rating: 5,
    content: 'Polite and reached on time.',
    date: snapshotDate,
    reviewed: false,
  ),
  (
    id: 'RV-1002',
    aboutDriver: true,
    subject: 'Meena Ravi',
    author: 'R. Karthik',
    ride: 'KR-1047',
    rating: 3,
    content: 'Trip was fine, but pickup took longer.',
    date: '15 Dec 2026',
    reviewed: true,
  ),
  (
    id: 'RV-1003',
    aboutDriver: false,
    subject: 'Anitha Selvi',
    author: 'Arun Kumar',
    ride: 'KR-1039',
    rating: 4,
    content: 'Clear pickup instructions.',
    date: '14 Dec 2026',
    reviewed: false,
  ),
  (
    id: 'RV-1004',
    aboutDriver: false,
    subject: 'S. Prakash',
    author: 'Vijay Raj',
    ride: 'KR-1036',
    rating: 2,
    content: 'Passenger was difficult to contact.',
    date: '13 Dec 2026',
    reviewed: false,
  ),
];

const destinations = [
  LanKeys.zoneAToB,
  LanKeys.zoneBToC,
  LanKeys.zoneAToC,
  LanKeys.zoneCToB,
  LanKeys.fullDay,
];

final rides = <Ride>[
  (
    id: 'KR-1048',
    route: destinations[0],
    driver: 'Arun Kumar',
    vehicle: LanKeys.mini,
    status: LanKeys.inProgress,
    fare: 350,
    time: '10:42 AM',
  ),
  (
    id: 'KR-1047',
    route: destinations[2],
    driver: 'Meena Ravi',
    vehicle: LanKeys.suv,
    status: LanKeys.toPickup,
    fare: 650,
    time: '10:39 AM',
  ),
  (
    id: 'KR-1046',
    route: destinations[3],
    driver: LanKeys.unassigned,
    vehicle: LanKeys.mini,
    status: LanKeys.awaitingDriver,
    fare: 250,
    time: '10:34 AM',
  ),
  (
    id: 'KR-1045',
    route: destinations[1],
    driver: 'Vijay Raj',
    vehicle: LanKeys.suv,
    status: LanKeys.inProgress,
    fare: 450,
    time: '10:29 AM',
  ),
  (
    id: 'KR-1044',
    route: destinations[2],
    driver: 'Priya Mani',
    vehicle: LanKeys.mini,
    status: LanKeys.toPickup,
    fare: 400,
    time: '10:21 AM',
  ),
];

const drivers = <Driver>[
  (
    name: 'Arun Kumar',
    number: 'TN 76 AX 2048',
    type: LanKeys.mini,
    approval: LanKeys.approved,
    onDuty: true,
  ),
  (
    name: 'Meena Ravi',
    number: 'TN 76 BR 7190',
    type: LanKeys.suv,
    approval: LanKeys.approved,
    onDuty: true,
  ),
  (
    name: 'Karthik Selvan',
    number: 'TN 76 CV 3812',
    type: LanKeys.mini,
    approval: LanKeys.pending,
    onDuty: false,
  ),
  (
    name: 'Vijay Raj',
    number: 'TN 76 DS 1640',
    type: LanKeys.suv,
    approval: LanKeys.approved,
    onDuty: true,
  ),
  (
    name: 'S. Balaji',
    number: 'TN 76 EK 7721',
    type: LanKeys.suv,
    approval: LanKeys.pending,
    onDuty: false,
  ),
  (
    name: 'M. Suresh',
    number: 'TN 76 BT 9618',
    type: LanKeys.mini,
    approval: LanKeys.blocked,
    onDuty: false,
  ),
  (
    name: 'Nandha Kumar',
    number: 'TN 76 FM 2140',
    type: LanKeys.mini,
    approval: LanKeys.approved,
    onDuty: true,
  ),
];
const snapshotDate = '16 Dec 2026';

const customers = <Customer>[
  (
    name: 'Anitha Selvi',
    id: 'KR-C0241',
    phone: '1842',
    joined: snapshotDate,
    rides: 8,
  ),
  (
    name: 'R. Karthik',
    id: 'KR-C0240',
    phone: '7804',
    joined: '15 Dec 2026',
    rides: 3,
  ),
  (
    name: 'Nila Raman',
    id: 'KR-C0239',
    phone: '6129',
    joined: '15 Dec 2026',
    rides: 2,
  ),
  (
    name: 'S. Prakash',
    id: 'KR-C0238',
    phone: '0943',
    joined: '14 Dec 2026',
    rides: 5,
  ),
  (
    name: 'Divya Kumar',
    id: 'KR-C0237',
    phone: '4408',
    joined: '14 Dec 2026',
    rides: 1,
  ),
  (
    name: 'Muthu Raj',
    id: 'KR-C0236',
    phone: '3157',
    joined: '13 Dec 2026',
    rides: 7,
  ),
];
