import 'package:train_schedule/data/models/train_config.dart';

sealed class HomeEvent {
  const HomeEvent();
}

final class HomeSeatsRequested extends HomeEvent {
  const HomeSeatsRequested(this.config, {this.trainIndex = 0});

  final TrainConfig config;
  final int trainIndex;
}

final class HomeCoachSelected extends HomeEvent {
  const HomeCoachSelected(this.coach);

  final String coach;
}

final class HomeBerthFilterChanged extends HomeEvent {
  const HomeBerthFilterChanged(this.allowedCodes);

  final Set<String> allowedCodes;
}

