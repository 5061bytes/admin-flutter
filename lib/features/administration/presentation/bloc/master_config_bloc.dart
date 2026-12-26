import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_config.dart';

sealed class MasterConfigEvent extends RBlocEvent {
  const MasterConfigEvent();
}

class SupportConfigurationSaved extends MasterConfigEvent {
  const SupportConfigurationSaved(this.configuration);
  final SupportConfiguration configuration;
}

class RideRequestConfigurationSaved extends MasterConfigEvent {
  const RideRequestConfigurationSaved(this.timeoutSeconds, this.active);
  final int timeoutSeconds;
  final bool active;
}

class ServiceAreaAdded extends MasterConfigEvent {
  const ServiceAreaAdded(this.area);
  final ServiceAreaConfiguration area;
}

class ServiceAreaStatusChanged extends MasterConfigEvent {
  const ServiceAreaStatusChanged(this.id, this.active);
  final String id;
  final bool active;
}

class MasterConfigState extends RBlocState<MasterConfigEvent> {
  const MasterConfigState({
    this.support = const SupportConfiguration(),
    this.rideRequest = const RideRequestConfiguration(),
    this.serviceAreas = const [],
    this.error,
    super.lastEvent,
    super.eventStatus = EventStatus.none,
  });

  final SupportConfiguration support;
  final RideRequestConfiguration rideRequest;
  final List<ServiceAreaConfiguration> serviceAreas;
  final String? error;
}

class MasterConfigBloc extends RBloc<MasterConfigEvent, MasterConfigState> {
  MasterConfigBloc() : super(const MasterConfigState()) {
    on<SupportConfigurationSaved>((event, emit) {
      final support = event.configuration;
      if (support.displayName.trim().isEmpty ||
          !_validEmail(support.email) ||
          !_validPhone(support.customerPhone) ||
          !_validPhone(support.driverPhone) ||
          (support.whatsApp.isNotEmpty && !_validPhone(support.whatsApp)) ||
          support.workingHours.trim().isEmpty) {
        emit(_updated(error: 'invalidSupport', event: event));
        return;
      }
      emit(_updated(support: support, event: event, status: EventStatus.done));
    });
    on<RideRequestConfigurationSaved>((event, emit) {
      if (event.timeoutSeconds < 5 || event.timeoutSeconds > 120) {
        emit(_updated(error: 'invalidTimeout', event: event));
        return;
      }
      emit(
        _updated(
          rideRequest: RideRequestConfiguration(
            timeoutSeconds: event.timeoutSeconds,
            active: event.active,
            updatedAt: DateTime.now(),
          ),
          event: event,
          status: EventStatus.done,
        ),
      );
    });
    on<ServiceAreaAdded>((event, emit) {
      final area = event.area;
      final duplicate = state.serviceAreas.any(
        (existing) => existing.code.toLowerCase() == area.code.toLowerCase(),
      );
      final validBoundary = switch (area.boundaryType) {
        ServiceBoundaryType.circle =>
          area.center != null &&
              _validPoint(area.center!) &&
              area.radiusKm != null &&
              area.radiusKm! > 0,
        ServiceBoundaryType.polygon => _validPolygon(area.polygon),
      };
      if (area.name.trim().isEmpty ||
          area.code.trim().isEmpty ||
          area.state.trim().isEmpty ||
          area.country.trim().isEmpty ||
          duplicate ||
          !validBoundary) {
        emit(_updated(error: 'invalidServiceArea', event: event));
        return;
      }
      emit(
        _updated(
          serviceAreas: [...state.serviceAreas, area],
          event: event,
          status: EventStatus.done,
        ),
      );
    });
    on<ServiceAreaStatusChanged>((event, emit) {
      emit(
        _updated(
          serviceAreas: [
            for (final area in state.serviceAreas)
              area.id == event.id
                  ? ServiceAreaConfiguration(
                      id: area.id,
                      name: area.name,
                      code: area.code,
                      state: area.state,
                      country: area.country,
                      boundaryType: area.boundaryType,
                      center: area.center,
                      radiusKm: area.radiusKm,
                      polygon: area.polygon,
                      vehicleCodes: area.vehicleCodes,
                      active: event.active,
                    )
                  : area,
          ],
          event: event,
          status: EventStatus.done,
        ),
      );
    });
  }

  MasterConfigState _updated({
    SupportConfiguration? support,
    RideRequestConfiguration? rideRequest,
    List<ServiceAreaConfiguration>? serviceAreas,
    String? error,
    MasterConfigEvent? event,
    EventStatus status = EventStatus.none,
  }) => MasterConfigState(
    support: support ?? state.support,
    rideRequest: rideRequest ?? state.rideRequest,
    serviceAreas: List.unmodifiable(serviceAreas ?? state.serviceAreas),
    error: error,
    lastEvent: event,
    eventStatus: status,
  );

  static bool _validEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());

  static bool _validPhone(String value) =>
      RegExp(r'^\+?[0-9 ()-]{7,20}$').hasMatch(value.trim());

  static bool _validPoint(GeoPoint point) =>
      point.latitude >= -90 &&
      point.latitude <= 90 &&
      point.longitude >= -180 &&
      point.longitude <= 180;

  static bool _validPolygon(List<GeoPoint> points) {
    if (points.length < 3 || points.any((point) => !_validPoint(point))) {
      return false;
    }
    double area = 0;
    for (var i = 0; i < points.length; i++) {
      final current = points[i];
      final next = points[(i + 1) % points.length];
      area +=
          current.longitude * next.latitude - next.longitude * current.latitude;
    }
    return area.abs() > 0.0000001;
  }
}
