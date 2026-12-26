import 'package:karrgo_admin_f/core/ui/filters.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  var _reviews = sampleReviews;
  var _driverTab = true;

  @override
  Widget build(BuildContext context) {
    final filters = context.watch<Filters>();
    final state = filters.state;
    final all = _reviews.where((r) => r.aboutDriver == _driverTab).toList();
    final filtered = all.where((r) {
      final rating = state.value(LanKeys.ratingFilter);
      final status = state.value(LanKeys.reviewStatus);
      return state.contains(
            '${r.subject} ${r.author} ${r.ride} ${r.content}',
          ) &&
          (rating == LanKeys.allRatings ||
              rating == LanKeys.ratingFilter ||
              rating == '${r.rating}') &&
          (status == LanKeys.allStatuses ||
              status == LanKeys.reviewStatus ||
              (status == LanKeys.reviewed ? r.reviewed : !r.reviewed));
    }).toList();
    return PageBody(
      context.strings.resolve(LanKeys.reviews),
      context.strings.resolve(LanKeys.reviews),
      context.strings.resolve(LanKeys.reviews),
      Art.review,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ActionButton(
              context.strings.resolve(LanKeys.driverReviews),
              () => setState(() => _driverTab = true),
              primary: _driverTab,
            ),
            ActionButton(
              context.strings.resolve(LanKeys.passengerReviews),
              () => setState(() => _driverTab = false),
              primary: !_driverTab,
            ),
          ],
        ),
        FilterBar(
          SearchBox(
            context.strings.resolve(LanKeys.review),
            filters.search,
            initial: state.text,
          ),
          [
            SelectBox(
              [LanKeys.allRatings, '5', '4', '3', '2', '1'],
              state.value(LanKeys.ratingFilter),
              (v) => filters.select(LanKeys.ratingFilter, v),
            ),
            SelectBox(
              [LanKeys.allStatuses, LanKeys.needsReview, LanKeys.reviewed],
              state.value(LanKeys.reviewStatus),
              (v) => filters.select(LanKeys.reviewStatus, v),
            ),
          ],
        ),
        if (context.cards)
          for (final review in filtered) _reviewCard(context, review)
        else
          Panel(
            title: context.strings.resolve(
              _driverTab ? LanKeys.driverReviews : LanKeys.passengerReviews,
            ),
            gap: 8,
            children: [
              if (filtered.isEmpty) const EmptyResults(),
              for (final review in filtered)
                Panel(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Label(review.subject, weight: bold)),
                        Status(
                          review.reviewed
                              ? LanKeys.reviewed
                              : LanKeys.needsReview,
                        ),
                      ],
                    ),
                    Caption(
                      '${review.author} · ${review.ride} · ${review.date}',
                    ),
                    Label('★' * review.rating, color: Tone.amber.fg),
                    Caption(review.content),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionButton(
                          context.strings.resolve(LanKeys.review),
                          () => _details(context, review),
                        ),
                        ActionButton(
                          context.strings.rideActivity,
                          () => context.go('/rides'),
                        ),
                        ActionButton(
                          context.strings.resolve(LanKeys.markReviewed),
                          () => _mark(review),
                        ),
                        ActionButton(
                          context.strings.resolve(LanKeys.sendWarning),
                          () => notify(
                            context,
                            context.strings.resolve(LanKeys.configurationSaved),
                          ),
                        ),
                        ActionButton(
                          context.strings.resolve(LanKeys.block),
                          () => _block(context, review),
                          tone: Tone.red,
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }

  Widget _reviewCard(BuildContext context, Review review) => Panel(
    children: [
      Row(
        children: [
          Expanded(child: Label(review.subject, weight: bold)),
          Status(review.reviewed ? LanKeys.reviewed : LanKeys.needsReview),
        ],
      ),
      Caption('${review.author} · ${review.ride} · ${review.date}'),
      Label('★' * review.rating, color: Tone.amber.fg),
      Caption(review.content),
      Wrap(
        spacing: 7,
        children: [
          ActionButton(
            context.strings.resolve(LanKeys.review),
            () => _details(context, review),
          ),
          ActionButton(
            context.strings.rideActivity,
            () => context.go('/rides'),
          ),
          ActionButton(
            context.strings.resolve(LanKeys.markReviewed),
            () => _mark(review),
          ),
          ActionButton(
            context.strings.resolve(LanKeys.sendWarning),
            () => notify(
              context,
              context.strings.resolve(LanKeys.configurationSaved),
            ),
          ),
          ActionButton(
            context.strings.resolve(LanKeys.block),
            () => _block(context, review),
            tone: Tone.red,
          ),
        ],
      ),
    ],
  );

  void _mark(Review target) => setState(() {
    _reviews = List.unmodifiable(
      _reviews.map(
        (r) => r.id == target.id
            ? (
                id: r.id,
                aboutDriver: r.aboutDriver,
                subject: r.subject,
                author: r.author,
                ride: r.ride,
                rating: r.rating,
                content: r.content,
                date: r.date,
                reviewed: true,
              )
            : r,
      ),
    );
  });

  void _details(BuildContext context, Review review) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.strings.resolve(LanKeys.review)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${review.author} · ${review.subject}'),
            Text('${review.ride} · ${review.date}'),
            Text('★' * review.rating),
            const SizedBox(height: 8),
            Text(review.content),
          ],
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

  Future<void> _block(BuildContext context, Review review) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.strings.resolve(LanKeys.block)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.strings.resolve(LanKeys.blockReason),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.strings.resolve(LanKeys.block)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || reason.isEmpty || !mounted) return;
    notify(
      this.context,
      this.context.strings.resolve(LanKeys.configurationSaved),
    );
  }
}
