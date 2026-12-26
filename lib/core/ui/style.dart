import 'package:intl/intl.dart';
import 'package:karrgo_core/core/show_msg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:karrgo_admin_f/core/lan/lan_keys.dart';

const navy = Color(0xff0a1931),
    ink = Color(0xff152942),
    muted = Color(0xff53657c),
    canvas = Color(0xffeff4f8),
    line = Color(0xffdde6ef),
    teal = Color(0xff14b8a6),
    green = Color(0xff00665a),
    aqua = Color(0xff81f1db),
    white = Color(0xffffffff),
    lightInk = Color(0xffa7bad1),
    darkLine = Color(0xff35485e);
const semi = FontWeight.w600, bold = FontWeight.w700;
const rule = Divider(height: 1, thickness: 1, color: line);

ThemeData get consoleTheme => ThemeData(
  fontFamily: 'Inter',
  fontFamilyFallback: const ['NotoSansTamil'],
  scaffoldBackgroundColor: canvas,
  colorScheme: ColorScheme.fromSeed(seedColor: teal)
      .copyWith(primary: green, onSurface: ink, surface: white),
  dividerColor: line,
  splashFactory: InkRipple.splashFactory,
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    hintStyle: font(13, color: muted),
    enabledBorder: fieldBorder(line),
    focusedBorder: fieldBorder(teal),
    border: fieldBorder(line),
    errorBorder: fieldBorder(Tone.red.fg),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: navy,
    behavior: SnackBarBehavior.floating,
  ),
);

OutlineInputBorder fieldBorder(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(8),
  borderSide: BorderSide(color: color),
);

enum Tone {
  positive(green, Color(0xffddf7ef)),
  blue(Color(0xff30529c), Color(0xffe7eefc)),
  amber(Color(0xff795100), Color(0xfffff0d3)),
  red(Color(0xffa02a44), Color(0xfffae7ec)),
  purple(Color(0xff5a3990), Color(0xffeee7fa)),
  neutral(muted, canvas),
  dark(white, navy);

  const Tone(this.fg, this.bg);
  final Color fg, bg;
  static Tone forStatus(String status) => switch (status) {
    LanKeys.approved ||
    LanKeys.onDuty ||
    LanKeys.active ||
    LanKeys.inProgress ||
    LanKeys.succeeded ||
    LanKeys.capture ||
    LanKeys.matched ||
    LanKeys.ready ||
    LanKeys.processed ||
    LanKeys.current ||
    LanKeys.submitted => positive,
    LanKeys.toPickup ||
    LanKeys.refunded ||
    LanKeys.refund ||
    LanKeys.partiallyRefunded => blue,
    LanKeys.awaitingDriver ||
    LanKeys.pending ||
    LanKeys.awaiting ||
    LanKeys.queued ||
    LanKeys.fee ||
    LanKeys.missing ||
    LanKeys.awaitingApproval ||
    LanKeys.actionRequired => amber,
    LanKeys.blocked || LanKeys.failed || LanKeys.mismatch => red,
    LanKeys.disputed => purple,
    _ => neutral,
  };
}

extension ScreenWidth on BuildContext {
  double get width => MediaQuery.sizeOf(this).width;
  bool get mobile => width < 650;
  bool get desktop => width >= 1080;
  bool get cards =>
      width < 940 ||
      (desktop && width < 1160) ||
      MediaQuery.textScalerOf(this).scale(13) > 16;
}

final _rupees = NumberFormat('#,##0', 'en_IN');
String money(int rupees) => '₹${_rupees.format(rupees)}';
String amount(int paise) =>
    '${paise < 0 ? '−' : ''}${money(paise.abs() ~/ 100)}.${(paise.abs() % 100).toString().padLeft(2, '0')}';

TextStyle font(
  double size, {
  Color color = ink,
  FontWeight weight = FontWeight.w400,
  double? height,
  double? tracking,
}) => TextStyle(
  fontFamily: 'Inter',
  fontFamilyFallback: const ['NotoSansTamil'],
  fontSize: size,
  color: color,
  fontWeight: weight,
  letterSpacing: tracking ?? 0,
  height: (height ?? (size == 13 ? 18 : (size * 1.34).round())) / size,
);

class Label extends StatelessWidget {
  const Label(
    this.value, {
    this.size = 13,
    this.color = ink,
    this.weight = FontWeight.w400,
    this.height,
    this.spacing,
    this.align,
    this.lines,
    super.key,
  });
  final String value;
  final double size;
  final Color color;
  final FontWeight weight;
  final double? height, spacing;
  final TextAlign? align;
  final int? lines;
  @override
  Widget build(BuildContext context) => Text(
    value,
    maxLines: lines,
    overflow: lines != null ? TextOverflow.ellipsis : null,
    textAlign: align,
    style: font(
      size,
      color: color,
      weight: weight,
      height: height,
      tracking: spacing,
    ),
  );
}

class Caption extends Label {
  const Caption(
    super.value, {
    super.size = 12,
    super.color = muted,
    super.weight,
    super.height,
    super.lines,
    super.key,
  });
}

BoxDecoration surface([
  Color color = white,
  double radius = 8,
  Color? border,
]) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: border == null ? null : Border.all(color: border),
);

void notify(BuildContext context, String message) {
  showRSnackBar(context, RMsg(msg: message), const Duration(seconds: 3), null);
}
