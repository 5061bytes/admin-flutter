import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import 'package:karrgo_admin_f/core/ui/ui.dart';

String toCsv(List<List<String>> rows) => rows
    .map((row) => row.map((v) => '"${v.replaceAll('"', '""')}"').join(','))
    .join('\r\n');

Future<void> download(
  BuildContext context,
  String name,
  String content, {
  bool csv = false,
}) async {
  try {
    final result = await FileSaver.instance.saveAs(
      name: name,
      bytes: Uint8List.fromList(utf8.encode('\ufeff$content')),
      fileExtension: csv ? 'csv' : 'txt',
      mimeType: csv ? MimeType.csv : MimeType.text,
    );
    if (context.mounted && result != null) {
      notify(
        context,
        result.startsWith('/')
            ? AppStrings.instance.savedTo(result)
            : AppStrings.instance.downloadRequested(name),
      );
    }
  } on Exception {
    if (context.mounted) {
      notify(context, AppStrings.instance.saveFileError);
    }
  }
}

class ExportCsv extends StatelessWidget {
  const ExportCsv(this.name, this.rows, {super.key});
  final String name;
  final List<List<String>> rows;
  @override
  Widget build(BuildContext context) => ActionButton(
    context.strings.exportCsv,
    () => download(context, name, toCsv(rows), csv: true),
    icon: Art.export,
  );
}
