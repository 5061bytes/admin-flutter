import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_core/core/enum/lan.dart' show Lan;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:karrgo_admin_f/features/directory/presentation/bloc/drivers_bloc.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_bloc.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/finance_configuration_bloc.dart';
import 'package:karrgo_admin_f/features/session/data/auth_repository.dart';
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
