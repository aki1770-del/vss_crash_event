/// Obstacle warning category.
///
/// Mirrors the `allowed` value set of VSS
/// `Vehicle.ADAS.ObstacleDetection.WarningType` (string sensor).
enum ObstacleWarningType {
  /// Object detection warning not further categorized.
  undefined('UNDEFINED'),

  /// Detected object is on an indirect trajectory that may intersect.
  crossTraffic('CROSS_TRAFFIC'),

  /// Detected object may not be in driver line of sight, including mirrors.
  blindSpot('BLIND_SPOT');

  const ObstacleWarningType(this.vssValue);

  /// The verbatim VSS `allowed` string for this value.
  final String vssValue;

  /// Resolves a VSS `WarningType` string to its enum value.
  ///
  /// Returns `null` for unknown or null input rather than throwing, so callers
  /// can treat unrecognized vocabulary as "no categorized warning".
  static ObstacleWarningType? fromVss(String? value) {
    if (value == null) return null;
    for (final type in ObstacleWarningType.values) {
      if (type.vssValue == value) return type;
    }
    return null;
  }
}

/// Derived severity classification for a crash event.
///
/// NOT a native VSS signal. VSS exposes the underlying sensor primitives
/// (airbag deployment, time-to-impact, brake-assist engagement); this
/// classification is computed from them by `CrashEvent.classifySeverity` and is
/// provided as a convenience for edge developers. Treat it as advisory.
enum CrashSeverity {
  /// No impact indicators present.
  none,

  /// Impact imminent or brake-assist engaged, no deployment yet.
  minor,

  /// At least one airbag deployed.
  moderate,

  /// Multiple airbags deployed, or deployment with imminent impact.
  severe,
}
