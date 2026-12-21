import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:train_schedule/data/models/vbd.dart';
import 'package:train_schedule/data/repositories/train_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

const _kLastTrainKey = 'last_train_index';
const _kBerthFilterKey = 'berth_filter';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository, this._prefs) : super(const HomeInitial()) {
    on<HomeSeatsRequested>(_onSeatsRequested, transformer: restartable());
    on<HomeCoachSelected>(_onCoachSelected);
    on<HomeBerthFilterChanged>(_onBerthFilterChanged);
  }

  final TrainRepository _repository;
  final SharedPreferences _prefs;
  Timer? _refreshTimer;

  int get lastTrainIndex => _prefs.getInt(_kLastTrainKey) ?? 0;

  Set<String> get _savedBerthFilter {
    final saved = _prefs.getString(_kBerthFilterKey);
    if (saved == null || saved.isEmpty) return {};
    return saved.split(',').toSet();
  }

  Future<void> _onSeatsRequested(
    HomeSeatsRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    await _prefs.setInt(_kLastTrainKey, event.trainIndex);

    try {
      final result = await _repository
          .getVacantBerths(event.config)
          .timeout(const Duration(seconds: 45));

      if (result.berths.isEmpty) {
        _refreshTimer?.cancel();
        emit(HomeEmpty(selectedTrainIndex: event.trainIndex));
        return;
      }

      final coachMap = _buildCoachMap(result.berths);
      final coaches = coachMap.keys.toList()..sort();

      emit(HomeLoaded(
        coachMap: coachMap,
        coaches: coaches,
        selectedCoach: coaches.first,
        isFreshData: result.isFreshData,
        selectedTrainIndex: event.trainIndex,
        lastUpdated: DateTime.now(),
        berthFilter: _savedBerthFilter,
      ));

      _refreshTimer?.cancel();
      _refreshTimer = Timer(
        const Duration(minutes: 3),
        () => add(HomeSeatsRequested(event.config, trainIndex: event.trainIndex)),
      );
    } catch (_) {
      _refreshTimer?.cancel();
      emit(HomeFailure(selectedTrainIndex: event.trainIndex));
    }
  }

  void _onCoachSelected(HomeCoachSelected event, Emitter<HomeState> emit) {
    final current = state;
    if (current is HomeLoaded) {
      emit(current.copyWith(selectedCoach: event.coach));
    }
  }

  void _onBerthFilterChanged(
    HomeBerthFilterChanged event,
    Emitter<HomeState> emit,
  ) {
    final current = state;
    if (current is! HomeLoaded) return;
    _prefs.setString(_kBerthFilterKey, event.allowedCodes.join(','));
    emit(current.copyWith(berthFilter: event.allowedCodes));
  }

  Map<String, List<Vbd>> _buildCoachMap(List<Vbd> berths) {
    final coachMap = <String, List<Vbd>>{};
    for (final item in berths) {
      coachMap.putIfAbsent(item.coachName!, () => []).add(item);
    }
    for (final list in coachMap.values) {
      list.sort((a, b) => a.berthNumber!.compareTo(b.berthNumber!));
      for (int i = list.length - 1; i > 0; i--) {
        if (list[i] == list[i - 1]) list.removeAt(i);
      }
    }
    return coachMap;
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}
