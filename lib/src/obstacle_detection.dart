import 'enums.dart';

/// Forward obstacle/impact sensor readings.
///
/// Models VSS `Vehicle.ADAS.ObstacleDetection`:
/// - [distanceMeters] ← `Distance` (float, unit `m`, min `0.0`)
/// - [timeGapMs] ← `TimeGap` (uint32, unit `ms`, "time before potential
///   impact object")
/// - [warningType] ← `WarningType` (string, allowed set)
class ObstacleDetection {
  /// Distance in meters to the detected object. VSS min is `0.0`.
  final double? distanceMeters;

  /// Milliseconds before a potential impact with the object (time-to-impact).
  final int? timeGapMs;

  /// Category of the obstacle warning, if classified.
  final ObstacleWarningType? warningType;

  const ObstacleDetection._({
    this.distanceMeters,
    this.timeGapMs,
    this.warningType,
  });

  /// Creates an [ObstacleDetection], validating VSS unit constraints.
  ///
  /// Throws [ArgumentError] if [distanceMeters] or [timeGapMs] is negative
  /// (both are non-negative quantities per the VSS `min`/`uint32` definitions).
  factory ObstacleDetection({
    double? distanceMeters,
    int? timeGapMs,
    ObstacleWarningType? warningType,
  }) {
    if (distanceMeters != null && distanceMeters < 0) {
      throw ArgumentError.value(
        distanceMeters,
        'distanceMeters',
        'must be >= 0 (VSS ObstacleDetection.Distance min is 0.0)',
      );
    }
    if (timeGapMs != null && timeGapMs < 0) {
      throw ArgumentError.value(
        timeGapMs,
        'timeGapMs',
        'must be >= 0 (VSS ObstacleDetection.TimeGap is uint32)',
      );
    }
    return ObstacleDetection._(
      distanceMeters: distanceMeters,
      timeGapMs: timeGapMs,
      warningType: warningType,
    );
  }

  /// Whether an impact is imminent within [thresholdMs] (default 1000 ms).
  ///
  /// `false` when [timeGapMs] is unknown.
  bool isImpactImminent({int thresholdMs = 1000}) {
    final gap = timeGapMs;
    return gap != null && gap <= thresholdMs;
  }

  Map<String, Object?> toJson() => {
        'distanceMeters': distanceMeters,
        'timeGapMs': timeGapMs,
        'warningType': warningType?.vssValue,
      };

  factory ObstacleDetection.fromJson(Map<String, Object?> json) {
    return ObstacleDetection(
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      timeGapMs: (json['timeGapMs'] as num?)?.toInt(),
      warningType: ObstacleWarningType.fromVss(json['warningType'] as String?),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ObstacleDetection &&
      other.distanceMeters == distanceMeters &&
      other.timeGapMs == timeGapMs &&
      other.warningType == warningType;

  @override
  int get hashCode => Object.hash(distanceMeters, timeGapMs, warningType);

  @override
  String toString() =>
      'ObstacleDetection(distanceMeters: $distanceMeters, '
      'timeGapMs: $timeGapMs, warningType: $warningType)';
}
