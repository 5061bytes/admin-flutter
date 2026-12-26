abstract class RBlocEvent {
  const RBlocEvent({this.eventData});

  final Object? eventData;
}

class RInitEvent extends RBlocEvent {
  const RInitEvent();
}

class RLoadingEvent extends RBlocEvent {
  const RLoadingEvent({super.eventData});
}

class RFinishEvent extends RBlocEvent {
  const RFinishEvent();
}

class RDisposeEvent extends RBlocEvent {
  const RDisposeEvent();
}
