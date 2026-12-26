import 'package:file_picker/file_picker.dart';

import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_event.dart';

class DisputeScreen extends StatelessWidget {
  const DisputeScreen({super.key});

  Future<void> _chooseFile(BuildContext context) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'txt'],
      );
      if (file == null) return;
      final size = await file.length();
      if (!context.mounted) return;
      if (size == null || size == 0) {
        notify(context, AppStrings.instance.emptyFile);
        return;
      }
      context.read<PaymentsBloc>().add(EvidenceAdded(file.name, size));
      notify(context, AppStrings.instance.attachedLocally);
    } on Exception {
      if (context.mounted) notify(context, AppStrings.instance.filePickerError);
    }
  }

  void _view(
    BuildContext context,
    String title,
    String description,
    String details,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Label(title, size: 18, weight: bold),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Caption(description),
              Label(details),
              Caption(context.strings.sampleEvidence),
            ],
          ),
        ),
        actions: [
          ActionButton(context.strings.close, () => Navigator.pop(dialog)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<PaymentsBloc>(), s = bloc.state;
    final attached = s.evidence != null,
        submitted = s.dispute == LanKeys.submitted;
    final evidence = [
      (
        context.strings.rideReceipt,
        context.strings.receiptAdded,
        context.strings.receiptDetails,
      ),
      (
        context.strings.tripLog,
        context.strings.logAdded,
        context.strings.logDetails,
      ),
      (
        context.strings.communication,
        s.evidence?.name ?? context.strings.redactHint,
        context.strings.attachmentSize(s.evidence?.size ?? 0),
      ),
    ];
    return PageBody(
      context.strings.disputeCase,
      context.strings.disputeIntro,
      context.strings.disputeSection,
      Art.paymentsHeading,
      children: [
        Panel(
          color: const Color(0xfffff8e9),
          border: const Color(0xfff8d899),
          padding: 16,
          children: [
            Row(
              spacing: 14,
              children: [
                Container(
                  decoration: surface(Tone.amber.bg),
                  padding: const EdgeInsets.all(9),
                  child: Art.deadline.icon,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Label(
                        context.strings.deadline,
                        size: 10,
                        color: Tone.amber.fg,
                        weight: bold,
                        spacing: .7,
                      ),
                      Label(
                        context.strings.deadlineDate,
                        weight: bold,
                        size: 21,
                      ),
                      Caption(
                        submitted
                            ? context.strings.demoSubmitted
                            : attached
                            ? context.strings.evidenceReady
                            : context.strings.evidenceIncomplete,
                        color: Tone.amber.fg,
                      ),
                    ],
                  ),
                ),
                if (!context.mobile)
                  Status(
                    submitted ? LanKeys.submitted : LanKeys.actionRequired,
                    dot: true,
                  ),
              ],
            ),
          ],
        ),
        Split(
          Column(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                title: context.strings.checklist,
                subtitle: context.strings.checklistHint,
                action: Status(
                  attached ? LanKeys.threeReady : LanKeys.twoReady,
                  tone: Tone.blue,
                  dot: true,
                ),
                gap: 13,
                children: [
                  for (final (i, (title, description, details))
                      in evidence.indexed) ...[
                    rule,
                    Row(
                      spacing: 8,
                      children: [
                        if (!context.mobile)
                          Container(
                            decoration: surface(Tone.blue.bg),
                            padding: const EdgeInsets.all(8),
                            child: Art.evidence.icon,
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Label(title, weight: bold),
                              Caption(description, size: 11),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (context.width > 380)
                              Status(
                                i == 2 && !attached
                                    ? LanKeys.missing
                                    : LanKeys.ready,
                                dot: true,
                              ),
                            if (i == 2 && !attached)
                              ActionButton(
                                context.strings.upload,
                                () => _chooseFile(context),
                                icon: Art.upload,
                              )
                            else
                              ActionButton(
                                context.strings.view,
                                () =>
                                    _view(context, title, description, details),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                  rule,
                  Caption(context.strings.privacyHint, size: 11),
                ],
              ),
              Panel(
                title: context.strings.response,
                subtitle: submitted
                    ? context.strings.submittedHint
                    : attached
                    ? context.strings.reviewEvidence
                    : context.strings.completeChecklist,
                action: Status(s.dispute, dot: true),
                children: [
                  if (!submitted)
                    Wrap(
                      alignment: WrapAlignment.end,
                      runSpacing: 8,
                      spacing: 8,
                      children: [
                        ActionButton(context.strings.saveDraft, () {
                          bloc.add(const UpdateDispute());
                          notify(context, AppStrings.instance.sessionDraft);
                        }),
                        ActionButton(
                          context.strings.submitResponse,
                          attached
                              ? () =>
                                    bloc.add(const UpdateDispute(submit: true))
                              : null,
                          primary: true,
                          icon: attached ? Art.approve : Art.password,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
          Column(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                color: navy,
                gap: 11,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Label(
                        context.strings.disputedAmount,
                        color: aqua,
                        weight: bold,
                        size: 10,
                        spacing: .7,
                      ),
                      Art.flag.icon,
                    ],
                  ),
                  Label('₹550.00', size: 32, weight: bold, color: white),
                  Label(
                    context.strings.noService,
                    size: 14,
                    weight: semi,
                    color: lightInk,
                  ),
                  const Divider(height: 1, color: darkLine),
                  for (final (a, b) in [
                    (context.strings.caseId, 'DSP-DEMO-061'),
                    (
                      context.strings.opened,
                      context.strings.timestamp('16 Dec 2026 · 11:20 AM IST'),
                    ),
                    (context.strings.payment, 'KR-P1078'),
                    (context.strings.gatewayReference, 'pay_Demo1078'),
                    (context.strings.ride, 'KR-1032'),
                    (context.strings.gateway, context.strings.gatewayCard),
                  ])
                    Detail(a, b, dark: true),
                ],
              ),
              Panel(
                title: context.strings.caseActivity,
                subtitle: context.strings.sampleCase,
                children: [
                  for (final (icon, title, info) in [
                    if (submitted)
                      (
                        Art.caseFlag,
                        context.strings.responseSubmitted,
                        context.strings.demoGateway,
                      ),
                    if (attached)
                      (
                        Art.requested,
                        context.strings.evidenceAttached,
                        s.evidence!.name,
                      ),
                    (
                      Art.requested,
                      context.strings.evidenceAdded,
                      context.strings.logReady,
                    ),
                    (
                      Art.caseFlag,
                      context.strings.caseOpened,
                      context.strings.gatewayAlert,
                    ),
                  ]) ...[
                    rule,
                    Row(
                      spacing: 9,
                      children: [
                        icon.icon,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 3,
                            children: [
                              Label(title, weight: semi),
                              Caption(info, size: 11),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
          mainFlex: 66,
          sideFlex: 34,
        ),
      ],
    );
  }
}
