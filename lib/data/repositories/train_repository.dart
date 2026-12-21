import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import 'package:train_schedule/core/constants/station_constants.dart';
import 'package:train_schedule/data/models/search_result.dart';
import 'package:train_schedule/data/models/train_config.dart';
import 'package:train_schedule/data/models/vbd.dart';

class TrainRepository {
  TrainRepository({required Dio dio, required String baseUrl})
      : _dio = dio,
        _baseUrl = baseUrl;

  final Dio _dio;
  final String _baseUrl;

  Future<({List<Vbd> berths, bool isFreshData})> getVacantBerths(
    TrainConfig config,
  ) async {
    await FirebaseAnalytics.instance.logEvent(
      name: 'fetch_vacant_berths',
      parameters: {'train_no': config.trainNo},
    );

    for (final chartType in [2, 1]) {
      final result = await _fetch(config.copyWith(chartType: chartType));
      if (result.vbd != null && result.vbd!.isNotEmpty) {
        final filtered = _filterBerths(result.vbd!, config);
        if (filtered.isNotEmpty) {
          return (berths: filtered, isFreshData: chartType == 2);
        }
      }
    }
    return (berths: const <Vbd>[], isFreshData: false);
  }

  Future<SearchResult> _fetch(TrainConfig config) async {
    try {
      final response = await _dio.post(
        '${_baseUrl}www.irctc.co.in/online-charts/api/vacantBerth',
        data: json.encode(config.toJson()),
        options: Options(
          followRedirects: false,
          validateStatus: (status) => status! < 500,
        ),
      );
      if (response.statusCode == 200) {
        return SearchResult.fromJson(response.data as Map<String, dynamic>);
      }
    } on DioException {
      rethrow;
    }
    return const SearchResult(vbd: null, error: null);
  }

  List<Vbd> _filterBerths(List<Vbd> vbdList, TrainConfig config) {
    final boardingIdx = _stationIndex(config.boardingStation);
    final sourceIdx = _stationIndex(config.trainSourceStation);

    if (boardingIdx == -1) return List.of(vbdList);

    final goingDown = sourceIdx != -1 && sourceIdx > boardingIdx;

    return vbdList
        .where((berth) => _isUsableAtBoarding(berth, boardingIdx, goingDown))
        .map(_withResolvedBerthCode)
        .toList();
  }

  bool _isUsableAtBoarding(Vbd berth, int boardingIdx, bool goingDown) {
    final fromIdx = _stationIndex(berth.from);
    final toIdx = _stationIndex(berth.to);
    if (fromIdx == -1 || toIdx == -1) return false;

    return goingDown
        ? fromIdx >= boardingIdx && toIdx <= boardingIdx - 2
        : fromIdx <= boardingIdx && toIdx >= boardingIdx + 2;
  }

  Vbd _withResolvedBerthCode(Vbd berth) {
    final code = berth.berthCode;
    if (code != null && code.trim().isNotEmpty) return berth;
    final num = berth.berthNumber;
    if (num == null) return berth;
    return berth.copyWith(berthCode: _calculateBerthCode(num));
  }

  String _calculateBerthCode(int berthNumber) {
    final slot = ((berthNumber - 1) % 8) + 1;
    return '${berthCodes[berthNumberAndType[slot]]} *';
  }

  int _stationIndex(String? stationCode) {
    if (stationCode == null) return -1;
    for (final entry in stationCodeSequence.entries) {
      if (entry.value == stationCode) return entry.key;
    }
    return -1;
  }
}
