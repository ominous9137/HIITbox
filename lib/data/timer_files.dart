import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:share_plus/share_plus.dart';

const _fileName = 'hiitbox-timers.json';

/// Leest timers uit een bestand van HIITbox of OpenHIIT.
List<WorkoutTimer> decodeTimers(String content) => [
      for (final json in jsonDecode(content) as List)
        WorkoutTimer.fromJson(json as Map<String, dynamic>),
    ];

String encodeTimers(List<WorkoutTimer> timers) => jsonEncode([
      for (final timer in timers) timer.toJson(),
    ]);

Uint8List _encodeBytes(List<WorkoutTimer> timers) =>
    utf8.encode(encodeTimers(timers));

/// Laat een bestand kiezen. Geeft niets terug als je annuleert.
Future<List<WorkoutTimer>?> pickTimers() async {
  final files = await FilePicker.pickFiles(
      type: FileType.custom, allowedExtensions: ['json', 'txt']);
  final path = files.isEmpty ? null : files.first.path;
  return path == null ? null : decodeTimers(await File(path).readAsString());
}

/// Geeft terug of het bestand bewaard is.
Future<bool> saveTimers(List<WorkoutTimer> timers) async {
  final path = await FilePicker.saveFile(
      fileName: _fileName, bytes: _encodeBytes(timers));
  return path != null;
}

/// Geeft terug of je de timers echt gedeeld hebt.
Future<bool> shareTimers(List<WorkoutTimer> timers) async {
  final file = XFile.fromData(_encodeBytes(timers),
      mimeType: 'application/json', name: _fileName);
  final result = await SharePlus.instance
      .share(ShareParams(files: [file], fileNameOverrides: [_fileName]));
  return result.status == ShareResultStatus.success;
}
