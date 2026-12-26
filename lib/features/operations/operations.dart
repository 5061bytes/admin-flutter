import 'package:karrgo_admin_f/core/ui/filters.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/features/operations/service_map.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';

class Overview extends StatelessWidget {
  const Overview({super.key});
  @override
  Widget build(BuildContext context) {
    final online = context.select((DriversBloc b) => b.state.online);
    final map = Panel(
      title: context.strings.liveServiceMap,
      subtitle: context.strings.mapCaption,
      children: [ServiceMap(context.mobile ? Art.mobileMap : Art.serviceMap)],
    );
    return PageBody(
      context.strings.overview,
      context.strings.overviewIntro,
      context.strings.operationsSection,
      Art.homeHeading,
      date: context.strings.snapshotDate,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            spacing: 8,
            children: [
              IconButton(
                tooltip: context.strings.settings,
                onPressed: () => context.go('/settings'),
                icon: const Icon(Icons.settings_outlined),
              ),
              IconButton(
                tooltip: context.strings.signOut,
                onPressed: () =>
                    context.read<SessionBloc>().add(const SignOut()),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
        ),
        Metrics([
          (
            context.strings.ridesToday,
            '128',
            context.strings.totalBookings,
            Art.ridesToday,
          ),
          (
            context.strings.liveRides,
            '12',
            context.strings.currentlyActive,
            Art.liveRides,
          ),
          (
            context.strings.driversOnline,
            '$online',
            context.strings.onDutyNow,
            Art.online,
          ),
          (
            context.strings.grossFares,
            '₹8,640',
            context.strings.completedRidesToday,
            Art.gross,
          ),
        ]),
        if (context.mobile)
          map
        else
          Split(
            map,
            Panel(
              title: context.strings.dispatchSnapshot,
              subtitle: context.strings.activeRideCounts,
              gap: 11,
              children: [
                for (final (title, count) in [
                  (LanKeys.inProgress, '7'),
                  (LanKeys.toPickup, '3'),
                  (LanKeys.awaitingDriver, '2'),
                ]) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Status(title),
                      Label(count, size: 19, weight: bold),
                    ],
                  ),
                  rule,
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionButton(
                    context.strings.openLiveRides,
                    () => context.go('/rides'),
                    icon: Art.arrow,
                  ),
                ),
              ],
            ),
            asideWidth: 292,
          ),
        _RideQueue(
          context.mobile ? [rides[2], rides[0]] : rides.take(3).toList(),
        ),
      ],
    );
  }
}

class LiveRides extends StatelessWidget {
  const LiveRides({super.key});
  @override
  Widget build(BuildContext context) {
    final filters = context.watch<Filters>(), state = filters.state;
    final assignments = context.watch<AdminBloc>().state.assignments;
    const statuses = LanKeys.allRideStatuses, vehicles = LanKeys.allVehicles;
    final filtered = rides
        .map((r) {
          final number = assignments[r.id];
          if (number == null) return r;
          final matches = context.read<DriversBloc>().state.items.where(
            (d) => d.number == number,
          );
          return (
            id: r.id,
            route: r.route,
            driver: matches.isEmpty ? r.driver : matches.first.name,
            vehicle: r.vehicle,
            status: LanKeys.toPickup,
            fare: r.fare,
            time: r.time,
          );
        })
        .where(
          (r) =>
              state.matches(statuses, r.status) &&
              state.matches(vehicles, r.vehicle) &&
              state.contains(
                '${r.id} ${context.strings.resolve(r.route)} ${r.driver}',
              ),
        )
        .toList();
    return PageBody(
      context.strings.liveRides,
      context.strings.liveRidesIntro,
      context.strings.dispatchSection,
      Art.ridesHeading,
      children: [
        FilterBar(
          SearchBox(
            context.strings.searchRide,
            filters.search,
            initial: state.text,
          ),
          [
            SelectBox(
              [
                statuses,
                LanKeys.inProgress,
                LanKeys.toPickup,
                LanKeys.awaitingDriver,
              ],
              state.value(statuses),
              (v) => filters.select(statuses, v),
            ),
            SelectBox(
              [vehicles, LanKeys.mini, LanKeys.suv],
              state.value(vehicles),
              (v) => filters.select(vehicles, v),
            ),
          ],
        ),
        Panel(
          title: context.strings.serviceAreaActivity,
          subtitle: context.strings.illustrativeMap,
          children: [ServiceMap(context.mobile ? Art.mobileMap : Art.areaMap)],
        ),
        _RideQueue(filtered, live: true),
      ],
    );
  }
}

class _RideQueue extends StatelessWidget {
  const _RideQueue(this.items, {this.live = false});
  final List<Ride> items;
  final bool live;
  String driverName(Ride r) => r.driver == LanKeys.unassigned
      ? AppStrings.instance.unassigned
      : r.driver;
  @override
  Widget build(BuildContext context) {
    final assignments = context.watch<AdminBloc>().state.assignments;
    final shown = items.map((r) {
      final number = assignments[r.id];
      if (number == null) return r;
      final matches = context.read<DriversBloc>().state.items.where(
        (d) => d.number == number,
      );
      return (
        id: r.id,
        route: r.route,
        driver: matches.isEmpty ? r.driver : matches.first.name,
        vehicle: r.vehicle,
        status: LanKeys.toPickup,
        fare: r.fare,
        time: r.time,
      );
    }).toList();
    return Panel(
      title: live
          ? context.strings.rideActivity
          : context.strings.activeRideQueue,
      gap: context.mobile ? 10 : 9,
      subtitle: live
          ? context.strings.rideCount(shown.length)
          : context.mobile
          ? context.strings.latestBookings
          : context.strings.latestServiceAreaBookings,
      children: [
        if (context.cards) ...[
          if (shown.isEmpty) const EmptyResults(),
          for (final r in shown) ...[
            rule,
            Tap(
              onTap: () => r.status == LanKeys.awaitingDriver
                  ? context.go('/rides/${r.id}/assign')
                  : live
                  ? showDialog<void>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        title: Label(r.id, weight: bold, size: 20),
                        content: Text(
                          '${dialog.strings.resolve(r.route)}\n${driverName(r)} · ${dialog.strings.resolve(r.vehicle)}\n${dialog.strings.resolve(r.status)} · ${money(r.fare)}\n${dialog.strings.timestamp(r.time)}',
                        ),
                      ),
                    )
                  : context.go('/rides'),
              child: Row(
                spacing: 6,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Label(r.id, color: green, weight: bold, size: 11),
                        Label(context.strings.resolve(r.route), weight: semi),
                        if (live)
                          Caption(
                            '${driverName(r)} · ${context.strings.resolve(r.vehicle)} · ${context.strings.timestamp(r.time)}',
                            size: 11,
                          ),
                      ],
                    ),
                  ),
                  Flexible(
                    flex: 0,
                    child: Column(
                      spacing: 5,
                      children: [
                        Status(r.status),
                        if (live) Label(money(r.fare), weight: bold),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ] else
          GridTable(
            {
              context.strings.rideId: 102,
              context.strings.route: 300,
              context.strings.driver: 150,
              context.strings.vehicle: 102,
              context.strings.rideStatus: 165,
              context.strings.fare: live ? 100 : 154,
              if (live) context.strings.updated: 170,
            },
            [
              for (final r in shown)
                [
                  r.status == LanKeys.awaitingDriver
                      ? ActionButton(
                          context.strings.assignDriver,
                          () => context.go('/rides/${r.id}/assign'),
                        )
                      : Label(r.id, weight: semi),
                  Caption(context.strings.resolve(r.route), size: 13),
                  Caption(driverName(r), size: 13),
                  Caption(context.strings.resolve(r.vehicle), size: 13),
                  Status(r.status),
                  Label(money(r.fare), weight: bold),
                  if (live)
                    Caption(context.strings.timestamp(r.time), size: 13),
                ],
            ],
          ),
      ],
    );
  }
}
