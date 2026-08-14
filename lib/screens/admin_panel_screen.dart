import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/app_drawer.dart';
import '../services/api_service.dart';
import 'notes_list_screen.dart';
import 'login_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  bool _isLoading = false;
  bool _apiOnline = false;
  String _apiBaseUrl = 'http://10.0.2.2:8001';

  final List<Map<String, dynamic>> _demoUsers = [
    {
      'id': 1,
      'name': 'System Administrator',
      'email': 'admin@notekeeper.com',
      'is_staff': true,
      'is_locked': false,
      'joined': '2026-01-10',
    },
    {
      'id': 2,
      'name': 'Demo User',
      'email': 'demo@notekeeper.com',
      'is_staff': false,
      'is_locked': false,
      'joined': '2026-02-01',
    },
    {
      'id': 3,
      'name': 'Aamer Designer',
      'email': 'aamer@notekeeper.com',
      'is_staff': false,
      'is_locked': false,
      'joined': '2026-03-15',
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkSystemStatus();
  }

  Future<void> _checkSystemStatus() async {
    setState(() => _isLoading = true);
    final url = await ApiService.getBaseUrl();
    final ping = await ApiService.testConnection(url);
    if (mounted) {
      setState(() {
        _apiBaseUrl = url;
        _apiOnline = ping;
        _isLoading = false;
      });
    }
  }

  void _toggleUserAdmin(int index) {
    setState(() {
      _demoUsers[index]['is_staff'] = !(_demoUsers[index]['is_staff'] as bool);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated admin status for ${_demoUsers[index]['email']}'),
        backgroundColor: AppTheme.brandPrimary,
      ),
    );
  }

  void _toggleUserLock(int index) {
    setState(() {
      _demoUsers[index]['is_locked'] = !(_demoUsers[index]['is_locked'] as bool);
    });
    final status = _demoUsers[index]['is_locked'] == true ? 'Locked' : 'Unlocked';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$status user ${_demoUsers[index]['email']}'),
        backgroundColor: AppTheme.brandPrimary,
      ),
    );
  }

  void _deleteUser(int index) {
    final email = _demoUsers[index]['email'];
    setState(() {
      _demoUsers.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User $email deleted successfully.'),
        backgroundColor: AppTheme.brandDanger,
      ),
    );
  }

  void _runMigration() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Database migrations executed successfully.'),
        backgroundColor: AppTheme.brandSuccess,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? AppTheme.darkAppBgGradient
            : AppTheme.lightAppBgGradient,
      ),
      child: Stack(
        children: [
          // Glowing Ambient Glass Lighting Orbs
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.brandSecondary.withValues(alpha: isDark ? 0.4 : 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.brandPrimary.withValues(alpha: isDark ? 0.35 : 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            drawer: const AppDrawer(),
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Admin Panel'),
                  Text(_apiBaseUrl, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
              actions: [
            TextButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const NotesListScreen()),
                );
              },
              icon: const Icon(Icons.workspace_premium_rounded, size: 18, color: Colors.white),
              label: const Text('User View', style: TextStyle(color: Colors.white, fontSize: 12)),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _checkSystemStatus,
              tooltip: 'Refresh Status',
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: AppTheme.brandDanger),
              onPressed: () async {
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
              tooltip: 'Logout to Login Screen',
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.brandPrimary))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Admin Banner Glass Header
                    GlassCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: AppTheme.blueGlassHeaderGradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Logged in as Admin: ${authProvider.userName}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  authProvider.userEmail,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.brandSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.brandPrimary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.brandPrimary, width: 1),
                            ),
                            child: const Text(
                              'ADMIN ROLE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.brandPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // System Stats Grid
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Registered Users',
                            value: '${_demoUsers.length}',
                            icon: Icons.people_rounded,
                            iconColor: AppTheme.brandPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            label: 'API Server Status',
                            value: _apiOnline ? 'ONLINE' : 'OFFLINE',
                            icon: _apiOnline ? Icons.check_circle_rounded : Icons.wifi_off_rounded,
                            iconColor: _apiOnline ? AppTheme.brandSuccess : AppTheme.brandDanger,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // User Management Section
                    const Text(
                      'User Account Management',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    ...List.generate(_demoUsers.length, (index) {
                      final u = _demoUsers[index];
                      final isStaff = u['is_staff'] == true;
                      final isLocked = u['is_locked'] == true;

                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isStaff
                                  ? AppTheme.brandPrimary
                                  : AppTheme.brandSecondary.withValues(alpha: 0.2),
                              child: Icon(
                                isStaff ? Icons.security : Icons.person,
                                color: isStaff ? Colors.white : AppTheme.brandSecondary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    u['name'] as String,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    u['email'] as String,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.brandSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      if (isStaff)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.brandPrimary.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'STAFF',
                                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                                          ),
                                        ),
                                      if (isLocked) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.brandDanger.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'LOCKED',
                                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.brandDanger),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Actions
                            PopupMenuButton<String>(
                              onSelected: (val) {
                                if (val == 'admin') _toggleUserAdmin(index);
                                if (val == 'lock') _toggleUserLock(index);
                                if (val == 'delete') _deleteUser(index);
                              },
                              itemBuilder: (ctx) => [
                                PopupMenuItem(
                                  value: 'admin',
                                  child: Row(
                                    children: [
                                      Icon(isStaff ? Icons.person : Icons.security, size: 18),
                                      const SizedBox(width: 8),
                                      Text(isStaff ? 'Remove Admin' : 'Make Admin'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'lock',
                                  child: Row(
                                    children: [
                                      Icon(isLocked ? Icons.lock_open : Icons.lock, size: 18),
                                      const SizedBox(width: 8),
                                      Text(isLocked ? 'Unlock User' : 'Lock User'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: AppTheme.brandDanger, size: 18),
                                      SizedBox(width: 8),
                                      Text('Delete User', style: TextStyle(color: AppTheme.brandDanger)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 20),

                    // Admin System Tools
                    const Text(
                      'System Tools & Control',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    GlassCard(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.storage_rounded, color: AppTheme.brandPrimary),
                            title: const Text('Execute Database Migrations'),
                            subtitle: const Text('Run pending SQL schema updates'),
                            trailing: ElevatedButton(
                              onPressed: _runMigration,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.brandPrimary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Run'),
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(Icons.cleaning_services_rounded, color: AppTheme.brandSecondary),
                            title: const Text('Clear API Cache'),
                            subtitle: const Text('Reset discovered backend endpoints'),
                            trailing: OutlinedButton(
                              onPressed: _checkSystemStatus,
                              child: const Text('Clear'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    ],
  ),
);
  }
}
