import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/content/domain/communication_item.dart';

sealed class CommunicationEvent extends RBlocEvent {
  const CommunicationEvent();
}

final class CommunicationSaved extends CommunicationEvent {
  const CommunicationSaved(this.item);
  final CommunicationItem item;
}

final class CommunicationStatusChanged extends CommunicationEvent {
  const CommunicationStatusChanged(this.id, this.status);
  final String id;
  final CommunicationStatus status;
}

final class CommunicationState extends RBlocState<CommunicationEvent> {
  const CommunicationState({
    this.items = const [],
    this.error,
    super.lastEvent,
    super.eventStatus,
  });
  final List<CommunicationItem> items;
  final String? error;
}

class CommunicationBloc extends RBloc<CommunicationEvent, CommunicationState> {
  CommunicationBloc() : super(const CommunicationState()) {
    on<CommunicationSaved>((event, emit) {
      if (!isValidCommunication(event.item)) {
        emit(
          CommunicationState(
            items: state.items,
            error: 'invalidCommunication',
            lastEvent: event,
            eventStatus: EventStatus.error,
          ),
        );
        return;
      }
      final items = [
        ...state.items.where((item) => item.id != event.item.id),
        event.item,
      ];
      emit(
        CommunicationState(
          items: List.unmodifiable(items),
          error: null,
          lastEvent: event,
          eventStatus: EventStatus.done,
        ),
      );
    });
    on<CommunicationStatusChanged>((event, emit) {
      final target = state.items
          .where((item) => item.id == event.id)
          .firstOrNull;
      if (target?.kind == CommunicationKind.popup &&
          event.status == CommunicationStatus.active &&
          state.items.any(
            (item) =>
                item.id != event.id &&
                item.kind == CommunicationKind.popup &&
                item.status == CommunicationStatus.active,
          )) {
        emit(
          CommunicationState(
            items: state.items,
            error: 'popupLimit',
            lastEvent: event,
            eventStatus: EventStatus.error,
          ),
        );
        return;
      }
      emit(
        CommunicationState(
          items: List.unmodifiable(
            state.items.map(
              (item) =>
                  item.id == event.id ? item.withStatus(event.status) : item,
            ),
          ),
          error: null,
          lastEvent: event,
          eventStatus: EventStatus.done,
        ),
      );
    });
  }
}

bool isValidCommunication(CommunicationItem item) {
  if (item.title.trim().isEmpty ||
      (item.kind != CommunicationKind.banner && item.message.trim().isEmpty)) {
    return false;
  }
  if (item.kind == CommunicationKind.notification &&
      item.audience == 'selectedUsers' &&
      item.recipientIds.isEmpty) {
    return false;
  }
  if (item.kind == CommunicationKind.banner && item.mediaUrl.trim().isEmpty) {
    return false;
  }
  if (item.mediaUrl.trim().isNotEmpty) {
    final uri = Uri.tryParse(item.mediaUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
  }
  if (item.startAt != null &&
      item.endAt != null &&
      !item.endAt!.isAfter(item.startAt!)) {
    return false;
  }
  if (item.kind != CommunicationKind.notification &&
      (item.startAt == null || item.endAt == null)) {
    return false;
  }
  if (!{
    '/',
    '/rides',
    '/payments',
    '/prices',
    '/settings',
  }.contains(item.destination.isEmpty ? '/' : item.destination)) {
    return false;
  }
  if (item.order < 0 || item.priority < 0) return false;
  return true;
}
