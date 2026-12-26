import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/payments/domain/payment.dart';
import 'package:karrgo_admin_f/features/pricing/domain/finance_configuration.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/finance_configuration_bloc.dart';

enum _FinanceTab {
  pricing(LanKeys.pricingMaster),
  waiting(LanKeys.waitingCharges),
  coupons(LanKeys.couponManagement),
  cancellation(LanKeys.cancellationCharges),
  commission(LanKeys.commissionManagement),
  settlement(LanKeys.settlementConfiguration);

  const _FinanceTab(this.label);
  final String label;
}

class PricingFinanceScreen extends StatefulWidget {
  const PricingFinanceScreen({this.initialSettlementTab = false, super.key});
  final bool initialSettlementTab;
  @override
  State<PricingFinanceScreen> createState() => _PricingFinanceScreenState();
}

class _PricingFinanceScreenState extends State<PricingFinanceScreen> {
  late _FinanceTab selected = widget.initialSettlementTab
      ? _FinanceTab.settlement
      : _FinanceTab.pricing;

  @override
  Widget build(BuildContext context) => PageBody(
    context.strings.resolve(LanKeys.pricingMaster),
    context.strings.pricingIntro,
    context.strings.pricingSection,
    Art.pricesHeading,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tab in _FinanceTab.values)
            ActionButton(
              context.strings.resolve(tab.label),
              () => setState(() => selected = tab),
              primary: selected == tab,
            ),
        ],
      ),
      switch (selected) {
        _FinanceTab.pricing => const _PricingMasterForm(),
        _FinanceTab.waiting => const _WaitingChargeForm(),
        _FinanceTab.coupons => const _CouponsMaster(),
        _FinanceTab.cancellation => const _CancellationMaster(),
        _FinanceTab.commission => const _CommissionMaster(),
        _FinanceTab.settlement => const _SettlementConfigurationForm(),
      },
    ],
  );
}

class _PricingMasterForm extends StatefulWidget {
  const _PricingMasterForm();
  @override
  State<_PricingMasterForm> createState() => _PricingMasterFormState();
}

class _PricingMasterFormState extends State<_PricingMasterForm> {
  late final values = [
    for (final value in [
      context.read<FinanceConfigurationBloc>().state.pricing.baseFarePaise,
      context
          .read<FinanceConfigurationBloc>()
          .state
          .pricing
          .includedDistanceMeters,
      context.read<FinanceConfigurationBloc>().state.pricing.additionalKmPaise,
      context.read<FinanceConfigurationBloc>().state.pricing.minimumFarePaise,
      context
          .read<FinanceConfigurationBloc>()
          .state
          .pricing
          .additionalChargePaise,
    ])
      TextEditingController(text: value == 0 ? '' : value.toString()),
  ];
  final vehicle = TextEditingController();
  final area = TextEditingController();
  bool active = true;

  @override
  void dispose() {
    for (final value in values) {
      value.dispose();
    }
    vehicle.dispose();
    area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel(
    title: context.strings.resolve(LanKeys.pricingMaster),
    subtitle: context.strings.faresInRupees,
    children: [
      for (final (index, key) in [
        LanKeys.baseFare,
        LanKeys.includedDistance,
        LanKeys.additionalKmCharge,
        LanKeys.minimumRideFare,
        LanKeys.additionalCharges,
      ].indexed)
        Field(context.strings.resolve(key), values[index], numeric: true),
      Field(context.strings.resolve(LanKeys.vehicleCode), vehicle),
      Field(context.strings.resolve(LanKeys.areaCode), area),
      _activeSwitch(context, active, (value) => setState(() => active = value)),
      _saveButton(context, () {
        final amountFields = [0, 2, 3, 4].map((i) => _paise(values[i].text));
        final amounts = amountFields.toList();
        final meters = int.tryParse(values[1].text) ?? 0;
        if (amounts.any((value) => value == null) || meters < 0) {
          _notifyError(context, 'invalidPricing');
          return;
        }
        context.read<FinanceConfigurationBloc>().add(
          PricingMasterSaved(
            PricingMasterConfiguration(
              baseFarePaise: amounts[0]!,
              includedDistanceMeters: meters,
              additionalKmPaise: amounts[1]!,
              minimumFarePaise: amounts[2]!,
              additionalChargePaise: amounts[3]!,
              vehicleCode: vehicle.text.trim(),
              serviceAreaCode: area.text.trim(),
              active: active,
            ),
          ),
        );
        _notifyDemo(context);
      }),
    ],
  );
}

class _WaitingChargeForm extends StatefulWidget {
  const _WaitingChargeForm();
  @override
  State<_WaitingChargeForm> createState() => _WaitingChargeFormState();
}

class _WaitingChargeFormState extends State<_WaitingChargeForm> {
  late final existing = context.read<FinanceConfigurationBloc>().state.waiting;
  late final free = TextEditingController(text: '${existing.freeSeconds}');
  late final amount = TextEditingController(
    text: existing.chargePaise == 0 ? '' : _rupees(existing.chargePaise),
  );
  late final interval = TextEditingController(
    text: '${existing.intervalSeconds}',
  );
  late final maximum = TextEditingController(
    text: existing.maximumPaise == null ? '' : _rupees(existing.maximumPaise!),
  );
  final vehicle = TextEditingController();
  bool active = true;

  @override
  void dispose() {
    free.dispose();
    amount.dispose();
    interval.dispose();
    maximum.dispose();
    vehicle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel(
    title: context.strings.resolve(LanKeys.waitingCharges),
    children: [
      Field(
        context.strings.resolve(LanKeys.freeWaitingDuration),
        free,
        numeric: true,
      ),
      Field(
        context.strings.resolve(LanKeys.additionalCharges),
        amount,
        numeric: true,
      ),
      Field(
        context.strings.resolve(LanKeys.waitingChargeInterval),
        interval,
        numeric: true,
      ),
      Field(
        context.strings.resolve(LanKeys.maximumWaitingCharge),
        maximum,
        numeric: true,
      ),
      Field(context.strings.resolve(LanKeys.vehicleCode), vehicle),
      _activeSwitch(context, active, (value) => setState(() => active = value)),
      _saveButton(context, () {
        final charge = _paise(amount.text);
        final max = maximum.text.trim().isEmpty ? null : _paise(maximum.text);
        final freeSeconds = int.tryParse(free.text),
            every = int.tryParse(interval.text);
        if (charge == null ||
            (maximum.text.trim().isNotEmpty && max == null) ||
            freeSeconds == null ||
            every == null) {
          _notifyError(context, 'invalidWaiting');
          return;
        }
        context.read<FinanceConfigurationBloc>().add(
          WaitingChargeSaved(
            WaitingChargeConfiguration(
              freeSeconds: freeSeconds,
              chargePaise: charge,
              intervalSeconds: every,
              vehicleCode: vehicle.text.trim(),
              maximumPaise: max,
              active: active,
            ),
          ),
        );
        _notifyDemo(context);
      }),
    ],
  );
}

class _CouponsMaster extends StatefulWidget {
  const _CouponsMaster();
  @override
  State<_CouponsMaster> createState() => _CouponsMasterState();
}

class _CouponsMasterState extends State<_CouponsMaster> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final coupons = context
        .watch<FinanceConfigurationBloc>()
        .state
        .coupons
        .where(
          (coupon) => '${coupon.code} ${coupon.name}'.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Panel(
          title: context.strings.resolve(LanKeys.couponManagement),
          action: ActionButton(
            context.strings.resolve(LanKeys.addCoupon),
            () => _CouponForm.open(context),
            primary: true,
          ),
          children: [
            SearchBox(
              context.strings.resolve(LanKeys.couponCode),
              (value) => setState(() => query = value),
            ),
            if (coupons.isEmpty)
              const EmptyResults()
            else
              for (final coupon in coupons) _CouponRow(coupon: coupon),
          ],
        ),
      ],
    );
  }
}

class _CouponRow extends StatelessWidget {
  const _CouponRow({required this.coupon});
  final CouponConfiguration coupon;
  @override
  Widget build(BuildContext context) => Panel(
    padding: 12,
    children: [
      Row(
        children: [
          Expanded(
            child: Label('${coupon.code} · ${coupon.name}', weight: bold),
          ),
          Status(coupon.active ? LanKeys.active : LanKeys.inactive),
        ],
      ),
      Caption(
        '${context.strings.resolve(coupon.discountKind == DiscountKind.fixed ? LanKeys.fixedAmount : LanKeys.percentage)} · ${coupon.discountKind == DiscountKind.fixed ? amount(coupon.discountValue) : '${(coupon.discountValue / 100).toStringAsFixed(2)}%'} · ${coupon.validFrom.toIso8601String().substring(0, 10)} – ${coupon.validUntil.toIso8601String().substring(0, 10)}',
      ),
      Align(
        alignment: Alignment.centerRight,
        child: Wrap(
          spacing: 8,
          children: [
            ActionButton(
              context.strings.edit,
              () => _CouponForm.open(context, coupon),
            ),
            ActionButton(
              coupon.active ? context.strings.disable : context.strings.enable,
              () => context.read<FinanceConfigurationBloc>().add(
                CouponStatusChanged(coupon.code, !coupon.active),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _CouponForm {
  static Future<void> open(
    BuildContext context, [
    CouponConfiguration? initial,
  ]) async {
    final fields = [
      TextEditingController(text: initial?.code ?? ''),
      TextEditingController(text: initial?.name ?? ''),
      TextEditingController(text: initial?.description ?? ''),
      TextEditingController(
        text: initial == null
            ? ''
            : initial.discountKind == DiscountKind.fixed
            ? _rupees(initial.discountValue)
            : (initial.discountValue / 100).toStringAsFixed(2),
      ),
      TextEditingController(
        text: initial?.maximumDiscountPaise == null
            ? ''
            : _rupees(initial!.maximumDiscountPaise!),
      ),
      TextEditingController(
        text: initial?.minimumFarePaise == null
            ? ''
            : _rupees(initial!.minimumFarePaise!),
      ),
      TextEditingController(
        text: initial?.validFrom.toIso8601String().substring(0, 10) ?? '',
      ),
      TextEditingController(
        text: initial?.validUntil.toIso8601String().substring(0, 10) ?? '',
      ),
      TextEditingController(text: initial?.usageLimit?.toString() ?? ''),
      TextEditingController(text: initial?.perUserLimit?.toString() ?? ''),
    ];
    var kind = initial?.discountKind ?? DiscountKind.fixed;
    final result = await showDialog<CouponConfiguration>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            context.strings.resolve(
              initial == null ? LanKeys.addCoupon : LanKeys.couponManagement,
            ),
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (index, key) in [
                    LanKeys.couponCode,
                    LanKeys.couponName,
                    LanKeys.description,
                  ].indexed)
                    Field(context.strings.resolve(key), fields[index]),
                  DropdownButtonFormField<DiscountKind>(
                    initialValue: kind,
                    decoration: InputDecoration(
                      labelText: context.strings.resolve(LanKeys.discountType),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: DiscountKind.fixed,
                        child: Text(
                          context.strings.resolve(LanKeys.fixedAmount),
                        ),
                      ),
                      DropdownMenuItem(
                        value: DiscountKind.percentage,
                        child: Text(
                          context.strings.resolve(LanKeys.percentage),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => kind = value ?? kind),
                  ),
                  for (final (index, key) in [
                    LanKeys.discount,
                    LanKeys.maximumDiscount,
                    LanKeys.minimumFare,
                    LanKeys.validFrom,
                    LanKeys.validUntil,
                    LanKeys.usageLimit,
                    LanKeys.perUserLimit,
                  ].indexed)
                    Field(context.strings.resolve(key), fields[index + 3]),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.strings.cancel),
            ),
            TextButton(
              onPressed: () {
                final discount = kind == DiscountKind.fixed
                    ? _paise(fields[3].text)
                    : _basisPoints(fields[3].text);
                final from = DateTime.tryParse(fields[6].text);
                final until = DateTime.tryParse(fields[7].text);
                if (fields[0].text.trim().isEmpty ||
                    fields[1].text.trim().isEmpty ||
                    discount == null ||
                    from == null ||
                    until == null) {
                  notify(
                    dialogContext,
                    context.strings.resolve(LanKeys.invalidCoupon),
                  );
                  return;
                }
                final maxDiscount = fields[4].text.trim().isEmpty
                    ? null
                    : _paise(fields[4].text);
                final minFare = fields[5].text.trim().isEmpty
                    ? null
                    : _paise(fields[5].text);
                final usage = fields[8].text.trim().isEmpty
                    ? null
                    : int.tryParse(fields[8].text);
                final perUser = fields[9].text.trim().isEmpty
                    ? null
                    : int.tryParse(fields[9].text);
                if ((fields[4].text.trim().isNotEmpty && maxDiscount == null) ||
                    (fields[5].text.trim().isNotEmpty && minFare == null) ||
                    (fields[8].text.trim().isNotEmpty && usage == null) ||
                    (fields[9].text.trim().isNotEmpty && perUser == null)) {
                  notify(
                    dialogContext,
                    context.strings.resolve(LanKeys.invalidCoupon),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  CouponConfiguration(
                    code: fields[0].text.trim(),
                    name: fields[1].text.trim(),
                    description: fields[2].text.trim(),
                    discountKind: kind,
                    discountValue: discount,
                    maximumDiscountPaise: maxDiscount,
                    minimumFarePaise: minFare,
                    validFrom: from,
                    validUntil: until,
                    usageLimit: usage,
                    perUserLimit: perUser,
                  ),
                );
              },
              child: Text(context.strings.resolve(LanKeys.saveConfiguration)),
            ),
          ],
        ),
      ),
    );
    if (result != null && context.mounted) {
      context.read<FinanceConfigurationBloc>().add(
        CouponSaved(result, existingCode: initial?.code),
      );
      _notifyDemo(context);
    }
    for (final field in fields) {
      field.dispose();
    }
  }
}

class _CancellationMaster extends StatefulWidget {
  const _CancellationMaster();
  @override
  State<_CancellationMaster> createState() => _CancellationMasterState();
}

class _CancellationMasterState extends State<_CancellationMaster> {
  final fields = [for (var i = 0; i < 8; i++) TextEditingController()];
  final active = [true, true];
  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel(
    title: context.strings.resolve(LanKeys.cancellationCharges),
    children: [
      for (final (offset, party) in [
        CancellationParty.passenger,
        CancellationParty.driver,
      ].indexed)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Label(
              context.strings.resolve(
                offset == 0
                    ? LanKeys.passengerCancellation
                    : LanKeys.driverCancellation,
              ),
              weight: bold,
            ),
            Field(
              context.strings.resolve(LanKeys.additionalCharges),
              fields[offset * 4],
              numeric: true,
            ),
            Field(
              context.strings.resolve(LanKeys.cancellationConditions),
              fields[offset * 4 + 1],
            ),
            Field(
              context.strings.resolve(LanKeys.applicableRideStatus),
              fields[offset * 4 + 2],
            ),
            Field(
              context.strings.resolve(LanKeys.freeCancellationDuration),
              fields[offset * 4 + 3],
              numeric: true,
            ),
            _activeSwitch(
              context,
              active[offset],
              (value) => setState(() => active[offset] = value),
            ),
            const SizedBox(height: 10),
            ActionButton(
              context.strings.resolve(LanKeys.saveConfiguration),
              () {
                final amount = _paise(fields[offset * 4].text);
                final freeSeconds = int.tryParse(fields[offset * 4 + 3].text);
                if (amount == null || freeSeconds == null) {
                  _notifyError(context, 'invalidCancellation');
                  return;
                }
                context.read<FinanceConfigurationBloc>().add(
                  CancellationChargeSaved(
                    CancellationChargeConfiguration(
                      party: party,
                      chargePaise: amount,
                      conditions: fields[offset * 4 + 1].text,
                      rideStatus: fields[offset * 4 + 2].text,
                      freeDurationSeconds: freeSeconds,
                      active: active[offset],
                    ),
                  ),
                );
                _notifyDemo(context);
              },
            ),
            const SizedBox(height: 12),
            rule,
          ],
        ),
    ],
  );
}

class _CommissionMaster extends StatefulWidget {
  const _CommissionMaster();
  @override
  State<_CommissionMaster> createState() => _CommissionMasterState();
}

class _CommissionMasterState extends State<_CommissionMaster> {
  late final initial = context
      .read<FinanceConfigurationBloc>()
      .state
      .commission;
  late final days = TextEditingController(text: '${initial.initialPeriodDays}');
  late final fixed = TextEditingController(
    text: _rupees(initial.initialFixedPaise),
  );
  late final percent = TextEditingController(
    text: '${initial.regularBasisPoints / 100}',
  );
  final effective = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  bool active = true;
  @override
  void dispose() {
    days.dispose();
    fixed.dispose();
    percent.dispose();
    effective.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FinanceConfigurationBloc>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Panel(
          title: context.strings.resolve(LanKeys.commissionManagement),
          children: [
            Field(
              context.strings.resolve(LanKeys.initialCommissionPeriod),
              days,
              numeric: true,
            ),
            Field(
              context.strings.resolve(LanKeys.initialFixedCommission),
              fixed,
              numeric: true,
            ),
            Field(
              context.strings.resolve(LanKeys.regularCommissionPercent),
              percent,
              numeric: true,
            ),
            Field(context.strings.resolve(LanKeys.effectiveDate), effective),
            _activeSwitch(
              context,
              active,
              (value) => setState(() => active = value),
            ),
            _saveButton(context, () {
              final period = int.tryParse(days.text);
              final amount = _paise(fixed.text);
              final bps = _basisPoints(percent.text);
              final date = DateTime.tryParse(effective.text);
              if (period == null ||
                  amount == null ||
                  bps == null ||
                  date == null) {
                _notifyError(context, 'invalidCommission');
                return;
              }
              context.read<FinanceConfigurationBloc>().add(
                CommissionConfigurationSaved(
                  CommissionConfiguration(
                    initialPeriodDays: period,
                    initialFixedPaise: amount,
                    regularBasisPoints: bps,
                    effectiveDate: date,
                    active: active,
                  ),
                ),
              );
              _notifyDemo(context);
            }),
            Caption(
              'Version ${state.commission.version} · ${context.strings.resolve(LanKeys.effectiveDate)} ${state.commission.effectiveDate?.toIso8601String().substring(0, 10) ?? '—'}',
            ),
          ],
        ),
        if (state.commissionHistory.isNotEmpty)
          Panel(
            title: context.strings.resolve(LanKeys.commissionManagement),
            children: [
              for (final old in state.commissionHistory.reversed)
                Caption(
                  'Version ${old.version} · ${old.effectiveDate?.toIso8601String().substring(0, 10) ?? '—'} · ${old.initialPeriodDays} days · ${amount(old.initialFixedPaise)} · ${old.regularBasisPoints / 100}%',
                ),
            ],
          ),
      ],
    );
  }
}

class _SettlementConfigurationForm extends StatefulWidget {
  const _SettlementConfigurationForm();
  @override
  State<_SettlementConfigurationForm> createState() =>
      _SettlementConfigurationFormState();
}

class _SettlementConfigurationFormState
    extends State<_SettlementConfigurationForm> {
  final weekday = TextEditingController(text: '${DateTime.friday}');
  final grace = TextEditingController(text: '2');
  final maximum = TextEditingController();
  final threshold = TextEditingController();
  bool automaticBlock = false;
  @override
  void dispose() {
    weekday.dispose();
    grace.dispose();
    maximum.dispose();
    threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel(
    title: context.strings.resolve(LanKeys.settlementConfiguration),
    children: [
      Field(
        context.strings.resolve(LanKeys.settlementDay),
        weekday,
        numeric: true,
      ),
      Caption(context.strings.resolve(LanKeys.weekdayHelp)),
      Field(
        context.strings.resolve(LanKeys.paymentGracePeriod),
        grace,
        numeric: true,
      ),
      Field(
        context.strings.resolve(LanKeys.maximumOutstandingBalance),
        maximum,
        numeric: true,
      ),
      Field(
        context.strings.resolve(LanKeys.rideBlockingThreshold),
        threshold,
        numeric: true,
      ),
      Material(
        color: Colors.transparent,
        child: SwitchListTile(
          title: Text(context.strings.resolve(LanKeys.automaticRideBlocking)),
          contentPadding: EdgeInsets.zero,
          value: automaticBlock,
          onChanged: (value) => setState(() => automaticBlock = value),
        ),
      ),
      _saveButton(context, () {
        final day = int.tryParse(weekday.text),
            graceDays = int.tryParse(grace.text);
        final max = maximum.text.trim().isEmpty ? 0 : _paise(maximum.text);
        final block = threshold.text.trim().isEmpty
            ? 0
            : _paise(threshold.text);
        if (day == null || graceDays == null || max == null || block == null) {
          _notifyError(context, 'invalidSettlement');
          return;
        }
        context.read<FinanceConfigurationBloc>().add(
          SettlementConfigurationSaved(
            SettlementConfiguration(
              weekday: day,
              graceDays: graceDays,
              maximumOutstandingPaise: max,
              automaticRideBlock: automaticBlock,
              rideBlockThresholdPaise: block,
            ),
          ),
        );
        _notifyDemo(context);
      }),
    ],
  );
}

class DriverSettlementsScreen extends StatefulWidget {
  const DriverSettlementsScreen({super.key});
  @override
  State<DriverSettlementsScreen> createState() =>
      _DriverSettlementsScreenState();
}

class _DriverSettlementsScreenState extends State<DriverSettlementsScreen> {
  int selected = 0;
  @override
  Widget build(BuildContext context) => PageBody(
    context.strings.resolve(LanKeys.settlements),
    context.strings.settlementPeriod,
    context.strings.paymentSection,
    Art.bank,
    children: [
      Wrap(
        spacing: 8,
        children: [
          ActionButton(
            context.strings.resolve(LanKeys.receivables),
            () => setState(() => selected = 0),
            primary: selected == 0,
          ),
          ActionButton(
            context.strings.resolve(LanKeys.payables),
            () => setState(() => selected = 1),
            primary: selected == 1,
          ),
          ActionButton(
            context.strings.resolve(LanKeys.settlementConfiguration),
            () => context.go('/prices/masters?tab=settlement'),
          ),
        ],
      ),
      Metrics([
        (
          context.strings.resolve(LanKeys.totalOutstanding),
          amount(0),
          context.strings.resolve(LanKeys.pendingDrivers),
          Art.awaiting,
        ),
        (
          context.strings.resolve(LanKeys.overdueAmount),
          amount(0),
          context.strings.resolve(LanKeys.settlementStatus),
          Art.failed,
        ),
      ], finance: true),
      Panel(
        title: context.strings.resolve(
          selected == 0 ? LanKeys.receivables : LanKeys.payables,
        ),
        children: [
          Label(context.strings.resolve(LanKeys.noSettlementsConfigured)),
        ],
      ),
    ],
  );
}

Widget _activeSwitch(
  BuildContext context,
  bool value,
  ValueChanged<bool> changed,
) => Material(
  color: Colors.transparent,
  child: SwitchListTile(
    title: Text(context.strings.resolve(LanKeys.activeStatus)),
    contentPadding: EdgeInsets.zero,
    value: value,
    onChanged: changed,
  ),
);

Widget _saveButton(BuildContext context, VoidCallback onPressed) => Align(
  alignment: Alignment.centerRight,
  child: ActionButton(
    context.strings.resolve(LanKeys.saveConfiguration),
    onPressed,
    primary: true,
  ),
);

void _notifyDemo(BuildContext context) =>
    notify(context, context.strings.resolve(LanKeys.configurationSaved));

void _notifyError(BuildContext context, String key) =>
    notify(context, context.strings.resolve(key));

int? _paise(String text) => parsePaise(text);
String _rupees(int paise) =>
    '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';
int? _basisPoints(String text) => parsePaise(text);
