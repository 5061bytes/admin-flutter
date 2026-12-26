import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as picker;

import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/control_master_bloc.dart';

class VehicleMasterScreen extends StatefulWidget {
  const VehicleMasterScreen({super.key});
  @override
  State<VehicleMasterScreen> createState() => _VehicleMasterScreenState();
}

class _VehicleMasterScreenState extends State<VehicleMasterScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminBloc>().state;
    final vehicles =
        state.vehicles
            .where(
              (vehicle) =>
                  '${vehicle.name} ${vehicle.code} ${vehicle.displayName}'
                      .toLowerCase()
                      .contains(query.toLowerCase()),
            )
            .toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return PageBody(
      context.strings.vehicleMaster,
      context.strings.preferredVehicle,
      context.strings.vehicleMaster,
      Art.pricesHeading,
      children: [
        SearchBox(context.strings.resolve(LanKeys.searchVehicles), (value) {
          setState(() => query = value);
        }),
        Align(
          alignment: Alignment.centerRight,
          child: ActionButton(
            context.strings.addVehicle,
            () => showDialog<void>(
              context: context,
              builder: (_) => const _VehicleForm(),
            ),
            primary: true,
          ),
        ),
        for (final vehicle in vehicles)
          Panel(
            children: [
              Row(
                children: [
                  if (vehicle.image != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Image.memory(
                        vehicle.image!,
                        width: 70,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                  Expanded(
                    child: Label(
                      vehicle.displayName.isEmpty
                          ? vehicle.name
                          : vehicle.displayName,
                      size: 17,
                      weight: bold,
                    ),
                  ),
                  Status(vehicle.active ? LanKeys.active : LanKeys.inactive),
                ],
              ),
              Caption(
                '${vehicle.code} · ${vehicle.passengerCapacity} ${context.strings.resolve(LanKeys.passengerCapacity)} · ${context.strings.resolve(LanKeys.displayOrder)} ${vehicle.displayOrder}',
              ),
              Caption(
                '${context.strings.resolve(LanKeys.additionalFare)} ${amount(vehicle.additionalFarePaise)}',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: ActionButton(
                  vehicle.active
                      ? context.strings.disable
                      : context.strings.enable,
                  () => context.read<AdminBloc>().add(
                    VehicleStatusChanged(vehicle.id, !vehicle.active),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _VehicleForm extends StatefulWidget {
  const _VehicleForm();
  @override
  State<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<_VehicleForm> {
  final name = TextEditingController();
  final code = TextEditingController();
  final displayName = TextEditingController();
  final passengers = TextEditingController(text: '4');
  final fare = TextEditingController(text: '0');
  final order = TextEditingController();
  Uint8List? image;
  @override
  void dispose() {
    name.dispose();
    code.dispose();
    displayName.dispose();
    passengers.dispose();
    fare.dispose();
    order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.strings.addVehicle),
    content: SizedBox(
      width: 410,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Field(context.strings.vehicleName, name),
            const SizedBox(height: 10),
            Field(context.strings.resolve(LanKeys.vehicleCode), code),
            const SizedBox(height: 10),
            Field(context.strings.resolve(LanKeys.displayName), displayName),
            const SizedBox(height: 10),
            Field(
              context.strings.resolve(LanKeys.passengerCapacity),
              passengers,
              numeric: true,
            ),
            const SizedBox(height: 10),
            Field(
              context.strings.resolve(LanKeys.additionalFare),
              fare,
              numeric: true,
            ),
            const SizedBox(height: 10),
            Field(
              context.strings.resolve(LanKeys.displayOrder),
              order,
              numeric: true,
            ),
            const SizedBox(height: 12),
            ActionButton(context.strings.vehicleImage, () async {
              final result = await picker.FilePicker.pickFile(
                type: picker.FileType.image,
              );
              if (result != null) {
                final bytes = await result.readAsBytes();
                if (mounted) setState(() => image = bytes);
              }
            }),
            if (image != null) Image.memory(image!, height: 100),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.strings.cancel),
      ),
      TextButton(
        onPressed: () {
          final capacity = int.tryParse(passengers.text);
          final displayOrder = int.tryParse(order.text);
          final farePaise = _parseRupeesPaise(fare.text);
          if (name.text.trim().isEmpty ||
              code.text.trim().isEmpty ||
              displayName.text.trim().isEmpty ||
              capacity == null ||
              capacity < 1 ||
              displayOrder == null ||
              displayOrder < 0 ||
              farePaise == null) {
            notify(context, context.strings.resolve(LanKeys.requiredField));
            return;
          }
          context.read<AdminBloc>().add(
            VehicleAdded(
              name.text,
              image,
              code: code.text,
              displayName: displayName.text,
              passengerCapacity: capacity,
              additionalFarePaise: farePaise,
              displayOrder: displayOrder,
            ),
          );
          Navigator.pop(context);
        },
        child: Text(context.strings.saveContent),
      ),
    ],
  );
}

int? _parseRupeesPaise(String input) {
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(input.trim());
  if (match == null) return null;
  final rupees = int.tryParse(match[1]!);
  final fraction = match[2] == null ? 0 : int.parse(match[2]!.padRight(2, '0'));
  if (rupees == null) return null;
  return rupees * 100 + fraction;
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => PageBody(
    context.strings.settings,
    context.strings.appearance,
    context.strings.settings,
    Art.themes,
    children: [
      Panel(
        title: context.strings.chooseLanguage,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ActionButton(
                context.strings.english,
                () => context.read<AppCubit>().setLanguage(Lan.en),
                primary: context.watch<AppCubit>().state.lan == Lan.en,
              ),
              ActionButton(
                context.strings.tamil,
                () => context.read<AppCubit>().setLanguage(Lan.ta),
                primary: context.watch<AppCubit>().state.lan == Lan.ta,
              ),
            ],
          ),
        ],
      ),
      Panel(
        title: context.strings.appearance,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ActionButton(
                context.strings.lightBackground,
                () => context.read<AppCubit>().setBackground(false),
                primary: !context.watch<AppCubit>().state.darkBackground,
              ),
              ActionButton(
                context.strings.darkBackground,
                () => context.read<AppCubit>().setBackground(true),
                primary: context.watch<AppCubit>().state.darkBackground,
              ),
            ],
          ),
        ],
      ),
      Panel(
        title: context.strings.resolve(LanKeys.settings),
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final (label, route) in [
                (LanKeys.helpSupport, '/help-support'),
                (LanKeys.rideRequestSettings, '/ride-request-settings'),
                (LanKeys.controlMaster, '/control-master'),
                (LanKeys.serviceAreas, '/service-areas'),
                (LanKeys.languageManagement, '/language-master'),
                (
                  LanKeys.settlementConfiguration,
                  '/prices/masters?tab=settlement',
                ),
              ])
                ActionButton(
                  context.strings.resolve(label),
                  () => context.go(route),
                ),
              ActionButton(
                context.strings.resolve(LanKeys.vehicleMaster),
                () => context.go('/vehicles'),
              ),
            ],
          ),
        ],
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: ActionButton(
          context.strings.signOut,
          () => context.read<SessionBloc>().add(const SignOut()),
          tone: Tone.red,
        ),
      ),
    ],
  );
}

class ControlMasterScreen extends StatelessWidget {
  const ControlMasterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ControlMasterBloc>().state.items;
    return PageBody(
      context.strings.resolve(LanKeys.controlMaster),
      context.strings.settings,
      context.strings.settings,
      Art.pricesHeading,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: ActionButton(
            context.strings.resolve(LanKeys.add),
            () => _edit(context),
            primary: true,
          ),
        ),
        Panel(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(
                    label: Label(
                      context.strings.resolve(LanKeys.ctrlText),
                      weight: bold,
                    ),
                  ),
                  DataColumn(
                    label: Label(
                      context.strings.resolve(LanKeys.ctrlValue),
                      weight: bold,
                    ),
                  ),
                  DataColumn(
                    label: Label(
                      context.strings.resolve(LanKeys.ctrlType),
                      weight: bold,
                    ),
                  ),
                  DataColumn(
                    label: Label(
                      context.strings.resolve(LanKeys.description),
                      weight: bold,
                    ),
                  ),
                  const DataColumn(label: Text('')),
                ],
                rows: [
                  for (final item in items)
                    DataRow(
                      cells: [
                        DataCell(Text(item.ctrlText)),
                        DataCell(Text(item.ctrlValue)),
                        DataCell(Text(item.ctrlType)),
                        DataCell(Text(item.description)),
                        DataCell(
                          IconButton(
                            tooltip: context.strings.edit,
                            icon: Art.edit.icon,
                            onPressed: () => _edit(context, item),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, [AdminControl? existing]) async {
    final text = TextEditingController(text: existing?.ctrlText ?? '');
    final value = TextEditingController(text: existing?.ctrlValue ?? '');
    final description = TextEditingController(
      text: existing?.description ?? '',
    );
    var type = existing?.ctrlType ?? 'text';
    final saved = await showDialog<AdminControl>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            context.strings.resolve(
              existing == null ? LanKeys.add : LanKeys.edit,
            ),
          ),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Field(context.strings.resolve(LanKeys.ctrlText), text),
                const SizedBox(height: 10),
                Field(context.strings.resolve(LanKeys.ctrlValue), value),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: InputDecoration(
                    labelText: context.strings.resolve(LanKeys.ctrlType),
                  ),
                  items: [
                    for (final (code, key) in [
                      ('text', LanKeys.controlTypeText),
                      ('number', LanKeys.controlTypeNumber),
                      ('currency', LanKeys.controlTypeCurrency),
                      ('percentage', LanKeys.controlTypePercentage),
                      ('boolean', LanKeys.controlTypeBoolean),
                    ])
                      DropdownMenuItem(
                        value: code,
                        child: Text(context.strings.resolve(key)),
                      ),
                  ],
                  onChanged: (next) => setState(() => type = next ?? type),
                ),
                const SizedBox(height: 10),
                Field(
                  context.strings.resolve(LanKeys.description),
                  description,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(context.strings.cancel),
            ),
            TextButton(
              onPressed: () {
                if (text.text.trim().isEmpty ||
                    value.text.trim().isEmpty ||
                    description.text.trim().isEmpty) {
                  notify(
                    dialog,
                    context.strings.resolve(LanKeys.requiredField),
                  );
                  return;
                }
                final control = AdminControl(
                  id:
                      existing?.id ??
                      text.text
                          .trim()
                          .replaceAll(RegExp(r'\\s+'), '_')
                          .toLowerCase(),
                  ctrlText: text.text.trim(),
                  ctrlValue: value.text.trim(),
                  ctrlType: type,
                  description: description.text.trim(),
                );
                if (!isValidAdminControl(control)) {
                  notify(
                    dialog,
                    context.strings.resolve(LanKeys.invalidControlValue),
                  );
                  return;
                }
                Navigator.pop(dialog, control);
              },
              child: Text(context.strings.resolve(LanKeys.saveConfiguration)),
            ),
          ],
        ),
      ),
    );
    text.dispose();
    value.dispose();
    description.dispose();
    if (saved != null && context.mounted) {
      context.read<ControlMasterBloc>().add(ControlSaved(saved));
    }
  }
}

class LegalContentScreen extends StatelessWidget {
  const LegalContentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminBloc>().state;
    return PageBody(
      context.strings.legalContent,
      context.strings.termsConditions,
      context.strings.settings,
      Art.reports,
      children: [
        for (final terms in [true, false])
          Panel(
            title: terms
                ? context.strings.termsConditions
                : context.strings.privacyPolicy,
            children: [
              Row(
                children: [
                  Status(
                    (terms ? state.termsPublished : state.privacyPublished)
                        ? LanKeys.published
                        : LanKeys.legalDraft,
                  ),
                  const SizedBox(width: 8),
                  Caption(
                    context.strings
                        .resolve(LanKeys.documentVersion)
                        .replaceAll(
                          '{version}',
                          '${terms ? state.termsVersion : state.privacyVersion}',
                        ),
                  ),
                ],
              ),
              if ((terms ? state.termsUpdatedAt : state.privacyUpdatedAt) !=
                  null)
                Caption(
                  '${context.strings.resolve(LanKeys.lastUpdated)} · ${(terms ? state.termsUpdatedAt : state.privacyUpdatedAt)!.toLocal().toString().split('.').first}',
                ),
              const SizedBox(height: 10),
              _HtmlPreview(terms ? state.termsHtml : state.privacyHtml),
              Align(
                alignment: Alignment.centerRight,
                child: ActionButton(
                  context.strings.resolve(LanKeys.editBlocks),
                  () => showDialog<void>(
                    context: context,
                    builder: (_) => _LegalEditor(
                      terms: terms,
                      initial: terms ? state.termsHtml : state.privacyHtml,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _LegalBlock {
  _LegalBlock(
    this.tag,
    this.text, {
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });
  String tag;
  final String text;
  final TextEditingController controller = TextEditingController();
  bool bold, italic, underline;
  void dispose() => controller.dispose();
}

class _LegalEditor extends StatefulWidget {
  const _LegalEditor({required this.terms, required this.initial});
  final bool terms;
  final String initial;
  @override
  State<_LegalEditor> createState() => _LegalEditorState();
}

class _HtmlPreview extends StatelessWidget {
  const _HtmlPreview(this.html);
  final String html;
  @override
  Widget build(BuildContext context) {
    final blocks = RegExp(
      r'<(h[1-6]|p|li)[^>]*>(.*?)</\1>',
      caseSensitive: false,
      dotAll: true,
    ).allMatches(html).toList();
    String plain(String value) => value
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocks.isEmpty) SelectableText(plain(html)),
        for (final block in blocks)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: SelectableText(
              plain(block[2]!),
              style: TextStyle(
                color: ink,
                fontWeight: block[1]!.startsWith('h')
                    ? FontWeight.w700
                    : FontWeight.w400,
                fontSize: block[1]!.startsWith('h') ? 18 : 14,
              ),
            ),
          ),
      ],
    );
  }
}

class _LegalEditorState extends State<_LegalEditor> {
  late final List<_LegalBlock> blocks = _parse(widget.initial);
  @override
  void dispose() {
    for (final block in blocks) {
      block.dispose();
    }
    super.dispose();
  }

  String _decode(String text) => text
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
  List<_LegalBlock> _parse(String html) {
    final parsed = <_LegalBlock>[];
    final matches = RegExp(
      r'<(ol|ul)\b[^>]*>([\s\S]*?)</\1>|<(h[1-6]|p)\b[^>]*>(.*?)</\3>',
      caseSensitive: false,
      dotAll: true,
    ).allMatches(html);
    for (final match in matches) {
      final listType = match[1]?.toLowerCase();
      final container = listType == null ? match[4]! : match[2]!;
      final contentMatches = listType == null
          ? <(String, String)>[(match[3]!.toLowerCase(), container)]
          : [
              for (final item in RegExp(
                r'<li\b[^>]*>(.*?)</li>',
                caseSensitive: false,
                dotAll: true,
              ).allMatches(container))
                (listType == 'ol' ? 'ol' : 'li', item[1]!),
            ];
      for (final contentMatch in contentMatches) {
        final tag = contentMatch.$1;
        final raw = contentMatch.$2;
        final content = raw
            .replaceAll(
              RegExp(
                r'<(strong|b)\b[^>]*>|</(strong|b)>',
                caseSensitive: false,
              ),
              '',
            )
            .replaceAll(
              RegExp(r'<(em|i)\b[^>]*>|</(em|i)>', caseSensitive: false),
              '',
            )
            .replaceAll(RegExp(r'<u\b[^>]*>|</u>', caseSensitive: false), '');
        final block = _LegalBlock(
          tag,
          _decode(content),
          bold: raw.contains(RegExp(r'<(strong|b)\b', caseSensitive: false)),
          italic: raw.contains(RegExp(r'<(em|i)\b', caseSensitive: false)),
          underline: raw.contains(RegExp(r'<u\b', caseSensitive: false)),
        );
        block.controller.text = block.text;
        parsed.add(block);
      }
    }
    if (parsed.isEmpty) {
      final block = _LegalBlock(
        'p',
        _decode(html.replaceAll(RegExp(r'<[^>]+>'), '')),
      );
      block.controller.text = block.text;
      parsed.add(block);
    }
    return parsed;
  }

  void _add(String tag) => setState(() => blocks.add(_LegalBlock(tag, '')));
  String _escape(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
  String _html() {
    final out = StringBuffer();
    for (final block in blocks) {
      var content = _escape(block.controller.text.trim());
      if (block.bold) content = '<strong>$content</strong>';
      if (block.italic) content = '<em>$content</em>';
      if (block.underline) content = '<u>$content</u>';
      final tag = block.tag;
      if (tag == 'li' || tag == 'ol') {
        final listTag = tag == 'ol' ? 'ol' : 'ul';
        out.write('<$listTag><li>$content</li></$listTag>');
      } else {
        out.write('<$tag>$content</$tag>');
      }
    }
    return sanitizeLegalHtml(out.toString());
  }

  Future<void> _save(bool publish) async {
    if (blocks.every((block) => block.controller.text.trim().isEmpty)) {
      notify(context, context.strings.resolve(LanKeys.requiredField));
      return;
    }
    if (publish) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.strings.resolve(LanKeys.publish)),
          content: Text(context.strings.resolve(LanKeys.confirmPublishContent)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.strings.resolve(LanKeys.publish)),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    context.read<AdminBloc>().add(
      LegalContentSaved(widget.terms, _html(), publish: publish),
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _addButton(BuildContext context, String key, String tag) =>
      ActionButton(context.strings.resolve(key), () => _add(tag));
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.strings.resolve(LanKeys.editBlocks)),
    content: SizedBox(
      width: 680,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _addButton(context, LanKeys.addHeading, 'h1'),
                _addButton(context, LanKeys.addSubheading, 'h2'),
                _addButton(context, LanKeys.addParagraph, 'p'),
                _addButton(context, LanKeys.addBullet, 'li'),
                _addButton(context, LanKeys.addNumbered, 'ol'),
              ],
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < blocks.length; index++)
              _blockEditor(context, index),
            Panel(
              title: context.strings.resolve(LanKeys.preview),
              children: [_HtmlPreview(_html())],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.strings.cancel),
      ),
      TextButton(
        onPressed: () => _save(false),
        child: Text(context.strings.resolve(LanKeys.saveDraft)),
      ),
      TextButton(
        onPressed: () => _save(true),
        child: Text(context.strings.resolve(LanKeys.publish)),
      ),
    ],
  );

  Widget _blockEditor(BuildContext context, int index) {
    final block = blocks[index];
    final label = switch (block.tag) {
      'h1' => context.strings.resolve(LanKeys.addHeading),
      'h2' => context.strings.resolve(LanKeys.addSubheading),
      'li' => context.strings.resolve(LanKeys.addBullet),
      'ol' => context.strings.resolve(LanKeys.addNumbered),
      _ => context.strings.resolve(LanKeys.addParagraph),
    };
    return Panel(
      children: [
        Row(
          children: [
            Expanded(child: Label(label, weight: semi)),
            ActionButton(
              context.strings.resolve(LanKeys.moveUp),
              index == 0
                  ? null
                  : () => setState(() {
                      blocks.insert(index - 1, blocks.removeAt(index));
                    }),
            ),
            ActionButton(
              context.strings.resolve(LanKeys.moveDown),
              index == blocks.length - 1
                  ? null
                  : () => setState(() {
                      blocks.insert(index + 1, blocks.removeAt(index));
                    }),
            ),
            ActionButton(
              context.strings.resolve(LanKeys.remove),
              () => setState(() {
                blocks.removeAt(index).dispose();
              }),
            ),
          ],
        ),
        TextField(
          controller: block.controller,
          minLines: 2,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label),
        ),
        Wrap(
          spacing: 6,
          children: [
            FilterChip(
              label: const Text('B'),
              selected: block.bold,
              onSelected: (value) => setState(() => block.bold = value),
            ),
            FilterChip(
              label: const Text('I'),
              selected: block.italic,
              onSelected: (value) => setState(() => block.italic = value),
            ),
            FilterChip(
              label: const Text('U'),
              selected: block.underline,
              onSelected: (value) => setState(() => block.underline = value),
            ),
          ],
        ),
      ],
    );
  }
}
