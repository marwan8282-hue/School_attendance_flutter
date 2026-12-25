import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../pin_lock.dart';

Future<String?> askNewPin(BuildContext context) async {
  final c1 = TextEditingController();
  final c2 = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Set PIN'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: c1,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'New PIN (4-6 digits)', counterText: ''),
            ),
            TextField(
              controller: c2,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Confirm PIN', counterText: ''),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final p1 = c1.text.trim();
            final p2 = c2.text.trim();
            if (p1.length < 4) {
              ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('PIN must be at least 4 digits')));
              return;
            }
            if (p1 != p2) {
              ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('PINs do not match')));
              return;
            }
            Navigator.of(ctx).pop(p1);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

Future<bool> verifyCurrentPin(BuildContext context) async {
  final c1 = TextEditingController();
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Enter current PIN'),
      content: SizedBox(
        width: 280,
        child: TextField(
          controller: c1,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(counterText: ''),
          autofocus: true,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            final ok = await PinService.verify(c1.text.trim());
            if (ctx.mounted) Navigator.of(ctx).pop(ok);
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
  return result == true;
}
