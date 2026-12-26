import 'package:material_ui/material_ui.dart';

import 'package:karrgo_admin_f/core/app_cubit.dart';
import 'package:karrgo_admin_f/core/ui/art.dart';
import 'package:karrgo_admin_f/core/ui/style.dart';

class PageBody extends StatelessWidget {
  const PageBody(
    this.title,
    this.subtitle,
    this.section,
    this.art, {
    required this.children,
    this.date,
    super.key,
  });
  final String title, subtitle, section;
  final Art art;
  final String? date;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final small = context.mobile;
    // Each route paints its own background while the shell stays in place.
    return Material(
      color: context.darkBackground ? navy : canvas,
      child: SingleChildScrollView(
        key: PageStorageKey(art),
        padding: EdgeInsets.symmetric(
          horizontal: small ? 16 : 28,
          vertical: small ? 18 : 22,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: small ? 14 : 16,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Row(
                            spacing: 7,
                            children: [
                              art.icon,
                              Flexible(
                                child: Label(
                                  section,
                                  size: 10,
                                  height: 14,
                                  spacing: 0.7,
                                  weight: bold,
                                  color: context.darkBackground ? aqua : green,
                                ),
                              ),
                            ],
                          ),
                          Label(
                            title,
                            size: small ? 30 : 35,
                            height: small ? 40 : 47,
                            weight: bold,
                            color: context.darkBackground ? white : navy,
                          ),
                          Label(
                            subtitle,
                            size: small ? 13 : 14,
                            height: small ? 18 : 19,
                            color: context.darkBackground ? lightInk : muted,
                          ),
                        ],
                      ),
                    ),
                    if (date != null && !small)
                      Container(
                        decoration: surface(white, 8, line),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          spacing: 7,
                          children: [
                            Art.date.icon,
                            Label(date!, color: navy, weight: semi),
                          ],
                        ),
                      ),
                  ],
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    this.title,
    this.subtitle,
    this.action,
    this.padding = 18,
    this.gap = 10,
    this.color = white,
    this.border,
    this.children = const [],
  });
  final String? title, subtitle;
  final Widget? action;
  final double padding, gap;
  final Color color;
  final Color? border;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    decoration: surface(color, 14, border ?? (color == white ? line : null)),
    padding: EdgeInsets.all(padding + (color == navy ? 1 : 0)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        if (title != null) Heading(title!, subtitle, action: action),
        ...children,
      ],
    ),
  );
}

class Heading extends StatelessWidget {
  const Heading(
    this.title,
    this.subtitle, {
    this.action,
    this.size = 17,
    super.key,
  });
  final String title;
  final String? subtitle;
  final Widget? action;
  final double size;
  @override
  Widget build(BuildContext context) {
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        Label(title, size: size, weight: bold, color: navy),
        if (subtitle != null) Caption(subtitle!),
      ],
    );
    if (action == null) return main;
    return LayoutBuilder(
      builder: (_, c) => c.maxWidth < 440
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [main, action!],
            )
          : Row(
              spacing: 10,
              children: [
                Expanded(child: main),
                action!,
              ],
            ),
    );
  }
}

class Split extends StatelessWidget {
  const Split(
    this.main,
    this.aside, {
    super.key,
    this.asideWidth,
    this.mainFlex = 1,
    this.sideFlex = 1,
    this.minWidth = 730,
    this.gap = 14,
  });
  final Widget main, aside;
  final int mainFlex, sideFlex;
  final double? asideWidth;
  final double minWidth, gap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) => c.maxWidth < minWidth
        ? Column(
            spacing: gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [main, aside],
          )
        : Row(
            spacing: gap,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: mainFlex, child: main),
              if (asideWidth != null)
                SizedBox(width: asideWidth, child: aside)
              else
                Expanded(flex: sideFlex, child: aside),
            ],
          ),
  );
}

class Tiles extends StatelessWidget {
  const Tiles({
    required this.children,
    super.key,
    this.columns = 2,
    this.gap = 12,
    this.rowGap,
    this.equalHeights = false,
    this.minimum = 140,
  });
  final List<Widget> children;
  final int columns;
  final double gap, minimum;
  final double? rowGap;
  final bool equalHeights;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final count = ((c.maxWidth + gap) / (minimum + gap)).floor().clamp(
        1,
        columns,
      );
      final width = (c.maxWidth - gap * (count - 1)) / count;
      if (equalHeights) {
        return Column(
          spacing: rowGap ?? gap,
          children: [
            for (var start = 0; start < children.length; start += count)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (final tile in children.skip(start).take(count))
                      SizedBox(width: width, child: tile),
                  ],
                ),
              ),
          ],
        );
      }
      return Wrap(
        spacing: gap,
        runSpacing: rowGap ?? gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

typedef Metric = (String, String, String, Art);

class Metrics extends StatelessWidget {
  const Metrics(this.items, {this.finance = false, super.key});
  final List<Metric> items;
  final bool finance;
  @override
  Widget build(BuildContext context) {
    final small = context.mobile;
    return Tiles(
      columns: small
          ? 2
          : context.cards && items.length == 4
          ? 2
          : items.length,
      minimum: small ? 130 : 164,
      gap: small ? 10 : 14,
      rowGap: 14,
      equalHeights: true,
      children: [
        for (final (i, (title, value, caption, icon)) in items.indexed)
          Panel(
            padding: small && context.width < 370
                ? 12
                : finance
                ? 16
                : 18,
            gap: 5,
            color: i == 0 ? navy : white,
            children: [
              Row(
                spacing: 4,
                children: [
                  Expanded(
                    child: Label(
                      title,
                      size: small ? 11 : 13,
                      weight: semi,
                      color: i == 0 ? const Color(0xffdce8f6) : muted,
                    ),
                  ),
                  icon.icon,
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Label(
                    value,
                    weight: bold,
                    size: small
                        ? 25
                        : finance
                        ? 28
                        : 30,
                    height: small
                        ? 33
                        : finance
                        ? 38
                        : 40,
                    color: i == 0 ? white : navy,
                  ),
                ),
              ),
              Caption(
                caption,
                size: small ? 10 : 11,
                color: i == 0 ? const Color(0xff92ebdd) : muted,
              ),
            ],
          ),
      ],
    );
  }
}

class GridTable extends StatelessWidget {
  const GridTable(
    this.columns,
    this.rows, {
    super.key,
    this.onOpen,
    this.rowHeight = 49,
    this.finance = false,
  });
  final Map<String, int> columns;
  final List<List<Widget>> rows;
  final ValueChanged<int>? onOpen;
  final double rowHeight;
  final bool finance;
  @override
  Widget build(BuildContext context) {
    final widths = columns.values.toList();
    Widget buildRow(List<Widget> cells, bool header) => Container(
      constraints: BoxConstraints(
        minHeight: header ? (finance ? 29 : 31) : rowHeight,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: header ? surface(canvas, 7) : null,
      child: Row(
        spacing: 8,
        children: [
          for (final (i, cell) in cells.indexed)
            Expanded(
              flex: widths[i],
              child: Align(alignment: Alignment.centerLeft, child: cell),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildRow([
          for (final title in columns.keys)
            Caption(title, size: 11, weight: bold),
        ], true),
        if (rows.isEmpty) const EmptyResults(),
        for (final (i, cells) in rows.indexed) ...[
          if (i != 0) rule,
          if (onOpen == null)
            buildRow(cells, false)
          else
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onOpen!(i),
                child: buildRow(cells, false),
              ),
            ),
        ],
      ],
    );
  }
}

class EmptyResults extends StatelessWidget {
  const EmptyResults({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(24),
    child: Center(child: Caption(context.strings.noMatches)),
  );
}

class Detail extends StatelessWidget {
  const Detail(
    this.name,
    this.value, {
    super.key,
    this.stacked = false,
    this.dark = false,
    this.valueColor,
  });
  final String name, value;
  final bool stacked, dark;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => stacked
      ? Container(
          decoration: surface(canvas),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Caption(name, size: 11, weight: semi),
              Label(value, weight: bold),
            ],
          ),
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          children: [
            Flexible(child: Caption(name, color: dark ? lightInk : muted)),
            Flexible(
              child: Label(
                value,
                weight: semi,
                color: valueColor ?? (dark ? white : ink),
                align: TextAlign.end,
              ),
            ),
          ],
        );
}

class Note extends StatelessWidget {
  const Note(
    this.icon,
    this.title,
    this.body, {
    this.tone = Tone.blue,
    super.key,
  });
  final Art icon;
  final String title, body;
  final Tone tone;
  @override
  Widget build(BuildContext context) => Container(
    decoration: surface(tone.bg),
    padding: const EdgeInsets.all(12),
    child: Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        icon.icon,
        Expanded(
          child: Column(
            spacing: 3,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Label(title, color: tone.fg, weight: bold),
              Caption(body, color: tone.fg),
            ],
          ),
        ),
      ],
    ),
  );
}
