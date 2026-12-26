import 'package:karrgo_admin_f/core/ui/downloads.dart';
import 'package:karrgo_admin_f/core/ui/filters.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/payment_data.dart';
import 'package:karrgo_admin_f/features/payments/domain/payment.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_state.dart';

const _all = LanKeys.allStatuses,
    _methods = LanKeys.allMethods,
    _gateways = LanKeys.allGateways;
const _statuses = [
  _all,
  LanKeys.succeeded,
  LanKeys.awaiting,
  LanKeys.failed,
  LanKeys.refunded,
  LanKeys.disputed,
];

class Payments extends StatelessWidget {
  const Payments({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<PaymentsBloc>().state;
    final filters = context.watch<Filters>(), s = filters.state;
    final small = context.cards;
    final refund = 40000 + state.newRefunds;
    final ordered = context.mobile ? mobilePayments : payments;
    final result = ordered
        .where(
          (p) =>
              s.matches(_methods, p.method) &&
              s.matches(_all, state.status(p)) &&
              s.contains(
                '${p.id} ${p.gatewayId} ${p.orderId} ${p.ride} ${p.rider}',
              ),
        )
        .toList();
    final size = context.mobile ? 5 : 7;
    final page = s.page.clamp(
      0,
      result.isEmpty ? 0 : (result.length - 1) ~/ size,
    );
    final start = page * size;
    final items = result.skip(start).take(size).toList();
    final pending = state.dispute != LanKeys.submitted;
    void open(Payment payment) => context.go('/payments/${payment.id}');
    void dispute() => context.go('/payments/dispute');
    final chip = Status(
      pending ? LanKeys.reviewOneDispute : LanKeys.responseSubmitted,
      tone: pending ? Tone.purple : Tone.positive,
      dot: true,
    );
    final csv = ExportCsv('gateway-payments', [
      [
        context.strings.payment,
        context.strings.gatewayId,
        context.strings.order,
        context.strings.ride,
        context.strings.rider,
        context.strings.gateway,
        context.strings.method,
        context.strings.amountInr,
        context.strings.status,
        context.strings.refundedInr,
        context.strings.timeIst,
      ],
      for (final p in result)
        [
          p.id,
          p.gatewayId,
          p.orderId,
          p.ride,
          p.rider,
          context.strings.razorpay,
          context.strings.resolve(p.method),
          (p.total / 100).toStringAsFixed(2),
          context.strings.resolve(state.status(p)),
          (state.refunded(p) / 100).toStringAsFixed(2),
          context.strings.timestamp(p.time),
        ],
    ]);
    return PageBody(
      context.strings.payments,
      context.strings.paymentIntro,
      context.strings.paymentSection,
      Art.paymentsHeading,
      date: context.strings.snapshotDate,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ActionButton(
            context.strings.resolve(LanKeys.settlements),
            () => context.go('/payments/settlements'),
          ),
        ),
        Metrics([
          (
            context.strings.captured,
            '₹8,640',
            context.strings.capturedCount,
            Art.captured,
          ),
          (
            context.strings.awaiting,
            '₹900',
            context.strings.awaitingCount,
            Art.awaiting,
          ),
          (
            context.strings.failed,
            '2',
            context.strings.uncollected,
            Art.failed,
          ),
          (
            context.strings.refunded,
            refund % 100 == 0 ? money(refund ~/ 100) : amount(refund),
            state.refunds.isEmpty
                ? context.strings.oneRefund
                : context.strings.refundCount(state.refunds.length + 1),
            Art.refunded,
          ),
        ], finance: true),
        Panel(
          padding: 12,
          children: [
            Row(
              spacing: 9,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: surface(Tone.blue.bg),
                  child: Art.sync.icon,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Label(context.strings.razorpay, weight: bold),
                      Caption(context.strings.lastEvent, size: 11),
                    ],
                  ),
                ),
                if (!small) ...[
                  chip,
                  ActionButton(
                    context.strings.reviewDispute,
                    dispute,
                    after: Art.dispute,
                  ),
                ],
              ],
            ),
            if (small)
              Align(
                alignment: Alignment.centerLeft,
                child: Tap(
                  onTap: dispute,
                  label: context.strings.reviewDispute,
                  child: chip,
                ),
              ),
          ],
        ),
        Panel(
          title: context.strings.gatewayTransactions,
          subtitle: small
              ? context.strings.sampleDate
              : context.strings.gatewayScope,
          padding: 16,
          gap: small ? 9 : 7,
          action: small ? null : csv,
          children: [
            FilterBar(
              SearchBox(
                small
                    ? context.strings.searchPayment
                    : context.strings.searchTransaction,
                filters.search,
                initial: s.text,
                finance: true,
              ),
              [
                if (!small ||
                    s.value(_methods) != _methods ||
                    s.value(_gateways) != _gateways) ...[
                  SelectBox(
                    [_gateways, LanKeys.razorpay],
                    s.value(_gateways),
                    (v) => filters.select(_gateways, v),
                    icon: Art.filterPayment,
                  ),
                  SelectBox(
                    [_methods, LanKeys.upi, LanKeys.card],
                    s.value(_methods),
                    (v) => filters.select(_methods, v),
                    icon: Art.filterPayment,
                  ),
                ],
                SelectBox(
                  _statuses,
                  small && s.value(_all) == _all
                      ? LanKeys.status
                      : s.value(_all),
                  (v) => filters.select(_all, v),
                  icon: Art.filterPayment,
                ),
              ],
            ),
            if (!small) ...[
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final status in _statuses)
                    Tap(
                      onTap: () => filters.select(_all, status),
                      radius: 28,
                      child: Status(
                        status == _all ? LanKeys.all : status,
                        dot: status != _all,
                        tone: s.value(_all) == status
                            ? Tone.dark
                            : Tone.forStatus(status),
                        count: payments
                            .where(
                              (p) =>
                                  status == _all || state.status(p) == status,
                            )
                            .length,
                      ),
                    ),
                ],
              ),
              GridTable(
                {
                  context.strings.paymentGatewayId: 172,
                  context.strings.rideRider: 162,
                  context.strings.gatewayMethod: 136,
                  context.strings.amount: 96,
                  context.strings.status: 140,
                  context.strings.time: 130,
                  context.strings.view: 145,
                },
                [
                  for (final p in items)
                    [
                      _pair(p.id, p.gatewayId, green),
                      _pair(p.ride, p.rider),
                      _pair(
                        context.strings.razorpay,
                        context.strings.resolve(p.method),
                      ),
                      Label(money(p.total ~/ 100), weight: bold),
                      Status(state.status(p), dot: true),
                      Caption(context.strings.timestamp(p.time), size: 13),
                      Art.viewPayment.icon,
                    ],
                ],
                onOpen: (i) => open(items[i]),
                finance: true,
                rowHeight: 53,
              ),
            ] else ...[
              if (items.isEmpty) const EmptyResults(),
              for (final p in items) ...[
                Tap(
                  onTap: () => open(p),
                  child: Row(
                    spacing: 4,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 3,
                          children: [
                            Label(p.id, weight: bold),
                            Caption('${p.ride}  ·  ${p.rider}', size: 11),
                            Caption(
                              '${context.strings.razorpay} · ${context.strings.resolve(p.method)} · ${context.strings.timestamp(p.time)}',
                              size: 10,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 4,
                        children: [
                          Label(money(p.total ~/ 100), weight: bold, size: 14),
                          Status(state.status(p), dot: true),
                        ],
                      ),
                      Art.crumb.icon,
                    ],
                  ),
                ),
                rule,
              ],
            ],
            Row(
              spacing: 5,
              children: [
                Expanded(
                  child: Caption(
                    (small
                        ? context.strings.showingPage
                        : context.strings.showingTransactions)(
                      first: items.isEmpty ? 0 : start + 1,
                      last: start + items.length,
                      total: result.length,
                    ),
                    size: 11,
                  ),
                ),
                if (page > 0)
                  ActionButton(
                    small ? context.strings.prev : context.strings.previousPage,
                    () => filters.page(page - 1),
                  ),
                if (start + items.length < result.length)
                  ActionButton(
                    small ? context.strings.next : context.strings.nextPage,
                    () => filters.page(page + 1),
                    icon: Art.viewPayment,
                  ),
              ],
            ),
            if (small) Align(alignment: Alignment.centerRight, child: csv),
          ],
        ),
      ],
    );
  }

  Widget _pair(String value, String note, [Color color = ink]) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Label(value, weight: semi, size: 12, color: color),
      Caption(note, size: 11),
    ],
  );
}

class PaymentDetails extends StatelessWidget {
  const PaymentDetails(this.p, {super.key});
  final Payment p;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<PaymentsBloc>().state;
    final status = s.status(p),
        refunded = s.refunded(p),
        available = s.available(p);
    final disputed = status == LanKeys.disputed;
    final actions = Wrap(
      spacing: 14,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Status(
          refunded > 0 && available > 0 ? LanKeys.partiallyRefunded : status,
          dot: true,
        ),
        if (available > 0)
          ActionButton(
            context.strings.startRefund,
            () => context.go('/payments/${p.id}/refund'),
            icon: Art.refund,
            primary: true,
          ),
        if (disputed)
          ActionButton(
            context.strings.reviewDispute,
            () => context.go('/payments/dispute'),
            after: Art.dispute,
          ),
      ],
    );
    return PageBody(
      context.strings.paymentDetails,
      context.strings.paymentIntroDetails,
      context.strings.paymentSection,
      Art.paymentsHeading,
      children: [
        Panel(
          padding: 16,
          children: [
            Row(
              spacing: 14,
              children: [
                Container(
                  decoration: surface(Tone.blue.bg),
                  padding: const EdgeInsets.all(12),
                  child: Art.paymentCard.icon,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Caption(
                        context.strings.paymentReference(p.id),
                        size: 10,
                        weight: bold,
                      ),
                      Label(amount(p.total), size: 28, weight: bold),
                      Caption(
                        '${context.strings.razorpay} · ${context.strings.resolve(p.method)} · ${context.strings.snapshotDate}, ${context.strings.timestamp(p.time)} IST',
                      ),
                    ],
                  ),
                ),
                if (!context.cards) actions,
              ],
            ),
            if (context.cards) actions,
          ],
        ),
        Split(
          Column(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                title: context.strings.identifiers,
                subtitle: context.strings.identifierHint,
                padding: 16,
                gap: 13,
                children: [
                  Tiles(
                    minimum: 140,
                    children: [
                      for (final (key, value) in [
                        (context.strings.gatewayPaymentId, p.gatewayId),
                        (context.strings.gatewayOrderId, p.orderId),
                        (context.strings.rideId, p.ride),
                        (context.strings.rider, p.rider),
                      ])
                        Detail(key, value, stacked: true),
                    ],
                  ),
                ],
              ),
              _Timeline(p, s),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Panel(
                title: context.strings.amountBreakdown,
                subtitle: context.strings.gatewayAmounts,
                padding: 16,
                gap: 12,
                children: [
                  Detail(
                    context.strings.capturedAmount,
                    amount(p.captured ? p.total : 0),
                  ),
                  Detail(context.strings.gatewayFee, amount(-p.fee)),
                  Detail(context.strings.refunded, amount(refunded)),
                  rule,
                  Container(
                    decoration: surface(Tone.positive.bg),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Label(
                            context.strings.netSettlement,
                            size: 12,
                            weight: semi,
                            color: green,
                          ),
                        ),
                        Label(
                          amount((p.captured ? p.total : 0) - p.fee - refunded),
                          size: 17,
                          weight: bold,
                          color: green,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Panel(
                title: context.strings.settlementRefunds,
                padding: 16,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Label(
                          context.strings.settlementStatus,
                          size: 12,
                          weight: semi,
                        ),
                      ),
                      Status(
                        !p.captured
                            ? LanKeys.notCaptured
                            : disputed
                            ? LanKeys.disputed
                            : available == 0
                            ? LanKeys.refunded
                            : LanKeys.queued,
                        dot: true,
                      ),
                    ],
                  ),
                  if (available > 0) Caption(context.strings.expectedBatch),
                  rule,
                  Detail(context.strings.refundableAmount, amount(available)),
                  Caption(
                    !p.captured
                        ? context.strings.uncapturedPayment
                        : disputed
                        ? context.strings.disputeFirst
                        : refunded == 0
                        ? context.strings.refundAvailable
                        : available > 0
                        ? context.strings.partialRefundNote
                        : context.strings.fullRefundNote,
                  ),
                ],
              ),
            ],
          ),
          mainFlex: 64,
          sideFlex: 37,
        ),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.p, this.s);
  final Payment p;
  final PaymentsState s;
  @override
  Widget build(BuildContext context) {
    final events = [
      for (final r in s.refunds.reversed.where((r) => r.paymentId == p.id))
        (
          Art.tick,
          context.strings.refundProcessed,
          '${amount(r.paise)} · ${context.strings.resolve(r.reason)} · ${r.id}',
          '1:30 PM',
        ),
      if (p.originalStatus == LanKeys.refunded)
        (
          Art.refund,
          context.strings.refundProcessed,
          context.strings.fullReturned,
          p.time,
        ),
      if (p.captured) ...[
        (
          Art.tick,
          context.strings.paymentCaptured,
          context.strings.captureConfirmed,
          p.number == 1084 ? '11:42:16 AM' : p.time,
        ),
        (
          Art.authorized,
          context.strings.paymentAuthorized,
          context.strings.methodAuthorized(context.strings.resolve(p.method)),
          p.number == 1084 ? '11:42:14 AM' : p.time,
        ),
      ] else if (p.originalStatus == LanKeys.failed)
        (
          Art.decline,
          context.strings.paymentFailed,
          context.strings.resolve(p.failure),
          p.time,
        )
      else
        (
          Art.awaiting,
          context.strings.awaitingConfirmation,
          context.strings.gatewayWait,
          context.strings.timestamp(p.time),
        ),
      (
        Art.order,
        context.strings.orderCreated,
        context.strings.checkoutStarted(p.ride),
        p.number == 1084 ? '11:41:58 AM' : p.time,
      ),
    ];
    return Panel(
      title: context.strings.timeline,
      subtitle: context.strings.timelineHint,
      padding: 16,
      gap: 11,
      children: [
        for (final (icon, title, detail, time) in events) ...[
          rule,
          Row(
            spacing: 7,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: surface(Tone.positive.bg),
                child: icon.icon,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Label(title, weight: bold),
                    Caption(detail, size: 11),
                  ],
                ),
              ),
              Caption(context.strings.timestamp(time), size: 11, weight: semi),
            ],
          ),
        ],
      ],
    );
  }
}
