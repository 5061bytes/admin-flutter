import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';

class ApiListState<E extends RBlocEvent, T> extends RBlocState<E> {
  const ApiListState({
    this.items = const [],
    this.loaded = false,
    this.failure,
    this.notice,
    super.eventStatus,
  });
  final List<T> items;
  final bool loaded;
  final ApiFailure? failure;
  final String? notice;
  bool get busy => eventStatus == EventStatus.processing;
}

/// Shared async state transitions; feature BLoCs retain typed events and repos.
abstract class ApiListBloc<E extends RBlocEvent, T>
    extends RBloc<E, ApiListState<E, T>> {
  ApiListBloc() : super(ApiListState<E, T>());

  Future<void> load(
    Emitter<ApiListState<E, T>> emit,
    Future<List<T>> Function() read, {
    Future<void> Function()? write,
    bool clear = false,
  }) async {
    if (state.busy) return;
    final previous = clear ? <T>[] : state.items;
    final loaded = clear ? false : state.loaded;
    emit(
      ApiListState(
        items: previous,
        loaded: loaded,
        eventStatus: EventStatus.processing,
      ),
    );
    var saved = false;
    try {
      if (write != null) {
        await write();
        saved = true;
      }
      final items = await read();
      if (emit.isDone) return;
      emit(
        ApiListState(
          items: List.unmodifiable(items),
          loaded: true,
          notice: saved ? LanKeys.apiSaved : null,
          eventStatus: EventStatus.done,
        ),
      );
    } catch (error) {
      if (emit.isDone) return;
      emit(
        ApiListState(
          items: previous,
          loaded: loaded,
          failure: saved
              ? const ApiFailure(messageKey: LanKeys.apiSavedRefreshFailed)
              : error is ApiFailure
              ? error
              : const ApiFailure(),
          eventStatus: EventStatus.error,
        ),
      );
    }
  }
}
