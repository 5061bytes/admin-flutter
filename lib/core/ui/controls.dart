import 'package:karrgo_core/core/enum/lan.dart' show Lan;
import 'package:material_ui/material_ui.dart';

import 'package:karrgo_admin_f/core/app_cubit.dart';
import 'package:karrgo_admin_f/core/lan/app_strings.dart';
import 'package:karrgo_admin_f/core/ui/art.dart';
import 'package:karrgo_admin_f/core/ui/style.dart';

class Tap extends StatelessWidget {
  const Tap({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.transparent,
    this.border,
    this.radius = 8,
    this.padding = EdgeInsets.zero,
    this.label,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color? border;
  final double radius;
  final EdgeInsetsGeometry padding;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: label,
    child: Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.title,
    this.onTap, {
    this.icon,
    this.after,
    this.primary = false,
    this.tone,
    this.large = false,
    super.key,
  });
  final String title;
  final VoidCallback? onTap;
  final Art? icon, after;
  final bool primary, large;
  final Tone? tone;
  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Tap(
      onTap: onTap,
      color: disabled
          ? line
          : primary
          ? teal
          : tone?.bg ?? white,
      border: primary || disabled || tone != null ? null : line,
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 11,
        vertical: large ? 11 : 9,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 7,
        children: [
          ?icon?.icon,
          Flexible(
            child: Label(
              title,
              weight: semi,
              color: disabled ? muted : tone?.fg ?? navy,
              align: TextAlign.center,
            ),
          ),
          ?after?.icon,
        ],
      ),
    );
  }
}

class Status extends StatelessWidget {
  const Status(
    this.value, {
    this.tone,
    this.dot = false,
    this.uppercase = false,
    this.count,
    super.key,
  });
  final String value;
  final Tone? tone;
  final bool dot;
  final bool uppercase;
  final int? count;
  @override
  Widget build(BuildContext context) {
    final colors = tone ?? Tone.forStatus(value);
    final text = context.strings.resolve(value);
    return DecoratedBox(
      decoration: surface(colors.bg, 30),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 9, vertical: dot ? 4 : 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            if (dot)
              Container(width: 5, height: 5, decoration: surface(colors.fg, 3)),
            Flexible(
              child: Label(
                uppercase ? text.toUpperCase() : text,
                size: 11,
                height: 15,
                weight: semi,
                color: colors.fg,
              ),
            ),
            if (count != null)
              Label('$count', size: 11, weight: bold, color: colors.fg),
          ],
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox(
    this.hint,
    this.changed, {
    this.finance = false,
    this.initial = '',
    super.key,
  });
  final String hint, initial;
  final ValueChanged<String> changed;
  final bool finance;
  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initial,
    onChanged: changed,
    style: font(13, color: navy, weight: semi),
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: font(13, color: navy, weight: semi),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 11, right: 7),
        child: (finance ? Art.searchPayment : Art.search).icon,
      ),
      prefixIconConstraints: const BoxConstraints(),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
    ),
  );
}

class SelectBox extends StatelessWidget {
  const SelectBox(
    this.items,
    this.value,
    this.changed, {
    this.icon = Art.down,
    this.dark = false,
    this.trailing = false,
    this.tooltip,
    super.key,
  });
  final List<String> items;
  final String value;
  final ValueChanged<String> changed;
  final Art icon;
  final bool dark, trailing;
  final String? tooltip;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: tooltip ?? context.strings.resolve(value),
    initialValue: value,
    onSelected: changed,
    position: PopupMenuPosition.under,
    itemBuilder: (_) => [
      for (final title in items)
        PopupMenuItem(
          value: title,
          child: Label(
            AppStrings.instance.resolve(title),
            weight: title == value ? bold : FontWeight.w400,
          ),
        ),
    ],
    child: Container(
      decoration: surface(
        dark ? const Color(0xff18334e) : white,
        8,
        dark ? null : line,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: [
          if (!trailing) icon.icon,
          Flexible(
            child: Label(
              context.strings.resolve(value),
              weight: semi,
              color: dark ? white : navy,
            ),
          ),
          if (trailing) icon.icon,
        ],
      ),
    ),
  );
}

class FilterBar extends StatelessWidget {
  const FilterBar(this.search, this.filters, {super.key});
  final Widget search;
  final List<Widget> filters;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final tamil = context.strings.language == Lan.ta;
      if (c.maxWidth < (tamil ? 510 : 310) ||
          (tamil && filters.length > 1 && c.maxWidth < 1040) ||
          MediaQuery.textScalerOf(context).scale(13) > 16 ||
          (filters.length > 1 && c.maxWidth < 610) ||
          (filters.length > 2 && c.maxWidth < 820)) {
        return Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            search,
            Wrap(spacing: 8, runSpacing: 8, children: filters),
          ],
        );
      }
      return Row(
        spacing: 8,
        children: [
          Expanded(child: search),
          ...filters,
        ],
      );
    },
  );
}

class Field extends StatelessWidget {
  const Field(
    this.title,
    this.controller, {
    this.hint,
    this.prefix,
    this.icon,
    this.suffix,
    this.secure = false,
    this.numeric = false,
    this.readOnly = false,
    this.validator,
    this.onChange,
    this.onSubmit,
    this.helper,
    super.key,
  });
  final TextEditingController controller;
  final String title;
  final String? hint, prefix, helper;
  final Art? icon, suffix;
  final bool secure, numeric, readOnly;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChange;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Label(title, weight: semi),
      TextFormField(
        controller: controller,
        readOnly: readOnly,
        obscureText: secure,
        validator: validator,
        errorBuilder: (context, key) =>
            Label(context.strings.resolve(key), color: Tone.red.fg, size: 12),
        onChanged: onChange,
        onFieldSubmitted: onSubmit == null ? null : (_) => onSubmit!(),
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : secure
            ? TextInputType.visiblePassword
            : null,
        textInputAction: onSubmit == null
            ? TextInputAction.next
            : TextInputAction.done,
        style: font(
          numeric ? 15 : 13,
          weight: numeric ? semi : FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: hint,
          prefixText: prefix,
          prefixStyle: font(15, weight: bold, color: green),
          prefixIcon: icon == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: icon!.icon,
                ),
          suffixIcon: suffix == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: suffix!.icon,
                ),
          prefixIconConstraints: const BoxConstraints(),
          suffixIconConstraints: const BoxConstraints(),
          errorMaxLines: 3,
        ),
      ),
      if (helper != null) Caption(helper!, size: 11),
    ],
  );
}
