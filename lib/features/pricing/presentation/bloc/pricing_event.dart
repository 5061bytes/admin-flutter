import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';

import 'package:karrgo_admin_f/features/pricing/domain/fixed_price.dart';

sealed class PricingEvent extends RBlocEvent {
  const PricingEvent();
}

final class SavePrices extends PricingEvent {
  const SavePrices(this.index, this.mini, this.suv);
  final int index, mini, suv;
}

final class PriceAdded extends PricingEvent {
  const PriceAdded(this.route, this.mini, this.suv);
  final String route;
  final int mini, suv;
}

final class PriceStatusChanged extends PricingEvent {
  const PriceStatusChanged(this.id, this.active);
  final String id;
  final bool active;
}

final class PriceRecordRevised extends PricingEvent {
  const PriceRecordRevised(this.id, this.mini, this.suv);
  final String id;
  final int mini, suv;
}

final class PriceRecordsSaved extends PricingEvent {
  const PriceRecordsSaved(this.records);
  final List<PriceRecord> records;
}
