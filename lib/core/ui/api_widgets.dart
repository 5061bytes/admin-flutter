import 'package:karrgo_core/core/show_msg.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';

Future<bool> confirmApiChange(BuildContext context, String detail) =>
    askConfirm(
      context: context,
      msg: RMsg(msg: detail, displayOn: DisplayOn.dialog),
      title: context.strings.resolve(LanKeys.apiConfirm),
      cancelText: context.strings.cancel,
      confirmText: context.strings.resolve(LanKeys.apiConfirm),
    );

void presentApiFailure(BuildContext context, ApiFailure? failure) {
  if (failure?.message case final RMsg message
      when message.displayOn != DisplayOn.screen) {
    showRMsg<void>(
      context,
      message,
      defaultActionText: context.strings.resolve(LanKeys.apiClose),
    );
  }
}

class ApiStatusPanel extends StatelessWidget {
  const ApiStatusPanel({
    required this.busy,
    required this.loaded,
    required this.empty,
    required this.retry,
    this.failure,
    this.notice,
    super.key,
  });
  final bool busy, loaded, empty;
  final VoidCallback retry;
  final ApiFailure? failure;
  final String? notice;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (busy) const LinearProgressIndicator(),
      if (failure != null) ...[
        Text(
          failure!.message?.msg ?? context.strings.resolve(failure!.messageKey),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: ActionButton(
            context.strings.resolve(LanKeys.apiReload),
            busy ? null : retry,
          ),
        ),
      ] else if (notice != null)
        Text(context.strings.resolve(notice!)),
      if (loaded && empty && !busy && failure == null)
        Text(context.strings.resolve(LanKeys.apiEmpty)),
    ],
  );
}

/// A reusable editor that preserves input on errors and confirms route/system
/// back dismissal. Submitting returns a draft; BLoCs own all backend writes.
class ApiEditor extends StatefulWidget {
  const ApiEditor({
    required this.title,
    required this.labels,
    required this.initial,
    required this.validate,
    this.readOnly = const {},
    super.key,
  });
  final String title;
  final List<String> labels, initial;
  final Set<int> readOnly;
  final String? Function(List<String>) validate;
  @override
  State<ApiEditor> createState() => _ApiEditorState();
}

class _ApiEditorState extends State<ApiEditor> {
  late final fields = widget.initial
      .map((value) => TextEditingController(text: value))
      .toList();
  String? error;
  bool discardPromptOpen = false;
  bool get dirty => List.generate(
    fields.length,
    (i) => fields[i].text != widget.initial[i],
  ).any((v) => v);
  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> cancel() async {
    if (discardPromptOpen) return;
    discardPromptOpen = true;
    final discard =
        !dirty ||
        await confirmApiChange(
          context,
          context.strings.resolve(LanKeys.apiDiscard),
        );
    discardPromptOpen = false;
    if (mounted && discard) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) cancel();
    },
    child: AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < fields.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: fields[i],
                    readOnly: widget.readOnly.contains(i),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: widget.labels[i]),
                  ),
                ),
              if (error != null) Text(error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: cancel, child: Text(context.strings.cancel)),
        TextButton(
          onPressed: () async {
            final values = fields.map((c) => c.text.trim()).toList();
            final problem = widget.validate(values);
            if (problem != null) {
              setState(() => error = problem);
              return;
            }
            final approved = await confirmApiChange(
              context,
              context.strings.resolve(LanKeys.apiSaveConfirm),
            );
            if (context.mounted && approved) Navigator.pop(context, values);
          },
          child: Text(context.strings.resolve(LanKeys.saveConfiguration)),
        ),
      ],
    ),
  );
}
