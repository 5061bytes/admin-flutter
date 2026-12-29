import 'package:karrgo_admin_f/network/admin_api.dart';
import 'package:karrgo_admin_f/features/session/data/auth_data_source_impl.dart';
import 'package:karrgo_admin_f/features/session/data/auth_repository_impl.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_repository.dart';
import 'package:karrgo_admin_f/features/administration/data/master_data_source_impl.dart';
import 'package:karrgo_admin_f/features/administration/data/master_repository_impl.dart';
import 'package:karrgo_admin_f/features/directory/domain/directory_repository.dart';
import 'package:karrgo_admin_f/features/directory/data/directory_data_source_impl.dart';
import 'package:karrgo_admin_f/features/directory/data/directory_repository_impl.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/backend_controls_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/backend_languages_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/kyc_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/ride_ratings_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_core/core/enum/lan.dart' show Lan;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/finance_configuration_bloc.dart';
import 'package:karrgo_admin_f/features/session/domain/auth_repository.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/admin_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/master_config_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/control_master_bloc.dart';
import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_bloc.dart';
import 'package:karrgo_admin_f/features/content/presentation/bloc/communication_bloc.dart';
import 'package:karrgo_admin_f/core/app_cubit.dart';

List<BlocProvider> providers(SharedPreferences preferences) => [
  BlocProvider<AppCubit>(
    create: (_) => AppCubit(
      initialLan: preferences.getString('admin-language') == 'ta'
          ? Lan.ta
          : Lan.en,
      preferences: preferences,
    ),
  ),
  BlocProvider<SessionBloc>(
    create: (context) =>
        SessionBloc(context.read<AuthRepository>())
          ..add(const SessionCheckRequested()),
  ),
];

// Dispose in-memory requests, evidence metadata and driver edits on sign-out.
List<BlocProvider> workspaceProviders(SharedPreferences preferences) => [
  BlocProvider<BackendControlsBloc>(
    create: (context) =>
        BackendControlsBloc(context.read<MasterRepository>())
          ..add(const BackendControlsLoaded()),
  ),
  BlocProvider<BackendLanguagesBloc>(
    create: (context) =>
        BackendLanguagesBloc(context.read<MasterRepository>())
          ..add(const BackendLanguagesLoaded()),
  ),
  BlocProvider<KycBloc>(
    create: (context) =>
        KycBloc(context.read<DirectoryRepository>())..add(const KycLoaded()),
  ),
  BlocProvider<RideRatingsBloc>(
    create: (context) => RideRatingsBloc(context.read<DirectoryRepository>()),
  ),
  BlocProvider<DriversBloc>(create: (_) => DriversBloc()),
  BlocProvider<PricingBloc>(create: (_) => PricingBloc(preferences)),
  BlocProvider<ThemesBloc>(create: (_) => ThemesBloc(preferences)),
  BlocProvider<PaymentsBloc>(create: (_) => PaymentsBloc()),
  BlocProvider<AdminBloc>(
    create: (context) => AdminBloc(context.read<DriversBloc>()),
  ),
  BlocProvider<MasterConfigBloc>(create: (_) => MasterConfigBloc()),
  BlocProvider<ControlMasterBloc>(create: (_) => ControlMasterBloc()),
  BlocProvider<FinanceConfigurationBloc>(
    create: (_) => FinanceConfigurationBloc(),
  ),
  BlocProvider<CommunicationBloc>(create: (_) => CommunicationBloc()),
];

List<RepositoryProvider> repositories({
  FlutterSecureStorage? storage,
  AdminApi? api,
}) => [
  RepositoryProvider<AdminApi>(create: (_) => api ?? AdminApi()),
  RepositoryProvider<AuthRepository>(
    create: (context) => AuthRepositoryImpl(
      AuthDataSourceImpl(context.read<AdminApi>(), storage: storage),
    ),
    dispose: (repository) => repository.dispose(),
  ),
  RepositoryProvider<MasterRepository>(
    create: (context) =>
        MasterRepositoryImpl(MasterDataSourceImpl(context.read<AdminApi>())),
  ),
  RepositoryProvider<DirectoryRepository>(
    create: (context) => DirectoryRepositoryImpl(
      DirectoryDataSourceImpl(context.read<AdminApi>()),
    ),
  ),
];
