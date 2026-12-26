import 'package:karrgo_admin_f/core/ui/ui.dart';

import 'package:karrgo_core/core/show_msg.dart';

import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/content/domain/communication_item.dart';
import 'package:karrgo_admin_f/features/content/presentation/bloc/communication_bloc.dart';

class ContentManagementScreen extends StatefulWidget {
  const ContentManagementScreen({super.key});
  @override
  State<ContentManagementScreen> createState() =>
      _ContentManagementScreenState();
}

class _ContentManagementScreenState extends State<ContentManagementScreen>
    with SingleTickerProviderStateMixin {
  CommunicationKind _kind = CommunicationKind.notification;
  late final TabController _tabs = TabController(length: 3, vsync: this)
    ..addListener(() {
      if (_tabs.indexIsChanging) return;
      setState(() => _kind = CommunicationKind.values[_tabs.index]);
    });

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String _label(BuildContext context, CommunicationKind kind) =>
      context.strings.resolve(switch (kind) {
        CommunicationKind.notification => LanKeys.notifications,
        CommunicationKind.banner => LanKeys.banners,
        CommunicationKind.popup => LanKeys.popups,
      });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CommunicationBloc>().state;
    final items = state.items.where((item) => item.kind == _kind).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return PageBody(
      context.strings.resolve(LanKeys.contentManagement),
      context.strings.settings,
      context.strings.settings,
      Art.reports,
      children: [
        if (state.error != null)
          Panel(children: [Caption(context.strings.resolve(state.error!))]),
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: [
            for (final kind in CommunicationKind.values)
              Tab(text: _label(context, kind)),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: ActionButton(
            '${context.strings.resolve(LanKeys.createItem)} ${_label(context, _kind)}',
            () => _openForm(context),
            primary: true,
          ),
        ),
        Panel(
          title: context.strings.resolve(LanKeys.history),
          subtitle: '${items.length}',
          children: [
            if (items.isEmpty) const EmptyResults(),
            for (final item in items) _itemCard(context, item),
          ],
        ),
      ],
    );
  }

  Widget _itemCard(BuildContext context, CommunicationItem item) => Panel(
    children: [
      Row(
        children: [
          Expanded(child: Label(item.title, weight: bold, size: 16)),
          Status(
            item.status == CommunicationStatus.active
                ? LanKeys.active
                : item.status == CommunicationStatus.inactive
                ? LanKeys.inactive
                : item.status == CommunicationStatus.sent
                ? LanKeys.legalDraft
                : LanKeys.legalDraft,
          ),
        ],
      ),
      if (item.message.isNotEmpty) Caption(item.message),
      Caption(
        '${context.strings.resolve(LanKeys.audience)} · ${context.strings.resolve(item.audience)} · ${item.createdAt.toLocal()}',
      ),
      if (item.recipientIds.isNotEmpty)
        Caption(
          '${context.strings.resolve(item.recipientType)} · ${item.recipientIds.join(', ')}',
        ),
      if (item.mediaUrl.isNotEmpty)
        Caption(
          '${context.strings.resolve(LanKeys.mediaUrl)} · ${item.mediaUrl}',
        ),
      if (item.destination.isNotEmpty)
        Caption(
          '${context.strings.resolve(LanKeys.destination)} · ${item.destination}',
        ),
      if (item.deliveryStatus.isNotEmpty)
        Caption(
          '${context.strings.resolve(LanKeys.deliveryStatus)} · ${context.strings.resolve(item.deliveryStatus)}',
        ),
      if (item.failureReason.isNotEmpty)
        Caption(
          '${context.strings.resolve(LanKeys.failureReason)} · ${item.failureReason}',
        ),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          ActionButton(
            context.strings.resolve(LanKeys.preview),
            () => _preview(context, item),
          ),
          if (item.kind != CommunicationKind.notification)
            ActionButton(
              context.strings.resolve(
                item.status == CommunicationStatus.active
                    ? LanKeys.disable
                    : LanKeys.activate,
              ),
              () => context.read<CommunicationBloc>().add(
                CommunicationStatusChanged(
                  item.id,
                  item.status == CommunicationStatus.active
                      ? CommunicationStatus.inactive
                      : CommunicationStatus.active,
                ),
              ),
            ),
          ActionButton(
            context.strings.resolve(LanKeys.edit),
            () => _openForm(context, item),
          ),
        ],
      ),
    ],
  );

  void _preview(BuildContext context, CommunicationItem item) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.strings.resolve(LanKeys.preview)),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.mediaUrl.isNotEmpty) Caption(item.mediaUrl),
              Label(item.title, size: 19, weight: bold),
              if (item.message.isNotEmpty) Caption(item.message),
              if (item.primaryAction.isNotEmpty)
                ActionButton(item.primaryAction, null, primary: true),
              if (item.secondaryAction.isNotEmpty)
                ActionButton(item.secondaryAction, null),
              Caption(
                '${context.strings.resolve(LanKeys.targetApp)} · ${context.strings.resolve(item.audience)}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.strings.resolve(LanKeys.close)),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context, [
    CommunicationItem? initial,
  ]) async {
    final result = await showDialog<CommunicationItem>(
      context: context,
      builder: (_) => _CommunicationForm(kind: _kind, initial: initial),
    );
    if (result == null || !context.mounted) return;
    context.read<CommunicationBloc>().add(CommunicationSaved(result));
  }
}

class _CommunicationForm extends StatefulWidget {
  const _CommunicationForm({required this.kind, this.initial});
  final CommunicationKind kind;
  final CommunicationItem? initial;
  @override
  State<_CommunicationForm> createState() => _CommunicationFormState();
}

class _CommunicationFormState extends State<_CommunicationForm> {
  late final title = TextEditingController(text: widget.initial?.title ?? '');
  late final message = TextEditingController(
    text: widget.initial?.message ?? '',
  );
  late final mediaUrl = TextEditingController(
    text: widget.initial?.mediaUrl ?? '',
  );
  late final destination = TextEditingController(
    text: widget.initial?.destination ?? '',
  );
  late final start = TextEditingController(
    text: _dateText(widget.initial?.startAt),
  );
  late final end = TextEditingController(
    text: _dateText(widget.initial?.endAt),
  );
  late final primaryAction = TextEditingController(
    text: widget.initial?.primaryAction ?? '',
  );
  late final secondaryAction = TextEditingController(
    text: widget.initial?.secondaryAction ?? '',
  );
  late final order = TextEditingController(
    text: '${widget.initial?.order ?? 0}',
  );
  late final priority = TextEditingController(
    text: '${widget.initial?.priority ?? 0}',
  );
  late String audience = widget.initial?.audience ?? LanKeys.allUsers;
  late final TextEditingController recipientSearch = TextEditingController();
  late final Set<String> recipients = {...?widget.initial?.recipientIds};
  late String channel = widget.initial?.channel ?? LanKeys.pushChannel;
  late String target = widget.initial?.audience ?? LanKeys.passengersAudience;
  late String mediaType = widget.initial?.mediaType ?? 'image';
  late String frequency = widget.initial?.frequency ?? 'oncePerUser';
  late bool dismissible = widget.initial?.dismissible ?? true;
  String? error;

  static String _dateText(DateTime? date) => date == null
      ? ''
      : '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  @override
  void dispose() {
    for (final controller in [
      title,
      message,
      mediaUrl,
      destination,
      start,
      end,
      primaryAction,
      secondaryAction,
      order,
      priority,
      recipientSearch,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _choice(
    BuildContext context,
    String label,
    String value,
    List<String> values,
    ValueChanged<String?> changed,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final item in values)
          DropdownMenuItem(
            value: item,
            child: Text(context.strings.resolve(item)),
          ),
      ],
      onChanged: changed,
    ),
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      '${context.strings.resolve(widget.initial == null ? LanKeys.createItem : LanKeys.edit)} ${context.strings.resolve(switch (widget.kind) {
        CommunicationKind.notification => LanKeys.notifications,
        CommunicationKind.banner => LanKeys.banners,
        CommunicationKind.popup => LanKeys.popups,
      })}',
    ),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.kind == CommunicationKind.banner)
              Field(context.strings.resolve(LanKeys.bannerName), title)
            else
              Field(
                context.strings.resolve(
                  widget.kind == CommunicationKind.popup
                      ? LanKeys.popupTitle
                      : LanKeys.title,
                ),
                title,
              ),
            const SizedBox(height: 10),
            TextField(
              controller: message,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: context.strings.resolve(
                  widget.kind == CommunicationKind.banner
                      ? LanKeys.title
                      : LanKeys.message,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (widget.kind == CommunicationKind.notification) ...[
              Wrap(
                spacing: 6,
                children: [
                  for (final option in [
                    LanKeys.driversAudience,
                    LanKeys.passengersAudience,
                    LanKeys.allUsers,
                    LanKeys.selectedUsers,
                  ])
                    ChoiceChip(
                      label: Text(context.strings.resolve(option)),
                      selected: audience == option,
                      onSelected: (_) => setState(() => audience = option),
                    ),
                ],
              ),
              if (audience == LanKeys.selectedUsers) ...[
                _choice(
                  context,
                  context.strings.resolve(LanKeys.recipientType),
                  recipientType,
                  [LanKeys.driversAudience, LanKeys.passengersAudience],
                  (v) => setState(() {
                    recipientType = v ?? recipientType;
                    recipients.clear();
                  }),
                ),
                Autocomplete<String>(
                  optionsBuilder: (value) => _recipients
                      .where((person) => person.$3 == recipientType)
                      .where(
                        (person) => person.$1.toLowerCase().contains(
                          value.text.toLowerCase(),
                        ),
                      )
                      .map((person) => person.$1),
                  onSelected: (name) {
                    final person = _recipients
                        .where((p) => p.$1 == name && p.$3 == recipientType)
                        .first;
                    setState(() {
                      recipients
                        ..clear()
                        ..add(person.$2);
                    });
                  },
                  fieldViewBuilder:
                      (context, controller, focusNode, onSubmit) => TextField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          labelText: context.strings.resolve(
                            LanKeys.selectUser,
                          ),
                        ),
                      ),
                ),
                if (recipients.isNotEmpty) Caption(recipients.first),
              ],
              Field(context.strings.resolve(LanKeys.imageUrl), mediaUrl),
            ] else ...[
              Field(context.strings.resolve(LanKeys.mediaUrl), mediaUrl),
              _choice(
                context,
                context.strings.resolve(LanKeys.mediaType),
                mediaType,
                ['image', 'video'],
                (v) => setState(() => mediaType = v ?? mediaType),
              ),
              _choice(
                context,
                context.strings.resolve(LanKeys.targetApp),
                target,
                [
                  LanKeys.passengersAudience,
                  LanKeys.driversAudience,
                  LanKeys.bothApps,
                ],
                (v) => setState(() => target = v ?? target),
              ),
              Field(context.strings.resolve(LanKeys.destination), destination),
              Field(
                context.strings.resolve(LanKeys.startDate),
                start,
                hint: 'YYYY-MM-DD',
              ),
              Field(
                context.strings.resolve(LanKeys.endDate),
                end,
                hint: 'YYYY-MM-DD',
              ),
              if (widget.kind == CommunicationKind.banner)
                Field(
                  context.strings.resolve(LanKeys.displayOrder),
                  order,
                  numeric: true,
                ),
              if (widget.kind == CommunicationKind.popup) ...[
                Field(
                  context.strings.resolve(LanKeys.primaryAction),
                  primaryAction,
                ),
                Field(
                  context.strings.resolve(LanKeys.secondaryAction),
                  secondaryAction,
                ),
                _choice(
                  context,
                  context.strings.resolve(LanKeys.frequency),
                  frequency,
                  [
                    'oncePerUser',
                    'oncePerSession',
                    'oncePerDay',
                    'everyLaunch',
                  ],
                  (v) => setState(() => frequency = v ?? frequency),
                ),
                Field(
                  context.strings.resolve(LanKeys.priority),
                  priority,
                  numeric: true,
                ),
                SwitchListTile(
                  title: Text(context.strings.resolve(LanKeys.dismissible)),
                  value: dismissible,
                  onChanged: (v) => setState(() => dismissible = v),
                ),
              ],
            ],
            if (error != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(error!, style: TextStyle(color: Tone.red.fg)),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.strings.cancel),
      ),
      TextButton(
        onPressed: _save,
        child: Text(
          context.strings.resolve(
            widget.kind == CommunicationKind.notification
                ? LanKeys.confirmSend
                : LanKeys.saveDraft,
          ),
        ),
      ),
    ],
  );

  Future<void> _save() async {
    final strings = context.strings;
    if (title.text.trim().isEmpty ||
        (widget.kind != CommunicationKind.banner &&
            message.text.trim().isEmpty)) {
      setState(() => error = strings.resolve(LanKeys.requiredField));
      return;
    }
    if (widget.kind == CommunicationKind.notification &&
        audience == LanKeys.selectedUsers &&
        recipients.isEmpty) {
      setState(() => error = strings.resolve(LanKeys.requiredField));
      return;
    }
    final uri = mediaUrl.text.trim().isEmpty
        ? null
        : Uri.tryParse(mediaUrl.text.trim());
    if ((widget.kind == CommunicationKind.banner &&
            mediaUrl.text.trim().isEmpty) ||
        (uri != null && (uri.scheme != 'https' || uri.host.isEmpty))) {
      setState(() => error = strings.resolve(LanKeys.invalidUrl));
      return;
    }
    final startDate = start.text.trim().isEmpty
        ? null
        : DateTime.tryParse(start.text.trim());
    final endDate = end.text.trim().isEmpty
        ? null
        : DateTime.tryParse(end.text.trim());
    if ((widget.kind != CommunicationKind.notification &&
            (startDate == null || endDate == null)) ||
        (start.text.trim().isNotEmpty && startDate == null) ||
        (end.text.trim().isNotEmpty && endDate == null) ||
        (startDate != null && endDate != null && !endDate.isAfter(startDate))) {
      setState(() => error = strings.resolve(LanKeys.invalidDateRange));
      return;
    }
    if (destination.text.trim().isNotEmpty &&
        !{
          '/',
          '/rides',
          '/payments',
          '/prices',
          '/settings',
        }.contains(destination.text.trim())) {
      setState(() => error = strings.resolve(LanKeys.invalidDestination));
      return;
    }
    if (widget.kind == CommunicationKind.notification) {
      final confirmed = await askConfirm(
        context: context,
        msg: RMsg(msg: strings.resolve(LanKeys.confirmNotification)),
        title: strings.resolve(LanKeys.confirmSend),
        cancelText: strings.cancel,
        confirmText: strings.resolve(LanKeys.send),
      );
      if (!confirmed || !mounted) return;
    }
    final selectedAudience = widget.kind == CommunicationKind.notification
        ? audience
        : target;
    final kindStatus = widget.kind == CommunicationKind.notification
        ? CommunicationStatus.draft
        : (widget.initial?.status ?? CommunicationStatus.draft);
    Navigator.pop(
      context,
      CommunicationItem(
        id:
            widget.initial?.id ??
            'content-${DateTime.now().microsecondsSinceEpoch}',
        kind: widget.kind,
        title: title.text.trim(),
        message: message.text.trim(),
        audience: selectedAudience,
        channel: channel,
        mediaUrl: mediaUrl.text.trim(),
        destination: destination.text.trim(),
        status: kindStatus,
        createdAt: widget.initial?.createdAt ?? DateTime.now(),
        mediaType: mediaType,
        order: int.tryParse(order.text) ?? 0,
        startAt: startDate,
        endAt: endDate,
        frequency: frequency,
        priority: int.tryParse(priority.text) ?? 0,
        dismissible: dismissible,
        primaryAction: primaryAction.text.trim(),
        secondaryAction: secondaryAction.text.trim(),
        deliveryStatus: '',
        recipientIds: List.unmodifiable(recipients),
        recipientType: recipientType,
      ),
    );
  }

  late String recipientType = LanKeys.driversAudience;
  List<(String, String, String)> get _recipients => [
    for (final person in drivers)
      (person.name, person.number, LanKeys.driversAudience),
    for (final person in customers)
      (person.name, person.id, LanKeys.passengersAudience),
  ];
}
