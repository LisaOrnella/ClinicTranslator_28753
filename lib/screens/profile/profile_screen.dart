import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../navigation/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/translator_provider.dart';
import 'photo_actions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Log out?',
      message: 'You can log back in at any time. Unsaved conversations on this phone will be cleared.',
      confirmLabel: 'Log out',
    );
    if (!ok || !context.mounted) return;
    context.read<TranslatorProvider>().clear();
    await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final s = context.watch<LanguageProvider>().strings;
    final profile = profileProvider.profile;
    final text = Theme.of(context).textTheme;

    if (profileProvider.isLoading && profile == null) return const LoadingView(message: 'Loading profile…');
    if (profileProvider.error != null && profile == null) {
      return ErrorView(message: profileProvider.error!, onRetry: profileProvider.retry);
    }
    if (profile == null) {
      return EmptyView(
        icon: Icons.person_off_rounded,
        title: 'Profile not found',
        message: 'Your account exists but its profile could not be found.',
        action: FilledButton(onPressed: () => _logout(context), child: Text(s.t('log_out'))),
      );
    }

    final progress = profileProvider.uploadProgress;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Header
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => showPhotoActions(context),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Hero(
                          tag: 'profile-avatar',
                          child: UserAvatar(photoUrl: profile.photoUrl, initials: profile.initials, size: 96),
                        ),
                      ),
                      if (progress != null)
                        SizedBox(
                          width: 104,
                          height: 104,
                          child: CircularProgressIndicator(value: progress, strokeWidth: 4, color: Colors.white),
                        ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.camera_alt_rounded, size: 16, color: AppColors.brandBlue),
                        ),
                      ),
                    ],
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  Text('Uploading ${(progress * 100).round()}%', style: const TextStyle(color: Colors.white)),
                ],
                const SizedBox(height: 14),
                Text(profile.fullName, style: text.titleLarge?.copyWith(color: Colors.white), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(profile.email, style: text.bodyMedium?.copyWith(color: Colors.white70)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _HeaderChip(icon: Icons.work_rounded, label: profile.role.label),
                    _HeaderChip(icon: Icons.translate_rounded, label: profile.preferredLanguage.nativeName),
                    if (profile.isReviewer) const _HeaderChip(icon: Icons.verified_rounded, label: 'Reviewer'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Card(
              child: Column(
                children: [
                  _InfoRow(icon: Icons.local_hospital_rounded, label: 'Clinic / facility', value: profile.clinic),
                  _InfoRow(icon: Icons.medical_information_rounded, label: 'Department / specialty', value: profile.department),
                  _InfoRow(icon: Icons.event_rounded, label: 'Member since', value: DateFormatter.date(profile.createdAt)),
                  if (profile.bio.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Align(alignment: Alignment.centerLeft, child: Text(profile.bio, style: text.bodyMedium)),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Card(
              child: Column(
                children: [
                  _NavTile(icon: Icons.edit_rounded, title: s.t('edit_profile'), route: Routes.editProfile),
                  _NavTile(icon: Icons.settings_rounded, title: s.t('settings'), route: Routes.settings),
                  _NavTile(icon: Icons.flag_rounded, title: 'My translation reports', route: Routes.myReports),
                  if (profile.isReviewer)
                    const _NavTile(icon: Icons.rate_review_rounded, title: 'Review reports', route: Routes.reviewReports),
                  _NavTile(icon: Icons.help_outline_rounded, title: s.t('help'), route: Routes.help),
                  _NavTile(icon: Icons.privacy_tip_outlined, title: s.t('privacy'), route: Routes.privacy),
                  _NavTile(icon: Icons.info_outline_rounded, title: s.t('about'), route: Routes.about),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded),
              label: Text(s.t('log_out')),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(
        value.isEmpty ? 'Not set' : value,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: value.isEmpty ? Theme.of(context).colorScheme.onSurfaceVariant : null,
            ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.route});
  final IconData icon;
  final String title;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.pushNamed(context, route),
    );
  }
}
