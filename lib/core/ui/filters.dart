import 'package:flutter_bloc/flutter_bloc.dart';

/// Each list owns its filters. A query or filter change returns to page one.
class Filters extends Cubit<FilterState> {
  Filters() : super(const FilterState());
  void search(String text) => emit(FilterState(text, state.values));
  void select(String key, String value) =>
      emit(FilterState(state.text, {...state.values, key: value}));
  void page(int page) => emit(FilterState(state.text, state.values, page));
}

class FilterState {
  const FilterState([this.text = '', this.values = const {}, this.page = 0]);
  final String text;
  final Map<String, String> values;
  final int page;
  String value(String key) => values[key] ?? key;
  bool matches(String key, String candidate) =>
      value(key) == key || value(key) == candidate;
  bool contains(String candidate) =>
      candidate.toLowerCase().contains(text.toLowerCase().trim());
}
