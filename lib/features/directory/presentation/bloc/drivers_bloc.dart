import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_event.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_state.dart';

class DriversBloc extends RBloc<DriversEvent, DriversState> {
  DriversBloc() : super(const DriversState()) {
    on<DriverAccessChanged>(_change);
    on<DriverAdded>((event, emit) {
      if (state.items.any(
        (d) => d.number.toLowerCase() == event.driver.number.toLowerCase(),
      )) {
        return;
      }
      emit(
        DriversState(
          items: List.unmodifiable([...state.items, event.driver]),
          documents: Map.unmodifiable({
            ...state.documents,
            event.driver.number: Map.unmodifiable(event.documents),
          }),
          details: Map.unmodifiable({
            ...state.details,
            event.driver.number: event.details,
          }),
          eventStatus: EventStatus.done,
          lastEvent: event,
        ),
      );
    });
  }
  void _change(DriverAccessChanged event, Emitter<DriversState> emit) {
    if (event.approval == 'blocked' &&
        (event.reason == null || event.reason!.trim().isEmpty)) {
      return;
    }
    final items = state.items
        .map((driver) {
          if (driver.number != event.number) return driver;
          return (
            name: driver.name,
            number: driver.number,
            type: driver.type,
            approval: event.approval,
            onDuty: false,
          );
        })
        .toList(growable: false);
    emit(
      DriversState(
        items: items,
        documents: state.documents,
        details: state.details,
        eventStatus: EventStatus.done,
        lastEvent: event,
      ),
    );
  }
}
