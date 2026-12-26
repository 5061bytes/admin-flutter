import 'dart:convert';

import 'package:karrgo_admin_f/core/lan/lan_en.dart';
import 'package:karrgo_admin_f/core/lan/lan_ta.dart';

import 'package:excel/excel.dart' as xlsx;
import 'package:file_picker/file_picker.dart' as picker;

import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_config.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/master_config_bloc.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});
  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final controllers = List.generate(6, (_) => TextEditingController());
  bool active = true;
  bool initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final configuration = context.read<MasterConfigBloc>().state.support;
    controllers[0].text = configuration.displayName;
    controllers[1].text = configuration.customerPhone;
    controllers[2].text = configuration.driverPhone;
    controllers[3].text = configuration.email;
    controllers[4].text = configuration.whatsApp;
    controllers[5].text = configuration.workingHours;
    active = configuration.active;
  }

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageBody(
    context.strings.resolve(LanKeys.helpSupport),
    context.strings.settings,
    context.strings.settings,
    Art.themes,
    children: [
      Panel(
        title: context.strings.resolve(LanKeys.helpSupport),
        gap: 14,
        children: [
          for (final (index, key) in [
            LanKeys.supportDisplayName,
            LanKeys.customerCarePhone,
            LanKeys.driverSupportPhone,
            LanKeys.supportEmail,
            LanKeys.whatsappNumber,
            LanKeys.supportWorkingHours,
          ].indexed)
            Field(context.strings.resolve(key), controllers[index]),
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.strings.resolve(LanKeys.activeStatus)),
              value: active,
              onChanged: (value) => setState(() => active = value),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: ActionButton(
              context.strings.resolve(LanKeys.saveConfiguration),
              () {
                context.read<MasterConfigBloc>().add(
                  SupportConfigurationSaved(
                    SupportConfiguration(
                      displayName: controllers[0].text,
                      customerPhone: controllers[1].text,
                      driverPhone: controllers[2].text,
                      email: controllers[3].text,
                      whatsApp: controllers[4].text,
                      workingHours: controllers[5].text,
                      active: active,
                    ),
                  ),
                );
                notify(
                  context,
                  context.strings.resolve(LanKeys.configurationSaved),
                );
              },
              primary: true,
            ),
          ),
        ],
      ),
    ],
  );
}

class RideRequestSettingsScreen extends StatefulWidget {
  const RideRequestSettingsScreen({super.key});
  @override
  State<RideRequestSettingsScreen> createState() =>
      _RideRequestSettingsScreenState();
}

class _RideRequestSettingsScreenState extends State<RideRequestSettingsScreen> {
  late final timeout = TextEditingController(
    text:
        '${context.read<MasterConfigBloc>().state.rideRequest.timeoutSeconds}',
  );
  bool active = true;
  bool initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    active = context.read<MasterConfigBloc>().state.rideRequest.active;
  }

  @override
  void dispose() {
    timeout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<MasterConfigBloc>().state.rideRequest;
    return PageBody(
      context.strings.resolve(LanKeys.rideRequestSettings),
      context.strings.settings,
      context.strings.settings,
      Art.rides,
      children: [
        Panel(
          title: context.strings.resolve(LanKeys.rideRequestSettings),
          gap: 14,
          children: [
            Field(
              context.strings.resolve(LanKeys.requestTimeout),
              timeout,
              numeric: true,
            ),
            Caption(context.strings.resolve(LanKeys.seconds)),
            Material(
              color: Colors.transparent,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.strings.resolve(LanKeys.activeStatus)),
                value: active,
                onChanged: (value) => setState(() => active = value),
              ),
            ),
            if (settings.updatedAt != null)
              Caption(
                '${context.strings.resolve(LanKeys.lastUpdated)} · ${settings.updatedAt!.toLocal()}',
              ),
            Align(
              alignment: Alignment.centerRight,
              child: ActionButton(
                context.strings.resolve(LanKeys.saveConfiguration),
                () {
                  final seconds = int.tryParse(timeout.text);
                  if (seconds == null) {
                    notify(
                      context,
                      context.strings.resolve(LanKeys.invalidTimeout),
                    );
                    return;
                  }
                  context.read<MasterConfigBloc>().add(
                    RideRequestConfigurationSaved(seconds, active),
                  );
                  if (seconds >= 5 && seconds <= 120) {
                    notify(
                      context,
                      context.strings.resolve(LanKeys.configurationSaved),
                    );
                  } else {
                    notify(
                      context,
                      context.strings.resolve(LanKeys.invalidTimeout),
                    );
                  }
                },
                primary: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ServiceAreasScreen extends StatefulWidget {
  const ServiceAreasScreen({super.key});
  @override
  State<ServiceAreasScreen> createState() => _ServiceAreasScreenState();
}

class _ServiceAreasScreenState extends State<ServiceAreasScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final areas = context
        .watch<MasterConfigBloc>()
        .state
        .serviceAreas
        .where(
          (area) => '${area.name} ${area.code} ${area.state} ${area.country}'
              .toLowerCase()
              .contains(query.toLowerCase()),
        )
        .toList();
    return PageBody(
      context.strings.resolve(LanKeys.serviceAreas),
      context.strings.settings,
      context.strings.settings,
      Art.pricesHeading,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            SizedBox(
              width: context.mobile ? context.width - 32 : 360,
              child: TextField(
                decoration: InputDecoration(
                  labelText: context.strings.searchRide,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => query = value),
              ),
            ),
            ActionButton(
              context.strings.resolve(LanKeys.addServiceArea),
              () => showDialog<void>(
                context: context,
                builder: (_) => const _ServiceAreaForm(),
              ),
              primary: true,
            ),
          ],
        ),
        if (areas.isEmpty)
          Panel(
            children: [
              Label(context.strings.resolve(LanKeys.noServiceAreas)),
              const SizedBox(height: 8),
              Caption(context.strings.resolve(LanKeys.illustrativeMap)),
            ],
          ),
        for (final area in areas)
          Panel(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Label(
                      '${area.name} · ${area.code}',
                      size: 17,
                      weight: bold,
                    ),
                  ),
                  Status(area.active ? LanKeys.active : LanKeys.inactive),
                ],
              ),
              Caption(
                '${area.state}, ${area.country} · ${area.boundaryType.name}',
              ),
              if (area.center != null)
                Caption(
                  '${area.center!.latitude}, ${area.center!.longitude} · ${area.radiusKm} km',
                ),
              if (area.polygon.isNotEmpty)
                Caption('${area.polygon.length} polygon points'),
              Align(
                alignment: Alignment.centerRight,
                child: ActionButton(
                  area.active
                      ? context.strings.disable
                      : context.strings.enable,
                  () => context.read<MasterConfigBloc>().add(
                    ServiceAreaStatusChanged(area.id, !area.active),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ServiceAreaForm extends StatefulWidget {
  const _ServiceAreaForm();
  @override
  State<_ServiceAreaForm> createState() => _ServiceAreaFormState();
}

class _ServiceAreaFormState extends State<_ServiceAreaForm> {
  final fields = List.generate(8, (_) => TextEditingController());
  ServiceBoundaryType boundary = ServiceBoundaryType.circle;
  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.strings.resolve(LanKeys.addServiceArea)),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, key) in [
              LanKeys.areaName,
              LanKeys.areaCode,
              LanKeys.state,
              LanKeys.country,
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Field(context.strings.resolve(key), fields[index]),
              ),
            DropdownButtonFormField<ServiceBoundaryType>(
              initialValue: boundary,
              decoration: InputDecoration(
                labelText: context.strings.resolve(LanKeys.boundaryType),
              ),
              items: [
                DropdownMenuItem(
                  value: ServiceBoundaryType.circle,
                  child: Text(
                    context.strings.resolve(LanKeys.circularBoundary),
                  ),
                ),
                DropdownMenuItem(
                  value: ServiceBoundaryType.polygon,
                  child: Text(context.strings.resolve(LanKeys.polygonBoundary)),
                ),
              ],
              onChanged: (value) =>
                  setState(() => boundary = value ?? boundary),
            ),
            const SizedBox(height: 10),
            if (boundary == ServiceBoundaryType.circle) ...[
              Field(
                context.strings.resolve(LanKeys.centerLatitude),
                fields[4],
                numeric: true,
              ),
              const SizedBox(height: 10),
              Field(
                context.strings.resolve(LanKeys.centerLongitude),
                fields[5],
                numeric: true,
              ),
              const SizedBox(height: 10),
              Field(
                context.strings.resolve(LanKeys.radiusKm),
                fields[6],
                numeric: true,
              ),
            ] else
              TextField(
                controller: fields[6],
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: context.strings.resolve(
                    LanKeys.polygonCoordinates,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Field(
              context.strings.resolve(LanKeys.supportedVehicleTypes),
              fields[7],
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
        onPressed: () {
          final center = boundary == ServiceBoundaryType.circle
              ? GeoPoint(
                  double.tryParse(fields[4].text) ?? double.nan,
                  double.tryParse(fields[5].text) ?? double.nan,
                )
              : null;
          final points = <GeoPoint>[];
          if (boundary == ServiceBoundaryType.polygon) {
            for (final line in fields[6].text.split('\n')) {
              final parts = line.split(',');
              if (parts.length == 2) {
                points.add(
                  GeoPoint(
                    double.tryParse(parts[0].trim()) ?? double.nan,
                    double.tryParse(parts[1].trim()) ?? double.nan,
                  ),
                );
              }
            }
          }
          context.read<MasterConfigBloc>().add(
            ServiceAreaAdded(
              ServiceAreaConfiguration(
                id: 'area-${DateTime.now().microsecondsSinceEpoch}',
                name: fields[0].text.trim(),
                code: fields[1].text.trim(),
                state: fields[2].text.trim(),
                country: fields[3].text.trim(),
                boundaryType: boundary,
                center: center,
                radiusKm: boundary == ServiceBoundaryType.circle
                    ? double.tryParse(fields[6].text)
                    : null,
                polygon: points,
                vehicleCodes: fields[7].text
                    .split(',')
                    .map((code) => code.trim())
                    .where((code) => code.isNotEmpty)
                    .toList(),
              ),
            ),
          );
          final valid =
              fields.take(4).every((f) => f.text.trim().isNotEmpty) &&
              (boundary == ServiceBoundaryType.circle
                  ? center != null &&
                        center.latitude.isFinite &&
                        center.longitude.isFinite &&
                        (double.tryParse(fields[6].text) ?? 0) > 0
                  : points.length >= 3 &&
                        points.every(
                          (p) => p.latitude.isFinite && p.longitude.isFinite,
                        ));
          Navigator.pop(context);
          notify(
            context,
            context.strings.resolve(
              valid ? LanKeys.configurationSaved : LanKeys.invalidServiceArea,
            ),
          );
        },
        child: Text(context.strings.resolve(LanKeys.saveConfiguration)),
      ),
    ],
  );
}

class LanguageManagementScreen extends StatefulWidget {
  const LanguageManagementScreen({super.key});
  @override
  State<LanguageManagementScreen> createState() =>
      _LanguageManagementScreenState();
}

class _TranslationPreviewRow extends StatelessWidget {
  const _TranslationPreviewRow({required this.item});
  final ({
    String key,
    String oldEn,
    String oldTa,
    String newEn,
    String newTa,
    bool valid,
  })
  item;

  @override
  Widget build(BuildContext context) {
    final unchanged = item.oldEn == item.newEn && item.oldTa == item.newTa;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Label(item.key)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Caption(context.strings.resolve(LanKeys.oldValue)),
                    Label(item.oldEn),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Caption(context.strings.resolve(LanKeys.oldValue)),
                    Label(item.oldTa),
                  ],
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
          Row(
            children: [
              const Expanded(child: SizedBox()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Caption(context.strings.resolve(LanKeys.newValue)),
                    Label(
                      item.newEn,
                      color: item.valid ? green : Tone.red.fg,
                      weight: semi,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Caption(context.strings.resolve(LanKeys.newValue)),
                    Label(
                      item.newTa,
                      color: item.valid ? green : Tone.red.fg,
                      weight: semi,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 44,
                child: Icon(
                  !item.valid
                      ? Icons.error_outline
                      : unchanged
                      ? Icons.check_circle_outline
                      : Icons.add_circle_outline,
                  color: !item.valid
                      ? Tone.red.fg
                      : unchanged
                      ? muted
                      : green,
                  size: 19,
                ),
              ),
            ],
          ),
          rule,
        ],
      ),
    );
  }
}

class _LanguageManagementScreenState extends State<LanguageManagementScreen> {
  String query = '';
  bool missingOnly = false;
  late final Map<String, String> english = Map.of(kLanEn);
  late final Map<String, String> tamil = Map.of(kLanTa);
  List<
    ({
      String key,
      String oldEn,
      String oldTa,
      String newEn,
      String newTa,
      bool valid,
    })
  >
  pending = [];

  List<List<String>> _csvRows(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < input.length; i++) {
      final char = input[i];
      if (char == '"') {
        if (quoted && i + 1 < input.length && input[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = !quoted;
        }
      } else if (!quoted && char == ',') {
        row.add(cell.toString());
        cell.clear();
      } else if (!quoted && (char == '\n' || char == '\r')) {
        if (char == '\r' && i + 1 < input.length && input[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        if (row.any((value) => value.isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        cell.write(char);
      }
    }
    row.add(cell.toString());
    if (row.any((value) => value.isNotEmpty)) rows.add(row);
    return rows;
  }

  Future<void> _previewFile() async {
    try {
      final files = await picker.FilePicker.pickFiles(
        type: picker.FileType.custom,
        allowedExtensions: const ['csv', 'xlsx'],
      );
      if (files.isEmpty || !mounted) return;
      final file = files.single;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      List<List<String>> rows;
      if (file.extension?.toLowerCase() == 'xlsx') {
        final workbook = xlsx.Excel.decodeBytes(bytes);
        final sheet = workbook.tables.isEmpty
            ? null
            : workbook.tables.values.first;
        rows =
            sheet?.rows
                .map(
                  (row) => row.map((cell) => '${cell?.value ?? ''}').toList(),
                )
                .toList() ??
            [];
      } else {
        rows = _csvRows(utf8.decode(bytes));
      }
      _buildPreview(rows);
    } on Exception {
      if (mounted) {
        notify(
          context,
          context.strings.resolve(LanKeys.invalidTranslationFile),
        );
      }
    }
  }

  void _buildPreview(List<List<String>> rows) {
    if (rows.isEmpty || rows.first.length < 3) {
      notify(context, context.strings.resolve(LanKeys.invalidTranslationFile));
      return;
    }
    final header = rows.first
        .map((v) => v.replaceFirst('\ufeff', '').trim().toLowerCase())
        .toList();
    final keyCol = header.indexOf('key');
    final enCol = header.indexOf('english');
    final taCol = header.indexOf('tamil');
    if (keyCol < 0 || enCol < 0 || taCol < 0) {
      notify(context, context.strings.resolve(LanKeys.invalidTranslationFile));
      return;
    }
    if (rows.length < 2) {
      notify(context, context.strings.resolve(LanKeys.invalidTranslationFile));
      return;
    }
    final seen = <String>{};
    setState(() {
      pending = [
        for (final row in rows.skip(1))
          (() {
            final hasColumns = [
              keyCol,
              enCol,
              taCol,
            ].every((i) => i < row.length);
            final key = hasColumns ? row[keyCol].trim() : '';
            final en = hasColumns ? row[enCol].trim() : '';
            final ta = hasColumns ? row[taCol].trim() : '';
            final valid =
                hasColumns &&
                key.isNotEmpty &&
                en.isNotEmpty &&
                ta.isNotEmpty &&
                seen.add(key);
            return (
              key: key,
              oldEn: english[key] ?? '',
              oldTa: tamil[key] ?? '',
              newEn: en,
              newTa: ta,
              valid: valid,
            );
          })(),
      ];
    });
  }

  Future<void> _showSample() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.strings.resolve(LanKeys.sampleFile)),
      content: const SelectableText(
        'key,english,tamil\nrideId,Ride ID,பயண எண்',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.strings.resolve(LanKeys.close)),
        ),
      ],
    ),
  );

  void _applyPreview() {
    for (final item in pending) {
      if (!item.valid) return;
      english[item.key] = item.newEn;
      tamil[item.key] = item.newTa;
    }
    final bloc = context.read<AppCubit>();
    bloc.setLanguage(
      bloc.state.lan,
      languageMap: bloc.state.lan == Lan.ta ? tamil : english,
    );
    setState(() => pending = []);
  }

  @override
  Widget build(BuildContext context) {
    final keys = english.keys.where((key) {
      final match = '$key ${english[key]} ${tamil[key] ?? ''}'
          .toLowerCase()
          .contains(query.toLowerCase());
      return match && (!missingOnly || (tamil[key] ?? '').trim().isEmpty);
    }).toList()..sort();
    return PageBody(
      context.strings.resolve(LanKeys.languageManagement),
      context.strings.settings,
      context.strings.settings,
      Art.themes,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 360,
              child: TextField(
                decoration: InputDecoration(
                  labelText: context.strings.resolve(
                    LanKeys.searchTranslations,
                  ),
                ),
                onChanged: (value) => setState(() => query = value),
              ),
            ),
            FilterChip(
              label: Text(context.strings.resolve(LanKeys.missingTranslations)),
              selected: missingOnly,
              onSelected: (value) => setState(() => missingOnly = value),
            ),
            ActionButton(
              context.strings.resolve(LanKeys.addTranslation),
              () => _addTranslation(context),
              primary: true,
            ),
            ActionButton(
              context.strings.resolve(LanKeys.uploadFile),
              _previewFile,
            ),
            ActionButton(
              context.strings.resolve(LanKeys.previewSample),
              _showSample,
            ),
          ],
        ),
        if (pending.isNotEmpty)
          Panel(
            title: context.strings.resolve(LanKeys.importPreview),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 720,
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Expanded(child: Label('Key', weight: bold)),
                          Expanded(child: Label('English', weight: bold)),
                          Expanded(child: Label('Tamil', weight: bold)),
                          SizedBox(width: 44),
                        ],
                      ),
                      for (final item in pending)
                        _TranslationPreviewRow(item: item),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: ActionButton(
                  context.strings.resolve(LanKeys.applyChanges),
                  pending.every((item) => item.valid) ? _applyPreview : null,
                  primary: true,
                ),
              ),
            ],
          ),
        Panel(
          children: [
            for (final key in keys)
              Material(
                color: Colors.transparent,
                child: ListTile(
                  dense: true,
                  title: Text(key),
                  subtitle: Text('${english[key]}  ·  ${tamil[key] ?? ''}'),
                  trailing: IconButton(
                    tooltip: context.strings.edit,
                    icon: Art.edit.icon,
                    onPressed: () => _edit(context, key),
                  ),
                ),
              ),
            if (keys.isEmpty)
              Label(context.strings.resolve(LanKeys.noTranslations)),
          ],
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, String key) async {
    final en = TextEditingController(text: english[key]);
    final ta = TextEditingController(text: tamil[key]);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(key),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Field(context.strings.resolve(LanKeys.englishText), en),
              const SizedBox(height: 12),
              Field(context.strings.resolve(LanKeys.tamilText), ta),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.strings.resolve(LanKeys.saveConfiguration)),
          ),
        ],
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        english[key] = en.text;
        tamil[key] = ta.text;
      });
    }
    en.dispose();
    ta.dispose();
  }

  Future<void> _addTranslation(BuildContext context) async {
    final key = TextEditingController();
    final en = TextEditingController();
    final ta = TextEditingController();
    final result = await showDialog<({String key, String en, String ta})>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.strings.resolve(LanKeys.addTranslation)),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Field(context.strings.resolve(LanKeys.translationKey), key),
              const SizedBox(height: 12),
              Field(context.strings.resolve(LanKeys.englishText), en),
              const SizedBox(height: 12),
              Field(context.strings.resolve(LanKeys.tamilText), ta),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.strings.cancel),
          ),
          TextButton(
            onPressed: () {
              final newKey = key.text.trim();
              if (newKey.isEmpty ||
                  en.text.trim().isEmpty ||
                  ta.text.trim().isEmpty) {
                notify(
                  dialogContext,
                  context.strings.resolve(LanKeys.requiredField),
                );
                return;
              }
              if (english.containsKey(newKey)) {
                notify(
                  dialogContext,
                  context.strings.resolve(LanKeys.duplicateTranslationKey),
                );
                return;
              }
              Navigator.pop(dialogContext, (
                key: newKey,
                en: en.text.trim(),
                ta: ta.text.trim(),
              ));
            },
            child: Text(context.strings.resolve(LanKeys.saveConfiguration)),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      setState(() {
        english[result.key] = result.en;
        tamil[result.key] = result.ta;
      });
    }
    key.dispose();
    en.dispose();
    ta.dispose();
  }
}
