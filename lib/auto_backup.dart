import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

class AutoBackupEntry {
  final String path;
  final String fileName;
  final int sizeBytes;
  final DateTime modifiedAt;

  AutoBackupEntry({
    required this.path,
    required this.fileName,
    required this.sizeBytes,
    required this.modifiedAt,
  });
}

class AutoBackupService {
  static const int maxBackups = 30;

  static Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}auto_backups');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<File?> save(String jsonData) async {
    if (kIsWeb) return null;
    try {
      final dir = await _dir();
      final now = DateTime.now();
      final name =
          'auto_${now.year.toString().padLeft(4, '0')}'
          '${now.month.toString().padLeft(2, '0')}'
          '${now.day.toString().padLeft(2, '0')}_'
          '${now.hour.toString().padLeft(2, '0')}'
          '${now.minute.toString().padLeft(2, '0')}'
          '${now.second.toString().padLeft(2, '0')}.json';
      final file = File('${dir.path}${Platform.pathSeparator}$name');
      await file.writeAsString(jsonData, flush: true);
      await _prune(dir);
      return file;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _prune(Directory dir) async {
    try {
      final entries = <File>[];
      await for (final e in dir.list()) {
        if (e is File && e.path.endsWith('.json')) entries.add(e);
      }
      if (entries.length <= maxBackups) return;
      entries.sort((a, b) => a.statSync().modified.compareTo(b.statSync().modified));
      final toDelete = entries.length - maxBackups;
      for (int i = 0; i < toDelete; i++) {
        try {
          await entries[i].delete();
        } catch (_) {}
      }
    } catch (_) {}
  }

  static Future<List<AutoBackupEntry>> list() async {
    if (kIsWeb) return [];
    try {
      final dir = await _dir();
      final entries = <AutoBackupEntry>[];
      await for (final e in dir.list()) {
        if (e is File && e.path.endsWith('.json')) {
          final stat = await e.stat();
          final fileName = e.uri.pathSegments.isNotEmpty ? e.uri.pathSegments.last : '';
          entries.add(AutoBackupEntry(
            path: e.path,
            fileName: fileName,
            sizeBytes: stat.size,
            modifiedAt: stat.modified,
          ));
        }
      }
      entries.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return entries;
    } catch (_) {
      return [];
    }
  }

  static Future<String?> read(String path) async {
    if (kIsWeb) return null;
    try {
      return await File(path).readAsString();
    } catch (_) {
      return null;
    }
  }
}
