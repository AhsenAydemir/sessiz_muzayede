import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/admin_log.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// Admin: son 100 moderatör/admin işlemi. Kayıtlar değiştirilemez.
class AdminLogsScreen extends StatefulWidget {
  const AdminLogsScreen({super.key});

  @override
  State<AdminLogsScreen> createState() => _AdminLogsScreenState();
}

class _AdminLogsScreenState extends State<AdminLogsScreen> {
  late final Stream<List<AdminLog>> _logs;

  @override
  void initState() {
    super.initState();
    _logs = context.read<AdminProvider>().watchLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İşlem kayıtları')),
      body: StreamBuilder<List<AdminLog>>(
        stream: _logs,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const ErrorView(message: 'Kayıtlar yüklenemedi.');
          if (!snapshot.hasData) return const LoadingView();
          final logs = snapshot.data!;
          if (logs.isEmpty) {
            return const EmptyState(icon: Icons.history, title: 'Henüz kayıt yok');
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                itemCount: logs.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final l = logs[index];
                  return ListTile(
                    leading: Icon(l.actorRole == 'admin'
                        ? Icons.admin_panel_settings_outlined
                        : Icons.shield_outlined),
                    title: Text(l.actionLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${l.details.isEmpty ? l.targetType : l.details}\n'
                      '${l.actorRole == 'admin' ? 'Yönetici' : 'Moderatör'}, '
                      '${formatDateTime(l.createdAt)}',
                    ),
                    isThreeLine: true,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
