import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  bool _dbOk = false;
  int _noteCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _runDiagnostics();
  }

  void _runDiagnostics() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final ok = db?.isOpen ?? true;
      final notes = await DatabaseHelper.instance.getNotes();
      setState(() {
        _dbOk = ok;
        _noteCount = notes.length;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _dbOk = false;
        _loading = false;
      });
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
          title: const Text('System Diagnostics'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    GlassCard(
                      child: Column(
                        children: [
                          _buildDiagRow(
                            'SQLite Database Status',
                            _dbOk ? 'PASS' : 'FAIL',
                            _dbOk ? AppTheme.brandSuccess : AppTheme.brandDanger,
                          ),
                          const Divider(),
                          _buildDiagRow(
                            'Active Notes Query',
                            '$_noteCount notes found',
                            AppTheme.brandPrimary,
                          ),
                          const Divider(),
                          _buildDiagRow(
                            'App Architecture',
                            'Flutter v3.x Android',
                            AppTheme.brandSecondary,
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

  Widget _buildDiagRow(String label, String value, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
