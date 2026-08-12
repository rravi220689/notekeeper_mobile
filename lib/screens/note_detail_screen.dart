import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'note_editor_screen.dart';

class NoteDetailScreen extends StatelessWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formattedDate = DateFormat('MMMM dd, yyyy · hh:mm a').format(note.updatedAt);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppTheme.darkAppBgStart, AppTheme.darkAppBgEnd]
              : [AppTheme.lightAppBgStart, AppTheme.lightAppBgEnd],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Note Details'),
          actions: [
            IconButton(
              icon: Icon(
                note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                color: note.isPinned ? AppTheme.brandSecondary : null,
              ),
              onPressed: () => noteProvider.togglePin(note),
              tooltip: note.isPinned ? 'Unpin' : 'Pin',
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppTheme.brandPrimary),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
                );
              },
              tooltip: 'Edit Note',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.brandDanger),
              onPressed: () {
                noteProvider.moveToTrash(note);
                Navigator.pop(context);
              },
              tooltip: 'Move to Trash',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Content Card
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Badges
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            note.title.isEmpty ? 'Untitled' : note.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (note.isPinned)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.brandSecondary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.push_pin, size: 14, color: AppTheme.brandSecondary),
                                SizedBox(width: 4),
                                Text(
                                  'Pinned',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.brandSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Timestamp & Category Meta
                    Row(
                      children: [
                        Text(
                          formattedDate,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.brandPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            note.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.brandPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 24),

                    // Formatted Markdown Content Body
                    MarkdownBody(
                      data: note.content,
                      selectable: true,
                      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                        p: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: isDark ? AppTheme.darkTextMain : AppTheme.lightTextMain,
                        ),
                        blockquoteDecoration: BoxDecoration(
                          color: AppTheme.brandPrimary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: const Border(
                            left: BorderSide(color: AppTheme.brandSecondary, width: 4),
                          ),
                        ),
                        code: TextStyle(
                          backgroundColor: isDark ? Colors.white10 : Colors.black12,
                          fontSize: 13,
                        ),
                        codeblockDecoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    if (note.shareEmail != null && note.shareEmail!.isNotEmpty) ...[
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.share, size: 16, color: AppTheme.brandSecondary),
                          const SizedBox(width: 6),
                          Text(
                            'Shared with: ${note.shareEmail}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.brandSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Attachments Card
              if (note.attachmentPaths.isNotEmpty)
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.attach_file, color: AppTheme.brandPrimary),
                          const SizedBox(width: 8),
                          Text(
                            'Attachments (${note.attachmentPaths.length})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: note.attachmentPaths.map((path) {
                          final fileName = path.split(RegExp(r'[/\\]')).last;
                          return Chip(
                            avatar: const Icon(Icons.insert_drive_file, size: 16),
                            label: Text(fileName, style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
