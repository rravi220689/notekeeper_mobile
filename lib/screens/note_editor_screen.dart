import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/rich_text_editor.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _shareEmailController;
  late String _selectedCategory;
  late List<String> _attachmentPaths;
  bool _isPinned = false;
  bool _isArchived = false;

  final List<String> _categories = [
    'General',
    'Design',
    'Features',
    'Work',
    'Personal'
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _shareEmailController = TextEditingController(text: widget.note?.shareEmail ?? '');
    _selectedCategory = widget.note?.category ?? 'General';
    _attachmentPaths = List.from(widget.note?.attachmentPaths ?? []);
    _isPinned = widget.note?.isPinned ?? false;
    _isArchived = widget.note?.isArchived ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _shareEmailController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null && result.paths.isNotEmpty) {
      setState(() {
        for (var path in result.paths) {
          if (path != null && !_attachmentPaths.contains(path)) {
            _attachmentPaths.add(path);
          }
        }
      });
    }
  }

  void _saveNote() async {
    if (!_formKey.currentState!.validate()) return;

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    final title = _titleController.text.trim().isEmpty ? 'Untitled' : _titleController.text.trim();
    final content = _contentController.text.trim();
    final shareEmail = _shareEmailController.text.trim().isEmpty ? null : _shareEmailController.text.trim();

    if (widget.note == null) {
      final newNote = Note(
        title: title,
        content: content,
        category: _selectedCategory,
        shareEmail: shareEmail,
        attachmentPaths: _attachmentPaths,
        isPinned: _isPinned,
        isArchived: _isArchived,
      );
      await noteProvider.addNote(newNote);
    } else {
      final updatedNote = widget.note!.copyWith(
        title: title,
        content: content,
        category: _selectedCategory,
        shareEmail: shareEmail,
        attachmentPaths: _attachmentPaths,
        isPinned: _isPinned,
        isArchived: _isArchived,
        updatedAt: DateTime.now(),
      );
      await noteProvider.updateNote(updatedNote);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.note == null ? 'Note Created!' : 'Note Updated!'),
          backgroundColor: AppTheme.brandSuccess,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          title: Text(widget.note == null ? 'Create Note' : 'Edit Note'),
          actions: [
            IconButton(
              icon: Icon(
                _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                color: _isPinned ? AppTheme.brandSecondary : null,
              ),
              onPressed: () {
                setState(() {
                  _isPinned = !_isPinned;
                });
              },
              tooltip: 'Toggle Pin',
            ),
            IconButton(
              icon: const Icon(Icons.check, color: AppTheme.brandSuccess),
              onPressed: _saveNote,
              tooltip: 'Save Note',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Input
                GlassCard(
                  child: TextFormField(
                    controller: _titleController,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Note Title...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                      filled: false,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // TinyMCE Style Rich Text Editor Toolbar & Content
                RichTextEditor(
                  controller: _contentController,
                  hintText: 'Write your rich text, notes, code snippets, or documentation...',
                ),

                const SizedBox(height: 16),

                // Category & Options Glass Box
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.category_outlined, size: 20, color: AppTheme.brandPrimary),
                          const SizedBox(width: 8),
                          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          DropdownButton<String>(
                            value: _selectedCategory,
                            underline: const SizedBox(),
                            items: _categories.map((c) {
                              return DropdownMenuItem(value: c, child: Text(c));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedCategory = val);
                            },
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        children: [
                          const Icon(Icons.email_outlined, size: 20, color: AppTheme.brandSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _shareEmailController,
                              decoration: const InputDecoration(
                                hintText: 'Share via Email (optional)...',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                fillColor: Colors.transparent,
                                filled: false,
                                hintStyle: TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Attachments Glass Box
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.attach_file, color: AppTheme.brandPrimary),
                              SizedBox(width: 8),
                              Text('Attachments', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: _pickAttachment,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add File'),
                          ),
                        ],
                      ),
                      if (_attachmentPaths.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            'No files attached yet.',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _attachmentPaths.map((path) {
                            final fileName = path.split(RegExp(r'[/\\]')).last;
                            return Chip(
                              avatar: const Icon(Icons.insert_drive_file, size: 16),
                              label: Text(fileName, style: const TextStyle(fontSize: 12)),
                              onDeleted: () {
                                setState(() {
                                  _attachmentPaths.remove(path);
                                });
                              },
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Save Action Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _saveNote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.brandPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.save_rounded, color: Colors.white),
                    label: Text(
                      widget.note == null ? 'Create Note' : 'Save Changes',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
