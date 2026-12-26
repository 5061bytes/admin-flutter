import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karrgo_admin_f/core/lan/lan_en.dart';
import 'package:karrgo_admin_f/core/lan/lan_ta.dart';
import 'package:karrgo_admin_f/core/navigation/shell.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';
import 'package:karrgo_admin_f/features/session/presentation/sign_in.dart';
import 'package:karrgo_admin_f/features/payments/presentation/payments.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

const boundary = ValueKey('console');
Future<void> boot(WidgetTester tester, Size size) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    RepaintBoundary(key: boundary, child: KarrgoAdmin(prefs)),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText).first, 'raj');
  await tester.enterText(find.byType(EditableText).last, '123');
  await tap(tester, 'Sign in');
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/figma/crest.png'),
      tester.element(find.byType(ConsoleShell)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> navigate(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(ConsoleShell))).go(route);
  await tester.pumpAndSettle();
}

Future<void> changeConsoleLanguage(WidgetTester tester, String label) async {
  await navigate(tester, '/settings');
  await tap(tester, label);
}

void changeLanguageInPlace(WidgetTester tester, Lan language) {
  tester.element(find.byType(PageBody)).read<AppCubit>().setLanguage(language);
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> capture(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('PREVIEWS')) return;
  final node = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
  await tester.runAsync(() async {
    final image = await node.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/previews/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await font.load();
    final tamil = FontLoader('NotoSansTamil')
      ..addFont(rootBundle.load('assets/fonts/NotoSansTamil-Variable.ttf'));
    await tamil.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  test('Both admin catalogs contain the same keys and format arguments', () {
    expect(kLanTa.keys, unorderedEquals(kLanEn.keys));
    final token = RegExp(r'\{\w+\}');
    for (final key in kLanEn.keys) {
      expect(kLanTa[key]!.trim(), isNotEmpty, reason: key);
      expect(
        token.allMatches(kLanTa[key]!).map((m) => m[0]),
        unorderedEquals(token.allMatches(kLanEn[key]!).map((m) => m[0])),
        reason: key,
      );
    }
  });
  const routes = [
    '/',
    '/rides',
    '/rides/KR-1046/assign',
    '/drivers',
    '/drivers/new',
    '/customers',
    '/prices',
    '/prices/masters',
    '/vehicles',
    '/help-support',
    '/language-master',
    '/service-areas',
    '/ride-request-settings',
    '/control-master',
    '/content',
    '/prices/new',
    '/legal',
    '/settings',
    '/prices/0',
    '/reports',
    '/reports/ledger',
    '/reports/settlements',
    '/reports/performance',
    '/themes',
    '/payments',
    '/payments/settlements',
    '/payments/KR-P1084',
    '/payments/KR-P1084/refund',
    '/payments/dispute',
  ];
  for (final width in [1360, 390, 320, 768, 1080]) {
    testWidgets('Switch to Tamil and navigate all routes at $width', (
      tester,
    ) async {
      await boot(tester, Size(width.toDouble(), 950));
      expect(AppStrings.instance.language, Lan.en);
      await changeConsoleLanguage(tester, 'தமிழ்');
      expect(AppStrings.instance.language, Lan.ta);
      for (final route in routes) {
        await navigate(tester, route);
        expect(tester.takeException(), isNull, reason: '$width $route');
        expect(
          Localizations.localeOf(tester.element(find.byType(PageBody))),
          const Locale('ta'),
        );
        expect(
          find.textContaining(RegExp(r'^~[a-zA-Z]')),
          findsNothing,
          reason: route,
        );
        if ((width == 390 || width == 1360) &&
            [
              '/',
              '/payments',
              '/themes',
              '/drivers',
              '/payments/KR-P1084/refund',
            ].contains(route)) {
          await capture(
            tester,
            'ta-$width-${route == '/' ? 'overview' : route.substring(1).replaceAll('/', '-')}',
          );
        }
      }
      await changeConsoleLanguage(tester, 'English');
      await navigate(tester, '/payments/dispute');
      expect(find.text('Dispute case'), findsWidgets);
    });
  }
  for (final width in [1360, 390, 768, 320, 1080]) {
    testWidgets('All console routes at $width', (tester) async {
      await boot(tester, Size(width.toDouble(), width == 390 ? 968 : 926));
      for (final route in routes) {
        final referenceHeight = switch ((width, route)) {
          (390, '/themes') => 1190.0,
          (390, '/drivers') => 888.0,
          (390, '/prices') => 1109.0,
          (390, '/payments') => 1113.0,
          (1360, '/payments') => 1025.0,
          _ => width == 390 ? 968.0 : 926.0,
        };
        tester.view.physicalSize = Size(width.toDouble(), referenceHeight);
        await navigate(tester, route);
        expect(tester.takeException(), isNull, reason: '$width $route');
        expect(find.byType(PageBody), findsOneWidget, reason: route);
        if (width == 1360 || width == 390) {
          await capture(
            tester,
            '$width-${route == '/' ? 'overview' : route.substring(1).replaceAll('/', '-')}',
          );
        }
      }
    });
  }
  testWidgets('Phone with larger accessibility text and landscape rotation', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await boot(tester, const Size(320, 640));
    for (final route in routes) {
      await navigate(tester, route);
      expect(tester.takeException(), isNull, reason: route);
    }
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.text('Dispute case'), findsWidgets);
    await changeConsoleLanguage(tester, 'தமிழ்');
    await navigate(tester, '/payments/dispute');
    expect(find.text(AppStrings.instance.disputeCase), findsWidgets);
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    for (final route in routes) {
      await navigate(tester, route);
      expect(tester.takeException(), isNull, reason: route);
    }
  });
  testWidgets('Tamil remains selected through phone sign-out and sign-in', (
    tester,
  ) async {
    await boot(tester, const Size(320, 640));
    await changeConsoleLanguage(tester, 'தமிழ்');
    final tamil = AppStrings.instance;
    tester
        .element(find.byType(ConsoleShell))
        .read<SessionBloc>()
        .add(const SignOut());
    await tester.pumpAndSettle();
    expect(find.text(tamil.adminSignIn), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'raj');
    await tester.enterText(find.byType(EditableText).last, '123');
    await tap(tester, tamil.signIn);
    expect(find.text(tamil.overview), findsWidgets);
    expect(AppStrings.instance.language, Lan.ta);
  });
  testWidgets('Settings show the active language and appearance choices', (
    tester,
  ) async {
    await boot(tester, const Size(390, 900));
    await navigate(tester, '/settings');

    ActionButton button(String title) => tester
        .widgetList<ActionButton>(find.byType(ActionButton))
        .firstWhere((button) => button.title == title);

    expect(button('English').primary, isTrue);
    expect(button('தமிழ்').primary, isFalse);
    expect(button('Light background').primary, isTrue);
    expect(button('Dark background').primary, isFalse);

    await tap(tester, 'தமிழ்');
    expect(button('English').primary, isFalse);
    expect(button('தமிழ்').primary, isTrue);

    await tap(tester, AppStrings.instance.darkBackground);
    expect(button(AppStrings.instance.lightBackground).primary, isFalse);
    expect(button(AppStrings.instance.darkBackground).primary, isTrue);
    final background = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(PageBody),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(background.color, navy);
    await tap(tester, AppStrings.instance.lightBackground);
    final lightBackground = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(PageBody),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(lightBackground.color, canvas);
  });
  testWidgets(
    'Changing language preserves login input and translates visible errors',
    (tester) async {
      await boot(tester, const Size(1360, 900));
      await tap(tester, 'Sign out');
      await tester.enterText(find.byType(EditableText).first, 'invalid');
      await tap(tester, 'Sign in');
      expect(find.text('User name'), findsOneWidget);
      tester
          .element(find.byType(SignInScreen))
          .read<AppCubit>()
          .setLanguage(Lan.ta);
      await tester.pumpAndSettle();
      expect(find.text('invalid'), findsOneWidget);
      expect(find.text(AppStrings.instance.passwordHint), findsWidgets);
      expect(find.text('நிர்வாகி உள்நுழைவு'), findsOneWidget);
      await capture(tester, 'ta-sign-in');
    },
  );
  testWidgets(
    'Switching locale preserves filters and the refund under review',
    (tester) async {
      await boot(tester, const Size(390, 844));
      await navigate(tester, '/payments');
      await tap(tester, 'Status');
      await tester.tap(find.widgetWithText(PopupMenuItem<String>, 'Failed'));
      await tester.pumpAndSettle();
      changeLanguageInPlace(tester, Lan.ta);
      await tester.pumpAndSettle();
      expect(find.text('KR-P1082'), findsOneWidget);
      expect(find.text('KR-P1084'), findsNothing);
      await navigate(tester, '/payments/KR-P1084/refund');
      await tester.enterText(find.byType(EditableText).first, '123.45');
      await tester.enterText(find.byType(EditableText).last, 'Trip shortened');
      changeLanguageInPlace(tester, Lan.en);
      await tester.pumpAndSettle();
      expect(find.text('Trip shortened'), findsOneWidget);
      expect(find.text('123.45'), findsOneWidget);
      await tap(tester, 'Send for approval');
      changeLanguageInPlace(tester, Lan.ta);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.instance.fareAdjustment), findsOneWidget);
      await tap(tester, AppStrings.instance.approveSubmit);
      expect(
        find.text(AppStrings.instance.processedAmount('₹123.45')),
        findsOneWidget,
      );
      expect(find.text('₹226.55'), findsOneWidget);
      await capture(tester, 'ta-refund-confirmation');
    },
  );
  testWidgets('Payment filters, paging and changing display size', (
    tester,
  ) async {
    await boot(tester, const Size(1360, 1025));
    await tap(tester, 'Payments');
    await tap(tester, 'Next page');
    expect(find.text('KR-P1084'), findsNothing);
    await tap(tester, 'Previous page');
    await tap(tester, 'All methods');
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, 'Card'));
    await tester.pumpAndSettle();
    expect(find.text('KR-P1084'), findsNothing);
    expect(find.text('KR-P1082'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '1082');
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.text('KR-P1082'), findsOneWidget);
    expect(find.text('1082'), findsOneWidget);
  });
  testWidgets('Payment search displays and recovers from its empty state', (
    tester,
  ) async {
    await boot(tester, const Size(390, 844));
    await navigate(tester, '/payments');
    await tester.enterText(find.byType(EditableText).first, 'no-such-payment');
    await tester.pumpAndSettle();
    expect(find.byType(EmptyResults), findsOneWidget);
    expect(find.textContaining('0–0'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'KR-P1084');
    await tester.pumpAndSettle();
    expect(find.byType(EmptyResults), findsNothing);
    expect(find.text('KR-P1084'), findsNWidgets(2));
  });
  testWidgets('Mobile navigation, customers and account access', (
    tester,
  ) async {
    await boot(tester, const Size(390, 844));
    await tap(tester, 'Drivers');
    expect(find.text('Karthik Selvan'), findsOneWidget);
    await tap(tester, 'Approve');
    expect(find.text('Approve'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tap(tester, 'More');
    await tap(tester, 'Customers');
    expect(find.text('Customer directory'), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.instance.signOut));
    await tester.pumpAndSettle();
    expect(find.text('Admin sign in'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'raj');
    await tester.enterText(find.byType(EditableText).last, '123');
    await tap(tester, 'Sign in');
    expect(find.text('Live service map'), findsOneWidget);
  });
  testWidgets('Desktop navigation, sign out and login validation', (
    tester,
  ) async {
    await boot(tester, const Size(1360, 900));
    await tap(tester, 'Open live rides');
    await tester.enterText(find.byType(EditableText), '1047');
    await tester.pumpAndSettle();
    expect(find.text('KR-1048'), findsNothing);
    expect(find.text('KR-1047'), findsOneWidget);
    await tap(tester, 'Sign out');
    await capture(tester, 'sign-in');
    await tap(tester, 'Sign in');
    expect(find.text('User name'), findsWidgets);
  });
  testWidgets('Desktop detail pages expose a back action', (tester) async {
    await boot(tester, const Size(1360, 900));
    await navigate(tester, '/payments/KR-P1084');
    await tester.tap(find.byTooltip(AppStrings.instance.back));
    await tester.pumpAndSettle();
    expect(find.byType(Payments), findsOneWidget);
  });
  testWidgets('Price validation and saved fare', (tester) async {
    await boot(tester, const Size(1360, 926));
    await tap(tester, 'Fixed prices');
    await tap(tester, 'Edit prices');
    await tester.enterText(find.byType(EditableText).first, '0');
    await tap(tester, 'Save prices');
    expect(find.textContaining('positive whole fare'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '375');
    await tap(tester, 'Save prices');
    expect(find.text('₹375'), findsOneWidget);
  });
  testWidgets('Theme selection is independent for each app', (tester) async {
    await boot(tester, const Size(1360, 926));
    await tap(tester, 'App Themes');
    await tap(tester, 'Apply to rider app');
    expect(find.text('Royal Crest'), findsWidgets);
    await tester.tap(find.text('Driver app').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Replace Night Shift with Karrgo Classic'),
      findsOneWidget,
    );
    await tap(tester, 'Apply to driver app');
    expect(find.text('Royal Crest'), findsNWidgets(2));
  });
  for (final full in [false, true]) {
    testWidgets('Review and approve a ${full ? 'full' : 'partial'} refund', (
      tester,
    ) async {
      await boot(tester, full ? const Size(390, 844) : const Size(1360, 926));
      if (full) await tap(tester, 'More');
      await tap(tester, 'Payments');
      await tap(tester, 'KR-P1084');
      await tap(tester, 'Start refund');
      if (full) await tap(tester, 'Full refund');
      await tap(tester, 'Send for approval');
      await capture(tester, 'approval-$full');
      await tap(tester, 'Return for edits');
      await tap(tester, 'Send for approval');
      await tap(tester, 'Approve & submit');
      await capture(tester, 'confirmation-$full');
      expect(find.text('Refund confirmation'), findsOneWidget);
      await tap(tester, 'Back to payment');
      expect(find.text('Start refund'), full ? findsNothing : findsOneWidget);
      if (!full) expect(find.text('₹200.00'), findsOneWidget);
    });
  }
}
