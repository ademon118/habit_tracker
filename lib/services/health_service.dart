import 'dart:io';

import 'package:health/health.dart';

/// Health data type key used in the app (matches [Habit.healthDataType]).
/// Values: "steps", "water", "sleep", "distance"
const String kHealthTypeSteps = 'steps';
const String kHealthTypeWater = 'water';
const String kHealthTypeSleep = 'sleep';
const String kHealthTypeDistance = 'distance';

/// Service for reading/writing health data, synced with Apple HealthKit on iOS.
///
/// Aligns with [HealthKit](https://developer.apple.com/documentation/healthkit/about-the-healthkit-framework):
/// - **Authorization**: [requestAuthorization] / [requestAuthorizationAll] map to
///   HKHealthStore.requestAuthorization(toShare:read:). We request only the types
///   we need (steps, water, sleep, distance).
/// - **Reading**: [getTodayValue] uses date-range queries; on iOS this uses
///   HKStatisticsQuery (e.g. cumulative sum for steps) and HKSampleQuery for
///   sample-based types (water, sleep).
/// - **Privacy**: Usage strings are in ios/Runner/Info.plist
///   (NSHealthShareUsageDescription, NSHealthUpdateUsageDescription). HealthKit
///   capability must be enabled in Xcode: Runner → Signing & Capabilities → + Capability → HealthKit.
class HealthService {
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;

  HealthService._internal();

  final Health _health = Health();

  bool _configured = false;

  /// Types we request for READ access (for syncing to habits).
  /// Requesting READ_WRITE for all types can cause `hasPermissions` to return
  /// false if the user didn’t grant write access for one of the types.
  static List<HealthDataType> get _readTypes => [
        HealthDataType.STEPS,
        HealthDataType.WATER,
        HealthDataType.SLEEP_ASLEEP,
        HealthDataType.DISTANCE_WALKING_RUNNING,
      ];

  static List<HealthDataAccess> get _readAccess =>
      List.filled(_readTypes.length, HealthDataAccess.READ);

  HealthDataType? _mapToHealthDataType(String healthDataType) {
    switch (healthDataType) {
      case kHealthTypeSteps:
        return HealthDataType.STEPS;
      case kHealthTypeWater:
        return HealthDataType.WATER;
      case kHealthTypeSleep:
        return HealthDataType.SLEEP_ASLEEP;
      case kHealthTypeDistance:
        return HealthDataType.DISTANCE_WALKING_RUNNING;
      default:
        return null;
    }
  }

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  /// Request READ authorization for all habit-related types.
  Future<bool> requestAuthorizationAll() async {
    if (!Platform.isIOS && !Platform.isAndroid) return false;
    await _ensureConfigured();
    return _health.requestAuthorization(_readTypes, permissions: _readAccess);
  }

  /// Request authorization for specific types.
  Future<bool> requestAuthorization(List<HealthDataType> types,
      {List<HealthDataAccess>? permissions}) async {
    if (!Platform.isIOS && !Platform.isAndroid) return false;
    await _ensureConfigured();
    final perms = permissions ??
        List.filled(types.length, HealthDataAccess.READ_WRITE);
    return _health.requestAuthorization(types, permissions: perms);
  }

  /// Check if READ permission is granted for a single health type (steps/water/sleep/distance).
  Future<bool> hasReadPermission(String healthDataType) async {
    if (!Platform.isIOS && !Platform.isAndroid) return false;
    await _ensureConfigured();
    final type = _mapToHealthDataType(healthDataType);
    if (type == null) return false;
    final result = await _health.hasPermissions(
      [type],
      permissions: const [HealthDataAccess.READ],
    );
    return result ?? false;
  }

  /// Get today's value for a health data type.
  /// [healthDataType] is one of [kHealthTypeSteps], [kHealthTypeWater],
  /// [kHealthTypeSleep], [kHealthTypeDistance].
  /// Returns null if not supported or error.
  Future<double?> getTodayValue(String healthDataType) async {
    if (!Platform.isIOS && !Platform.isAndroid) return null;
    await _ensureConfigured();

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    try {
      switch (healthDataType) {
        case kHealthTypeSteps:
          int? steps = await _health.getTotalStepsInInterval(startOfDay, now);
          if (steps == null) {
            final points = await _health.getHealthDataFromTypes(
              types: [HealthDataType.STEPS],
              startTime: startOfDay,
              endTime: now,
            );
            double total = 0;
            for (final p in points) {
              if (p.value is NumericHealthValue) {
                total += (p.value as NumericHealthValue).numericValue;
              }
            }
            return total;
          }
          return steps.toDouble();
        case kHealthTypeWater:
          final points = await _health.getHealthDataFromTypes(
            types: [HealthDataType.WATER],
            startTime: startOfDay,
            endTime: now,
          );
          double totalLiters = 0;
          for (final p in points) {
            if (p.value is NumericHealthValue) {
              totalLiters += (p.value as NumericHealthValue).numericValue;
            }
          }
          return totalLiters;
        case kHealthTypeSleep:
          final points = await _health.getHealthDataFromTypes(
            types: [HealthDataType.SLEEP_ASLEEP],
            startTime: startOfDay,
            endTime: now,
          );
          double totalMinutes = 0;
          for (final p in points) {
            if (p.value is NumericHealthValue) {
              totalMinutes += (p.value as NumericHealthValue).numericValue;
            }
          }
          return totalMinutes;
        case kHealthTypeDistance:
          final points = await _health.getHealthDataFromTypes(
            types: [HealthDataType.DISTANCE_WALKING_RUNNING],
            preferredUnits: const {
              HealthDataType.DISTANCE_WALKING_RUNNING: HealthDataUnit.METER,
            },
            startTime: startOfDay,
            endTime: now,
          );
          double totalMeters = 0;
          for (final p in points) {
            if (p.value is NumericHealthValue) {
              totalMeters += (p.value as NumericHealthValue).numericValue;
            }
          }
          return totalMeters;
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Convert displayed value to health unit for comparison.
  /// Steps: same. Water: goal might be in cups/oz - we store in Health as liters (1 cup ≈ 0.236 L). Sleep: goal in hours, Health gives minutes.
  double normalizeToHealthUnit(String healthDataType, double goalValue, String goalUnit) {
    switch (healthDataType) {
      case kHealthTypeSteps:
        return goalValue; // count
      case kHealthTypeWater:
        if (goalUnit.toLowerCase().contains('cup')) return goalValue * 0.236;
        if (goalUnit.toLowerCase().contains('oz')) return goalValue * 0.0295735;
        return goalValue; // assume liters
      case kHealthTypeSleep:
        if (goalUnit.toLowerCase().contains('hour')) return goalValue * 60;
        return goalValue; // assume minutes
      case kHealthTypeDistance:
        if (goalUnit.toLowerCase().contains('mile')) return goalValue * 1609.34;
        if (goalUnit.toLowerCase().contains('km')) return goalValue * 1000;
        return goalValue; // assume meters
      default:
        return goalValue;
    }
  }
}
