import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';

import 'package:karrgo_core/core/show_msg.dart';

import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_event.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_state.dart';
import 'package:karrgo_admin_f/features/pricing/domain/fixed_price.dart';

String _trip(int i) => i == 4 ? LanKeys.packageLimit : LanKeys.oneWay;

class Prices extends StatefulWidget {
  const Prices({super.key});
  @override
  State<Prices> createState() => _PricesState();
}

class _PricesState extends State<Prices> {
  String filter = LanKeys.allPriceStatuses;
  void edit(PriceRecord record) {
    if (record.baseIndex != null) {
      context.go('/prices/${record.baseIndex}');
    } else {
      context.go('/prices/new?edit=${Uri.encodeComponent(record.id)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = context
        .watch<PricingBloc>()
        .state
        .records
        .where(
          (r) =>
              filter == LanKeys.allPriceStatuses ||
              (filter == LanKeys.active ? r.active : !r.active),
        )
        .toList();
    return PageBody(
      context.strings.fixedPrices,
      context.strings.pricingIntro,
      context.strings.pricingSection,
      Art.pricesHeading,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ActionButton(
            context.strings.resolve(LanKeys.pricingMaster),
            () => context.go('/prices/masters'),
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            SelectBox(
              [LanKeys.allPriceStatuses, LanKeys.active, LanKeys.inactive],
              filter,
              (value) => setState(() => filter = value),
            ),
            ActionButton(
              context.strings.addFixedPrice,
              () => context.go('/prices/new'),
              primary: true,
            ),
          ],
        ),
        for (final record in records)
          Panel(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Label(
                      record.baseIndex == null
                          ? record.route
                          : context.strings.resolve(record.route),
                      size: 17,
                      weight: bold,
                    ),
                  ),
                  Status(record.active ? LanKeys.active : LanKeys.inactive),
                ],
              ),
              Caption(
                context.strings.resolve(
                  record.baseIndex == null
                      ? LanKeys.oneWay
                      : _trip(record.baseIndex!),
                ),
              ),
              Tiles(
                minimum: 130,
                children: record.vehicleCode.isEmpty
                    ? [
                        Detail(context.strings.mini, money(record.fare.mini)),
                        Detail(context.strings.suv, money(record.fare.suv)),
                      ]
                    : [
                        Detail(
                          record.vehicleCode,
                          money(
                            record.fare.mini > 0
                                ? record.fare.mini
                                : record.fare.suv,
                          ),
                        ),
                      ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (record.active)
                    ActionButton(
                      context.strings.editPrices,
                      () => edit(record),
                      icon: Art.edit,
                    ),
                  ActionButton(
                    record.active
                        ? context.strings.disable
                        : context.strings.enable,
                    () => context.read<PricingBloc>().add(
                      PriceStatusChanged(record.id, !record.active),
                    ),
                  ),
                ],
              ),
            ],
          ),
        if (records.isEmpty) const EmptyResults(),
      ],
    );
  }
}

class FixedPriceEntryScreen extends StatefulWidget {
  const FixedPriceEntryScreen({this.initial, super.key});
  final PriceRecord? initial;
  @override
  State<FixedPriceEntryScreen> createState() => _FixedPriceEntryScreenState();
}

class _FixedPriceEntryScreenState extends State<FixedPriceEntryScreen> {
  final route = TextEditingController();
  final fare = TextEditingController();
  final startLat = TextEditingController();
  final startLng = TextEditingController();
  final endLat = TextEditingController();
  final endLng = TextEditingController();
  final staged = <PriceRecord>[];
  String? vehicleCode;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) return;
    route.text = initial.route;
    vehicleCode = initial.vehicleCode.isEmpty ? null : initial.vehicleCode;
    fare.text =
        '${initial.fare.mini > 0 ? initial.fare.mini : initial.fare.suv}';
    startLat.text = initial.startLatitude?.toString() ?? '';
    startLng.text = initial.startLongitude?.toString() ?? '';
    endLat.text = initial.endLatitude?.toString() ?? '';
    endLng.text = initial.endLongitude?.toString() ?? '';
  }

  @override
  void dispose() {
    for (final c in [route, fare, startLat, startLng, endLat, endLng]) {
      c.dispose();
    }
    super.dispose();
  }

  void _clear() {
    route.clear();
    fare.clear();
    startLat.clear();
    startLng.clear();
    endLat.clear();
    endLng.clear();
    setState(() => vehicleCode = null);
  }

  void _add() {
    final price = int.tryParse(fare.text.trim());
    final a = double.tryParse(startLat.text.trim());
    final b = double.tryParse(startLng.text.trim());
    final c = double.tryParse(endLat.text.trim());
    final d = double.tryParse(endLng.text.trim());
    if (route.text.trim().isEmpty ||
        vehicleCode == null ||
        price == null ||
        price <= 0 ||
        a == null ||
        b == null ||
        c == null ||
        d == null ||
        a < -90 ||
        a > 90 ||
        c < -90 ||
        c > 90 ||
        b < -180 ||
        b > 180 ||
        d < -180 ||
        d > 180) {
      notify(context, context.strings.resolve(LanKeys.invalidFare));
      return;
    }
    setState(() {
      staged.add(
        PriceRecord(
          'staged-${DateTime.now().microsecondsSinceEpoch}',
          route.text.trim(),
          vehicleCode!.toUpperCase() == 'SUV'
              ? (mini: 0, suv: price)
              : (mini: price, suv: 0),
          vehicleCode: vehicleCode!,
          startLatitude: a,
          startLongitude: b,
          endLatitude: c,
          endLongitude: d,
        ),
      );
    });
    _clear();
  }

  Future<void> _edit(int index) async {
    final okay = await askConfirm(
      context: context,
      msg: RMsg(msg: context.strings.resolve(LanKeys.confirmEditPrice)),
      cancelText: context.strings.cancel,
      confirmText: context.strings.edit,
    );
    if (!okay || !mounted) return;
    final item = staged.removeAt(index);
    setState(() {
      route.text = item.route;
      vehicleCode = item.vehicleCode;
      fare.text = '${item.fare.mini > 0 ? item.fare.mini : item.fare.suv}';
      startLat.text = '${item.startLatitude}';
      startLng.text = '${item.startLongitude}';
      endLat.text = '${item.endLatitude}';
      endLng.text = '${item.endLongitude}';
    });
  }

  Future<void> _delete(int index) async {
    final okay = await askConfirm(
      context: context,
      msg: RMsg(msg: context.strings.resolve(LanKeys.confirmDeletePrice)),
      cancelText: context.strings.cancel,
      confirmText: context.strings.resolve(LanKeys.delete),
    );
    if (okay && mounted) setState(() => staged.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context
        .watch<AdminBloc>()
        .state
        .vehicles
        .where((v) => v.active)
        .toList();
    if (vehicleCode != null && vehicles.every((v) => v.code != vehicleCode)) {
      vehicleCode = null;
    }
    return PageBody(
      context.strings.addFixedPrice,
      context.strings.pricingIntro,
      context.strings.pricingSection,
      Art.pricesHeading,
      children: [
        Panel(
          title: context.strings.resolve(LanKeys.fixedPrices),
          children: [
            Field(context.strings.route, route),
            DropdownButtonFormField<String>(
              initialValue: vehicleCode,
              decoration: InputDecoration(labelText: context.strings.vehicle),
              items: [
                for (final v in vehicles)
                  DropdownMenuItem(
                    value: v.code,
                    child: Text(v.displayName.isEmpty ? v.name : v.displayName),
                  ),
              ],
              onChanged: (value) => setState(() => vehicleCode = value),
            ),
            Field(context.strings.resolve(LanKeys.fare), fare, numeric: true),
            Field(
              context.strings.resolve(LanKeys.startLocationLatitude),
              startLat,
              numeric: true,
            ),
            Field(
              context.strings.resolve(LanKeys.startLocationLongitude),
              startLng,
              numeric: true,
            ),
            Field(
              context.strings.resolve(LanKeys.endLocationLatitude),
              endLat,
              numeric: true,
            ),
            Field(
              context.strings.resolve(LanKeys.endLocationLongitude),
              endLng,
              numeric: true,
            ),
            Wrap(
              spacing: 8,
              children: [
                ActionButton(
                  context.strings.resolve(LanKeys.add),
                  _add,
                  primary: true,
                ),
                ActionButton(context.strings.resolve(LanKeys.clear), _clear),
              ],
            ),
          ],
        ),
        Panel(
          title: context.strings.resolve(LanKeys.fixedPrices),
          children: [
            if (staged.isEmpty) const EmptyResults(),
            if (staged.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(context.strings.route)),
                    DataColumn(label: Text(context.strings.vehicle)),
                    DataColumn(
                      label: Text(context.strings.resolve(LanKeys.fare)),
                    ),
                    DataColumn(
                      label: Text(
                        context.strings.resolve(LanKeys.startLocationLatitude),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        context.strings.resolve(LanKeys.startLocationLongitude),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        context.strings.resolve(LanKeys.endLocationLatitude),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        context.strings.resolve(LanKeys.endLocationLongitude),
                      ),
                    ),
                    const DataColumn(label: Text('')),
                    const DataColumn(label: Text('')),
                  ],
                  rows: [
                    for (final (index, item) in staged.indexed)
                      DataRow(
                        cells: [
                          DataCell(Text(item.route)),
                          DataCell(Text(item.vehicleCode)),
                          DataCell(
                            Text(
                              money(
                                item.fare.mini > 0
                                    ? item.fare.mini
                                    : item.fare.suv,
                              ),
                            ),
                          ),
                          DataCell(Text('${item.startLatitude}')),
                          DataCell(Text('${item.startLongitude}')),
                          DataCell(Text('${item.endLatitude}')),
                          DataCell(Text('${item.endLongitude}')),
                          DataCell(
                            IconButton(
                              tooltip: context.strings.edit,
                              onPressed: () => _edit(index),
                              icon: Art.edit.icon,
                            ),
                          ),
                          DataCell(
                            IconButton(
                              tooltip: context.strings.resolve(LanKeys.delete),
                              onPressed: () => _delete(index),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: ActionButton(
                context.strings.resolve(LanKeys.saveConfiguration),
                staged.isEmpty
                    ? null
                    : () {
                        context.read<PricingBloc>().add(
                          PriceRecordsSaved(List.unmodifiable(staged)),
                        );
                        context.go('/prices');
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
}

class EditPrice extends StatefulWidget {
  const EditPrice(this.index, {super.key});
  final int index;
  @override
  State<EditPrice> createState() => _EditPriceState();
}

class _EditPriceState extends State<EditPrice> {
  final form = GlobalKey<FormState>();
  late final Fare fare = context.read<PricingBloc>().state.fares[widget.index];
  late final mini = TextEditingController(text: '${fare.mini}'),
      suv = TextEditingController(text: '${fare.suv}');
  @override
  void dispose() {
    mini.dispose();
    suv.dispose();
    super.dispose();
  }

  String? validate(String? value) =>
      RegExp(r'^[1-9]\d{0,6}$').hasMatch(value!) ? null : LanKeys.invalidFare;
  void save() {
    if (form.currentState!.validate()) {
      context.read<PricingBloc>().add(
        SavePrices(widget.index, int.parse(mini.text), int.parse(suv.text)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<PricingBloc, PricingState>(
    listener: (context, s) {
      if (s.eventStatus == EventStatus.done) {
        context.go('/prices');
        notify(context, AppStrings.instance.pricesSaved);
      }
      if (s.eventStatus == EventStatus.error) {
        notify(context, AppStrings.instance.pricesFailed);
      }
    },
    builder: (context, state) => PageBody(
      context.strings.editFixedFare,
      context.strings.pricingIntro,
      context.strings.pricingSection,
      Art.pricesHeading,
      children: [
        Split(
          Form(
            key: form,
            child: Panel(
              title: context.strings.vehicleFares,
              subtitle: context.strings.faresInRupees,
              gap: 17,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Status(
                    _trip(widget.index),
                    uppercase: true,
                    tone: Tone.blue,
                  ),
                ),
                Label(
                  context.strings.resolve(destinations[widget.index]),
                  size: 23,
                  weight: bold,
                  color: navy,
                ),
                Tiles(
                  minimum: 190,
                  children: [
                    Field(
                      context.strings.miniFare,
                      mini,
                      numeric: true,
                      prefix: '₹  ',
                      validator: validate,
                    ),
                    Field(
                      context.strings.suvFare,
                      suv,
                      numeric: true,
                      prefix: '₹  ',
                      validator: validate,
                      onSubmit: save,
                    ),
                  ],
                ),
                rule,
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionButton(
                      context.strings.cancel,
                      () => context.go('/prices'),
                    ),
                    ActionButton(
                      context.strings.savePrices,
                      state.eventStatus == EventStatus.processing ? null : save,
                      primary: true,
                      icon: Art.approve,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Panel(
            title: context.strings.whatChanges,
            subtitle: context.strings.futurePrices,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Status(LanKeys.upfront, tone: Tone.positive),
              ),
            ],
          ),
          asideWidth: 290,
        ),
      ],
    ),
  );
}
