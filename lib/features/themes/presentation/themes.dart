import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_bloc.dart';
import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_event.dart';
import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_state.dart';

enum Palette {
  classic(
    LanKeys.classic,
    LanKeys.classicIntro,
    navy,
    teal,
    white,
    Color(0xffd5eae5),
    Color(0xffcfded9),
    Art.classicField,
    Art.smallClassic,
    Art.classicCar,
    Art.classicGo,
    Art.smallClassicGo,
  ),
  royal(
    LanKeys.royal,
    LanKeys.royalIntro,
    Color(0xff382054),
    Color(0xffeabd68),
    Color(0xfffffaf1),
    Color(0xffe7dff2),
    Color(0xffe0d3bf),
    Art.royalField,
    Art.smallRoyal,
    Art.royalCar,
    Art.royalGo,
    Art.smallRoyalGo,
  ),
  night(
    LanKeys.night,
    LanKeys.nightIntro,
    Color(0xff182b37),
    Color(0xffb7e081),
    Color(0xff20333f),
    Color(0xff263948),
    Color(0xff415560),
    Art.nightField,
    Art.smallNight,
    Art.nightCar,
    Art.nightGo,
    Art.smallNightGo,
  );

  const Palette(
    this.title,
    this.description,
    this.base,
    this.accent,
    this.paper,
    this.bg,
    this.border,
    this.field,
    this.smallField,
    this.car,
    this.go,
    this.smallGo,
  );
  final String title, description;
  final Color base, accent, paper, bg, border;
  final Art field, smallField, car, go, smallGo;
  bool get dark => this == night;
  Widget get colors => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 3,
    children: [
      for (final color in [base, accent, paper])
        Container(width: 12, height: 12, decoration: surface(color, 4, border)),
    ],
  );
}

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocConsumer<ThemesBloc, ThemesState>(
    listener: (context, s) {
      if (s.lastEvent is ThemeApplied) {
        notify(
          context,
          s.eventStatus == EventStatus.done
              ? AppStrings.instance.themeSaved
              : AppStrings.instance.themeFailed,
        );
      }
    },
    builder: (context, s) {
      final bloc = context.read<ThemesBloc>(), small = context.cards;
      final pending = s.active != s.selected;
      final selectApp = Container(
        decoration: surface(white, 9, line),
        padding: const EdgeInsets.all(3),
        child: Wrap(
          spacing: 3,
          children: [
            for (final driver in [false, true])
              Tap(
                onTap: () => bloc.add(TargetChanged(driver)),
                color: driver == s.driver ? navy : white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    (driver
                            ? s.driver
                                  ? Art.wheelSelected
                                  : Art.wheelIdle
                            : s.driver
                            ? Art.riderIdle
                            : Art.riderSelected)
                        .icon,
                    Flexible(
                      child: Label(
                        driver
                            ? context.strings.driverApp
                            : context.strings.riderApp,
                        size: 12,
                        weight: semi,
                        color: driver == s.driver ? white : muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
      final summary = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Label(
            pending
                ? context.strings.pendingChange
                : context.strings.currentTheme,
            size: 10,
            weight: bold,
            spacing: 0.7,
            color: aqua,
          ),
          Label(
            pending
                ? context.strings.replaceTheme(
                    context.strings.resolve(Palette.values[s.active].title),
                    context.strings.resolve(Palette.values[s.selected].title),
                  )
                : context.strings.resolve(Palette.values[s.active].title),
            size: small ? 16 : 18,
            weight: bold,
            color: white,
          ),
          Caption(
            pending
                ? (s.driver
                      ? context.strings.onlyDriver
                      : context.strings.onlyRider)
                : (s.driver
                      ? context.strings.activeDriver
                      : context.strings.activeRider),
            color: lightInk,
          ),
        ],
      );
      final apply = ActionButton(
        (s.driver ? context.strings.applyDriver : context.strings.applyRider),
        () => bloc.add(const ThemeApplied()),
        after: Art.apply,
        primary: true,
        large: true,
      );
      return PageBody(
        context.strings.appThemes,
        context.strings.themeIntro,
        context.strings.appearanceSection,
        Art.themesHeading,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Label(context.strings.currentThemes, size: 19, weight: bold),
              Tiles(
                minimum: 330,
                gap: small ? 8 : 14,
                children: [
                  for (final driver in [false, true])
                    _Current(
                      driver,
                      Palette.values[driver ? s.driverTheme : s.riderTheme],
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: small ? 10 : 12,
            children: [
              Heading(
                context.strings.availableThemes,
                context.strings.themeHint,
                size: small ? 19 : 22,
                action: selectApp,
              ),
              Tiles(
                columns: small ? 1 : 3,
                minimum: small ? 240 : 250,
                gap: small ? 10 : 14,
                children: [
                  for (final theme in Palette.values) _Option(theme, s, small),
                ],
              ),
            ],
          ),
          Panel(
            color: navy,
            padding: small ? 14 : 18,
            children: [
              if (small) ...[
                summary,
                if (pending) apply,
              ] else
                Row(
                  spacing: 14,
                  children: [
                    Expanded(child: summary),
                    if (pending) apply,
                  ],
                ),
            ],
          ),
        ],
      );
    },
  );
}

class _Current extends StatelessWidget {
  const _Current(this.driver, this.theme);
  final bool driver;
  final Palette theme;
  @override
  Widget build(BuildContext context) {
    final small = context.cards;
    return Panel(
      padding: small ? 13 : 17,
      children: [
        Row(
          spacing: small ? 12 : 15,
          children: [
            Container(
              width: small ? 40 : 50,
              height: small ? 40 : 50,
              decoration: surface(theme.base, 10),
              child: Center(
                child:
                    (driver
                            ? small
                                  ? Art.mobileWheel
                                  : Art.wheel
                            : small
                            ? Art.mobileRider
                            : Art.rider)
                        .icon,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Caption(
                    driver
                        ? context.strings.driverApp
                        : context.strings.riderApp,
                    weight: semi,
                  ),
                  Label(
                    context.strings.resolve(theme.title),
                    size: small ? 17 : 21,
                    weight: bold,
                    color: navy,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 7,
              children: [
                Status(LanKeys.current, dot: true),
                if (!small) theme.colors,
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.theme, this.s, this.small);
  final Palette theme;
  final ThemesState s;
  final bool small;
  @override
  Widget build(BuildContext context) {
    final current = theme.index == s.active,
        selected = s.selected == theme.index && !current;
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: small ? 6 : 9,
      children: [
        Row(
          spacing: 5,
          children: [
            Expanded(
              child: Label(
                context.strings.resolve(theme.title),
                size: small ? 16 : 20,
                weight: bold,
                color: navy,
              ),
            ),
            if (!small) theme.colors,
          ],
        ),
        Row(
          spacing: 5,
          children: [
            (theme.dark ? Art.moon : Art.sun).icon,
            Flexible(
              child: Caption(
                theme.dark
                    ? context.strings.darkAppearance
                    : context.strings.lightAppearance,
                weight: semi,
              ),
            ),
          ],
        ),
        if (!small) ...[
          Caption(context.strings.resolve(theme.description), size: 13),
          rule,
        ] else
          theme.colors,
        Row(
          spacing: 7,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: surface(
                current
                    ? Tone.positive.bg
                    : selected
                    ? green
                    : white,
                20,
                selected || current ? null : lightInk,
              ),
              child: Center(
                child: current
                    ? Art.inUse.icon
                    : selected
                    ? Art.selected.icon
                    : null,
              ),
            ),
            Flexible(
              child: Label(
                current
                    ? (s.driver
                          ? context.strings.usedByDriver
                          : context.strings.usedByRider)
                    : selected
                    ? context.strings.selected
                    : context.strings.selectTheme,
                size: 12,
                weight: semi,
                color: selected || current ? green : muted,
              ),
            ),
          ],
        ),
      ],
    );
    final preview = _Preview(theme, s.driver, small);
    return Semantics(
      selected: selected,
      child: Tap(
        onTap: () => context.read<ThemesBloc>().add(ThemeSelected(theme.index)),
        color: white,
        radius: 13,
        border: selected ? green : line,
        padding: EdgeInsets.all(small ? 11 : 13),
        child: small
            ? Row(
                spacing: 13,
                children: [
                  preview,
                  Expanded(child: detail),
                ],
              )
            : Column(spacing: 14, children: [preview, detail]),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.p, this.driver, this.small);
  final Palette p;
  final bool driver, small;
  @override
  Widget build(BuildContext context) {
    final fg = p.dark
        ? white
        : p == Palette.classic
        ? ink
        : const Color(0xff3b2842);
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Container(
        color: p.bg,
        width: small ? 116 : double.infinity,
        height: small ? 128 : 195,
        child: Stack(
          children: [
            (small ? p.smallField : p.field).background,
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: small ? 93 : 215,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      decoration: surface(p.paper, 9, p.border),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            color: p.base,
                            padding: EdgeInsets.symmetric(
                              horizontal: small ? 6 : 11,
                              vertical: small ? 5 : 7,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Label(
                                  context.strings.brand,
                                  weight: bold,
                                  color: white,
                                  size: small ? 6 : 9,
                                  spacing: 1,
                                ),
                                if (small)
                                  Container(
                                    width: 12,
                                    height: 3,
                                    decoration: surface(p.accent),
                                  )
                                else
                                  Label(
                                    driver
                                        ? context.strings.driverTag
                                        : context.strings.riderTag,
                                    size: 7,
                                    weight: semi,
                                    color: white,
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(small ? 6 : 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: small ? 5 : 7,
                              children: [
                                Label(
                                  driver
                                      ? context.strings.pickupRequest
                                      : context.strings.rideEstimate,
                                  size: small ? 8 : 12,
                                  weight: semi,
                                  color: fg.withValues(alpha: 0.72),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Label(
                                      '₹350',
                                      size: small ? 15 : 22,
                                      color: fg,
                                      weight: bold,
                                    ),
                                    if (!small)
                                      Container(
                                        decoration: surface(
                                          p.dark
                                              ? const Color(0xff304750)
                                              : p == Palette.classic
                                              ? const Color(0xffe6f4ef)
                                              : const Color(0xfff3e9d7),
                                          5,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 3,
                                        ),
                                        child: Row(
                                          spacing: 4,
                                          children: [
                                            p.car.icon,
                                            Label(
                                              context.strings.mini,
                                              size: 9,
                                              color: fg,
                                              weight: semi,
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                if (!small)
                                  Row(
                                    spacing: 5,
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 4,
                                        decoration: surface(p.accent),
                                      ),
                                      Flexible(
                                        child: Label(
                                          context.strings.sampleRoute,
                                          size: 10,
                                          color: fg.withValues(alpha: .75),
                                        ),
                                      ),
                                    ],
                                  ),
                                Container(
                                  decoration: surface(p.accent, 4),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: small ? 5 : 8,
                                    vertical: small ? 4 : 5,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Label(
                                          driver
                                              ? context.strings.acceptRide
                                              : context.strings.bookRide,
                                          size: small ? 7 : 10,
                                          weight: semi,
                                          color: p.base,
                                        ),
                                      ),
                                      (small ? p.smallGo : p.go).icon,
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
