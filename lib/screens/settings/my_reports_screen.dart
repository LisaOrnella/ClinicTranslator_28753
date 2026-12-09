import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/error_messages.dart';
import '../../core/widgets/state_views.dart';
import '../../models/translation_report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../admin/report_card.dart';
import '../../core/widgets/responsive.dart';

/// Reports the signed-in user has sent, with their live review status.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  Stream<List<TranslationReport>>? _stream;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    final uid = context.read<AuthProvider>().uid;
    if (uid != null) _stream = context.read<ReportProvider>().mine(uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My reports')),
      body: ResponsiveBody(maxWidth: 760, child: StreamBuilder<List<TranslationReport>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return ErrorView(message: ErrorMessages.from(snap.error!), onRetry: () => setState(_subscribe));
          }
          if (!snap.hasData) return const LoadingView();
          final reports = snap.data!;
          if (reports.isEmpty) {
            return const EmptyView(
              icon: Icons.flag_outlined,
              title: 'No reports yet',
              message: 'When a translation looks wrong, tap Report on the message. Reviewers check every report.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: reports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => ReportCard(report: reports[i]),
          );
        },
      )),
    );
  }
}
