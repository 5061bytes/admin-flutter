import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/operations/service_map.dart';

class AssignDriverScreen extends StatefulWidget {
  const AssignDriverScreen(this.ride, {super.key});
  final Ride ride;
  @override
  State<AssignDriverScreen> createState() => _AssignDriverScreenState();
}

class _AssignDriverScreenState extends State<AssignDriverScreen> {
  String? selected;
  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminBloc>();
    final ride = widget.ride;
    final available = context
        .watch<DriversBloc>()
        .state
        .items
        .where((driver) => admin.canAssign(ride, driver))
        .toList();
    final assigned = admin.state.assignments.containsKey(ride.id);
    return PageBody(
      context.strings.assignDriver,
      ride.id,
      context.strings.liveRides,
      Art.ridesHeading,
      children: [
        Split(
          Panel(
            title: context.strings.rideDetails,
            children: [
              Detail(context.strings.rideId, ride.id),
              Detail(context.strings.passengerName, 'R. Karthik'),
              Detail(
                context.strings.pickupLocation,
                context.strings.resolve(LanKeys.pickupLocation),
              ),
              Detail(
                context.strings.dropLocation,
                context.strings.resolve(ride.route),
              ),
              Detail(context.strings.distance, '8.4 km'),
              Detail(context.strings.fare, money(ride.fare)),
              Detail(
                context.strings.preferredVehicle,
                context.strings.resolve(ride.vehicle),
              ),
              const ServiceMap(Art.areaMap),
            ],
          ),
          Panel(
            title: context.strings.availableDrivers,
            children: [
              if (available.isEmpty)
                Label(
                  assigned
                      ? context.strings.rideAssigned
                      : context.strings.noAvailableDrivers,
                ),
              Material(
                color: white,
                child: RadioGroup<String>(
                  groupValue: selected,
                  onChanged: (v) => setState(() => selected = v),
                  child: Column(
                    children: [
                      for (final driver in available)
                        RadioListTile<String>(
                          title: Text(driver.name),
                          subtitle: Text(driver.number),
                          value: driver.number,
                        ),
                    ],
                  ),
                ),
              ),
              ActionButton(
                context.strings.assignDriver,
                selected == null || assigned
                    ? null
                    : () {
                        admin.add(RideAssigned(ride.id, selected!));
                        notify(context, context.strings.notificationPending);
                        context.go('/rides');
                      },
                primary: true,
              ),
            ],
          ),
          minWidth: 780,
        ),
      ],
    );
  }
}
