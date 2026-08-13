import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../screens/settings_screen.dart';
import '../screens/diagnostics_screen.dart';
import '../screens/admin_panel_screen.dart';
import '../screens/offline_config_screen.dart';
import '../screens/notes_list_screen.dart';
import '../screens/login_screen.dart';
import '../services/export_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppTheme.brandDanger),
            SizedBox(width: 10),
            Text('Sign Out'),
          ],
        ),
        content: const Text('Are you sure you want to log out of your session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandDanger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glassBg = isDark ? AppTheme.darkGlassBg : AppTheme.lightGlassBg;

    final initial = authProvider.userName.isNotEmpty
        ? authProvider.userName[0].toUpperCase()
        : 'U';

    return Drawer(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Container(
            color: glassBg,
            child: SafeArea(
              child: Column(
                children: [
                  // Brand Header
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: AppTheme.blueGlassHeaderGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.brandPrimary.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.description, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [AppTheme.brandPrimary, AppTheme.brandSecondary],
                          ).createShader(bounds),
                          child: const Text(
                            'NoteKeeper',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(indent: 20, endIndent: 20),

                  // Navigation Links
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      children: [
                        _buildNavItem(
                          context,
                          icon: Icons.space_dashboard_rounded,
                          title: 'Workspace',
                          count: noteProvider.stats['total'],
                          isSelected: noteProvider.currentViewMode == NoteViewMode.workspace,
                          onTap: () {
                            noteProvider.setViewMode(NoteViewMode.workspace);
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const NotesListScreen()),
                              (route) => false,
                            );
                          },
                        ),
                        _buildNavItem(
                          context,
                          icon: Icons.push_pin_rounded,
                          title: 'Pinned Notes',
                          count: noteProvider.stats['pinned'],
                          isSelected: noteProvider.currentViewMode == NoteViewMode.pinned,
                          onTap: () {
                            noteProvider.setViewMode(NoteViewMode.pinned);
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const NotesListScreen()),
                              (route) => false,
                            );
                          },
                        ),
                        _buildNavItem(
                          context,
                          icon: Icons.archive_rounded,
                          title: 'Archived',
                          count: noteProvider.stats['archived'],
                          isSelected: noteProvider.currentViewMode == NoteViewMode.archived,
                          onTap: () {
                            noteProvider.setViewMode(NoteViewMode.archived);
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const NotesListScreen()),
                              (route) => false,
                            );
                          },
                        ),
                        _buildNavItem(
                          context,
                          icon: Icons.delete_outline_rounded,
                          title: 'Trash Bin',
                          count: noteProvider.stats['trash'],
                          isSelected: noteProvider.currentViewMode == NoteViewMode.trash,
                          onTap: () {
                            noteProvider.setViewMode(NoteViewMode.trash);
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const NotesListScreen()),
                              (route) => false,
                            );
                          },
                        ),

                        _buildNavItem(
                          context,
                          icon: Icons.table_chart_rounded,
                          title: 'Export Notes (Excel/CSV)',
                          onTap: () async {
                            Navigator.pop(context);
                            final notes = noteProvider.notes;
                            final csvData = ExportService.generateCsv(notes);
                            final file = await ExportService.saveExportFile(csvData, 'csv');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Notes exported to Excel CSV format: ${file.path}'),
                                  backgroundColor: AppTheme.brandSuccess,
                                ),
                              );
                            }
                          },
                        ),
                        _buildNavItem(
                          context,
                          icon: Icons.tune_rounded,
                          title: 'Offline Configuration',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const OfflineConfigScreen()),
                            );
                          },
                        ),

                        const SizedBox(height: 16),
                        const Divider(indent: 10, endIndent: 10),
                        const SizedBox(height: 8),

                        if (authProvider.isAdmin)
                          _buildNavItem(
                            context,
                            icon: Icons.admin_panel_settings_rounded,
                            title: 'Admin Control Panel',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
                              );
                            },
                          ),
                        _buildNavItem(
                          context,
                          icon: Icons.settings_rounded,
                          title: 'Settings & Sync',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SettingsScreen()),
                            );
                          },
                        ),
                        _buildNavItem(
                          context,
                          icon: Icons.healing_rounded,
                          title: 'Diagnostics',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DiagnosticsScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Authenticated User Profile & Logout Container
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppTheme.darkGlassBorder : AppTheme.lightGlassBorder,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.brandPrimary.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppTheme.brandPrimary,
                              radius: 20,
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authProvider.userName.isNotEmpty
                                        ? authProvider.userName
                                        : 'Authenticated User',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    authProvider.userEmail.isNotEmpty
                                        ? authProvider.userEmail
                                        : 'user@notekeeper.com',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.brandSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: authProvider.isApiConnected
                                              ? AppTheme.brandSuccess
                                              : Colors.amber,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        authProvider.isApiConnected
                                            ? 'API Connected (JWT)'
                                            : 'Offline Local Session',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: authProvider.isApiConnected
                                              ? AppTheme.brandSuccess
                                              : Colors.amber,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showLogoutDialog(context),
                            icon: const Icon(Icons.logout_rounded, size: 16, color: AppTheme.brandDanger),
                            label: const Text(
                              'Logout',
                              style: TextStyle(
                                color: AppTheme.brandDanger,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              side: BorderSide(
                                color: AppTheme.brandDanger.withValues(alpha: 0.4),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    int? count,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: isSelected
            ? AppTheme.brandPrimary
            : Colors.transparent,
        leading: Icon(
          icon,
          color: isSelected
              ? Colors.white
              : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: isSelected
                ? Colors.white
                : (isDark ? AppTheme.darkTextMain : AppTheme.lightTextMain),
          ),
        ),
        trailing: count != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white24
                      : (isDark ? Colors.white10 : Colors.black12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? AppTheme.darkTextMain : AppTheme.lightTextMain),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
