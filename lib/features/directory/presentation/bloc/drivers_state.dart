import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';
import 'package:file_picker/file_picker.dart';

import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_event.dart';

final class DriversState extends RBlocState<DriversEvent> {
  const DriversState({
    this.items = drivers,
    this.documents = const {},
    this.details = const {},
    super.lastEvent,
    super.eventStatus,
  });
  final List<Driver> items;
  final Map<String, Map<String, PlatformFile>> documents;
  final Map<String, DriverDetails> details;
  int get online => 43 + items.where((d) => d.onDuty).length;
  int count(String status) => items.where((d) => d.approval == status).length;
}
