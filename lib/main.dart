import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:karrgo_admin_f/core/app_providers.dart';
import 'package:karrgo_admin_f/core/navigation/routes.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/session/data/auth_repository.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    KarrgoAdmin(
      await SharedPreferences.getInstance(),
      storage: const FlutterSecureStorage(),
    ),
  );
}

class KarrgoAdmin extends StatelessWidget {
  const KarrgoAdmin(this.preferences, {this.storage, super.key});
  final SharedPreferences preferences;
  final FlutterSecureStorage? storage;
  @override
  Widget build(BuildContext context) => RepositoryProvider(
    create: (_) => AuthRepository(storage: storage),
    dispose: (auth) => auth.dispose(),
    child: MultiBlocProvider(
      providers: providers(preferences),
      child: _Console(preferences),
    ),
  );
}

class _Console extends StatefulWidget {
  const _Console(this.preferences);
  final SharedPreferences preferences;
  @override
  State<_Console> createState() => _ConsoleState();
}

class _ConsoleState extends State<_Console> {
  late final router = createRouter(
    context.read<SessionBloc>(),
    widget.preferences,
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<SessionBloc, SessionState>(
    listenWhen: (previous, next) =>
        previous.authenticated != next.authenticated ||
        previous.checking != next.checking,
    listener: (_, state) => router.go(state.authenticated ? '/' : '/sign-in'),
    child: BlocBuilder<AppCubit, AppState>(
      builder: (context, appState) => MaterialApp.router(
        title: appState.strings.appName,
        debugShowCheckedModeBanner: false,
        locale: Locale(appState.lan.name),
        supportedLocales: Lan.values.map((lan) => Locale(lan.name)),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ...GlobalCupertinoLocalizations.delegates,
        ],
        theme: appState.theme,
        builder: (context, child) => Column(
          children: [
            Expanded(child: child ?? const SizedBox.shrink()),
            Material(
              color: navy,
              child: SafeArea(
                top: false,
                child: Center(
                  child: InkWell(
                    onTap: () => launchUrl(Uri.parse('https://5061bytes.com')),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${appState.strings.poweredBy} ',
                              style: const TextStyle(color: lightInk),
                            ),
                            const TextSpan(
                              text: '5061bytes',
                              style: TextStyle(
                                color: aqua,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        routerConfig: router,
      ),
    ),
  );
}
