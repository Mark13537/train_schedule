import 'package:equatable/equatable.dart';

import 'package:train_schedule/core/constants/station_constants.dart';
import 'package:train_schedule/data/models/vbd.dart';

sealed class HomeState extends Equatable {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();

  @override
  List<Object?> get props => [];
}

final class HomeLoading extends HomeState {
  const HomeLoading();

  @override
  List<Object?> get props => [];
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.coachMap,
    required this.coaches,
    required this.selectedCoach,
    required this.isFreshData,
    required this.selectedTrainIndex,
    required this.lastUpdated,
    this.berthFilter = const {},
  });

  final Map<String, List<Vbd>> coachMap;
  final List<String> coaches;
  final String selectedCoach;
  final bool isFreshData;
  final int selectedTrainIndex;
  final DateTime lastUpdated;
  final Set<String> berthFilter;

  List<Vbd> get selectedCoachSeats => coachMap[selectedCoach] ?? [];

  Set<String> get availableBerthTypes => coachMap.values
      .expand((l) => l)
      .map((v) => berthTypeCode(v.berthCode))
      .where((c) => c.isNotEmpty)
      .toSet();

  List<Vbd> get filteredSeats {
    final seats = selectedCoachSeats;
    if (berthFilter.isEmpty) return seats;
    return seats
        .where((v) => berthFilter.contains(berthTypeCode(v.berthCode)))
        .toList();
  }

  HomeLoaded copyWith({
    String? selectedCoach,
    Set<String>? berthFilter,
    DateTime? lastUpdated,
  }) =>
      HomeLoaded(
        coachMap: coachMap,
        coaches: coaches,
        selectedCoach: selectedCoach ?? this.selectedCoach,
        isFreshData: isFreshData,
        selectedTrainIndex: selectedTrainIndex,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        berthFilter: berthFilter ?? this.berthFilter,
      );

  @override
  List<Object?> get props => [
        coachMap,
        coaches,
        selectedCoach,
        isFreshData,
        selectedTrainIndex,
        lastUpdated,
        berthFilter,
      ];
}

final class HomeEmpty extends HomeState {
  const HomeEmpty({required this.selectedTrainIndex});

  final int selectedTrainIndex;

  @override
  List<Object?> get props => [selectedTrainIndex];
}

final class HomeFailure extends HomeState {
  const HomeFailure({required this.selectedTrainIndex});

  final int selectedTrainIndex;

  @override
  List<Object?> get props => [selectedTrainIndex];
}
