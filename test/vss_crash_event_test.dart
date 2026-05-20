import 'package:test/test.dart';
import 'package:vss_crash_event/vss_crash_event.dart';

void main() {
  group('ObstacleWarningType', () {
    test('round-trips VSS allowed values', () {
      for (final type in ObstacleWarningType.values) {
        expect(ObstacleWarningType.fromVss(type.vssValue), type);
      }
    });

    test('unknown and null resolve to null', () {
      expect(ObstacleWarningType.fromVss('NOT_A_VALUE'), isNull);
      expect(ObstacleWarningType.fromVss(null), isNull);
    });
  });

  group('ObstacleDetection', () {
    test('rejects negative distance and time gap', () {
      expect(() => ObstacleDetection(distanceMeters: -1), throwsArgumentError);
      expect(() => ObstacleDetection(timeGapMs: -5), throwsArgumentError);
    });

    test('isImpactImminent honours threshold and null gap', () {
      expect(ObstacleDetection(timeGapMs: 500).isImpactImminent(), isTrue);
      expect(ObstacleDetection(timeGapMs: 1500).isImpactImminent(), isFalse);
      expect(
        ObstacleDetection(timeGapMs: 1500).isImpactImminent(thresholdMs: 2000),
        isTrue,
      );
      expect(ObstacleDetection().isImpactImminent(), isFalse);
    });

    test('JSON round-trip', () {
      final od = ObstacleDetection(
        distanceMeters: 12.5,
        timeGapMs: 800,
        warningType: ObstacleWarningType.crossTraffic,
      );
      expect(ObstacleDetection.fromJson(od.toJson()), od);
    });
  });

  group('BrakeAssistStatus', () {
    test('anyEngaged', () {
      expect(const BrakeAssistStatus().anyEngaged, isFalse);
      expect(const BrakeAssistStatus(absEngaged: true).anyEngaged, isTrue);
      expect(const BrakeAssistStatus(ebaEngaged: true).anyEngaged, isTrue);
    });

    test('JSON round-trip', () {
      const bas = BrakeAssistStatus(absEngaged: true, ebaEngaged: false);
      expect(BrakeAssistStatus.fromJson(bas.toJson()), bas);
    });
  });

  group('AirbagStatus', () {
    test('JSON round-trip', () {
      const a = AirbagStatus(
        position: 'Row1.Pos1',
        isEnabled: true,
        isDeployed: true,
      );
      expect(AirbagStatus.fromJson(a.toJson()), a);
    });

    test('fromJson requires String position', () {
      expect(
        () => AirbagStatus.fromJson(const {'position': 42}),
        throwsArgumentError,
      );
    });
  });

  group('CrashEvent.classifySeverity', () {
    test('none when no indicators', () {
      expect(CrashEvent.classifySeverity(), CrashSeverity.none);
    });

    test('minor on imminent impact or braking', () {
      expect(
        CrashEvent.classifySeverity(
          obstacleDetection: ObstacleDetection(timeGapMs: 300),
        ),
        CrashSeverity.minor,
      );
      expect(
        CrashEvent.classifySeverity(
          brakeAssist: const BrakeAssistStatus(ebaEngaged: true),
        ),
        CrashSeverity.minor,
      );
    });

    test('moderate on single deployment', () {
      expect(
        CrashEvent.classifySeverity(
          airbags: const [AirbagStatus(position: 'Row1.Pos1', isDeployed: true)],
        ),
        CrashSeverity.moderate,
      );
    });

    test('severe on multiple deployments', () {
      expect(
        CrashEvent.classifySeverity(
          airbags: const [
            AirbagStatus(position: 'Row1.Pos1', isDeployed: true),
            AirbagStatus(position: 'Row1.Pos2', isDeployed: true),
          ],
        ),
        CrashSeverity.severe,
      );
    });

    test('severe on deployment with imminent impact', () {
      expect(
        CrashEvent.classifySeverity(
          obstacleDetection: ObstacleDetection(timeGapMs: 100),
          airbags: const [AirbagStatus(position: 'Row1.Pos1', isDeployed: true)],
        ),
        CrashSeverity.severe,
      );
    });
  });

  group('CrashEvent', () {
    final base = DateTime.utc(2026, 5, 20, 9, 30);

    test('derives severity when not supplied', () {
      final event = CrashEvent(
        timestamp: base,
        airbags: const [AirbagStatus(position: 'Row1.Pos1', isDeployed: true)],
      );
      expect(event.severity, CrashSeverity.moderate);
      expect(event.deployedAirbagCount, 1);
    });

    test('explicit severity override is honoured', () {
      final event = CrashEvent(
        timestamp: base,
        severity: CrashSeverity.severe,
      );
      expect(event.severity, CrashSeverity.severe);
    });

    test('airbags list is unmodifiable', () {
      final event = CrashEvent(timestamp: base);
      expect(
        () => event.airbags.add(
          const AirbagStatus(position: 'Row1.Pos1'),
        ),
        throwsUnsupportedError,
      );
    });

    test('full JSON round-trip preserves equality', () {
      final event = CrashEvent(
        timestamp: base,
        obstacleDetection: ObstacleDetection(
          distanceMeters: 3.2,
          timeGapMs: 250,
          warningType: ObstacleWarningType.blindSpot,
        ),
        airbags: const [
          AirbagStatus(position: 'Row1.Pos1', isEnabled: true, isDeployed: true),
          AirbagStatus(position: 'Row1.Pos2', isEnabled: true, isDeployed: false),
        ],
        brakeAssist: const BrakeAssistStatus(absEngaged: true, ebaEngaged: true),
      );
      final decoded = CrashEvent.fromJson(event.toJson());
      expect(decoded, event);
      expect(decoded.severity, event.severity);
    });

    test('timestamp serialized as UTC ISO-8601', () {
      final event = CrashEvent(timestamp: base);
      expect(event.toJson()['timestamp'], '2026-05-20T09:30:00.000Z');
    });

    test('fromJson requires timestamp', () {
      expect(
        () => CrashEvent.fromJson(const {}),
        throwsArgumentError,
      );
    });
  });
}
