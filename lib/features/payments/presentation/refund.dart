import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/ui/downloads.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/payments/domain/payment.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_event.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_state.dart';

class RefundScreen extends StatefulWidget {
  const RefundScreen(this.payment, {super.key});
  final Payment payment;
  @override
  State<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends State<RefundScreen> {
  static const reasons = [
    LanKeys.fareAdjustment,
    LanKeys.duplicatePayment,
    LanKeys.cancelledRide,
    LanKeys.serviceIssue,
    LanKeys.other,
  ];
  late final initial = context.read<PaymentsBloc>().state;
  late final p = widget.payment;
  late final remaining = initial.available(p);
  final form = GlobalKey<FormState>();
  final note = TextEditingController();
  late final input = TextEditingController(
    text: remaining > 15000
        ? '150.00'
        : (remaining ~/ 2 / 100).toStringAsFixed(2),
  );
  int step = 0;
  bool full = false;
  String reason = reasons.first;
  Refund? request;
  int get value => parsePaise(input.text) ?? 0;
  void back() => context.go('/payments/${p.id}');
  @override
  void initState() {
    super.initState();
    full = remaining <= 1;
    if (full) input.text = (remaining / 100).toStringAsFixed(2);
  }

  @override
  void dispose() {
    input.dispose();
    note.dispose();
    super.dispose();
  }

  void changeType(bool next) {
    if (full == next || remaining < 2) return;
    setState(() {
      full = next;
      reason = reasons[full ? 1 : 0];
      input.text = full
          ? (remaining / 100).toStringAsFixed(2)
          : remaining > 15000
          ? '150.00'
          : (remaining ~/ 2 / 100).toStringAsFixed(2);
    });
  }

  void review() {
    if (!form.currentState!.validate()) return;
    request = Refund(
      paymentId: p.id,
      paise: value,
      previous: initial.refunded(p),
      full: full,
      reason: reason,
      note: note.text.trim(),
      sequence: initial.refunds.length + 1,
    );
    setState(() => step = 1);
  }

  void approve() => context.read<PaymentsBloc>().add(RefundSubmitted(request!));

  @override
  Widget build(BuildContext context) {
    final titles = [
      context.strings.reviewRefund,
      context.strings.approveRefund,
      context.strings.refundConfirmation,
    ];
    final subtitles = [
      context.strings.reviewIntro,
      context.strings.approvalIntro,
      context.strings.confirmationIntro,
    ];
    return BlocListener<PaymentsBloc, PaymentsState>(
      listenWhen: (_, s) =>
          s.lastEvent is RefundSubmitted &&
          (s.lastEvent as RefundSubmitted).refund == request,
      listener: (context, s) {
        if (s.eventStatus == EventStatus.done) {
          setState(() => step = 2);
        } else {
          notify(context, AppStrings.instance.balanceChanged);
          back();
        }
      },
      child: PageBody(
        titles[step],
        subtitles[step],
        full ? context.strings.fullSection : context.strings.partialSection,
        Art.paymentsHeading,
        key: ValueKey(step),
        children: [
          if (remaining == 0)
            Panel(
              title: context.strings.noBalance,
              children: [ActionButton(context.strings.backToPayment, back)],
            )
          else ...[
            _Steps(step),
            Split(
              switch (step) {
                0 => _review(),
                1 => _approval(),
                _ => _confirmation(),
              },
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Panel(
                    color: navy,
                    gap: 13,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Label(
                              step == 2
                                  ? context.strings.processedHeading
                                  : context.strings.refundSummary,
                              size: 10,
                              weight: bold,
                              spacing: .7,
                              color: aqua,
                            ),
                          ),
                          (step == 2 ? Art.refundComplete : Art.refundSummary)
                              .icon,
                        ],
                      ),
                      Label(
                        amount(value),
                        size: 32,
                        weight: bold,
                        color: white,
                      ),
                      Label(
                        full
                            ? context.strings.fullInr
                            : context.strings.partialInr,
                        color: lightInk,
                        weight: semi,
                      ),
                      const Divider(color: darkLine, height: 1),
                      Detail(
                        context.strings.originalPayment,
                        amount(p.total),
                        dark: true,
                      ),
                      Detail(
                        context.strings.previouslyRefunded,
                        amount(initial.refunded(p)),
                        dark: true,
                      ),
                      Detail(
                        step == 2
                            ? context.strings.thisRefund
                            : context.strings.requestedRefund,
                        amount(value),
                        dark: true,
                      ),
                      const Divider(color: darkLine, height: 1),
                      Detail(
                        step == 2
                            ? context.strings.remainingRefundable
                            : context.strings.remainingAfter,
                        value > remaining ? '—' : amount(remaining - value),
                        dark: true,
                      ),
                    ],
                  ),
                  Panel(
                    title: context.strings.originalPayment,
                    gap: 9,
                    children: [
                      Detail(context.strings.paymentId, p.id),
                      Detail(context.strings.rideId, p.ride),
                      Detail(context.strings.rider, p.rider),
                      Detail(
                        context.strings.returnMethod,
                        p.method == LanKeys.upi
                            ? context.strings.originalUpi
                            : context.strings.originalCard,
                      ),
                      Detail(
                        context.strings.gateway,
                        context.strings.sampleGateway,
                      ),
                    ],
                  ),
                ],
              ),
              mainFlex: 66,
              sideFlex: 34,
            ),
          ],
        ],
      ),
    );
  }

  Widget _type(bool isFull) {
    final active = full == isFull;
    return Semantics(
      selected: active,
      child: Tap(
        onTap: () => changeType(isFull),
        border: active ? teal : line,
        color: active ? const Color(0xffeaf8f5) : white,
        padding: const EdgeInsets.all(11),
        child: Row(
          spacing: 10,
          children: [
            Container(
              width: 17,
              height: 17,
              decoration: surface(white, 20, active ? green : lightInk),
              child: active
                  ? Center(
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: surface(green),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Label(
                    isFull
                        ? context.strings.fullRefund
                        : context.strings.partialRefund,
                    weight: bold,
                  ),
                  Caption(
                    isFull
                        ? context.strings.returnFull(amount(remaining))
                        : context.strings.returnCustom,
                    size: 11,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _review() => Form(
    key: form,
    child: Panel(
      title: context.strings.refundRequest,
      subtitle: context.strings.requiredHint,
      gap: 14,
      children: [
        Label(context.strings.refundType, weight: semi),
        Tiles(
          minimum: 190,
          gap: 10,
          children: [_type(true), if (remaining > 1) _type(false)],
        ),
        Tiles(
          minimum: 210,
          children: [
            Field(
              context.strings.refundAmount,
              input,
              numeric: true,
              prefix: '₹',
              readOnly: full,
              suffix: full ? Art.locked : null,
              onChange: (_) => setState(() {}),
              helper: full
                  ? context.strings.matchesBalance
                  : context.strings.refundRange(amount(remaining - 1)),
              validator: (_) => value <= 0 || value > remaining
                  ? LanKeys.invalidRefund
                  : !full && value == remaining
                  ? LanKeys.chooseFull
                  : null,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Label(context.strings.requiredReason, weight: semi),
                PopupMenuButton<String>(
                  onSelected: (v) => setState(() => reason = v),
                  initialValue: reason,
                  itemBuilder: (_) => [
                    for (final r in reasons)
                      PopupMenuItem(
                        value: r,
                        child: Label(AppStrings.instance.resolve(r)),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: surface(white, 8, line),
                    child: Row(
                      children: [
                        Expanded(
                          child: Label(
                            context.strings.resolve(reason),
                            weight: semi,
                          ),
                        ),
                        Art.reason.icon,
                      ],
                    ),
                  ),
                ),
                Caption(context.strings.reasonHint, size: 11),
              ],
            ),
          ],
        ),
        Field(
          context.strings.internalNote,
          note,
          hint: context.strings.addContext,
        ),
        Note(
          Art.protect,
          context.strings.financeRequired,
          context.strings.approvalNotice,
        ),
        rule,
        _buttons([
          ActionButton(context.strings.cancel, back),
          ActionButton(
            context.strings.sendForApproval,
            review,
            primary: true,
            icon: Art.arrow,
            large: true,
          ),
        ]),
      ],
    ),
  );
  Widget _buttons(List<Widget> children) => Wrap(
    alignment: WrapAlignment.end,
    spacing: 8,
    runSpacing: 8,
    children: children,
  );
  Widget _approval() => Panel(
    title: context.strings.awaitingApprovalTitle,
    subtitle: context.strings.verifyRefund,
    action: Status(LanKeys.awaitingApproval, dot: true),
    gap: 14,
    children: [
      Tiles(
        minimum: 200,
        children: [
          Detail(context.strings.requestId, request!.id, stacked: true),
          Detail(
            context.strings.preparedBy,
            context.strings.supportAgent,
            stacked: true,
          ),
          Detail(
            context.strings.requestedAt,
            context.strings.timestamp('16 Dec 2026 · 12:04 PM IST'),
            stacked: true,
          ),
          Detail(
            context.strings.reason,
            context.strings.resolve(reason),
            stacked: true,
          ),
        ],
      ),
      Detail(
        context.strings.internalNote,
        request!.note.isEmpty ? '—' : request!.note,
        stacked: true,
      ),
      Note(
        Art.warning,
        context.strings.approvalAmount(amount(value)),
        context.strings.demoApproval,
        tone: Tone.amber,
      ),
      rule,
      _buttons([
        ActionButton(
          context.strings.returnForEdits,
          () => setState(() => step = 0),
        ),
        ActionButton(
          context.strings.approveSubmit,
          approve,
          primary: true,
          icon: Art.submit,
          large: true,
        ),
      ]),
    ],
  );
  Widget _confirmation() => Panel(
    gap: 14,
    children: [
      Container(
        decoration: surface(const Color(0xffeaf8f5)),
        padding: const EdgeInsets.all(13),
        child: Row(
          spacing: 10,
          children: [
            Art.processed.icon,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Label(
                    context.strings.processedAmount(amount(value)),
                    weight: bold,
                    color: green,
                    size: 20,
                  ),
                  Caption(context.strings.confirmedRefund, color: green),
                ],
              ),
            ),
            if (!context.mobile) Status(LanKeys.processed, dot: true),
          ],
        ),
      ),
      Tiles(
        minimum: 190,
        children: [
          Detail(context.strings.refundRequestId, request!.id, stacked: true),
          Detail(
            context.strings.gatewayRefundId,
            request!.reference,
            stacked: true,
          ),
          Detail(
            context.strings.processedAt,
            context.strings.timestamp('16 Dec 2026 · 1:30 PM IST'),
            stacked: true,
          ),
          Detail(
            context.strings.paymentStatus,
            full
                ? context.strings.fullyRefunded
                : context.strings.partiallyRefunded,
            stacked: true,
          ),
        ],
      ),
      rule,
      Label(context.strings.refundHistory, weight: bold, size: 18),
      for (final (icon, title, time) in [
        (Art.requested, context.strings.requestedBy, '12:04 PM IST'),
        (Art.approved, context.strings.approvedBy, '12:18 PM IST'),
        (Art.matched, context.strings.processedBy, '1:30 PM IST'),
      ])
        Row(
          spacing: 7,
          children: [
            icon.icon,
            Expanded(child: Label(title, weight: semi)),
            Caption(context.strings.timestamp(time)),
          ],
        ),
      rule,
      _buttons([
        ActionButton(context.strings.backToPayment, back),
        ActionButton(
          context.strings.downloadReceipt,
          () {
            download(
              context,
              request!.id,
              AppStrings.instance.receiptText(
                date: AppStrings.instance.snapshotDate,
                payment: p.id,
                ride: p.ride,
                refund: request!.id,
                reference: request!.reference,
                amount: amount(value),
                reason: AppStrings.instance.resolve(reason),
                balance: amount(remaining - value),
              ),
            );
          },
          primary: true,
          icon: Art.receipt,
          large: true,
        ),
      ]),
    ],
  );
}

class _Steps extends StatelessWidget {
  const _Steps(this.step);
  final int step;
  @override
  Widget build(BuildContext context) => Panel(
    padding: 12,
    children: [
      Row(
        spacing: context.mobile ? 5 : 12,
        children: [
          for (final (i, title) in [
            context.strings.reviewRequest,
            context.strings.financeApproval,
            context.strings.confirmation,
          ].indexed) ...[
            if (i > 0 && !context.mobile) Art.stepNext.icon,
            Expanded(
              child: Container(
                decoration: surface(i == step ? Tone.positive.bg : canvas),
                padding: const EdgeInsets.all(8),
                child: Row(
                  spacing: 7,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 25,
                      height: 25,
                      decoration: surface(
                        i == step
                            ? navy
                            : i < step
                            ? Tone.positive.bg
                            : line,
                        20,
                      ),
                      child: Center(
                        child: i < step
                            ? Art.tick.icon
                            : step == 2
                            ? Art.done.icon
                            : Label(
                                '0${i + 1}',
                                size: 10,
                                color: i == step ? white : muted,
                                weight: bold,
                              ),
                      ),
                    ),
                    if (!context.mobile)
                      Expanded(
                        child: Label(
                          title,
                          weight: i == step ? bold : semi,
                          color: i == step ? green : muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      if (context.mobile)
        Label(
          [
            context.strings.reviewRequest,
            context.strings.financeApproval,
            context.strings.confirmation,
          ][step],
          weight: bold,
          color: green,
        ),
    ],
  );
}
