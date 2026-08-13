import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'login_screen.dart';

class OfflineConfigScreen extends StatefulWidget {
  const OfflineConfigScreen({super.key});

  @override
  State<OfflineConfigScreen> createState() => _OfflineConfigScreenState();
}

class _OfflineConfigScreenState extends State<OfflineConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _apiUrlController;
  late TextEditingController _syncIntervalController;
  late TextEditingController _maxUploadSizeController;
  late TextEditingController _dbEngineController;

  bool _allowOfflineLogin = true;
  bool _autoSyncEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _apiUrlController = TextEditingController(text: 'http://10.0.2.2:8001');
    _syncIntervalController = TextEditingController(text: '30');
    _maxUploadSizeController = TextEditingController(text: '25');
    _dbEngineController = TextEditingController(text: 'SQLite3 Local Storage');
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final url = await ApiService.getBaseUrl();
    setState(() {
      _apiUrlController.text = url;
      _syncIntervalController.text = prefs.getString('cfg_sync_interval') ?? '30';
      _maxUploadSizeController.text = prefs.getString('cfg_max_upload_size') ?? '25';
      _dbEngineController.text = prefs.getString('cfg_db_engine') ?? 'SQLite3 Local Storage';
      _allowOfflineLogin = prefs.getBool('cfg_allow_offline_login') ?? true;
      _autoSyncEnabled = prefs.getBool('cfg_auto_sync') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    await ApiService.setBaseUrl(_apiUrlController.text.trim());
    await prefs.setString('cfg_sync_interval', _syncIntervalController.text.trim());
    await prefs.setString('cfg_max_upload_size', _maxUploadSizeController.text.trim());
    await prefs.setString('cfg_db_engine', _dbEngineController.text.trim());
    await prefs.setBool('cfg_allow_offline_login', _allowOfflineLogin);
    await prefs.setBool('cfg_auto_sync', _autoSyncEnabled);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offline configuration saved successfully!'),
          backgroundColor: AppTheme.brandSuccess,
        ),
      );
    }
  }

  @override
  void dispose() {
    _apiUrlController.dispose();
    _syncIntervalController.dispose();
    _maxUploadSizeController.dispose();
    _dbEngineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? AppTheme.darkAppBgGradient
            : AppTheme.lightAppBgGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Offline Configuration Editor'),
          actions: [
            IconButton(
              icon: const Icon(Icons.save_rounded, color: AppTheme.brandSuccess),
              onPressed: _saveConfig,
              tooltip: 'Save Configuration',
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      GlassCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: AppTheme.blueGlassHeaderGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.settings_applications_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Offline Config & Web Sync',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Configure connection settings, local database engine, and auto-sync rules.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.brandSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Settings Form Glass Box
                      GlassCard(
                        child: Column(
                          children: [
                            // API Base URL
                            TextFormField(
                              controller: _apiUrlController,
                              decoration: const InputDecoration(
                                labelText: 'REST API Base URL',
                                hintText: 'http://10.0.2.2:8001',
                                prefixIcon: Icon(Icons.link_rounded, color: AppTheme.brandPrimary),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'API URL cannot be empty';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            // Database Engine Name
                            TextFormField(
                              controller: _dbEngineController,
                              decoration: const InputDecoration(
                                labelText: 'Local Database Engine',
                                prefixIcon: Icon(Icons.storage_rounded, color: AppTheme.brandSecondary),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Sync Interval
                            TextFormField(
                              controller: _syncIntervalController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Auto-Sync Interval (Seconds)',
                                prefixIcon: Icon(Icons.timer_rounded, color: AppTheme.brandSecondary),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Max Upload Size
                            TextFormField(
                              controller: _maxUploadSizeController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Max Attachment Size (MB)',
                                prefixIcon: Icon(Icons.cloud_upload_rounded, color: AppTheme.brandSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Toggles Glass Box
                      GlassCard(
                        child: Column(
                          children: [
                            SwitchListTile(
                              value: _allowOfflineLogin,
                              onChanged: (val) => setState(() => _allowOfflineLogin = val),
                              title: const Text('Allow Offline Login'),
                              subtitle: const Text('Permit fallback login when API server is offline'),
                              secondary: const Icon(Icons.offline_pin_rounded, color: AppTheme.brandSuccess),
                            ),
                            const Divider(),
                            SwitchListTile(
                              value: _autoSyncEnabled,
                              onChanged: (val) => setState(() => _autoSyncEnabled = val),
                              title: const Text('Auto-Sync Notes Online'),
                              subtitle: const Text('Background sync with NoteKeeper REST server'),
                              secondary: const Icon(Icons.sync_rounded, color: AppTheme.brandPrimary),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _saveConfig,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.brandPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.save_rounded, color: Colors.white),
                          label: const Text(
                            'Save Configuration Settings',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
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
