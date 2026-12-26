import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';

class AdminControl {
  const AdminControl({
    required this.id,
    required this.ctrlText,
    required this.ctrlValue,
    required this.ctrlType,
    required this.description,
  });
  final String id, ctrlText, ctrlValue, ctrlType, description;
}

sealed class ControlMasterEvent extends RBlocEvent {
  const ControlMasterEvent();
}

final class ControlSaved extends ControlMasterEvent {
  const ControlSaved(this.control);
  final AdminControl control;
}

final class ControlMasterState extends RBlocState<ControlMasterEvent> {
  const ControlMasterState({
    this.items = defaults,
    super.lastEvent,
    super.eventStatus,
  });
  static const defaults = <AdminControl>[
    AdminControl(
      id: 'ringingTime',
      ctrlText: 'Ride request ringing time',
      ctrlValue: '15',
      ctrlType: 'number',
      description: 'Seconds a driver request rings.',
    ),
    AdminControl(
      id: 'commissionDays',
      ctrlText: 'Initial commission period',
      ctrlValue: '30',
      ctrlType: 'number',
      description: 'Days from driver registration.',
    ),
    AdminControl(
      id: 'initialDeduction',
      ctrlText: 'Initial deduction',
      ctrlValue: '10',
      ctrlType: 'currency',
      description: 'Amount per completed ride.',
    ),
    AdminControl(
      id: 'regularDeduction',
      ctrlText: 'After initial period deduction',
      ctrlValue: '15',
      ctrlType: 'percentage',
      description: 'Percentage of applicable ride fare.',
    ),
    AdminControl(
      id: 'baseFare',
      ctrlText: 'Base fare',
      ctrlValue: '0',
      ctrlType: 'currency',
      description: 'Fare for the configured base distance.',
    ),
    AdminControl(
      id: 'farePerKm',
      ctrlText: 'Fare per kilometre',
      ctrlValue: '0',
      ctrlType: 'currency',
      description: 'Distance charge for each extra kilometre.',
    ),
    AdminControl(
      id: 'waitingCharge',
      ctrlText: 'Waiting charge',
      ctrlValue: '0',
      ctrlType: 'currency',
      description: 'Charge for the configured waiting interval.',
    ),
    AdminControl(
      id: 'minimumFare',
      ctrlText: 'Minimum ride fare',
      ctrlValue: '0',
      ctrlType: 'currency',
      description: 'Minimum fare applied to a completed ride.',
    ),
    AdminControl(
      id: 'freeWaiting',
      ctrlText: 'Free waiting duration',
      ctrlValue: '0',
      ctrlType: 'number',
      description: 'Waiting time before charges begin, in minutes.',
    ),
    AdminControl(
      id: 'additionalCharges',
      ctrlText: 'Additional charges',
      ctrlValue: '0',
      ctrlType: 'currency',
      description: 'Additional per-ride charge amount.',
    ),
  ];
  final List<AdminControl> items;
}

class ControlMasterBloc extends RBloc<ControlMasterEvent, ControlMasterState> {
  ControlMasterBloc() : super(const ControlMasterState()) {
    on<ControlSaved>((event, emit) {
      final item = event.control;
      if (!isValidAdminControl(item)) {
        emit(
          ControlMasterState(
            items: state.items,
            lastEvent: event,
            eventStatus: EventStatus.error,
          ),
        );
        return;
      }
      emit(
        ControlMasterState(
          items: List.unmodifiable([
            for (final current in state.items)
              if (current.id != item.id) current,
            item,
          ]),
          lastEvent: event,
          eventStatus: EventStatus.done,
        ),
      );
    });
  }
}

bool isValidAdminControl(AdminControl item) {
  const types = {'text', 'number', 'currency', 'percentage', 'boolean'};
  if (item.ctrlText.trim().isEmpty ||
      item.ctrlValue.trim().isEmpty ||
      item.description.trim().isEmpty ||
      !types.contains(item.ctrlType)) {
    return false;
  }
  if (item.ctrlType == 'number' ||
      item.ctrlType == 'currency' ||
      item.ctrlType == 'percentage') {
    final value = double.tryParse(item.ctrlValue);
    if (value == null || !value.isFinite || value < 0) return false;
    if (item.ctrlType == 'percentage' && value > 100) return false;
  }
  if (item.ctrlType == 'boolean' &&
      !{'true', 'false'}.contains(item.ctrlValue.toLowerCase())) {
    return false;
  }
  return true;
}
