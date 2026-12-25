import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../pin_lock.dart';
import 'pin_dialogs.dart';
import 'ui_helpers.dart';

class ClearDataSection extends StatelessWidget {
  final AppController c;
  final String lang;
  final VoidCallback onCleared;
  const ClearDataSection({
    super.key,
    required this.c,
    required this.lang,
    required this.onCleared,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Divider(),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              lang,
              'Clear All Data',
              'This will delete ALL groups, students and attendance. This cannot be undone. Continue?',
            );
            if (!ok) return;
            await c.clearAllData();
            onCleared();
          },
          icon: const Icon(Icons.delete_forever, color: Colors.red),
          label: const Text(
            'Clear All Data (Start Fresh)',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}

class LockSection extends StatelessWidget {
  final bool hasPin;
  final void Function(bool) setHasPin;
  const LockSection({
    super.key,
    required this.hasPin,
    required this.setHasPin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Divider(),
        const SizedBox(height: 6),
        const Text('App Lock (PIN)', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        if (!hasPin)
          OutlinedButton.icon(
            onPressed: () async {
              final pin = await askNewPin(context);
              if (pin != null && pin.isNotEmpty) {
                await PinService.setPin(pin);
                setHasPin(true);
              }
            },
            icon: const Icon(Icons.lock),
            label: const Text('Set PIN'),
          )
        else ...[
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await verifyCurrentPin(context);
              if (!ok) return;
              final pin = await askNewPin(context);
              if (pin != null && pin.isNotEmpty) {
                await PinService.setPin(pin);
              }
            },
            icon: const Icon(Icons.lock_reset),
            label: const Text('Change PIN'),
          ),
          TextButton.icon(
            onPressed: () async {
              final ok = await verifyCurrentPin(context);
              if (!ok) return;
              await PinService.removePin();
              setHasPin(false);
            },
            icon: const Icon(Icons.lock_open, color: Colors.red),
            label: const Text('Remove PIN', style: TextStyle(color: Colors.red)),
          ),
        ],
      ],
    );
  }
}
