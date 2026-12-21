import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum FontScale { compact, normal, large }

extension FontScaleX on FontScale {
  double get factor => switch (this) {
        FontScale.compact => 0.85,
        FontScale.normal => 1.0,
        FontScale.large => 1.2,
      };

  String get label => switch (this) {
        FontScale.compact => 'Compact',
        FontScale.normal => 'Normal',
        FontScale.large => 'Large',
      };
}

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.fontScale = FontScale.normal,
  });

  final ThemeMode themeMode;
  final FontScale fontScale;

  SettingsState copyWith({ThemeMode? themeMode, FontScale? fontScale}) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        fontScale: fontScale ?? this.fontScale,
      );

  @override
  List<Object?> get props => [themeMode, fontScale];
}
