import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinService {
  static final ValueNotifier<int> versionNotifier = ValueNotifier(0);

  static const String _key = 'app_pin_hash';

  static String _hash(String pin) {
    final salt = 'school_attendance_salt_v1';
    var hash = 0;
    for (final c in '$salt:$pin'.codeUnits) {
      hash = ((hash * 31) + c) & 0x7fffffff;
    }
    return hash.toRadixString(16);
  }

  static Future<bool> hasPin() async {
    final p = await SharedPreferences.getInstance();
    final v = p.getString(_key);
    return v != null && v.isNotEmpty;
  }

  static Future<void> setPin(String pin) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, _hash(pin));
    versionNotifier.value++;
  }

  static Future<void> removePin() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
    versionNotifier.value++;
  }

  static Future<bool> verify(String pin) async {
    final p = await SharedPreferences.getInstance();
    final stored = p.getString(_key);
    return stored != null && stored == _hash(pin);
  }
}

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  const PinLockScreen({super.key, required this.onUnlocked});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final TextEditingController _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _ctrl.text.trim();
    if (pin.length < 4) {
      setState(() => _error = 'Enter 4-digit PIN');
      return;
    }
    final ok = await PinService.verify(pin);
    if (ok) {
      widget.onUnlocked();
    } else {
      setState(() {
        _error = 'Wrong PIN';
        _ctrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, size: 56, color: Colors.teal),
                const SizedBox(height: 16),
                const Text(
                  'Enter PIN',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ctrl,
                  autofocus: true,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, letterSpacing: 8),
                  decoration: InputDecoration(
                    errorText: _error,
                    counterText: '',
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Unlock'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
