import 'package:karrgo_admin_f/features/administration/presentation/backend_masters.dart';
import 'package:karrgo_admin_f/features/directory/presentation/backend_directory.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:karrgo_admin_f/features/directory/presentation/directory.dart';
import 'package:karrgo_admin_f/features/directory/presentation/driver_forms.dart';
import 'package:karrgo_admin_f/features/directory/presentation/reviews.dart';
import 'package:karrgo_admin_f/features/administration/presentation/admin_pages.dart';
import 'package:karrgo_admin_f/features/administration/presentation/master_configurations.dart';
import 'package:karrgo_admin_f/features/operations/operations.dart';
import 'package:karrgo_admin_f/features/operations/assign_driver.dart';
import 'package:karrgo_admin_f/features/payments/presentation/dispute.dart';
import 'package:karrgo_admin_f/features/payments/presentation/payments.dart';
import 'package:karrgo_admin_f/features/payments/presentation/refund.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/prices.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/finance_masters.dart';
import 'package:karrgo_admin_f/features/reports/presentation/reports.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/sign_in.dart';
import 'package:karrgo_admin_f/features/themes/presentation/themes.dart';
import 'package:karrgo_admin_f/features/content/presentation/content_management.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/mock/payment_data.dart';
import 'package:karrgo_admin_f/core/app_providers.dart';
import 'package:karrgo_admin_f/core/ui/filters.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/core/navigation/shell.dart';

Widget _filtered(Widget child) =>
    BlocProvider(create: (_) => Filters(), child: child);

GoRouter createRouter(
  SessionBloc session,
  SharedPreferences preferences,
) => GoRouter(
  redirect: (context, state) {
    if (session.state.checking) {
      return state.uri.path == '/splash' ? null : '/splash';
    }
    if (!session.state.authenticated) {
      return state.uri.path == '/sign-in' ? null : '/sign-in';
    }
    return state.uri.path == '/sign-in' ? '/' : null;
  },
  onException: (context, state, router) => router.go('/'),
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, _) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/figma/crest.png', width: 88, height: 96),
              const SizedBox(height: 18),
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ),
        ),
      ),
    ),
    GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
    ShellRoute(
      builder: (context, state, child) => MultiBlocProvider(
        providers: workspaceProviders(preferences),
        child: ConsoleShell(state.uri.path, child),
      ),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Overview()),
        GoRoute(
          path: '/rides',
          builder: (_, _) => _filtered(const LiveRides()),
          routes: [
            GoRoute(
              path: 'masters',
              builder: (_, state) => PricingFinanceScreen(
                initialSettlementTab:
                    state.uri.queryParameters['tab'] == 'settlement',
              ),
            ),
            GoRoute(
              path: ':id/assign',
              redirect: (_, s) =>
                  rides.any(
                    (r) =>
                        r.id == s.pathParameters['id'] &&
                        r.status == LanKeys.awaitingDriver,
                  )
                  ? null
                  : '/rides',
              builder: (_, s) => AssignDriverScreen(
                rides.firstWhere((r) => r.id == s.pathParameters['id']),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/drivers',
          builder: (_, _) => session.auth.demo
              ? _filtered(const DriversScreen())
              : const PendingKycScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, _) => const DriverOnboardingScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/customers',
          builder: (_, _) => _filtered(const CustomersScreen()),
        ),
        GoRoute(
          path: '/reviews',
          builder: (_, _) => session.auth.demo
              ? _filtered(const ReviewsScreen())
              : const RideRatingsScreen(),
        ),
        GoRoute(path: '/themes', builder: (_, _) => const ThemesScreen()),
        GoRoute(
          path: '/vehicles',
          builder: (_, _) => const VehicleMasterScreen(),
        ),
        GoRoute(
          path: '/help-support',
          builder: (_, _) => const HelpSupportScreen(),
        ),
        GoRoute(
          path: '/language-master',
          builder: (_, _) => session.auth.demo
              ? const LanguageManagementScreen()
              : const BackendLanguagesScreen(),
        ),
        GoRoute(
          path: '/service-areas',
          builder: (_, _) => const ServiceAreasScreen(),
        ),
        GoRoute(
          path: '/ride-request-settings',
          builder: (_, _) => const RideRequestSettingsScreen(),
        ),
        GoRoute(
          path: '/control-master',
          builder: (_, _) => session.auth.demo
              ? const ControlMasterScreen()
              : const BackendControlsScreen(),
        ),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(path: '/legal', builder: (_, _) => const LegalContentScreen()),
        GoRoute(
          path: '/content',
          builder: (_, _) => const ContentManagementScreen(),
        ),
        GoRoute(
          path: '/prices',
          builder: (_, _) => const Prices(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) {
                final id = state.uri.queryParameters['edit'];
                final initial = id == null
                    ? null
                    : context
                          .read<PricingBloc>()
                          .state
                          .records
                          .where((r) => r.id == id)
                          .firstOrNull;
                return FixedPriceEntryScreen(initial: initial);
              },
            ),
            GoRoute(
              path: ':index',
              redirect: (_, s) {
                final index = int.tryParse(s.pathParameters['index']!);
                return index == null ||
                        index < 0 ||
                        index >= destinations.length
                    ? '/prices'
                    : null;
              },
              builder: (_, s) => EditPrice(
                int.parse(s.pathParameters['index']!),
                key: ValueKey(s.uri.path),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/payments',
          builder: (_, _) => _filtered(const Payments()),
          routes: [
            GoRoute(
              path: 'settlements',
              builder: (_, _) => const DriverSettlementsScreen(),
            ),
            GoRoute(path: 'dispute', builder: (_, _) => const DisputeScreen()),
            GoRoute(
              path: ':id',
              redirect: (_, s) => paymentById(s.pathParameters['id']) == null
                  ? '/payments'
                  : null,
              builder: (_, s) =>
                  PaymentDetails(paymentById(s.pathParameters['id'])!),
              routes: [
                GoRoute(
                  path: 'refund',
                  builder: (_, s) => RefundScreen(
                    paymentById(s.pathParameters['id'])!,
                    key: ValueKey(s.uri.path),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/reports',
          builder: (_, _) => const ReportsScreen(Report.rides),
          routes: [
            for (final report in Report.values.skip(1))
              GoRoute(
                path: report.name,
                builder: (_, _) => _filtered(ReportsScreen(report)),
              ),
          ],
        ),
      ],
    ),
  ],
);
