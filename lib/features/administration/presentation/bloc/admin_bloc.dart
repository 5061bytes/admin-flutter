import 'dart:typed_data';

import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';

class VehicleType {
  const VehicleType(
    this.id,
    this.name, {
    this.code = '',
    this.displayName = '',
    this.passengerCapacity = 4,
    this.additionalFarePaise = 0,
    this.displayOrder = 0,
    this.image,
    this.active = true,
  });
  final String id, name;
  final String code, displayName;
  final int passengerCapacity, additionalFarePaise, displayOrder;
  final Uint8List? image;
  final bool active;
  VehicleType withActive(bool value) => VehicleType(
    id,
    name,
    code: code,
    displayName: displayName,
    passengerCapacity: passengerCapacity,
    additionalFarePaise: additionalFarePaise,
    displayOrder: displayOrder,
    image: image,
    active: value,
  );
}

sealed class AdminEvent extends RBlocEvent {
  const AdminEvent();
}

class VehicleAdded extends AdminEvent {
  const VehicleAdded(
    this.name,
    this.image, {
    this.code = '',
    this.displayName = '',
    this.passengerCapacity = 4,
    this.additionalFarePaise = 0,
    this.displayOrder = 0,
  });
  final String name;
  final Uint8List? image;
  final String code, displayName;
  final int passengerCapacity, additionalFarePaise, displayOrder;
}

class VehicleStatusChanged extends AdminEvent {
  const VehicleStatusChanged(this.id, this.active);
  final String id;
  final bool active;
}

class RideAssigned extends AdminEvent {
  const RideAssigned(this.rideId, this.driverNumber);
  final String rideId, driverNumber;
}

class LegalContentSaved extends AdminEvent {
  const LegalContentSaved(this.terms, this.html, {this.publish = false});
  final bool terms;
  final String html;
  final bool publish;
}

class AdminState extends RBlocState<AdminEvent> {
  const AdminState({
    this.vehicles = const [
      VehicleType(
        'mini',
        'Mini',
        code: 'MINI',
        displayName: 'Mini',
        displayOrder: 1,
      ),
      VehicleType(
        'suv',
        'SUV',
        code: 'SUV',
        displayName: 'SUV',
        displayOrder: 2,
      ),
    ],
    this.assignments = const {},
    this.termsHtml =
        '<h1>Terms and conditions</h1><p>Content awaiting publication.</p>',
    this.privacyHtml =
        '<h1>Privacy policy</h1><p>Content awaiting publication.</p>',
    this.termsPublishedHtml =
        '<h1>Terms and conditions</h1><p>Content awaiting publication.</p>',
    this.privacyPublishedHtml =
        '<h1>Privacy policy</h1><p>Content awaiting publication.</p>',
    this.termsVersion = 0,
    this.privacyVersion = 0,
    this.termsUpdatedAt,
    this.privacyUpdatedAt,
    this.termsPublished = false,
    this.privacyPublished = false,
    this.error,
    super.lastEvent,
  });
  final List<VehicleType> vehicles;
  final Map<String, String> assignments;
  final String termsHtml, privacyHtml;
  final String termsPublishedHtml, privacyPublishedHtml;
  final int termsVersion, privacyVersion;
  final DateTime? termsUpdatedAt, privacyUpdatedAt;
  final bool termsPublished, privacyPublished;
  final String? error;
  VehicleType? vehicle(String id) {
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }
}

class AdminBloc extends RBloc<AdminEvent, AdminState> {
  AdminBloc(this.drivers) : super(const AdminState()) {
    on<VehicleAdded>((e, emit) {
      final name = e.name.trim();
      final code = e.code.trim();
      if (name.isEmpty ||
          code.isEmpty ||
          e.displayName.trim().isEmpty ||
          e.passengerCapacity < 1 ||
          e.additionalFarePaise < 0 ||
          e.displayOrder < 0 ||
          state.vehicles.any(
            (v) =>
                v.name.toLowerCase() == name.toLowerCase() ||
                v.code.toLowerCase() == code.toLowerCase(),
          )) {
        emit(_next(error: LanKeys.vehicleInUse, event: e));
        return;
      }
      emit(
        _next(
          vehicles: [
            ...state.vehicles,
            VehicleType(
              'vehicle-${DateTime.now().microsecondsSinceEpoch}',
              name,
              code: code,
              displayName: e.displayName.trim(),
              passengerCapacity: e.passengerCapacity,
              additionalFarePaise: e.additionalFarePaise,
              displayOrder: e.displayOrder,
              image: e.image,
            ),
          ],
          event: e,
        ),
      );
    });
    on<VehicleStatusChanged>(
      (e, emit) => emit(
        _next(
          vehicles: [
            for (final v in state.vehicles)
              v.id == e.id ? v.withActive(e.active) : v,
          ],
          event: e,
        ),
      ),
    );
    on<RideAssigned>((e, emit) {
      final ride = rides.where((r) => r.id == e.rideId).firstOrNull;
      final driver = drivers.state.items
          .where((d) => d.number == e.driverNumber)
          .firstOrNull;
      if (ride == null || driver == null || !canAssign(ride, driver)) return;
      emit(
        _next(
          assignments: {...state.assignments, e.rideId: e.driverNumber},
          event: e,
        ),
      );
    });
    on<LegalContentSaved>((e, emit) {
      final html = sanitizeLegalHtml(e.html);
      emit(
        _next(
          terms: e.terms ? html : state.termsHtml,
          privacy: e.terms ? state.privacyHtml : html,
          termsPublishedHtml: e.terms && e.publish
              ? html
              : state.termsPublishedHtml,
          privacyPublishedHtml: !e.terms && e.publish
              ? html
              : state.privacyPublishedHtml,
          termsVersion: e.terms && e.publish
              ? state.termsVersion + 1
              : state.termsVersion,
          privacyVersion: !e.terms && e.publish
              ? state.privacyVersion + 1
              : state.privacyVersion,
          termsPublished: e.terms
              ? (e.publish || state.termsPublished)
              : state.termsPublished,
          privacyPublished: !e.terms
              ? (e.publish || state.privacyPublished)
              : state.privacyPublished,
          termsUpdatedAt: e.terms ? DateTime.now() : state.termsUpdatedAt,
          privacyUpdatedAt: !e.terms ? DateTime.now() : state.privacyUpdatedAt,
          event: e,
        ),
      );
    });
  }
  final DriversBloc drivers;
  AdminState _next({
    List<VehicleType>? vehicles,
    Map<String, String>? assignments,
    String? terms,
    String? privacy,
    String? termsPublishedHtml,
    String? privacyPublishedHtml,
    int? termsVersion,
    int? privacyVersion,
    DateTime? termsUpdatedAt,
    DateTime? privacyUpdatedAt,
    bool? termsPublished,
    bool? privacyPublished,
    String? error,
    AdminEvent? event,
  }) => AdminState(
    vehicles: List.unmodifiable(vehicles ?? state.vehicles),
    assignments: Map.unmodifiable(assignments ?? state.assignments),
    termsHtml: terms ?? state.termsHtml,
    privacyHtml: privacy ?? state.privacyHtml,
    termsPublishedHtml: termsPublishedHtml ?? state.termsPublishedHtml,
    privacyPublishedHtml: privacyPublishedHtml ?? state.privacyPublishedHtml,
    termsVersion: termsVersion ?? state.termsVersion,
    privacyVersion: privacyVersion ?? state.privacyVersion,
    termsUpdatedAt: termsUpdatedAt ?? state.termsUpdatedAt,
    privacyUpdatedAt: privacyUpdatedAt ?? state.privacyUpdatedAt,
    termsPublished: termsPublished ?? state.termsPublished,
    privacyPublished: privacyPublished ?? state.privacyPublished,
    error: error,
    lastEvent: event,
  );

  bool canAssign(Ride ride, Driver driver) =>
      ride.status == LanKeys.awaitingDriver &&
      driver.approval == LanKeys.approved &&
      driver.onDuty &&
      driver.type == ride.vehicle &&
      !rides.any(
        (r) => r.driver == driver.name && r.status != LanKeys.awaitingDriver,
      ) &&
      !state.assignments.values.contains(driver.number) &&
      !state.assignments.containsKey(ride.id);
}

String sanitizeLegalHtml(String html) {
  final withoutExecutable = html
      .replaceAll(
        RegExp(
          r'<(script|style)\b[^>]*>[\s\S]*?</\1\s*>',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(
        RegExp(
          r"""\son\w+\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)""",
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(
        RegExp(
          r"""(href|src)\s*=\s*(["'])\s*javascript:[\s\S]*?\2""",
          caseSensitive: false,
        ),
        '',
      );
  final tags = RegExp(r'</?([a-zA-Z0-9]+)[^>]*>').allMatches(withoutExecutable);
  var safe = withoutExecutable;
  for (final match in tags.toList().reversed) {
    final tag = match.group(1)!.toLowerCase();
    if (!{
      'h1',
      'h2',
      'h3',
      'h4',
      'h5',
      'h6',
      'p',
      'ul',
      'ol',
      'li',
      'strong',
      'b',
      'em',
      'i',
      'u',
      'br',
    }.contains(tag)) {
      safe = safe.replaceRange(match.start, match.end, '');
    } else {
      final closing = match.group(0)!.startsWith('</');
      safe = safe.replaceRange(
        match.start,
        match.end,
        closing ? '</$tag>' : '<$tag>',
      );
    }
  }
  return safe.trim();
}
