/// Deployment state of a single airbag at a seat position.
///
/// Models VSS `Vehicle.Cabin.Seat.Row{N}.Pos{M}.Airbag`:
/// - [isEnabled] ← `IsEnabled` (boolean sensor)
/// - [isDeployed] ← `IsDeployed` (boolean sensor)
///
/// [position] is the seat identifier this airbag belongs to (e.g.
/// `Row1.Pos1`). The package does not prescribe a seat-naming scheme; pass the
/// VSS seat path segment your data source uses.
class AirbagStatus {
  /// Seat position identifier this airbag is mounted at.
  final String position;

  /// Whether the airbag is armed/enabled.
  final bool? isEnabled;

  /// Whether the airbag has deployed.
  final bool? isDeployed;

  const AirbagStatus({
    required this.position,
    this.isEnabled,
    this.isDeployed,
  });

  Map<String, Object?> toJson() => {
        'position': position,
        'isEnabled': isEnabled,
        'isDeployed': isDeployed,
      };

  factory AirbagStatus.fromJson(Map<String, Object?> json) {
    final position = json['position'];
    if (position is! String) {
      throw ArgumentError.value(
        position,
        'position',
        'AirbagStatus requires a String "position"',
      );
    }
    return AirbagStatus(
      position: position,
      isEnabled: json['isEnabled'] as bool?,
      isDeployed: json['isDeployed'] as bool?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AirbagStatus &&
      other.position == position &&
      other.isEnabled == isEnabled &&
      other.isDeployed == isDeployed;

  @override
  int get hashCode => Object.hash(position, isEnabled, isDeployed);

  @override
  String toString() => 'AirbagStatus(position: $position, '
      'isEnabled: $isEnabled, isDeployed: $isDeployed)';
}
