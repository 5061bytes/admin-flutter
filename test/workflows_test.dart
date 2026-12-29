import 'package:flutter_test/flutter_test.dart';
import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/ui/downloads.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/master_config_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/control_master_bloc.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_config.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_event.dart';
import 'package:karrgo_admin_f/features/content/domain/communication_item.dart';
import 'package:karrgo_admin_f/features/content/presentation/bloc/communication_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_event.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/finance_configuration_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/domain/finance_configuration.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:karrgo_admin_f/features/payments/domain/payment.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_event.dart';
import 'package:karrgo_admin_f/features/session/domain/auth_repository.dart';
import 'package:karrgo_admin_f/features/session/data/auth_repository_impl.dart';
import 'package:karrgo_admin_f/features/session/data/auth_data_source_impl.dart';
import 'package:karrgo_admin_f/network/admin_api.dart';
import 'package:karrgo_admin_f/mock/payment_data.dart';
import 'package:karrgo_core/core/lan/app_strings.dart' as rider;
import 'package:karrgo_core/http_util.dart';

void main() {
  test('Control master enforces typed values', () {
    expect(
      isValidAdminControl(
        const AdminControl(
          id: 'commission',
          ctrlText: 'Commission',
          ctrlValue: '15',
          ctrlType: 'percentage',
          description: 'Commission rate',
        ),
      ),
      isTrue,
    );
    expect(
      isValidAdminControl(
        const AdminControl(
          id: 'commission',
          ctrlText: 'Commission',
          ctrlValue: '150',
          ctrlType: 'percentage',
          description: 'Commission rate',
        ),
      ),
      isFalse,
    );
  });
  test(
    'Legal content is sanitized and draft publishing increments version',
    () async {
      expect(
        sanitizeLegalHtml(
          '<h1 onclick="evil()">Safe</h1><script>alert(1)</script><p>Text</p>',
        ),
        '<h1>Safe</h1><p>Text</p>',
      );
      final drivers = DriversBloc();
      final admin = AdminBloc(drivers);
      addTearDown(admin.close);
      addTearDown(drivers.close);
      admin.add(
        const LegalContentSaved(true, '<h1>Updated</h1><script>bad()</script>'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(admin.state.termsHtml, '<h1>Updated</h1>');
      expect(admin.state.termsVersion, 0);
      expect(admin.state.termsPublished, isFalse);
      admin.add(
        const LegalContentSaved(true, '<h1>Updated</h1>', publish: true),
      );
      await Future<void>.delayed(Duration.zero);
      expect(admin.state.termsPublishedHtml, '<h1>Updated</h1>');
      expect(admin.state.termsVersion, 1);
      expect(admin.state.termsPublished, isTrue);
    },
  );

  test(
    'Communication records reject unsafe media and allow valid campaigns',
    () async {
      final bloc = CommunicationBloc();
      addTearDown(bloc.close);
      CommunicationItem banner(String url) => CommunicationItem(
        id: 'b1',
        kind: CommunicationKind.banner,
        title: 'Welcome',
        message: '',
        audience: 'passengersAudience',
        channel: '',
        mediaUrl: url,
        destination: '/rides',
        status: CommunicationStatus.draft,
        createdAt: DateTime(2026),
        startAt: DateTime(2026, 1),
        endAt: DateTime(2027, 1),
      );
      bloc.add(CommunicationSaved(banner('http://unsafe.example')));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.items, isEmpty);
      expect(bloc.state.error, 'invalidCommunication');
      bloc.add(CommunicationSaved(banner('https://cdn.example/banner.png')));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.items, hasLength(1));
      expect(bloc.state.error, isNull);
    },
  );

  test('Popup activation prevents overlapping active popups', () async {
    final bloc = CommunicationBloc();
    addTearDown(bloc.close);
    CommunicationItem popup(String id) => CommunicationItem(
      id: id,
      kind: CommunicationKind.popup,
      title: 'Notice',
      message: 'Message',
      audience: 'passengersAudience',
      channel: '',
      mediaUrl: '',
      destination: '/',
      status: CommunicationStatus.draft,
      createdAt: DateTime(2026),
      startAt: DateTime(2026, 1),
      endAt: DateTime(2027, 1),
    );
    bloc.add(CommunicationSaved(popup('p1')));
    await Future<void>.delayed(Duration.zero);
    bloc.add(CommunicationSaved(popup('p2')));
    await Future<void>.delayed(Duration.zero);
    bloc.add(
      const CommunicationStatusChanged('p1', CommunicationStatus.active),
    );
    await Future<void>.delayed(Duration.zero);
    bloc.add(
      const CommunicationStatusChanged('p2', CommunicationStatus.active),
    );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.error, 'popupLimit');
    expect(
      bloc.state.items.where(
        (item) => item.status == CommunicationStatus.active,
      ),
      hasLength(1),
    );
  });

  test(
    'Directory ratings distinguish unrated users and block requires reason',
    () async {
      expect(driverRatings['TN 76 CV 3812']!.$2, 0);
      expect(customerRatings['KR-C0239']!.$2, 0);
      final bloc = DriversBloc();
      addTearDown(bloc.close);
      final original = bloc.state.items.firstWhere(
        (driver) => driver.number == 'TN 76 AX 2048',
      );
      bloc.add(const DriverAccessChanged('TN 76 AX 2048', 'blocked'));
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.items
            .firstWhere((driver) => driver.number == original.number)
            .approval,
        original.approval,
      );
      bloc.add(
        const DriverAccessChanged(
          'TN 76 AX 2048',
          'blocked',
          reason: 'Repeated safety reports',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.items
            .firstWhere((driver) => driver.number == original.number)
            .approval,
        'blocked',
      );
    },
  );

  test(
    'Commission configuration preserves versions and validates ranges',
    () async {
      final bloc = FinanceConfigurationBloc();
      addTearDown(bloc.close);
      expect(bloc.state.commission.initialPeriodDays, 30);
      expect(bloc.state.commission.initialFixedPaise, 1000);
      expect(bloc.state.commission.regularBasisPoints, 1500);
      final bad = bloc.stream.first;
      bloc.add(
        CommissionConfigurationSaved(
          CommissionConfiguration(
            initialPeriodDays: 30,
            initialFixedPaise: 1000,
            regularBasisPoints: 10001,
            effectiveDate: DateTime(2026, 12, 18),
          ),
        ),
      );
      expect((await bad).error, 'invalidCommission');
      final saved = bloc.stream.first;
      bloc.add(
        CommissionConfigurationSaved(
          CommissionConfiguration(
            initialPeriodDays: 45,
            initialFixedPaise: 1500,
            regularBasisPoints: 1250,
            effectiveDate: DateTime(2027, 1, 1),
          ),
        ),
      );
      final state = await saved;
      expect(state.commission.version, 2);
      expect(state.commissionHistory.single.version, 1);
    },
  );

  test(
    'Coupon rules reject over-100-percent discounts and duplicate codes',
    () async {
      final bloc = FinanceConfigurationBloc();
      addTearDown(bloc.close);
      CouponConfiguration coupon(int percent) => CouponConfiguration(
        code: 'WELCOME',
        name: 'Welcome',
        description: '',
        discountKind: DiscountKind.percentage,
        discountValue: percent,
        validFrom: DateTime(2026, 1, 1),
        validUntil: DateTime(2027, 1, 1),
      );
      final invalid = bloc.stream.first;
      bloc.add(CouponSaved(coupon(10001)));
      expect((await invalid).error, 'invalidCoupon');
      final added = bloc.stream.first;
      bloc.add(CouponSaved(coupon(1500)));
      expect((await added).coupons, hasLength(1));
      final duplicate = bloc.stream.first;
      bloc.add(CouponSaved(coupon(500)));
      expect((await duplicate).error, 'duplicateCoupon');
    },
  );

  test(
    'Ride request timeout is bounded and keeps the configured default',
    () async {
      final bloc = MasterConfigBloc();
      addTearDown(bloc.close);
      expect(bloc.state.rideRequest.timeoutSeconds, 15);
      final rejected = bloc.stream.first;
      bloc.add(const RideRequestConfigurationSaved(121, true));
      expect((await rejected).error, 'invalidTimeout');
      final saved = bloc.stream.first;
      bloc.add(const RideRequestConfigurationSaved(30, true));
      expect((await saved).rideRequest.timeoutSeconds, 30);
    },
  );

  test('Service areas reject duplicate codes and invalid polygons', () async {
    final bloc = MasterConfigBloc();
    addTearDown(bloc.close);
    const triangle = ServiceAreaConfiguration(
      id: 'a1',
      name: 'North',
      code: 'NORTH',
      state: 'TN',
      country: 'IN',
      boundaryType: ServiceBoundaryType.polygon,
      polygon: [GeoPoint(10, 78), GeoPoint(11, 78), GeoPoint(10, 79)],
    );
    final first = bloc.stream.first;
    bloc.add(const ServiceAreaAdded(triangle));
    expect((await first).serviceAreas, hasLength(1));
    final duplicate = bloc.stream.first;
    bloc.add(const ServiceAreaAdded(triangle));
    expect((await duplicate).error, 'invalidServiceArea');
    final invalid = bloc.stream.first;
    bloc.add(
      const ServiceAreaAdded(
        ServiceAreaConfiguration(
          id: 'bad',
          name: 'Bad',
          code: 'BAD',
          state: 'TN',
          country: 'IN',
          boundaryType: ServiceBoundaryType.polygon,
          polygon: [GeoPoint(91, 181), GeoPoint(0, 0), GeoPoint(1, 1)],
        ),
      ),
    );
    expect((await invalid).error, 'invalidServiceArea');
  });

  test(
    'Vehicle master requires a unique code and retains fare metadata',
    () async {
      final drivers = DriversBloc();
      final bloc = AdminBloc(drivers);
      addTearDown(drivers.close);
      addTearDown(bloc.close);
      final added = bloc.stream.first;
      bloc.add(
        const VehicleAdded(
          'Auto',
          null,
          code: 'AUTO',
          displayName: 'Auto rickshaw',
          passengerCapacity: 3,
          additionalFarePaise: 1250,
          displayOrder: 3,
        ),
      );
      final vehicle = (await added).vehicles.last;
      expect(vehicle.code, 'AUTO');
      expect(vehicle.passengerCapacity, 3);
      expect(vehicle.additionalFarePaise, 1250);
      final duplicate = bloc.stream.first;
      bloc.add(
        const VehicleAdded(
          'Three Wheeler',
          null,
          code: 'AUTO',
          displayName: 'Auto',
          passengerCapacity: 3,
          displayOrder: 4,
        ),
      );
      expect((await duplicate).error, LanKeys.vehicleInUse);
    },
  );

  test('Admin language selection persists across app cubit creation', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final app = AppCubit(preferences: preferences);
    app.setLanguage(Lan.ta);
    await Future<void>.delayed(Duration.zero);
    expect(preferences.getString('admin-language'), 'ta');
    final restored = AppCubit(
      initialLan: preferences.getString('admin-language') == 'ta'
          ? Lan.ta
          : Lan.en,
      preferences: preferences,
    );
    expect(restored.state.lan, Lan.ta);
    await app.close();
    await restored.close();
  });

  test('Assignment accepts only an available matching driver once', () async {
    final driversBloc = DriversBloc();
    final admin = AdminBloc(driversBloc);
    addTearDown(driversBloc.close);
    addTearDown(admin.close);
    final ride = rides.firstWhere((r) => r.id == 'KR-1046');
    expect(admin.canAssign(ride, drivers.first), isFalse);
    final matching = driversBloc.state.items.firstWhere(
      (d) => d.name == 'Nandha Kumar',
    );
    expect(admin.canAssign(ride, matching), isTrue);
    admin.add(RideAssigned(ride.id, matching.number));
    await admin.stream.first;
    expect(admin.state.assignments[ride.id], matching.number);
    expect(admin.canAssign(ride, matching), isFalse);
  });
  test('Price revision retains an inactive history record', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final bloc = PricingBloc(prefs);
    addTearDown(bloc.close);
    final previous = bloc.state.records.first;
    bloc.add(const SavePrices(0, 375, 575));
    await bloc.stream.firstWhere((s) => s.fares.first.mini == 375);
    expect(bloc.state.records.first.active, isFalse);
    expect(bloc.state.records.last.active, isTrue);
    expect(bloc.state.records.last.route, previous.route);
  });
  test('Admin language changes leave the rider catalog untouched', () {
    final riderStrings = rider.AppStrings.instance;
    final app = AppCubit();
    addTearDown(app.close);
    expect(app.state.lan, Lan.en);
    final overrides = {LanKeys.overview: 'சுருக்கம்'};
    app.setLanguage(Lan.ta, languageMap: overrides);
    overrides.clear();
    expect(app.state.strings, same(AppStrings.instance));
    expect(app.state.strings.overview, 'சுருக்கம்');
    expect(app.state.strings.drivers, 'ஓட்டுநர்கள்');
    expect(rider.AppStrings.instance, same(riderStrings));
    app.setLanguage(Lan.en);
    expect(app.state.strings.overview, 'Overview');
  });

  test(
    'Configured auth calls the admin API and revokes its in-memory session',
    () async {
      final requests =
          <({Uri url, Object? body, Map<String, dynamic> headers})>[];
      final language = AppCubit();
      addTearDown(language.close);
      language.setLanguage(Lan.ta);
      final repo = AuthRepositoryImpl(
        AuthDataSourceImpl(
          AdminApi(
            baseUrl: 'https://admin.example.com/admin/api/v1',
            interceptors: [
              InterceptorsWrapper(
                onRequest: (r, handler) {
                  requests.add((url: r.uri, body: r.data, headers: r.headers));
                  handler.resolve(
                    Response(
                      requestOptions: r,
                      statusCode: 200,
                      data: {
                        'status': true,
                        'err': null,
                        'data': {
                          'accessToken': 'test-access',
                          'refreshToken': 'test-refresh',
                          'expiresIn': 60000,
                          'tokenType': 'Bearer',
                          'user': {
                            'email': 'staff@example.com',
                            'role': 'ADMIN',
                            'active': true,
                          },
                        },
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
      addTearDown(repo.dispose);
      expect(repo.demo, isFalse);
      expect(
        await repo.login('staff@example.com', 'sample'),
        const Duration(minutes: 1),
      );
      expect(HttpUtil.instance.token, 'test-access');
      language.setLanguage(Lan.en);
      await repo.logout();
      expect(HttpUtil.instance.token, isNull);
      expect(requests.first.headers['Accept-Language'], 'ta');
      expect(requests.last.headers['Accept-Language'], 'en');
      await repo.logout();
      expect(requests.map((r) => r.url.path), [
        '/admin/api/v1/auth/admin/login',
        '/admin/api/v1/auth/logout',
      ]);
      expect(requests.first.body, {
        'email': 'staff@example.com',
        'password': 'sample',
      });
      expect(requests.last.body, {'refreshToken': 'test-refresh'});
      expect(requests.last.headers['Authorization'], 'Bearer test-access');
    },
  );
  test('Configured sign-in never falls back to sample credentials', () async {
    final repo = AuthRepositoryImpl(
      AuthDataSourceImpl(
        AdminApi(
          baseUrl: 'https://admin.example.com/admin/api/v1',
          interceptors: [
            InterceptorsWrapper(
              onRequest: (r, handler) => handler.reject(
                DioException(
                  requestOptions: r,
                  response: Response(requestOptions: r, statusCode: 401),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    addTearDown(repo.dispose);
    await expectLater(
      repo.login('admin@example.com', 'demo'),
      throwsA(isA<AuthError>()),
    );
  });
  test('Capture report matches all sample pages', () {
    expect(payments.length, 110);
    final captured = payments.where((p) => p.captured);
    expect(captured.length, 106);
    expect(captured.fold<int>(0, (v, p) => v + p.total), 864000);
    expect(captured.where((p) => p.method == LanKeys.upi).length, 88);
    expect(payments.first.fee, 826);
  });
  test('INR conversion only allows whole paise and preserves precision', () {
    expect(parsePaise('0.01'), 1);
    expect(parsePaise('1.5'), 150);
    expect(parsePaise('349.99'), 34999);
    for (final bad in ['NaN', '1.999', '-1', '1e5', '']) {
      expect(parsePaise(bad), isNull);
    }
  });
  test(
    'Partial refund, duplicate, over-refund, balance and stale request',
    () async {
      final bloc = PaymentsBloc();
      addTearDown(bloc.close);
      final p = payments.first;
      Future<void> submit(
        int requested,
        int prior,
        int sequence, {
        bool full = false,
        bool error = false,
      }) async {
        final next = bloc.stream.first;
        bloc.add(
          RefundSubmitted(
            Refund(
              paymentId: p.id,
              paise: requested,
              previous: prior,
              full: full,
              reason: LanKeys.fareAdjustment,
              note: '',
              sequence: sequence,
            ),
          ),
        );
        expect(
          (await next).eventStatus,
          error ? EventStatus.error : EventStatus.done,
        );
      }

      await submit(15000, 0, 1);
      await submit(15000, 0, 1, error: true);
      await submit(20001, 15000, 2, error: true);
      await submit(10, 0, 3, error: true);
      expect(bloc.state.available(p), 20000);
      await submit(20000, 15000, 4, full: true);
      expect(bloc.state.available(p), 0);
      expect(bloc.state.newRefunds, 35000);
      expect(bloc.state.refunds.length, 2);
      for (final payment in payments.skip(1).take(6)) {
        expect(bloc.state.available(payment), 0);
      }
    },
  );
  test('Evidence is required before submitting the dispute', () async {
    final bloc = PaymentsBloc();
    addTearDown(bloc.close);
    bloc.add(const UpdateDispute(submit: true));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.dispute, LanKeys.notSubmitted);
    final ready = bloc.stream.first;
    bloc.add(const EvidenceAdded('receipt.pdf', 100));
    expect((await ready).evidence?.size, 100);
    final submitted = bloc.stream.first;
    bloc.add(const UpdateDispute(submit: true));
    expect((await submitted).dispute, LanKeys.submitted);
  });
  test('CSV export escapes quotes, commas and embedded line breaks', () {
    expect(
      toCsv([
        ['one', 'two'],
        ['a,b', 'a"b\nc'],
      ]),
      '"one","two"\r\n"a,b","a""b\nc"',
    );
  });
}
