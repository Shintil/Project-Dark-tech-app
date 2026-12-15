import 'package:material_ui/material_ui.dart';

/// Sent to the Pico to stop every finger at once (no number = all servos).
const releaseCommand = 'stop';

class FingerCommand {
  const FingerCommand({required this.icon, required this.label, this.servo});
  final IconData icon;
  final String label;

  /// Servo number on the Pico (1-3). null = the "stop all" tile.
  final int? servo;
}

// servo 1 = pointer, 2 = middle, 3 = ring + pinkie (change if wired differently)
const fingerCommands = [
  FingerCommand(icon: Icons.touch_app, label: 'Wijsvinger', servo: 1),
  FingerCommand(icon: Icons.touch_app, label: 'Middelvinger', servo: 2),
  FingerCommand(icon: Icons.touch_app, label: 'Ring + pink', servo: 3),
  FingerCommand(icon: Icons.stop_circle, label: 'Stop alles'),
];