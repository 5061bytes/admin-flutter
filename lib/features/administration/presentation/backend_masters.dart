import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/core/ui/api_widgets.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/api_list_bloc.dart';
import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/backend_controls_bloc.dart';
import 'package:karrgo_admin_f/features/administration/presentation/bloc/backend_languages_bloc.dart';

class BackendControlsScreen extends StatelessWidget {
  const BackendControlsScreen({super.key});
  Future<void> _edit(BuildContext context, BackendControl item) async {
    final values = await showDialog<List<String>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ApiEditor(
        title: item.code,
        labels: [
          context.strings.resolve(LanKeys.apiValue),
          context.strings.resolve(LanKeys.description),
        ],
        initial: [item.value, item.description],
        validate: (values) =>
            BackendControl(
              code: item.code,
              type: item.type,
              value: values[0],
              description: values[1],
            ).valid
            ? null
            : context.strings.resolve(LanKeys.invalidControlValue),
      ),
    );
    if (context.mounted && values != null) {
      context.read<BackendControlsBloc>().add(
        BackendControlSaved(
          BackendControl(
            code: item.code,
            type: item.type,
            value: values[0],
            description: values[1],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<
        BackendControlsBloc,
        ApiListState<BackendControlsEvent, BackendControl>
      >(
        listener: (context, state) => presentApiFailure(context, state.failure),
        builder: (context, state) => PageBody(
          context.strings.resolve(LanKeys.controlMaster),
          context.strings.resolve(LanKeys.apiControlsHint),
          context.strings.admin,
          Art.pricesHeading,
          children: [
            ActionButton(
              context.strings.resolve(LanKeys.apiReload),
              state.busy
                  ? null
                  : () => context.read<BackendControlsBloc>().add(
                      const BackendControlsLoaded(),
                    ),
            ),
            ApiStatusPanel(
              busy: state.busy,
              loaded: state.loaded,
              empty: state.items.isEmpty,
              failure: state.failure,
              notice: state.notice,
              retry: () => context.read<BackendControlsBloc>().add(
                const BackendControlsLoaded(),
              ),
            ),
            if (state.loaded)
              for (final code in BackendControl.codes)
                Builder(
                  builder: (context) {
                    final item =
                        state.items
                            .where((item) => item.code == code)
                            .firstOrNull ??
                        BackendControl(
                          code: code,
                          type: code == 'LAN_VERSION' ? 'TEXT' : 'INTEGER',
                          value: '',
                          description: '',
                        );
                    return Panel(
                      title: code,
                      children: [
                        Text('${item.type} · ${item.value}'),
                        Text(item.description),
                        ActionButton(
                          context.strings.resolve(LanKeys.edit),
                          state.busy || state.failure != null
                              ? null
                              : () => _edit(context, item),
                        ),
                      ],
                    );
                  },
                ),
          ],
        ),
      );
}

class BackendLanguagesScreen extends StatefulWidget {
  const BackendLanguagesScreen({super.key});
  @override
  State<BackendLanguagesScreen> createState() => _BackendLanguagesScreenState();
}

class _BackendLanguagesScreenState extends State<BackendLanguagesScreen> {
  String query = '';
  bool missingOnly = false;
  Future<void> _edit([BackendTranslation? item]) async {
    final bloc = context.read<BackendLanguagesBloc>();
    final values = await showDialog<List<String>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => ApiEditor(
        title: context.strings.resolve(LanKeys.languageManagement),
        labels: [
          context.strings.resolve(LanKeys.translationKey),
          context.strings.resolve(LanKeys.englishText),
          context.strings.resolve(LanKeys.tamilText),
          context.strings.resolve(LanKeys.apiVersion),
        ],
        initial: [item?.key ?? '', item?.en ?? '', item?.ta ?? '', ''],
        readOnly: item == null ? const {} : const {0},
        validate: (values) {
          if (values.any((value) => value.isEmpty)) {
            return context.strings.resolve(LanKeys.apiInvalidFields);
          }
          if (item == null &&
              bloc.state.items.any((item) => item.key == values[0])) {
            return context.strings.resolve(LanKeys.duplicateTranslationKey);
          }
          return null;
        },
      ),
    );
    if (mounted && values != null) {
      bloc.add(
        BackendTranslationSaved(
          BackendTranslation(key: values[0], en: values[1], ta: values[2]),
          values[3],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<
        BackendLanguagesBloc,
        ApiListState<BackendLanguagesEvent, BackendTranslation>
      >(
        listener: (context, state) => presentApiFailure(context, state.failure),
        builder: (context, state) {
          final items = state.items
              .where(
                (item) =>
                    (!missingOnly || item.en.isEmpty || item.ta.isEmpty) &&
                    '${item.key} ${item.en} ${item.ta}'.toLowerCase().contains(
                      query.toLowerCase(),
                    ),
              )
              .toList();
          return PageBody(
            context.strings.resolve(LanKeys.languageManagement),
            context.strings.resolve(LanKeys.apiLanguageHint),
            context.strings.admin,
            Art.language,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionButton(
                    context.strings.resolve(LanKeys.apiReload),
                    state.busy
                        ? null
                        : () => context.read<BackendLanguagesBloc>().add(
                            const BackendLanguagesLoaded(),
                          ),
                  ),
                  ActionButton(
                    context.strings.resolve(LanKeys.addTranslation),
                    state.busy || !state.loaded || state.failure != null
                        ? null
                        : () => _edit(),
                  ),
                  FilterChip(
                    label: Text(
                      context.strings.resolve(LanKeys.missingTranslations),
                    ),
                    selected: missingOnly,
                    onSelected: (value) => setState(() => missingOnly = value),
                  ),
                ],
              ),
              TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  labelText: context.strings.resolve(
                    LanKeys.searchTranslations,
                  ),
                ),
              ),
              ApiStatusPanel(
                busy: state.busy,
                loaded: state.loaded,
                empty: items.isEmpty,
                failure: state.failure,
                notice: state.notice,
                retry: () => context.read<BackendLanguagesBloc>().add(
                  const BackendLanguagesLoaded(),
                ),
              ),
              for (final item in items)
                Panel(
                  title: item.key,
                  children: [
                    Text(
                      '${context.strings.resolve(LanKeys.englishText)}: ${item.en}',
                    ),
                    Text(
                      '${context.strings.resolve(LanKeys.tamilText)}: ${item.ta}',
                    ),
                    ActionButton(
                      context.strings.resolve(LanKeys.edit),
                      state.busy || state.failure != null
                          ? null
                          : () => _edit(item),
                    ),
                  ],
                ),
            ],
          );
        },
      );
}
