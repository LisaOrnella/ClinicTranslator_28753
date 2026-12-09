import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/error_messages.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/translation_report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/phrasebook_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/report_service.dart';
import 'report_card.dart';
import '../../core/widgets/responsive.dart';

/// Reviewer interface. Approving a report publishes a corrected pair to the
/// shared phrasebook; rejecting it changes nothing else.
class ReviewReportsScreen extends StatelessWidget {
  const ReviewReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isReviewer = context.watch<ProfileProvider>().profile?.isReviewer ?? false;
    if (!isReviewer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review reports')),
        body: ResponsiveBody(maxWidth: 820, child: const EmptyView(
          icon: Icons.lock_rounded,
          title: 'Reviewers only',
          message: 'An administrator can make you a reviewer in the Firebase console (users/{uid}.isReviewer = true).',
        )),
      );
    }
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Review reports'),
          bottom: const TabBar(tabs: [Tab(text: 'Pending'), Tab(text: 'Approved'), Tab(text: 'Rejected')]),
        ),
        body: ResponsiveBody(maxWidth: 820, child: const TabBarView(
          children: [
            _ReportList(status: ReportStatus.pending),
            _ReportList(status: ReportStatus.approved),
            _ReportList(status: ReportStatus.rejected),
          ],
        )),
      ),
    );
  }
}

class _ReportList extends StatefulWidget {
  const _ReportList({required this.status});
  final ReportStatus status;

  @override
  State<_ReportList> createState() => _ReportListState();
}

class _ReportListState extends State<_ReportList> {
  late Stream<List<TranslationReport>> _stream;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() => _stream = context.read<ReportProvider>().byStatus(widget.status);

  Future<void> _reject(TranslationReport r) async {
    final note = await _askNote(context);
    if (note == null || !mounted) return;
    final uid = context.read<AuthProvider>().uid!;
    final error = await context.read<ReportProvider>().reject(report: r, reviewerId: uid, note: note);
    if (mounted) {
      showAppSnack(context, error ?? 'Report rejected.', type: error == null ? SnackType.success : SnackType.error);
    }
  }

  Future<void> _approve(TranslationReport r) async {
    final approved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ApproveSheet(report: r),
    );
    if (approved == true && mounted) {
      showAppSnack(context, 'Approved and added to the phrasebook.', type: SnackType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TranslationReport>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return ErrorView(message: ErrorMessages.from(snap.error!), onRetry: () => setState(_subscribe));
        }
        if (!snap.hasData) return const LoadingView();
        final reports = snap.data!;
        if (reports.isEmpty) {
          return EmptyView(
            icon: Icons.inbox_rounded,
            title: 'Nothing here',
            message: widget.status == ReportStatus.pending
                ? 'No reports are waiting for review.'
                : 'No ${widget.status.name} reports yet.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          itemCount: reports.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final r = reports[i];
            return ReportCard(
              report: r,
              actions: widget.status != ReportStatus.pending
                  ? null
                  : Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(onPressed: () => _reject(r), child: const Text('Reject')),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(onPressed: () => _approve(r), child: const Text('Approve')),
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }
}

Future<String?> _askNote(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Reject report'),
      content: TextField(
        controller: controller,
        maxLength: 200,
        decoration: const InputDecoration(labelText: 'Reason (optional)'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Reject')),
      ],
    ),
  );
}

/// Reviewer edits the final English/Kinyarwanda pair before publishing it.
class _ApproveSheet extends StatefulWidget {
  const _ApproveSheet({required this.report});
  final TranslationReport report;

  @override
  State<_ApproveSheet> createState() => _ApproveSheetState();
}

class _ApproveSheetState extends State<_ApproveSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _en;
  late final TextEditingController _rw;
  final _note = TextEditingController();
  String _category = 'general';
  String? _error;

  @override
  void initState() {
    super.initState();
    final (en, rw) = ReportService.pairOf(widget.report);
    _en = TextEditingController(text: en);
    _rw = TextEditingController(text: rw);
  }

  @override
  void dispose() {
    _en.dispose();
    _rw.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().uid!;
    final error = await context.read<ReportProvider>().approve(
          report: widget.report,
          reviewerId: uid,
          english: _en.text,
          kinyarwanda: _rw.text,
          category: _category,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.read<PhrasebookProvider>().categories;
    final busy = context.watch<ReportProvider>().isBusy;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Approve correction', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('Check both sentences carefully. They will be shared with every user as a reviewed phrase.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _en,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'English'),
                validator: (v) => Validators.required(v, field: 'English'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _rw,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Kinyarwanda'),
                validator: (v) => Validators.required(v, field: 'Kinyarwanda'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Phrasebook category'),
                items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.english))).toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 12),
              TextField(controller: _note, decoration: const InputDecoration(labelText: 'Reviewer note (optional)')),
              const SizedBox(height: 16),
              if (_error != null) ...[ErrorBox(message: _error!), const SizedBox(height: 12)],
              PrimaryButton(label: 'Approve and publish', loading: busy, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
