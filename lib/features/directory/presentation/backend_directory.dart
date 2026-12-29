import 'package:url_launcher/url_launcher.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/core/ui/api_widgets.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/api_list_bloc.dart';
import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/kyc_bloc.dart';
import 'package:karrgo_admin_f/features/directory/presentation/bloc/ride_ratings_bloc.dart';

class PendingKycScreen extends StatelessWidget {
  const PendingKycScreen({super.key});
  Future<void> _review(
    BuildContext context,
    PendingDriver driver,
    KycDecision decision,
  ) async {
    var reason = '';
    if (decision != KycDecision.approved) {
      final values = await showDialog<List<String>>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ApiEditor(
          title: context.strings.resolve(LanKeys.apiKycReview),
          labels: [context.strings.resolve(LanKeys.reason)],
          initial: const [''],
          validate: (values) => values[0].isEmpty
              ? context.strings.resolve(LanKeys.reasonRequired)
              : null,
        ),
      );
      if (values == null || !context.mounted) return;
      reason = values[0];
    }
    if (!context.mounted) return;
    if (!await confirmApiChange(
      context,
      '${driver.vehicleNumber}\n${driver.id}\n${context.strings.resolve(_decisionKey(decision))}\n$reason',
    )) {
      return;
    }
    if (context.mounted) {
      context.read<KycBloc>().add(KycReviewed(driver.id, decision, reason));
    }
  }

  String _decisionKey(KycDecision decision) => switch (decision) {
    KycDecision.approved => LanKeys.approve,
    KycDecision.rejected => LanKeys.apiReject,
    KycDecision.blocked => LanKeys.block,
  };
  Widget _document(BuildContext context, String label, String? value) {
    final uri = value == null ? null : Uri.tryParse(value);
    final valid =
        uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
    return ActionButton(
      label,
      !valid
          ? null
          : () async {
              try {
                if (!await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    ) &&
                    context.mounted) {
                  notify(
                    context,
                    context.strings.resolve(LanKeys.apiDocumentFailed),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  notify(
                    context,
                    context.strings.resolve(LanKeys.apiDocumentFailed),
                  );
                }
              }
            },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<KycBloc, ApiListState<KycEvent, PendingDriver>>(
    listener: (context, state) => presentApiFailure(context, state.failure),
    builder: (context, state) => PageBody(
      context.strings.resolve(LanKeys.apiPendingKyc),
      context.strings.resolve(LanKeys.apiKycHint),
      context.strings.drivers,
      Art.driversHeading,
      children: [
        ActionButton(
          context.strings.resolve(LanKeys.apiReload),
          state.busy
              ? null
              : () => context.read<KycBloc>().add(const KycLoaded()),
        ),
        ApiStatusPanel(
          busy: state.busy,
          loaded: state.loaded,
          empty: state.items.isEmpty,
          failure: state.failure,
          notice: state.notice,
          retry: () => context.read<KycBloc>().add(const KycLoaded()),
        ),
        for (final driver in state.items)
          Panel(
            title: driver.vehicleNumber,
            children: [
              SelectableText(driver.id),
              Text('${driver.vehicleModel} · ${driver.vehicleCategory}'),
              Text(
                '${context.strings.resolve(LanKeys.license)}: ${driver.licenseNumber}',
              ),
              Text(driver.status),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _document(
                    context,
                    context.strings.resolve(LanKeys.apiPhoto),
                    driver.photoUrl,
                  ),
                  _document(
                    context,
                    context.strings.resolve(LanKeys.license),
                    driver.licenseDocUrl,
                  ),
                  _document(
                    context,
                    context.strings.resolve(LanKeys.apiRegistrationDocument),
                    driver.rcBookDocUrl,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final decision in KycDecision.values)
                    ActionButton(
                      context.strings.resolve(_decisionKey(decision)),
                      state.busy ||
                              state.failure != null ||
                              driver.status != 'PENDING'
                          ? null
                          : () => _review(context, driver, decision),
                    ),
                ],
              ),
            ],
          ),
      ],
    ),
  );
}

class RideRatingsScreen extends StatefulWidget {
  const RideRatingsScreen({super.key});
  @override
  State<RideRatingsScreen> createState() => _RideRatingsScreenState();
}

class _RideRatingsScreenState extends State<RideRatingsScreen> {
  final ride = TextEditingController();
  @override
  void dispose() {
    ride.dispose();
    super.dispose();
  }

  void load() =>
      context.read<RideRatingsBloc>().add(RideRatingsLoaded(ride.text));
  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<RideRatingsBloc, ApiListState<RideRatingsEvent, RideRating>>(
    listener: (context, state) => presentApiFailure(context, state.failure),
    builder: (context, state) => PageBody(
      context.strings.resolve(LanKeys.apiRideRatings),
      context.strings.resolve(LanKeys.apiRatingsHint),
      context.strings.resolve(LanKeys.reviews),
      Art.review,
      children: [
        TextField(
          controller: ride,
          readOnly: state.busy,
          decoration: InputDecoration(
            labelText: context.strings.resolve(LanKeys.rideId),
          ),
          onSubmitted: state.busy ? null : (_) => load(),
        ),
        ActionButton(
          context.strings.resolve(LanKeys.apiLookup),
          state.busy ? null : load,
        ),
        ApiStatusPanel(
          busy: state.busy,
          loaded: state.loaded,
          empty: state.items.isEmpty,
          failure: state.failure,
          notice: state.notice,
          retry: load,
        ),
        for (final rating in state.items)
          Panel(
            children: [
              Text('${rating.rating} / 5'),
              Text(rating.remarks),
              Text(
                '${context.strings.resolve(LanKeys.apiRatingBy)}: ${rating.ratingBy}',
              ),
              Text(
                '${context.strings.resolve(LanKeys.apiRatingTo)}: ${rating.ratingTo}',
              ),
              Text(rating.createdAt.toLocal().toString()),
            ],
          ),
      ],
    ),
  );
}
