import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as picker;
import 'package:file_saver/file_saver.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_event.dart';

const documentKeys = [
  LanKeys.driverPhoto,
  LanKeys.drivingLicense,
  LanKeys.identityProof,
  LanKeys.vehiclePhoto,
  LanKeys.vehicleRegistration,
];

class DriverOnboardingScreen extends StatefulWidget {
  const DriverOnboardingScreen({super.key});
  @override
  State<DriverOnboardingScreen> createState() => _DriverOnboardingScreenState();
}

class _DriverOnboardingScreenState extends State<DriverOnboardingScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      phone = TextEditingController(),
      licence = TextEditingController(),
      plate = TextEditingController(),
      bank = TextEditingController(),
      ifsc = TextEditingController();
  final docs = <String, picker.PlatformFile>{};
  String? type;
  @override
  void dispose() {
    for (final c in [name, phone, licence, plate, bank, ifsc]) {
      c.dispose();
    }
    super.dispose();
  }

  String? requiredValue(String? value) =>
      value == null || value.trim().isEmpty ? LanKeys.requiredField : null;
  Future<void> pick(String key) async {
    final result = await picker.FilePicker.pickFile(
      type: picker.FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (mounted && result != null) setState(() => docs[key] = result);
  }

  void save() {
    if (!form.currentState!.validate() ||
        type == null ||
        docs.length != documentKeys.length) {
      notify(context, context.strings.uploadDocument);
      return;
    }
    context.read<DriversBloc>().add(
      DriverAdded(
        (
          name: name.text.trim(),
          number: plate.text.trim().toUpperCase(),
          type: type!,
          approval: LanKeys.pending,
          onDuty: false,
        ),
        Map.unmodifiable(docs),
        (
          phone: phone.text.trim(),
          licence: licence.text.trim(),
          bank: bank.text.trim(),
          ifsc: ifsc.text.trim(),
        ),
      ),
    );
    context.go('/drivers');
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context
        .watch<AdminBloc>()
        .state
        .vehicles
        .where((v) => v.active)
        .toList();
    return PageBody(
      context.strings.addDriver,
      context.strings.driverDocuments,
      context.strings.drivers,
      Art.driversHeading,
      children: [
        Form(
          key: form,
          child: Panel(
            children: [
              Tiles(
                minimum: 240,
                children: [
                  Field(
                    context.strings.fullName,
                    name,
                    validator: requiredValue,
                  ),
                  Field(
                    context.strings.phoneNumber,
                    phone,
                    validator: requiredValue,
                  ),
                  Field(
                    context.strings.licenseNumber,
                    licence,
                    validator: requiredValue,
                  ),
                  Field(
                    context.strings.vehicleNumber,
                    plate,
                    validator: requiredValue,
                  ),
                  Field(
                    context.strings.bankAccount,
                    bank,
                    validator: requiredValue,
                  ),
                  Field(
                    context.strings.ifscCode,
                    ifsc,
                    validator: requiredValue,
                  ),
                ],
              ),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: InputDecoration(
                  labelText: context.strings.preferredVehicle,
                ),
                items: [
                  for (final v in vehicles)
                    DropdownMenuItem(value: v.id, child: Text(v.name)),
                ],
                onChanged: (v) => setState(() => type = v),
                validator: (v) =>
                    v == null ? context.strings.preferredVehicle : null,
              ),
              for (final key in documentKeys)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Label(context.strings.resolve(key)),
                    const SizedBox(height: 5),
                    ActionButton(
                      docs[key]?.name ?? context.strings.uploadDocument,
                      () => pick(key),
                    ),
                  ],
                ),
              Align(
                alignment: Alignment.centerRight,
                child: ActionButton(
                  context.strings.saveDriver,
                  save,
                  primary: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DriverDocumentsDialog extends StatelessWidget {
  const DriverDocumentsDialog(this.driver, {super.key});
  final Driver driver;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<DriversBloc>().state;
    final docs = state.documents[driver.number] ?? {};
    final details = state.details[driver.number];
    return AlertDialog(
      title: Text(context.strings.driverDocuments),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Detail(context.strings.driver, driver.name),
              Detail(context.strings.vehicleNumber, driver.number),
              if (details != null) ...[
                Detail(context.strings.phoneNumber, details.phone),
                Detail(context.strings.licenseNumber, details.licence),
              ],
              for (final key in documentKeys)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(context.strings.resolve(key), weight: bold),
                      if (docs[key] == null)
                        Caption(context.strings.licenseNotAttached)
                      else ...[
                        if (!docs[key]!.name.toLowerCase().endsWith('.pdf'))
                          FutureBuilder<Uint8List>(
                            future: docs[key]!.readAsBytes(),
                            builder: (context, snapshot) => snapshot.hasData
                                ? Image.memory(
                                    snapshot.data!,
                                    height: 140,
                                    fit: BoxFit.contain,
                                  )
                                : const CircularProgressIndicator(),
                          ),
                        ActionButton(docs[key]!.name, () async {
                          final file = docs[key]!;
                          if (await canLaunchUrl(file.uri)) {
                            await launchUrl(file.uri);
                          } else {
                            await FileSaver.instance.saveAs(
                              name: file.name.split('.').first,
                              bytes: await file.readAsBytes(),
                              fileExtension: file.extension ?? 'pdf',
                              mimeType: file.extension == 'pdf'
                                  ? MimeType.pdf
                                  : MimeType.png,
                            );
                          }
                        }),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.strings.close),
        ),
      ],
    );
  }
}
