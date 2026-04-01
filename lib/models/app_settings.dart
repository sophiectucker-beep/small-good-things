import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    required this.remindersEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      remindersEnabled: true,
      reminderHour: 20,
      reminderMinute: 0,
    );
  }

  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  AppSettings copyWith({
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}
