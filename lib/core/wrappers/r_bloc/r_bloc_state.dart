import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';

abstract class RBlocState<E extends RBlocEvent> {
  const RBlocState({
    this.eventStatus = EventStatus.none,
    this.lastEvent,
    this.canBuild = true,
  });

  final EventStatus eventStatus;
  final E? lastEvent;
  final bool canBuild;
}

class RLoadingState<E extends RBlocEvent> extends RBlocState<E> {
  const RLoadingState({
    this.msg,
    super.eventStatus = EventStatus.processing,
    super.lastEvent,
  });

  final String? msg;
}

class RFinishState<E extends RBlocEvent> extends RBlocState<E> {
  const RFinishState({super.eventStatus = EventStatus.done, super.lastEvent});
}
