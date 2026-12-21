import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vbd.g.dart';

@JsonSerializable()
class Vbd extends Equatable {
  const Vbd({
    this.coachName,
    this.berthCode,
    this.cabinCoupe,
    this.cabinCoupeNo,
    this.berthNumber,
    this.from,
    this.to,
    this.splitNo,
  });

  final String? coachName;
  final String? berthCode;
  final String? cabinCoupe;
  final String? cabinCoupeNo;
  final int? berthNumber;
  final String? from;
  final String? to;
  final int? splitNo;

  Vbd copyWith({String? berthCode}) => Vbd(
        coachName: coachName,
        berthCode: berthCode ?? this.berthCode,
        cabinCoupe: cabinCoupe,
        cabinCoupeNo: cabinCoupeNo,
        berthNumber: berthNumber,
        from: from,
        to: to,
        splitNo: splitNo,
      );

  factory Vbd.fromJson(Map<String, dynamic> json) => _$VbdFromJson(json);

  Map<String, dynamic> toJson() => _$VbdToJson(this);

  @override
  List<Object?> get props => [
        coachName,
        berthCode,
        cabinCoupe,
        cabinCoupeNo,
        berthNumber,
        from,
        to,
        splitNo,
      ];
}
