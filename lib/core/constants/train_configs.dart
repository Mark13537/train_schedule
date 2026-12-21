import 'package:intl/intl.dart';

import 'package:train_schedule/data/models/train_config.dart';

abstract final class TrainConfigs {
  static String get _today => DateFormat('yyyy-MM-dd').format(DateTime.now());

  static TrainConfig flyingMorning({String? date}) => TrainConfig(
        trainNo: '12922',
        boardingStation: 'DRD',
        jDate: date ?? _today,
        cls: '2S',
        chartType: 2,
        remoteStation: 'ST',
        trainSourceStation: 'ST',
      );

  static TrainConfig flyingReturn({String? date}) => TrainConfig(
        trainNo: '12921',
        boardingStation: 'MMCT',
        jDate: date ?? _today,
        cls: '2S',
        chartType: 2,
        remoteStation: 'MMCT',
        trainSourceStation: 'MMCT',
      );

  static TrainConfig lokshaktiReturn({String? date}) => TrainConfig(
        trainNo: '19017',
        boardingStation: 'ADH',
        jDate: date ?? _today,
        cls: 'SL',
        chartType: 2,
        remoteStation: 'BDTS',
        trainSourceStation: 'BDTS',
      );

  static TrainConfig aravaliReturn({String? date}) => TrainConfig(
        trainNo: '14702',
        boardingStation: 'BDTS',
        jDate: date ?? _today,
        cls: 'SL',
        chartType: 2,
        remoteStation: 'BDTS',
        trainSourceStation: 'BDTS',
      );

  static const labels = [
    'Lokshakti Return',
    'Flying Morning',
    'Flying Return',
    'Aravali Return',
  ];

  static TrainConfig forIndex(int index, {String? date}) => switch (index) {
        0 => lokshaktiReturn(date: date),
        1 => flyingMorning(date: date),
        2 => flyingReturn(date: date),
        _ => aravaliReturn(date: date),
      };
}
