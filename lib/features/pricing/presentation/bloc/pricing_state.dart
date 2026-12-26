import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_event.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';
import 'package:karrgo_admin_f/features/pricing/domain/fixed_price.dart';

final class PricingState extends RBlocState<PricingEvent> {
  const PricingState({
    this.fares = defaults,
    this.records = const [],
    super.lastEvent,
    super.eventStatus,
  });
  static const defaults = <Fare>[
    (mini: 350, suv: 550),
    (mini: 300, suv: 450),
    (mini: 400, suv: 650),
    (mini: 250, suv: 400),
    (mini: 1800, suv: 2800),
  ];
  final List<Fare> fares;
  final List<PriceRecord> records;
  static List<PriceRecord> initial(List<Fare> fares) => [
    for (final (i, fare) in fares.indexed)
      PriceRecord('base-$i', destinations[i], fare, baseIndex: i),
  ];
}
