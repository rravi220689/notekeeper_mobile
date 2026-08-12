import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/note_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/app_drawer.dart';
import 'note_editor_screen.dart';
import 'note_detail_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'General',
    'Design',
    'Features',
    'Work',
    'Personal'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getViewTitle(NoteViewMode mode) {
    switch (mode) {
      case NoteViewMode.workspace:
        return 'Personal Workspace';
      case NoteViewMode.pinned:
        return 'Pinned Notes';
      case NoteViewMode.archived:
        return 'Archived Notes';
      case NoteViewMode.trash:
        return 'Trash Bin';
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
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
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: Text(_getViewTitle(noteProvider.currentViewMode)),
          actions: [
            IconButton(
              icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.wb_sunny_rounded
                    : Icons.nightlight_round,
              ),
              onPressed: () => themeProvider.toggleTheme(),
              tooltip: 'Toggle Dark Mode',
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: AppTheme.brandDanger),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    title: const Text('Sign Out'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.brandDanger,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          Navigator.of(ctx).pop();
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          await authProvider.logout();
                        },
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
              },
              tooltip: 'Logout',
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => noteProvider.loadNotes(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Search Bar Box
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: AppTheme.brandPrimary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => noteProvider.setSearchQuery(val),
                          decoration: const InputDecoration(
                            hintText: 'Search notes by title or content...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            noteProvider.setSearchQuery('');
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Dashboard Statistics Row
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.9,
                  children: [
                    StatCard(
                      icon: Icons.push_pin_rounded,
                      iconColor: AppTheme.brandPrimary,
                      value: '${noteProvider.stats['pinned'] ?? 0}',
                      label: 'Pinned',
                      onTap: () => noteProvider.setViewMode(NoteViewMode.pinned),
                    ),
                    StatCard(
                      icon: Icons.history_rounded,
                      iconColor: AppTheme.brandSuccess,
                      value: '${noteProvider.stats['today'] ?? 0}',
                      label: 'Today',
                    ),
                    StatCard(
                      icon: Icons.attach_file_rounded,
                      iconColor: AppTheme.brandSecondary,
                      value: '${noteProvider.stats['assets'] ?? 0}',
                      label: 'Assets',
                    ),
                    StatCard(
                      icon: Icons.description_rounded,
                      iconColor: AppTheme.brandDanger,
                      value: '${noteProvider.stats['total'] ?? 0}',
                      label: 'Total',
                      onTap: () => noteProvider.setViewMode(NoteViewMode.workspace),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Category Filter Pills
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = noteProvider.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (_) => noteProvider.setCategory(cat),
                          selectedColor: AppTheme.brandPrimary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Note Cards Grid / List
                if (noteProvider.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (noteProvider.notes.isEmpty)
                  _buildEmptyState(context, noteProvider)
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: noteProvider.notes.length,
                    itemBuilder: (context, index) {
                      final note = noteProvider.notes[index];
                      return _buildNoteCard(context, note, noteProvider, isDark);
                    },
                  ),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
            );
          },
          backgroundColor: AppTheme.brandPrimary,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'New Note',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, NoteProvider noteProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60.0),
        child: Column(
          children: [
            Icon(
              Icons.article_outlined,
              size: 64,
              color: AppTheme.brandPrimary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No entries found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Your workspace is clear. Start capturing your thoughts.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.brandPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Create Note', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard(
    BuildContext context,
    dynamic note,
    NoteProvider noteProvider,
    bool isDark,
  ) {
    final formattedDate = DateFormat('MMM dd, yyyy').format(note.updatedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title.isEmpty ? 'Untitled' : note.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (note.isPinned)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.push_pin, size: 18, color: AppTheme.brandSecondary),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note.content,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.brandSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (note.attachmentPaths.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.attach_file, size: 14, color: AppTheme.brandAccent),
                  Text(
                    ' ${note.attachmentPaths.length}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.brandAccent),
                  ),
                ],
                const Spacer(),

                // Action Buttons
                if (noteProvider.currentViewMode == NoteViewMode.trash) ...[
                  IconButton(
                    icon: const Icon(Icons.restore_from_trash, size: 20, color: AppTheme.brandSuccess),
                    onPressed: () => noteProvider.restoreFromTrash(note),
                    tooltip: 'Restore',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, size: 20, color: AppTheme.brandDanger),
                    onPressed: () => noteProvider.deletePermanently(note.id!),
                    tooltip: 'Delete Forever',
                  ),
                ] else ...[
                  IconButton(
                    icon: Icon(
                      note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                      size: 18,
                      color: AppTheme.brandSecondary,
                    ),
                    onPressed: () => noteProvider.togglePin(note),
                    tooltip: note.isPinned ? 'Unpin' : 'Pin',
                  ),
                  IconButton(
                    icon: Icon(
                      note.isArchived ? Icons.unarchive : Icons.archive_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
                    onPressed: () => noteProvider.toggleArchive(note),
                    tooltip: note.isArchived ? 'Unarchive' : 'Archive',
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.brandPrimary),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NoteEditorScreen(note: note),
                        ),
                      );
                    },
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.brandDanger),
                    onPressed: () => noteProvider.moveToTrash(note),
                    tooltip: 'Move to Trash',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
