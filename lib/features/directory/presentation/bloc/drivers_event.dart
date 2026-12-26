import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:file_picker/file_picker.dart';

import 'package:karrgo_admin_f/mock/directory_data.dart';

sealed class DriversEvent extends RBlocEvent {
  const DriversEvent();
}

final class DriverAccessChanged extends DriversEvent {
  const DriverAccessChanged(this.number, this.approval, {this.reason});
  final String number, approval;
  final String? reason;
}

final class DriverAdded extends DriversEvent {
  const DriverAdded(this.driver, this.documents, this.details);
  final Driver driver;
  final Map<String, PlatformFile> documents;
  final DriverDetails details;
}
