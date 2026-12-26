import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_event.dart';
import 'package:karrgo_admin_f/features/pricing/presentation/bloc/pricing_state.dart';
import 'package:karrgo_admin_f/features/pricing/domain/fixed_price.dart';

class PricingBloc extends RBloc<PricingEvent, PricingState> {
  PricingBloc(this.store)
    : super(
        PricingState(
          fares: [
            for (final (i, f) in PricingState.defaults.indexed)
              _load(store, i, f),
          ],
          records: _loadRecords(store, [
            for (final (i, f) in PricingState.defaults.indexed)
              _load(store, i, f),
          ]),
        ),
      ) {
    on<SavePrices>(_save);
    on<PriceAdded>((e, emit) async {
      if (e.route.trim().isEmpty || e.mini <= 0 || e.suv <= 0) return;
      final next = PricingState(
        fares: state.fares,
        records: List.unmodifiable([
          for (final r in state.records)
            r.route.toLowerCase() == e.route.trim().toLowerCase() && r.active
                ? r.withActive(false)
                : r,
          PriceRecord(
            'price-${DateTime.now().microsecondsSinceEpoch}',
            e.route.trim(),
            (mini: e.mini, suv: e.suv),
          ),
        ]),
        lastEvent: e,
        eventStatus: EventStatus.done,
      );
      await _persist(next.records);
      emit(next);
    });
    on<PriceRecordsSaved>((e, emit) async {
      if (e.records.isEmpty ||
          e.records.any(
            (r) =>
                r.route.trim().isEmpty ||
                r.vehicleCode.isEmpty ||
                r.fare.mini < 0 ||
                r.fare.suv < 0 ||
                r.startLatitude == null ||
                r.startLongitude == null ||
                r.endLatitude == null ||
                r.endLongitude == null ||
                r.startLatitude! < -90 ||
                r.startLatitude! > 90 ||
                r.endLatitude! < -90 ||
                r.endLatitude! > 90 ||
                r.startLongitude! < -180 ||
                r.startLongitude! > 180 ||
                r.endLongitude! < -180 ||
                r.endLongitude! > 180,
          )) {
        return;
      }
      final timestamp = DateTime.now().microsecondsSinceEpoch;
      final added = [
        for (final (i, r) in e.records.indexed)
          PriceRecord(
            'price-$timestamp-$i',
            r.route,
            r.fare,
            vehicleCode: r.vehicleCode,
            startLatitude: r.startLatitude,
            startLongitude: r.startLongitude,
            endLatitude: r.endLatitude,
            endLongitude: r.endLongitude,
          ),
      ];
      final routes = added.map((r) => r.route.toLowerCase()).toSet();
      final next = PricingState(
        fares: state.fares,
        records: List.unmodifiable([
          for (final r in state.records)
            routes.contains(r.route.toLowerCase()) && r.active
                ? r.withActive(false)
                : r,
          ...added,
        ]),
        lastEvent: e,
        eventStatus: EventStatus.done,
      );
      await _persist(next.records);
      emit(next);
    });
    on<PriceStatusChanged>((e, emit) async {
      final selected = state.records.where((r) => r.id == e.id).firstOrNull;
      if (selected == null) {
        return;
      }
      final fares = [...state.fares];
      if (e.active && selected.baseIndex != null) {
        fares[selected.baseIndex!] = selected.fare;
      }
      final next = PricingState(
        fares: fares,
        records: List.unmodifiable([
          for (final r in state.records)
            r.id == e.id
                ? r.withActive(e.active)
                : e.active && r.route == selected.route
                ? r.withActive(false)
                : r,
        ]),
        lastEvent: e,
        eventStatus: EventStatus.done,
      );
      await _persist(next.records);
      emit(next);
    });
    on<PriceRecordRevised>((e, emit) async {
      final matches = state.records.where((r) => r.id == e.id && r.active);
      if (matches.isEmpty || e.mini <= 0 || e.suv <= 0) return;
      final old = matches.first;
      final next = PricingState(
        fares: state.fares,
        records: List.unmodifiable([
          for (final r in state.records) r.id == e.id ? r.withActive(false) : r,
          PriceRecord(
            'price-${DateTime.now().microsecondsSinceEpoch}',
            old.route,
            (mini: e.mini, suv: e.suv),
            baseIndex: old.baseIndex,
          ),
        ]),
        lastEvent: e,
        eventStatus: EventStatus.done,
      );
      await _persist(next.records);
      emit(next);
    });
  }
  final SharedPreferences store;

  static List<PriceRecord> _loadRecords(
    SharedPreferences store,
    List<Fare> fares,
  ) {
    final raw = store.getString('price-records');
    if (raw == null) return PricingState.initial(fares);
    try {
      final items = jsonDecode(raw) as List<dynamic>;
      return List.unmodifiable(
        items.map((item) {
          final value = item as Map<String, dynamic>;
          return PriceRecord(
            value['id'] as String,
            value['route'] as String,
            (mini: value['mini'] as int, suv: value['suv'] as int),
            active: value['active'] as bool,
            baseIndex: value['baseIndex'] as int?,
            vehicleCode: value['vehicleCode'] as String? ?? '',
            startLatitude: (value['startLatitude'] as num?)?.toDouble(),
            startLongitude: (value['startLongitude'] as num?)?.toDouble(),
            endLatitude: (value['endLatitude'] as num?)?.toDouble(),
            endLongitude: (value['endLongitude'] as num?)?.toDouble(),
          );
        }),
      );
    } on Exception {
      return PricingState.initial(fares);
    }
  }

  Future<void> _persist(List<PriceRecord> records) async {
    await store.setString(
      'price-records',
      jsonEncode([
        for (final r in records)
          {
            'id': r.id,
            'route': r.route,
            'mini': r.fare.mini,
            'suv': r.fare.suv,
            'active': r.active,
            'baseIndex': r.baseIndex,
            'vehicleCode': r.vehicleCode,
            'startLatitude': r.startLatitude,
            'startLongitude': r.startLongitude,
            'endLatitude': r.endLatitude,
            'endLongitude': r.endLongitude,
          },
      ]),
    );
  }

  static Fare _load(SharedPreferences store, int index, Fare fallback) {
    final pair = store.getStringList('fare-$index');
    if (pair == null || pair.length != 2) return fallback;
    return (
      mini: int.tryParse(pair.first) ?? fallback.mini,
      suv: int.tryParse(pair.last) ?? fallback.suv,
    );
  }

  Future<void> _save(SavePrices e, Emitter<PricingState> emit) async {
    if (state.eventStatus == EventStatus.processing) return;
    final fares = state.fares;
    emit(
      PricingState(
        fares: fares,
        records: state.records,
        lastEvent: e,
        eventStatus: EventStatus.processing,
      ),
    );
    try {
      if (e.mini <= 0 ||
          e.suv <= 0 ||
          e.index < 0 ||
          e.index >= fares.length ||
          !state.records.any((r) => r.baseIndex == e.index && r.active)) {
        throw const FormatException();
      }
      final saved = await store.setStringList('fare-${e.index}', [
        '${e.mini}',
        '${e.suv}',
      ]);
      if (!saved) throw Exception();
      final next = PricingState(
        fares: [...fares]..[e.index] = (mini: e.mini, suv: e.suv),
        records: List.unmodifiable([
          for (final r in state.records)
            r.baseIndex == e.index && r.active ? r.withActive(false) : r,
          PriceRecord(
            'price-${DateTime.now().microsecondsSinceEpoch}',
            state.records.firstWhere((r) => r.baseIndex == e.index).route,
            (mini: e.mini, suv: e.suv),
            baseIndex: e.index,
          ),
        ]),
        lastEvent: e,
        eventStatus: EventStatus.done,
      );
      await _persist(next.records);
      emit(next);
    } on Exception {
      emit(
        PricingState(
          fares: fares,
          records: state.records,
          lastEvent: e,
          eventStatus: EventStatus.error,
        ),
      );
    }
  }
}
