import 'airbag_status.dart';
import 'brake_assist_status.dart';
import 'enums.dart';
import 'obstacle_detection.dart';

/// An aggregated vehicle crash/impact event snapshot.
///
/// Composes VSS-derived sub-readings into a single timestamped value:
/// - [obstacleDetection] from `Vehicle.ADAS.ObstacleDetection`
/// - [airbags] from per-seat `Vehicle.Cabin.Seat...Airbag`
/// - [brakeAssist] from `Vehicle.ADAS.{ABS,EBA}.IsEngaged`
///
/// "CrashEvent" is not itself a VSS signal — VSS exposes the underlying
/// primitives. This class is the aggregation edge developers consume, with a
/// derived [severity] convenience (see [classifySeverity]).
class CrashEvent {
  /// When this snapshot was captured. Serialized as UTC ISO-8601.
  final DateTime timestamp;

  /// Forward obstacle/impact reading, if available.
  final ObstacleDetection? obstacleDetection;

  /// Per-seat airbag states. Empty when no airbag data is present.
  final List<AirbagStatus> airbags;

  /// Active-braking engagement state, if available.
  final BrakeAssistStatus? brakeAssist;

  /// Derived severity classification. Advisory; see [classifySeverity].
  final CrashSeverity severity;

  const CrashEvent._({
    required this.timestamp,
    required this.obstacleDetection,
    required this.airbags,
    required this.brakeAssist,
    required this.severity,
  });

  /// Creates a [CrashEvent], deriving [severity] from the readings unless an
  /// explicit [severity] override is supplied.
  factory CrashEvent({
    required DateTime timestamp,
    ObstacleDetection? obstacleDetection,
    List<AirbagStatus> airbags = const [],
    BrakeAssistStatus? brakeAssist,
    CrashSeverity? severity,
  }) {
    final unmodifiable = List<AirbagStatus>.unmodifiable(airbags);
    return CrashEvent._(
      timestamp: timestamp,
      obstacleDetection: obstacleDetection,
      airbags: unmodifiable,
      brakeAssist: brakeAssist,
      severity: severity ??
          classifySeverity(
            obstacleDetection: obstacleDetection,
            airbags: unmodifiable,
            brakeAssist: brakeAssist,
          ),
    );
  }

  /// Number of airbags whose [AirbagStatus.isDeployed] is `true`.
  int get deployedAirbagCount =>
      airbags.where((a) => a.isDeployed == true).length;

  /// Derives a [CrashSeverity] from the raw readings.
  ///
  /// Heuristic, advisory only:
  /// - `severe`  — 2+ airbags deployed, or 1+ deployed with imminent impact
  /// - `moderate` — 1+ airbag deployed
  /// - `minor`   — impact imminent or a brake-assist subsystem engaged
  /// - `none`    — no indicators
  static CrashSeverity classifySeverity({
    ObstacleDetection? obstacleDetection,
    List<AirbagStatus> airbags = const [],
    BrakeAssistStatus? brakeAssist,
  }) {
    final deployed = airbags.where((a) => a.isDeployed == true).length;
    final imminent = obstacleDetection?.isImpactImminent() ?? false;
    final braking = brakeAssist?.anyEngaged ?? false;

    if (deployed >= 2 || (deployed >= 1 && imminent)) {
      return CrashSeverity.severe;
    }
    if (deployed >= 1) return CrashSeverity.moderate;
    if (imminent || braking) return CrashSeverity.minor;
    return CrashSeverity.none;
  }

  Map<String, Object?> toJson() => {
        'timestamp': timestamp.toUtc().toIso8601String(),
        'obstacleDetection': obstacleDetection?.toJson(),
        'airbags': airbags.map((a) => a.toJson()).toList(),
        'brakeAssist': brakeAssist?.toJson(),
        'severity': severity.name,
      };

  factory CrashEvent.fromJson(Map<String, Object?> json) {
    final ts = json['timestamp'];
    if (ts is! String) {
      throw ArgumentError.value(
        ts,
        'timestamp',
        'CrashEvent requires an ISO-8601 String "timestamp"',
      );
    }
    final rawAirbags = (json['airbags'] as List?) ?? const [];
    final obstacle = json['obstacleDetection'];
    final brake = json['brakeAssist'];
    return CrashEvent(
      timestamp: DateTime.parse(ts),
      obstacleDetection: obstacle == null
          ? null
          : ObstacleDetection.fromJson(
              (obstacle as Map).cast<String, Object?>(),
            ),
      airbags: rawAirbags
          .map((e) => AirbagStatus.fromJson((e as Map).cast<String, Object?>()))
          .toList(),
      brakeAssist: brake == null
          ? null
          : BrakeAssistStatus.fromJson((brake as Map).cast<String, Object?>()),
      severity: _severityFromName(json['severity'] as String?),
    );
  }

  static CrashSeverity? _severityFromName(String? name) {
    if (name == null) return null;
    for (final value in CrashSeverity.values) {
      if (value.name == name) return value;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is CrashEvent &&
      other.timestamp == timestamp &&
      other.obstacleDetection == obstacleDetection &&
      _listEquals(other.airbags, airbags) &&
      other.brakeAssist == brakeAssist &&
      other.severity == severity;

  @override
  int get hashCode => Object.hash(
        timestamp,
        obstacleDetection,
        Object.hashAll(airbags),
        brakeAssist,
        severity,
      );

  @override
  String toString() => 'CrashEvent(timestamp: ${timestamp.toIso8601String()}, '
      'severity: $severity, deployedAirbagCount: $deployedAirbagCount)';
}

bool _listEquals(List<AirbagStatus> a, List<AirbagStatus> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
