import 'package:json_annotation/json_annotation.dart';

import 'vbd.dart';

part 'search_result.g.dart';

@JsonSerializable()
class SearchResult {
  const SearchResult({this.vbd, this.error});

  final List<Vbd>? vbd;
  final dynamic error;

  factory SearchResult.fromJson(Map<String, dynamic> json) =>
      _$SearchResultFromJson(json);

  Map<String, dynamic> toJson() => _$SearchResultToJson(this);
}
