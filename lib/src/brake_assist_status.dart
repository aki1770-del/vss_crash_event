/// Active-braking subsystem engagement state at the time of the event.
///
/// Models the `IsEngaged` sensors of VSS `Vehicle.ADAS`:
/// - [absEngaged] ← `ABS.IsEngaged` (Antilock Braking System regulating)
/// - [ebaEngaged] ← `EBA.IsEngaged` (Emergency Brake Assist regulating)
class BrakeAssistStatus {
  /// Whether ABS is currently regulating brake pressure.
  final bool? absEngaged;

  /// Whether Emergency Brake Assist is currently regulating brake pressure.
  final bool? ebaEngaged;

  const BrakeAssistStatus({
    this.absEngaged,
    this.ebaEngaged,
  });

  /// Whether any tracked active-braking subsystem is engaged.
  bool get anyEngaged => (absEngaged ?? false) || (ebaEngaged ?? false);

  Map<String, Object?> toJson() => {
        'absEngaged': absEngaged,
        'ebaEngaged': ebaEngaged,
      };

  factory BrakeAssistStatus.fromJson(Map<String, Object?> json) {
    return BrakeAssistStatus(
      absEngaged: json['absEngaged'] as bool?,
      ebaEngaged: json['ebaEngaged'] as bool?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrakeAssistStatus &&
      other.absEngaged == absEngaged &&
      other.ebaEngaged == ebaEngaged;

  @override
  int get hashCode => Object.hash(absEngaged, ebaEngaged);

  @override
  String toString() =>
      'BrakeAssistStatus(absEngaged: $absEngaged, ebaEngaged: $ebaEngaged)';
}
