import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/core/navigation/shell.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/features/operations/service_map.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_bloc.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final email = TextEditingController(), password = TextEditingController();
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (form.currentState!.validate()) {
      context.read<SessionBloc>().add(SignIn(email.text, password.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<SessionBloc>();
    final state = bloc.state;
    final wide = context.width >= 900;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              Expanded(
                flex: 45,
                child: ColoredBox(
                  color: navy,
                  child: LayoutBuilder(
                    builder: (_, c) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 54,
                        vertical: 50,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (c.maxHeight - 100).clamp(
                            0,
                            double.infinity,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 28,
                          children: [
                            const Brand(large: true),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 16,
                              children: [
                                Status(
                                  LanKeys.signInRegion,
                                  tone: Tone.positive,
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Label(
                                    context.strings.signInHeadline,
                                    size: 51,
                                    height: 68,
                                    color: white,
                                    weight: bold,
                                  ),
                                ),
                                Label(
                                  context.strings.signInIntro,
                                  size: 17,
                                  color: Color(0xffc5d6e8),
                                ),
                                const ServiceMap(Art.loginMap),
                              ],
                            ),
                            Row(
                              spacing: 8,
                              children: [
                                Art.secure.icon,
                                Flexible(
                                  child: Label(
                                    context.strings.authorizedStaff,
                                    size: 12,
                                    weight: semi,
                                    color: lightInk,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              flex: 55,
              child: Column(
                children: [
                  Container(
                    color: wide ? canvas : navy,
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 30 : 16,
                      vertical: 18,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [if (!wide) Expanded(child: Brand())],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 410),
                          child: Form(
                            key: form,
                            child: Panel(
                              gap: 17,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    decoration: surface(Tone.positive.bg),
                                    padding: const EdgeInsets.all(11),
                                    child: Art.loginShield.icon,
                                  ),
                                ),
                                Label(
                                  context.strings.adminSignIn,
                                  size: 30,
                                  weight: bold,
                                ),
                                Caption(
                                  bloc.auth.demo
                                      ? context.strings.demoCredentials
                                      : context.strings.credentialsHint,
                                  size: 14,
                                ),
                                Field(
                                  context.strings.userName,
                                  email,
                                  hint: 'raj',
                                  validator: (v) => v!.trim().isNotEmpty
                                      ? null
                                      : LanKeys.userName,
                                ),
                                Field(
                                  context.strings.password,
                                  password,
                                  secure: true,
                                  icon: Art.password,
                                  hint: context.strings.passwordHint,
                                  validator: (v) =>
                                      v!.isEmpty ? LanKeys.passwordHint : null,
                                  onSubmit: submit,
                                ),
                                if (state.error != null)
                                  Label(
                                    context.strings.resolve(state.error!),
                                    color: Tone.red.fg,
                                  ),
                                ActionButton(
                                  state.eventStatus == EventStatus.processing
                                      ? context.strings.signingIn
                                      : context.strings.signIn,
                                  state.eventStatus == EventStatus.processing
                                      ? null
                                      : submit,
                                  primary: true,
                                  icon: Art.arrow,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
