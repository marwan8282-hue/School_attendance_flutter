import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../l10n.dart';

Widget buildLogoWidget(String base64Str, double size) {
  if (base64Str.trim().isEmpty) return const SizedBox.shrink();
  try {
    final bytes = Uint8List.fromList(base64Decode(base64Str));
    return Image.memory(
      bytes,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  } catch (_) {
    return const SizedBox.shrink();
  }
}

Widget buildAvatarWidget(String photoBase64, double size) {
  if (photoBase64.trim().isNotEmpty) {
    try {
      final bytes = Uint8List.fromList(base64Decode(photoBase64));
      return ClipOval(
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultAvatar(size),
        ),
      );
    } catch (_) {
      return _defaultAvatar(size);
    }
  }
  return _defaultAvatar(size);
}

Widget _defaultAvatar(double size) {
  return CircleAvatar(
    radius: size / 2,
    backgroundColor: Colors.grey.shade300,
    child: Icon(Icons.person, size: size * 0.65, color: Colors.grey.shade700),
  );
}

Future<bool> showConfirmDialog(
  BuildContext context,
  String lang,
  String title,
  String message,
) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(tr(lang, 'cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(tr(lang, 'ok')),
        ),
      ],
    ),
  );
  return res == true;
}

Widget attendanceButton({
  required String label,
  required bool selected,
  required Color selectedColor,
  Color textColorWhenSelected = Colors.white,
  required VoidCallback onTap,
}) {
  return ElevatedButton(
    style: ElevatedButton.styleFrom(
      minimumSize: const Size(48, 36),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      backgroundColor: selected ? selectedColor : Colors.white,
      foregroundColor: selected ? textColorWhenSelected : Colors.black87,
      side: BorderSide(color: selected ? selectedColor : Colors.grey.shade400),
      elevation: 0,
    ),
    onPressed: onTap,
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
  );
}
