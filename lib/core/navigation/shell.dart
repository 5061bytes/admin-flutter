import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';

import 'package:karrgo_core/core/show_msg.dart';
import 'package:flutter/services.dart';

import 'package:karrgo_admin_f/core/ui/ui.dart';

enum Section {
  overview(
    '/',
    LanKeys.overview,
    LanKeys.home,
    Art.home,
    Art.homeActive,
    Art.mobileHome,
  ),
  rides(
    '/rides',
    LanKeys.liveRides,
    LanKeys.navRides,
    Art.rides,
    Art.ridesActive,
  ),
  drivers(
    '/drivers',
    LanKeys.drivers,
    LanKeys.navDrivers,
    Art.drivers,
    Art.driversActive,
    Art.mobileDrivers,
  ),
  customers(
    '/customers',
    LanKeys.customers,
    LanKeys.customers,
    Art.customers,
    Art.customersActive,
  ),
  reviews('/reviews', LanKeys.reviews, LanKeys.reviews, Art.review, Art.review),
  prices(
    '/prices',
    LanKeys.fixedPrices,
    LanKeys.prices,
    Art.prices,
    Art.pricesActive,
    Art.mobilePrices,
  ),
  payments(
    '/payments',
    LanKeys.payments,
    LanKeys.payments,
    Art.payments,
    Art.paymentsActive,
  ),
  reports(
    '/reports',
    LanKeys.reports,
    LanKeys.navReports,
    Art.reports,
    Art.reportsActive,
  ),
  themes(
    '/themes',
    LanKeys.appThemes,
    LanKeys.themes,
    Art.themes,
    Art.themesActive,
  ),
  vehicles(
    '/vehicles',
    LanKeys.vehicleMaster,
    LanKeys.vehicleMaster,
    Art.prices,
    Art.pricesActive,
  ),
  helpSupport(
    '/help-support',
    LanKeys.helpSupport,
    LanKeys.helpSupport,
    Art.themes,
    Art.themesActive,
  ),
  languages(
    '/language-master',
    LanKeys.languageManagement,
    LanKeys.languageManagement,
    Art.themes,
    Art.themesActive,
  ),
  serviceAreas(
    '/service-areas',
    LanKeys.serviceAreas,
    LanKeys.serviceAreas,
    Art.pin,
    Art.pin,
  ),
  rideRequestSettings(
    '/ride-request-settings',
    LanKeys.rideRequestSettings,
    LanKeys.rideRequestSettings,
    Art.rides,
    Art.ridesActive,
  ),
  controlMaster(
    '/control-master',
    LanKeys.controlMaster,
    LanKeys.controlMaster,
    Art.prices,
    Art.pricesActive,
  ),
  legal(
    '/legal',
    LanKeys.legalContent,
    LanKeys.legalContent,
    Art.reports,
    Art.reportsActive,
  ),
  content(
    '/content',
    LanKeys.contentManagement,
    LanKeys.contentManagement,
    Art.reports,
    Art.reportsActive,
  ),
  settings(
    '/settings',
    LanKeys.settings,
    LanKeys.settings,
    Art.themes,
    Art.themesActive,
  );

  const Section(
    this.path,
    this.title,
    this.short,
    this.icon,
    this.selected, [
    this.small,
  ]);
  final String path, title, short;
  final Art icon, selected;
  final Art? small;
}

const sectionMenuKeys = <Section, String>{
  Section.overview: 'home',
  Section.rides: 'rides',
  Section.drivers: 'drivers',
  Section.customers: 'customers',
  Section.reviews: 'reviews',
  Section.prices: 'prices',
  Section.payments: 'payments',
  Section.reports: 'reports',
  Section.themes: 'themes',
  Section.vehicles: 'vehicles',
  Section.helpSupport: 'support',
  Section.languages: 'languages',
  Section.serviceAreas: 'serviceAreas',
  Section.rideRequestSettings: 'rideRequests',
  Section.controlMaster: 'controlMaster',
  Section.legal: 'legal',
  Section.content: 'content',
  Section.settings: 'settings',
};

// The authenticated session can replace this list with login response keys.
const allowedMenuKeys = <String>{
  'home',
  'rides',
  'drivers',
  'customers',
  'reviews',
  'prices',
  'payments',
  'reports',
  'themes',
  'vehicles',
  'support',
  'languages',
  'serviceAreas',
  'rideRequests',
  'controlMaster',
  'legal',
  'content',
  'settings',
};

List<Section> sectionsForMenuKeys(Iterable<String> keys) => Section.values
    .where((section) => keys.contains(sectionMenuKeys[section]))
    .toList(growable: false);

List<Section> get visibleSections => sectionsForMenuKeys(allowedMenuKeys);

class Brand extends StatelessWidget {
  const Brand({this.large = false, super.key});
  final bool large;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      Image.asset(
        'assets/figma/crest.png',
        width: large ? 54 : 33,
        height: large ? 59 : 37,
        fit: BoxFit.contain,
      ),
      Flexible(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Label(
              context.strings.brand,
              size: large ? 23 : 19,
              height: large ? 31 : 26,
              spacing: large ? 2.3 : 1.9,
              color: white,
              weight: bold,
            ),
            Label(
              context.strings.console,
              size: 9,
              height: 12,
              color: lightInk,
              weight: semi,
            ),
          ],
        ),
      ),
    ],
  );
}

class LanguageMenu extends StatelessWidget {
  const LanguageMenu({this.dark = false, super.key});
  final bool dark;
  @override
  Widget build(BuildContext context) => SelectBox(
    [LanKeys.english, LanKeys.tamil],
    context.watch<AppCubit>().state.lan == Lan.ta
        ? LanKeys.tamil
        : LanKeys.english,
    (key) => context.read<AppCubit>().setLanguage(
      key == LanKeys.tamil ? Lan.ta : Lan.en,
    ),
    tooltip: context.strings.chooseLanguage,
    dark: dark,
    trailing: true,
    icon: dark ? Art.mobileLanguage : Art.language,
  );
}

class ConsoleShell extends StatelessWidget {
  const ConsoleShell(this.path, this.child, {super.key});
  final String path;
  final Widget child;
  Section get current => Section.values.lastWhere(
    (s) => path == s.path || path.startsWith('${s.path}/'),
    orElse: () => Section.overview,
  );

  void signOut(BuildContext context) =>
      context.read<SessionBloc>().add(const SignOut());
  @override
  Widget build(BuildContext context) {
    final mobile = context.mobile;
    final compact = !context.desktop;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _systemBack(context);
      },
      child: Scaffold(
        backgroundColor: navy,
        body: SafeArea(
          child: Row(
            children: [
              if (!mobile) _sidebar(context, compact),
              Expanded(
                child: ColoredBox(
                  color: context.darkBackground ? navy : canvas,
                  child: Column(
                    children: [
                      if (mobile) _mobileHeader(context) else _topBar(context),
                      Expanded(child: child),
                      if (mobile &&
                          MediaQuery.viewInsetsOf(context).bottom == 0)
                        _mobileNav(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _systemBack(BuildContext context) async {
    if (path != '/') {
      context.go('/');
      return;
    }
    final shouldClose = await askConfirm(
      context: context,
      msg: RMsg(msg: context.strings.resolve(LanKeys.exitConfirmation)),
      title: context.strings.appName,
      cancelText: context.strings.cancel,
      confirmText: context.strings.resolve(LanKeys.exit),
    );
    if (shouldClose && context.mounted) SystemNavigator.pop();
  }

  Widget _sidebar(BuildContext context, bool compact) {
    Widget link(Section section) {
      final active = section == current;
      final tile = Tap(
        onTap: () => context.go(section.path),
        color: active ? const Color(0xff153a46) : navy,
        radius: 9,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Row(
          mainAxisAlignment: compact
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          spacing: 11,
          children: [
            (active ? section.selected : section.icon).icon,
            if (!compact)
              Expanded(
                child: Label(
                  context.strings.resolve(section.title),
                  weight: semi,
                  color: active ? aqua : white,
                ),
              ),
          ],
        ),
      );
      return compact
          ? Tooltip(
              message: context.strings.resolve(section.title),
              child: tile,
            )
          : tile;
    }

    return SizedBox(
      width: compact ? 72 : 224,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 15,
            vertical: 23,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (c.maxHeight - 46).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 22,
              children: [
                Column(
                  spacing: 5,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 19),
                      child: compact
                          ? Center(
                              child: Image.asset(
                                'assets/figma/crest.png',
                                width: 33,
                                height: 37,
                              ),
                            )
                          : const Brand(),
                    ),
                    if (!compact)
                      Label(
                        context.strings.workspace,
                        size: 10,
                        height: 14,
                        color: lightInk,
                        weight: bold,
                      ),
                    for (final section in visibleSections) link(section),
                  ],
                ),
                Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(color: darkLine, height: 1, thickness: 1),
                    if (!compact)
                      Row(
                        spacing: 8,
                        children: [
                          Art.pin.icon,
                          Expanded(
                            child: Label(
                              context.strings.region,
                              size: 12,
                              color: Color(0xffdce8f6),
                              weight: semi,
                            ),
                          ),
                        ],
                      ),
                    Tooltip(
                      message: context.strings.signOut,
                      child: Tap(
                        onTap: () => signOut(context),
                        color: navy,
                        child: Row(
                          mainAxisAlignment: compact
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          spacing: 8,
                          children: [
                            Art.exit.icon,
                            if (!compact)
                              Flexible(
                                child: Label(
                                  context.strings.signOut,
                                  size: 12,
                                  color: Color(0xffdce8f6),
                                  weight: semi,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Container(
    color: white,
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
    child: Row(
      spacing: 8,
      children: [
        IconButton(
          tooltip: context.strings.back,
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          icon: const Icon(Icons.arrow_back, color: navy),
        ),
        Expanded(
          child: Row(
            spacing: 10,
            children: [
              if (context.width > 760) ...[
                Tap(
                  onTap: () => context.go('/'),
                  child: Caption(context.strings.adminConsole, size: 13),
                ),
                Art.crumb.icon,
              ],
              Flexible(
                child: Tap(
                  onTap: () => context.go(current.path),
                  child: Label(
                    context.strings.resolve(current.title),
                    weight: semi,
                    lines: 1,
                  ),
                ),
              ),
              if (path.endsWith('/refund') || path.endsWith('/dispute')) ...[
                Art.dispute.icon,
                Flexible(
                  child: Label(
                    path.endsWith('/refund')
                        ? context.strings.refunds
                        : context.strings.disputeCase,
                    weight: semi,
                    lines: 1,
                  ),
                ),
              ],
            ],
          ),
        ),
        Tap(
          onTap: () => _account(context),
          color: Tone.blue.bg,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            spacing: 7,
            children: [
              Art.admin.icon,
              Label(
                context.watch<SessionBloc>().state.userName ??
                    context.strings.admin,
                color: Tone.blue.fg,
                weight: semi,
              ),
            ],
          ),
        ),
      ],
    ),
  );
  void _account(BuildContext context) {
    showRBottomSheet<void>(
      context,
      isDismissible: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Heading(sheet.strings.adminConsole, sheet.strings.sampleRegion),
                for (final s in visibleSections)
                  ListTile(
                    leading: s.icon.icon,
                    title: Label(sheet.strings.resolve(s.title)),
                    onTap: () {
                      Navigator.pop(sheet);
                      context.go(s.path);
                    },
                  ),
                rule,
                ListTile(
                  leading: Art.exit.icon,
                  title: Label(sheet.strings.signOut),
                  onTap: () {
                    Navigator.pop(sheet);
                    signOut(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileHeader(BuildContext context) => ColoredBox(
    color: navy,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Tooltip(
              message: context.strings.allSections,
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Brand(),
              ),
            ),
          ),
          IconButton(
            tooltip: context.strings.back,
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.arrow_back, color: white),
          ),
        ],
      ),
    ),
  );
  Widget _mobileNav(BuildContext context) => ColoredBox(
    color: navy,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: Row(
        children: [
          for (final s in [Section.overview, Section.rides, Section.drivers])
            Expanded(
              child: Semantics(
                selected: current == s,
                child: Tap(
                  onTap: () => context.go(s.path),
                  color: navy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      (s == current ? s.small ?? s.selected : s.icon).icon,
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Label(
                          context.strings.resolve(s.short),
                          size: 10,
                          height: 14,
                          weight: semi,
                          color: s == current ? aqua : const Color(0xffdce8f6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: Tap(
              onTap: () => _more(context),
              color: navy,
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  const Icon(Icons.more_horiz, color: aqua),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Label(
                      context.strings.resolve(LanKeys.more),
                      size: 10,
                      height: 14,
                      weight: semi,
                      color: const Color(0xffdce8f6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _more(BuildContext context) {
    showRBottomSheet<void>(
      context,
      isDismissible: true,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.1,
          children: [
            for (final s in visibleSections.where(
              (s) => ![
                Section.overview,
                Section.rides,
                Section.drivers,
              ].contains(s),
            ))
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.pop(sheet);
                  context.go(s.path);
                },
                child: Container(
                  decoration: surface(white, 12, line),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      s.icon.icon,
                      Label(
                        sheet.strings.resolve(s.short),
                        align: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
