import 'package:karrgo_admin_f/core/ui/downloads.dart';
import 'package:karrgo_admin_f/core/ui/filters.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/payment_data.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/finance_configuration_bloc.dart';

enum Report {
  rides(
    LanKeys.rideOperations,
    LanKeys.reportIntro,
    Art.reportNav,
    Art.reportNav,
    Art.reportNav,
    '',
  ),
  ledger(
    LanKeys.gatewayLedger,
    LanKeys.ledgerIntro,
    Art.ledgerNav,
    Art.ledgerNavActive,
    Art.ledger,
    LanKeys.ledgerHint,
  ),
  settlements(
    LanKeys.settlements,
    LanKeys.settlementIntro,
    Art.settlementNav,
    Art.settlementNavActive,
    Art.bank,
    LanKeys.settlementHint,
  ),
  performance(
    LanKeys.paymentPerformance,
    LanKeys.performanceIntro,
    Art.performanceNav,
    Art.performanceNavActive,
    Art.chart,
    LanKeys.performanceHint,
  );

  const Report(
    this.label,
    this.description,
    this.icon,
    this.active,
    this.link,
    this.hint,
  );
  final String label, description, hint;
  final Art icon, active, link;
  String get path => this == rides ? '/reports' : '/reports/$name';
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen(this.tab, {super.key});
  final Report tab;
  @override
  Widget build(BuildContext context) {
    final overview = tab == Report.rides;
    return PageBody(
      overview
          ? context.strings.reports
          : tab == Report.settlements
          ? context.strings.reconciliation
          : context.strings.resolve(tab.label),
      context.strings.resolve(tab.description),
      overview
          ? context.strings.analyticsSection
          : context.strings.financeSection,
      Art.reportsHeading,
      date: tab == Report.settlements
          ? context.strings.settlementPeriod
          : context.strings.snapshotDate,
      children: [
        if (!overview)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in Report.values)
                ActionButton(
                  context.strings.resolve(item.label),
                  () => context.go(item.path),
                  icon: item == tab ? item.active : item.icon,
                  tone: item == tab ? Tone.dark : null,
                ),
            ],
          ),
        ...switch (tab) {
          Report.rides => _operations(context),
          Report.ledger => ledger(context),
          Report.settlements => settlements(context),
          Report.performance => performance(context),
        },
      ],
    );
  }

  List<Widget> _operations(BuildContext context) {
    final commission = context
        .watch<FinanceConfigurationBloc>()
        .state
        .commission;
    return [
      Metrics([
        (
          context.strings.ridesToday,
          '128',
          context.strings.totalBookings,
          Art.partners,
        ),
        (
          context.strings.completedToday,
          '106',
          context.strings.excludeLive,
          Art.joined,
        ),
        (
          context.strings.grossFares,
          '₹8,640',
          context.strings.completedRidesToday,
          Art.repeat,
        ),
        (
          context.strings.earnings,
          '₹1,120',
          context.strings.commissionToday,
          Art.review,
        ),
      ]),
      Split(
        Panel(
          title: context.strings.ridesByDay,
          subtitle: context.strings.weekScope,
          gap: 14,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: context.mobile ? 6 : 13,
              children: [
                for (final (i, count) in [
                  78,
                  91,
                  84,
                  103,
                  98,
                  113,
                  128,
                ].indexed)
                  Expanded(
                    child: Tooltip(
                      message: context.strings.dayCount(10 + i, count),
                      child: Column(
                        spacing: 6,
                        children: [
                          Caption('$count', size: 11, weight: semi),
                          Container(
                            height: count * 1.25,
                            decoration: surface(
                              i == 6
                                  ? const Color(0xff007e73)
                                  : const Color(0xffb4e1d9),
                              5,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Caption(
                              context.strings.dayLabel(10 + i),
                              size: 11,
                              weight: semi,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Panel(
          title: context.strings.resolve(LanKeys.commissionManagement),
          subtitle: context.strings.resolve(LanKeys.commissionManagement),
          gap: 12,
          children: [
            Label(
              '${commission.initialPeriodDays} ${context.strings.resolve(LanKeys.days)} · ${amount(commission.initialFixedPaise)} ${context.strings.perRide}',
              weight: bold,
              size: 17,
            ),
            rule,
            Label(
              '${(commission.regularBasisPoints / 100).toStringAsFixed(2)}% ${context.strings.resolve(LanKeys.regularCommissionPercent)}',
              weight: bold,
              size: 17,
            ),
          ],
        ),
        asideWidth: 290,
      ),
      Panel(
        title: context.strings.breakdown,
        subtitle: context.strings.sampleDate,
        gap: 12,
        children: [
          Tiles(
            columns: 3,
            minimum: 160,
            children: [
              for (final (key, value) in [
                (context.strings.completed, '106'),
                (context.strings.live, '12'),
                (context.strings.cancelled, '10'),
              ])
                Container(
                  decoration: surface(canvas),
                  padding: const EdgeInsets.all(11),
                  child: Row(
                    children: [
                      Expanded(child: Caption(key, weight: semi, size: 13)),
                      Label(value, size: 19, weight: bold),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Art.book.icon,
              Label(context.strings.financialReports, size: 17, weight: bold),
            ],
          ),
          Tiles(
            columns: 3,
            minimum: 250,
            children: [
              for (final report in Report.values.skip(1))
                Tap(
                  onTap: () => context.go(report.path),
                  border: line,
                  color: white,
                  radius: 11,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    spacing: 9,
                    children: [
                      Container(
                        decoration: surface(Tone.blue.bg),
                        padding: const EdgeInsets.all(7),
                        child: report.link.icon,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 3,
                          children: [
                            Label(
                              context.strings.resolve(report.label),
                              weight: bold,
                            ),
                            Caption(
                              context.strings.resolve(report.hint),
                              size: 11,
                            ),
                          ],
                        ),
                      ),
                      Art.next.icon,
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    ];
  }

  List<Widget> ledger(BuildContext context) {
    final s = context.watch<PaymentsBloc>().state;
    final rows = [
      [
        context.strings.timestamp('12:00 AM'),
        context.strings.openingBalance,
        'BAL-1612',
        LanKeys.opening,
        '—',
        '—',
        '₹1,220.00',
      ],
      [
        context.strings.timestamp('11:20 AM'),
        context.strings.otherPayments,
        'CAP-1612-01',
        LanKeys.capture,
        '₹8,290.00',
        '—',
        '₹9,510.00',
      ],
      [
        context.strings.timestamp('11:24 AM'),
        context.strings.riderRefund('KR-1035'),
        'KR-P1081',
        LanKeys.refund,
        '—',
        '₹400.00',
        '₹9,110.00',
      ],
      [
        context.strings.timestamp('11:42 AM'),
        context.strings.ridePayment,
        'KR-P1084',
        LanKeys.capture,
        '₹350.00',
        '—',
        '₹9,460.00',
      ],
      [
        context.strings.timestamp('11:45 AM'),
        context.strings.gatewayFees,
        'FEE-1612-01',
        LanKeys.fee,
        '—',
        '₹203.90',
        '₹9,256.10',
      ],
      [
        context.strings.timestamp('11:50 AM'),
        context.strings.bankTransfer,
        'ST-1612-01',
        LanKeys.settlement,
        '—',
        '₹7,500.00',
        '₹1,756.10',
      ],
    ];
    int balance = 175610;
    for (final r in s.refunds) {
      balance -= r.paise;
      rows.add([
        context.strings.timestamp('01:30 PM'),
        context.strings.riderRefund(paymentById(r.paymentId)!.ride),
        r.paymentId,
        LanKeys.refund,
        '—',
        amount(r.paise),
        amount(balance),
      ]);
    }
    return [
      Metrics([
        (
          context.strings.closingBalance,
          amount(balance),
          context.strings.uncleared,
          Art.closing,
        ),
        (
          context.strings.openingBalance,
          '₹1,220.00',
          context.strings.dayStart,
          Art.opening,
        ),
        (
          context.strings.moneyIn,
          '₹8,640.00',
          context.strings.gatewayCaptures,
          Art.incoming,
        ),
        (
          context.strings.moneyOut,
          amount(810390 + s.newRefunds),
          context.strings.outgoingHint,
          Art.outgoing,
        ),
      ], finance: true),
      _Entries(rows, ledger: true),
    ];
  }

  List<Widget> settlements(BuildContext context) {
    final pending = amount(
      175610 - context.watch<PaymentsBloc>().state.newRefunds,
    );
    return [
      Metrics([
        (
          context.strings.awaitingTransfer,
          pending,
          context.strings.expectedTransfer,
          Art.pending,
        ),
        (
          context.strings.matchedReceipt,
          '₹7,500.00',
          context.strings.utrMatched,
          Art.matched,
        ),
        (
          context.strings.unresolved,
          '₹50.00',
          context.strings.priorBatch,
          Art.difference,
        ),
      ], finance: true),
      _Entries([
        [
          'ST-1712-01',
          context.strings.timestamp('17 Dec 2026'),
          context.strings.razorpay,
          pending,
          '—',
          '—',
          LanKeys.pending,
        ],
        [
          'ST-1612-01',
          context.strings.snapshotDate,
          context.strings.razorpay,
          '₹7,500.00',
          '₹7,500.00',
          '₹0.00',
          LanKeys.matched,
        ],
        [
          'ST-1512-02',
          context.strings.timestamp('15 Dec 2026'),
          context.strings.razorpay,
          '₹6,400.00',
          '₹6,350.00',
          '−₹50.00',
          LanKeys.mismatch,
        ],
      ]),
      Panel(
        title: context.strings.differenceTitle,
        subtitle: context.strings.differenceHint,
        action: ActionButton(
          context.strings.reviewMismatch,
          () => showDialog<void>(
            context: context,
            builder: (dialog) => AlertDialog(
              title: Label(
                context.strings.batchMismatch,
                weight: bold,
                size: 18,
              ),
              content: SizedBox(
                width: 350,
                child: SingleChildScrollView(
                  child: Column(
                    spacing: 12,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Detail(context.strings.gatewayStatement, '₹6,400.00'),
                      Detail(context.strings.bankReceipt, '₹6,350.00'),
                      rule,
                      Detail(context.strings.difference, '−₹50.00'),
                      Caption(context.strings.adjustmentHint),
                    ],
                  ),
                ),
              ),
              actions: [
                ActionButton(
                  context.strings.close,
                  () => Navigator.pop(dialog),
                ),
              ],
            ),
          ),
          icon: Art.reviewDifference,
          primary: true,
        ),
        padding: 16,
        children: [
          Tiles(
            columns: 3,
            minimum: 200,
            children: [
              Detail(
                context.strings.gatewayStatement,
                '₹6,400.00',
                stacked: true,
              ),
              Detail(context.strings.receiptUtr, '₹6,350.00', stacked: true),
              Detail(
                context.strings.nextStep,
                context.strings.checkAdjustments,
                stacked: true,
              ),
            ],
          ),
        ],
      ),
    ];
  }

  List<Widget> performance(BuildContext context) {
    final methods = [
      for (final method in [LanKeys.upi, LanKeys.card])
        (
          method: method,
          attempts: payments.where((p) => p.method == method).length,
          captures: payments
              .where((p) => p.method == method && p.captured)
              .length,
          total: payments
              .where((p) => p.method == method && p.captured)
              .fold<int>(0, (sum, p) => sum + p.total),
        ),
    ];
    return [
      Metrics([
        (
          context.strings.captureRate,
          '96.4%',
          context.strings.attemptCount,
          Art.rate,
        ),
        (
          context.strings.grossCaptured,
          '₹8,640',
          context.strings.beforeFees,
          Art.collected,
        ),
        (
          context.strings.awaiting,
          '2',
          context.strings.attemptRate,
          Art.opening,
        ),
        (
          context.strings.failed,
          '2',
          context.strings.attemptRate,
          Art.difference,
        ),
      ], finance: true),
      Split(
        Panel(
          title: context.strings.paymentMethods,
          subtitle: context.strings.methodRate,
          gap: 12,
          padding: 16,
          children: [
            for (final m in methods) ...[
              Detail(
                context.strings.resolve(m.method),
                '${(100 * m.captures / m.attempts).toStringAsFixed(1).replaceAll('.0', '')}%',
                valueColor: green,
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: m.captures / m.attempts,
                  minHeight: 9,
                  color: const Color(0xff007e73),
                  backgroundColor: canvas,
                ),
              ),
              Detail(
                context.strings.capturedAttempts(m.captures, m.attempts),
                money(m.total ~/ 100),
              ),
            ],
            rule,
            Caption(context.strings.captureNote, size: 11),
          ],
        ),
        Panel(
          title: context.strings.failureReasons,
          subtitle: context.strings.failureTotal,
          gap: 12,
          padding: 16,
          children: [
            for (final p in payments.where(
              (p) => p.originalStatus == LanKeys.failed,
            )) ...[
              rule,
              Tap(
                onTap: () => context.go('/payments/${p.id}'),
                child: Row(
                  spacing: 8,
                  children: [
                    Container(
                      decoration: surface(Tone.red.bg),
                      padding: const EdgeInsets.all(7),
                      child: Art.decline.icon,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Label(
                            context.strings.resolve(p.failure),
                            weight: semi,
                          ),
                          Caption(
                            '${context.strings.resolve(p.method)} · ${p.id}',
                            size: 11,
                          ),
                        ],
                      ),
                    ),
                    Label(money(p.total ~/ 100), weight: bold),
                  ],
                ),
              ),
            ],
            rule,
            Caption(context.strings.retryHint, size: 11),
          ],
        ),
      ),
      Panel(
        title: context.strings.reportScope,
        subtitle: context.strings.sampleReport,
        padding: 16,
        action: ExportCsv('payment-performance', [
          [
            context.strings.method,
            context.strings.attempts,
            context.strings.captured,
            context.strings.totalInr,
          ],
          for (final m in methods)
            [
              context.strings.resolve(m.method),
              '${m.attempts}',
              '${m.captures}',
              (m.total / 100).toStringAsFixed(2),
            ],
        ]),
      ),
    ];
  }
}

class _Entries extends StatelessWidget {
  const _Entries(this.rows, {this.ledger = false});
  final List<List<String>> rows;
  final bool ledger;
  @override
  Widget build(BuildContext context) {
    final filters = context.watch<Filters>(), state = filters.state;
    final columns = ledger
        ? {
            context.strings.posted: 108,
            context.strings.description: 230,
            context.strings.reference: 118,
            context.strings.entryType: 130,
            context.strings.moneyIn: 111,
            context.strings.moneyOut: 110,
            context.strings.balance: 160,
          }
        : {
            context.strings.batchId: 138,
            context.strings.expectedDate: 145,
            context.strings.gateway: 125,
            context.strings.expected: 125,
            context.strings.received: 125,
            context.strings.difference: 118,
            context.strings.status: 185,
          };
    final status = ledger ? 3 : 6;
    final key = ledger ? LanKeys.allEntries : LanKeys.allStatuses;
    final filtered = rows
        .where(
          (row) =>
              state.matches(key, row[status]) &&
              state.contains(
                [
                  row.join(' '),
                  context.strings.resolve(row[status]),
                  if (!ledger && row.last == LanKeys.mismatch) 'UTR 5612',
                ].join(' '),
              ),
        )
        .toList();
    return Panel(
      title: ledger
          ? context.strings.ledgerEntries
          : context.strings.settlementBatches,
      padding: 16,
      gap: 10,
      subtitle: ledger
          ? context.strings.gatewayScope
          : context.strings.settlementScope,
      action: ExportCsv(ledger ? 'gateway-ledger' : 'settlements', [
        columns.keys.toList(),
        for (final row in filtered)
          [
            for (final (i, value) in row.indexed)
              i == status ? context.strings.resolve(value) : value,
          ],
      ]),
      children: [
        FilterBar(
          SearchBox(
            ledger
                ? context.strings.searchReference
                : context.strings.searchBatch,
            filters.search,
            initial: state.text,
            finance: true,
          ),
          [
            SelectBox(
              [key, ...rows.map((r) => r[status]).toSet()],
              state.value(key),
              (v) => filters.select(key, v),
              icon: Art.filterPayment,
            ),
            if (ledger)
              SelectBox(
                [LanKeys.razorpay, LanKeys.allGateways],
                state.value(LanKeys.razorpay),
                (v) => filters.select(LanKeys.razorpay, v),
                icon: Art.filterPayment,
              ),
          ],
        ),
        if (context.cards) ...[
          if (filtered.isEmpty) const EmptyResults(),
          for (final row in filtered) ...[
            rule,
            Row(
              spacing: 6,
              children: [
                Expanded(child: Label(row[1], weight: bold)),
                Status(row[status], dot: true),
              ],
            ),
            for (final (i, v) in row.indexed)
              if (i != 1 && i != status && v != '—')
                Detail(columns.keys.elementAt(i), v),
          ],
        ] else
          GridTable(
            columns,
            [
              for (final row in filtered)
                [
                  for (final (i, v) in row.indexed)
                    if (i == status)
                      Status(v, dot: true)
                    else
                      Label(
                        v,
                        weight: i == 1 || i >= 3 ? semi : FontWeight.w400,
                        color: v.startsWith('−')
                            ? Tone.red.fg
                            : i == 0 || i == 2
                            ? muted
                            : ledger && i == 4 && v != '—'
                            ? green
                            : ink,
                      ),
                ],
            ],
            rowHeight: 55,
            finance: true,
          ),
        if (ledger)
          Container(
            decoration: surface(canvas),
            padding: const EdgeInsets.all(9),
            child: Row(
              spacing: 8,
              children: [
                Art.clearing.icon,
                Expanded(
                  child: Caption(context.strings.clearingNote, size: 11),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
