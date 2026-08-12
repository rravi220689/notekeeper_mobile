import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/note.dart';

class ExportService {
  /// Export notes to CSV / Excel compatible text format
  static String generateCsv(List<Note> notes) {
    final StringBuffer buffer = StringBuffer();
    // CSV Header row (Excel compatible)
    buffer.writeln('ID,Title,Category,IsPinned,IsArchived,IsDeleted,ShareEmail,CreatedAt,UpdatedAt,Content');

    for (final note in notes) {
      final id = note.id ?? '';
      final title = _escapeCsv(note.title);
      final category = _escapeCsv(note.category);
      final isPinned = note.isPinned ? 'YES' : 'NO';
      final isArchived = note.isArchived ? 'YES' : 'NO';
      final isDeleted = note.isDeleted ? 'YES' : 'NO';
      final shareEmail = _escapeCsv(note.shareEmail ?? '');
      final createdAt = note.createdAt.toIso8601String();
      final updatedAt = note.updatedAt.toIso8601String();
      final content = _escapeCsv(note.content);

      buffer.writeln('$id,"$title","$category",$isPinned,$isArchived,$isDeleted,"$shareEmail","$createdAt","$updatedAt","$content"');
    }

    return buffer.toString();
  }

  /// Export notes to formatted JSON file
  static String generateJson(List<Note> notes) {
    final list = notes.map((n) => n.toMap()).toList();
    return const JsonEncoder.withIndent('  ').convert(list);
  }

  static String _escapeCsv(String input) {
    return input.replaceAll('"', '""').replaceAll('\n', ' ');
  }

  /// Save exported file to local downloads / documents directory
  static Future<File> saveExportFile(String content, String extension) async {
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${dir.path}/notekeeper_export_$timestamp.$extension';
    final file = File(filePath);
    await file.writeAsString(content);
    return file;
  }
}
