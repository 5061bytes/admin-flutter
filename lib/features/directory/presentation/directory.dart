import 'package:karrgo_admin_f/core/ui/filters.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_event.dart';
import 'package:karrgo_admin_f/features/directory/presentation/driver_forms.dart';

class DriversScreen extends StatelessWidget {
  const DriversScreen({super.key});

  Future<void> _block(BuildContext context, Driver d, String status) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.strings.resolve(LanKeys.block)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.strings.resolve(LanKeys.blockReason),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.strings.resolve(LanKeys.block)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || reason.isEmpty || !context.mounted) return;
    context.read<DriversBloc>().add(
      DriverAccessChanged(d.number, status, reason: reason),
    );
  }

  Widget _actions(BuildContext context, Driver d) {
    void access(String status) {
      context.read<DriversBloc>().add(DriverAccessChanged(d.number, status));
      notify(context, '${d.name} · ${AppStrings.instance.resolve(status)}');
    }

    void documents() => showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<DriversBloc>(),
        child: DriverDocumentsDialog(d),
      ),
    );
    final accessAction = switch (d.approval) {
      LanKeys.pending => Wrap(
        spacing: 7,
        runSpacing: 5,
        children: [
          ActionButton(
            context.strings.approve,
            () => access(LanKeys.approved),
            icon: Art.approve,
            primary: true,
          ),
        ],
      ),
      LanKeys.blocked => ActionButton(
        context.strings.unblock,
        () => access(LanKeys.approved),
        tone: Tone.blue,
      ),
      _ => ActionButton(
        context.strings.block,
        () => _block(context, d, LanKeys.blocked),
        tone: Tone.red,
      ),
    };
    return Wrap(
      spacing: 7,
      runSpacing: 5,
      children: [
        ActionButton(
          context.strings.driverDocuments,
          documents,
          icon: Art.license,
        ),
        accessAction,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final drivers = context.watch<DriversBloc>().state,
        filters = context.watch<Filters>(),
        state = filters.state;
    const approvals = LanKeys.allApprovals, duties = LanKeys.allDuties;
    final compact = context.cards;
    String duty(Driver d) => d.onDuty ? LanKeys.onDuty : LanKeys.offDuty;
    final items = drivers.items
        .where(
          (d) =>
              state.matches(approvals, d.approval) &&
              state.matches(duties, duty(d)) &&
              _ratingMatches(
                state.value(LanKeys.ratingFilter),
                driverRatings[d.number],
              ) &&
              state.contains(
                '${d.name} ${d.number} ${d.number.replaceAll(' ', '')}',
              ),
        )
        .toList();
    final approved = items.where((d) => d.approval == LanKeys.approved);
    final sorted = [
      ...items.where((d) => d.approval == LanKeys.pending),
      ...approved.take(1),
      ...items.where((d) => d.approval == LanKeys.blocked),
      ...approved.skip(1),
    ];
    return PageBody(
      context.strings.drivers,
      context.strings.driversIntro,
      context.strings.driverSection,
      Art.driversHeading,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: ActionButton(
            context.strings.addDriver,
            () => context.go('/drivers/new'),
            primary: true,
          ),
        ),
        if (!context.mobile)
          Metrics([
            (
              context.strings.registeredDrivers,
              '68',
              context.strings.partnerAccounts,
              Art.partners,
            ),
            (
              context.strings.onDuty,
              '${drivers.online}',
              context.strings.availableOrRiding,
              Art.duty,
            ),
            (
              context.strings.pendingReview,
              '${drivers.count(LanKeys.pending)}',
              context.strings.checkLicenses,
              Art.review,
            ),
            (
              context.strings.blocked,
              '${drivers.count(LanKeys.blocked)}',
              context.strings.accessDisabled,
              Art.blocked,
            ),
          ]),
        FilterBar(
          SearchBox(
            context.mobile
                ? context.strings.searchDrivers
                : context.strings.searchNameVehicle,
            filters.search,
            initial: state.text,
          ),
          [
            if (context.mobile) ...[
              SelectBox(
                [
                  LanKeys.allStatuses,
                  LanKeys.pending,
                  LanKeys.approved,
                  LanKeys.blocked,
                  LanKeys.onDuty,
                  LanKeys.offDuty,
                ],
                state.value(approvals) != approvals
                    ? state.value(approvals)
                    : state.value(duties) != duties
                    ? state.value(duties)
                    : LanKeys.allStatuses,
                (v) {
                  filters.select(
                    approvals,
                    [
                          LanKeys.pending,
                          LanKeys.approved,
                          LanKeys.blocked,
                        ].contains(v)
                        ? v
                        : approvals,
                  );
                  filters.select(
                    duties,
                    [LanKeys.onDuty, LanKeys.offDuty].contains(v) ? v : duties,
                  );
                },
              ),
              SelectBox(
                [LanKeys.allRatings, '5', '4', '3', '2', '1'],
                state.value(LanKeys.ratingFilter),
                (v) => filters.select(LanKeys.ratingFilter, v),
              ),
            ] else ...[
              SelectBox(
                [approvals, LanKeys.approved, LanKeys.pending, LanKeys.blocked],
                state.value(approvals),
                (v) => filters.select(approvals, v),
              ),
              SelectBox(
                [duties, LanKeys.onDuty, LanKeys.offDuty],
                state.value(duties),
                (v) => filters.select(duties, v),
              ),
              SelectBox(
                [LanKeys.allRatings, '5', '4', '3', '2', '1'],
                state.value(LanKeys.ratingFilter),
                (v) => filters.select(LanKeys.ratingFilter, v),
              ),
            ],
          ],
        ),
        if (compact) ...[
          if (sorted.isEmpty) const EmptyResults(),
          for (final d in sorted)
            Panel(
              gap: 9,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(child: Label(d.name, weight: bold, size: 16)),
                    Status(d.approval),
                  ],
                ),
                Caption(
                  '${d.number}  ·  ${context.strings.resolve(d.type)}  ·  ${context.strings.resolve(duty(d))}',
                ),
                _rating(context, driverRatings[d.number]),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _actions(context, d),
                ),
              ],
            ),
        ] else
          Panel(
            title: context.strings.driverDirectory,
            subtitle: context.strings.driverCount(items.length),
            gap: 9,
            children: [
              GridTable(
                {
                  context.strings.driver: 170,
                  context.strings.vehicleNumber: 150,
                  context.strings.type: 90,
                  context.strings.approval: 124,
                  context.strings.dutyStatus: 115,
                  context.strings.actions: 336,
                  context.strings.resolve(LanKeys.averageRating): 145,
                },
                [
                  for (final d in items)
                    [
                      Label(d.name, weight: semi),
                      Caption(d.number, size: 13),
                      Caption(context.strings.resolve(d.type), size: 13),
                      Status(d.approval),
                      Status(duty(d)),
                      _actions(context, d),
                      _rating(context, driverRatings[d.number]),
                    ],
                ],
                rowHeight: 59,
              ),
            ],
          ),
      ],
    );
  }
}

Widget _rating(BuildContext context, (double, int, int)? stats) {
  if (stats == null || stats.$2 == 0) {
    return Caption(context.strings.resolve(LanKeys.notRated));
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Caption('★ ${stats.$1.toStringAsFixed(1)} / 5'),
      Caption(
        '${stats.$2} ${context.strings.resolve(LanKeys.ratingCount)} · ${stats.$3} ${context.strings.resolve(LanKeys.reviewCount)}',
        size: 11,
      ),
    ],
  );
}

bool _ratingMatches(String selected, (double, int, int)? stats) {
  if (selected == LanKeys.allRatings || selected == LanKeys.ratingFilter) {
    return true;
  }
  if (stats == null || stats.$2 == 0) return false;
  return stats.$1.floor() == int.tryParse(selected);
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final Set<String> _blocked = {};

  Future<void> _toggleBlock(BuildContext context, Customer customer) async {
    if (_blocked.contains(customer.id)) {
      setState(() => _blocked.remove(customer.id));
      return;
    }
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.strings.resolve(LanKeys.block)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.strings.resolve(LanKeys.blockReason),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.strings.resolve(LanKeys.block)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || reason.isEmpty || !mounted) return;
    setState(() => _blocked.add(customer.id));
  }

  @override
  Widget build(BuildContext context) {
    final filters = context.watch<Filters>(), state = filters.state;
    const all = LanKeys.allCustomers;
    final items = customers
        .where(
          (c) =>
              state.contains('${c.name} ${c.id} ${c.phone}') &&
              _ratingMatches(
                state.value(LanKeys.ratingFilter),
                customerRatings[c.id],
              ) &&
              switch (state.value(all)) {
                LanKeys.joinedToday => c.joined == snapshotDate,
                LanKeys.repeatRiders => c.rides > 1,
                LanKeys.oneRide => c.rides == 1,
                _ => true,
              },
        )
        .toList();
    return PageBody(
      context.strings.customers,
      context.strings.customersIntro,
      context.strings.customerSection,
      Art.customersHeading,
      children: [
        Metrics([
          (
            context.strings.customers,
            '241',
            context.strings.registeredRiders,
            Art.registered,
          ),
          (
            context.strings.joinedToday,
            '6',
            context.strings.newAccounts,
            Art.joined,
          ),
          (
            context.strings.rodeThisWeek,
            '104',
            context.strings.uniqueCustomers,
            Art.rode,
          ),
          (
            context.strings.repeatRiders,
            '76',
            context.strings.twoOrMoreRides,
            Art.repeat,
          ),
        ]),
        FilterBar(
          SearchBox(
            context.mobile
                ? context.strings.searchCustomers
                : context.strings.searchNameCustomerPhone,
            filters.search,
            initial: state.text,
          ),
          [
            SelectBox(
              [all, LanKeys.joinedToday, LanKeys.repeatRiders, LanKeys.oneRide],
              state.value(all),
              (v) => filters.select(all, v),
            ),
            SelectBox(
              [LanKeys.allRatings, '5', '4', '3', '2', '1'],
              state.value(LanKeys.ratingFilter),
              (v) => filters.select(LanKeys.ratingFilter, v),
            ),
          ],
        ),
        Panel(
          title: context.strings.customerDirectory,
          subtitle: context.strings.customerCount(items.length),
          gap: 9,
          children: [
            if (context.cards) ...[
              if (items.isEmpty) const EmptyResults(),
              for (final c in items) ...[
                rule,
                Detail(c.id, c.name),
                Caption(context.strings.customerActivity(c.phone, c.rides)),
                _rating(context, customerRatings[c.id]),
                ActionButton(
                  context.strings.resolve(
                    _blocked.contains(c.id) ? LanKeys.unblock : LanKeys.block,
                  ),
                  () => _toggleBlock(context, c),
                  tone: _blocked.contains(c.id) ? Tone.blue : Tone.red,
                ),
                Caption(
                  context.strings.joinedOn(context.strings.timestamp(c.joined)),
                ),
              ],
            ] else
              GridTable(
                {
                  context.strings.customer: 190,
                  context.strings.customerId: 145,
                  context.strings.mobileNumber: 150,
                  context.strings.joined: 160,
                  context.strings.rides: 110,
                  context.strings.account: 220,
                  context.strings.resolve(LanKeys.averageRating): 170,
                  context.strings.resolve(LanKeys.block): 120,
                },
                [
                  for (final c in items)
                    [
                      Label(c.name, weight: semi),
                      Caption(c.id, size: 13),
                      Caption('•••• ${c.phone}', size: 13),
                      Caption(context.strings.timestamp(c.joined), size: 13),
                      Caption('${c.rides}', size: 13),
                      Status(LanKeys.active),
                      _rating(context, customerRatings[c.id]),
                      ActionButton(
                        context.strings.resolve(
                          _blocked.contains(c.id)
                              ? LanKeys.unblock
                              : LanKeys.block,
                        ),
                        () => _toggleBlock(context, c),
                        tone: _blocked.contains(c.id) ? Tone.blue : Tone.red,
                      ),
                    ],
                ],
              ),
          ],
        ),
      ],
    );
  }

  bool _ratingMatches(String selected, (double, int, int)? stats) {
    if (selected == LanKeys.allRatings || selected == LanKeys.ratingFilter) {
      return true;
    }
    if (stats == null || stats.$2 == 0) return false;
    return stats.$1.floor() == int.tryParse(selected);
  }
}
