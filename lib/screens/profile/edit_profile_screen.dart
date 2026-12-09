import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/constants/roles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/app_user.dart';
import '../../providers/profile_provider.dart';
import 'photo_actions.dart';
import '../../core/widgets/responsive.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _clinic;
  late final TextEditingController _department;
  late final TextEditingController _bio;
  late UserRole _role;
  late AppLanguage _language;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: p?.fullName ?? '');
    _clinic = TextEditingController(text: p?.clinic ?? '');
    _department = TextEditingController(text: p?.department ?? '');
    _bio = TextEditingController(text: p?.bio ?? '');
    _role = p?.role ?? UserRole.nurse;
    _language = p?.preferredLanguage ?? AppLanguage.english;
  }

  @override
  void dispose() {
    _name.dispose();
    _clinic.dispose();
    _department.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save(AppUser current) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await context.read<ProfileProvider>().update(current.copyWith(
          fullName: _name.text,
          role: _role,
          clinic: _clinic.text,
          department: _department.text,
          bio: _bio.text,
          preferredLanguage: _language,
        ));
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = error;
    });
    if (error == null) {
      showAppSnack(context, 'Profile updated.', type: SnackType.success);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final profile = provider.profile;
    if (profile == null) {
      return Scaffold(appBar: AppBar(title: const Text('Edit profile')), body: ResponsiveBody(maxWidth: 640, child: const LoadingView()));
    }
    final progress = provider.uploadProgress;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ResponsiveBody(maxWidth: 640, child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      UserAvatar(photoUrl: profile.photoUrl, initials: profile.initials, size: 96),
                      if (progress != null)
                        SizedBox(
                          width: 104,
                          height: 104,
                          child: CircularProgressIndicator(value: progress, strokeWidth: 4),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: progress != null ? null : () => showPhotoActions(context),
                    icon: const Icon(Icons.photo_camera_rounded),
                    label: Text(progress != null
                        ? 'Uploading ${(progress * 100).round()}%'
                        : (profile.photoUrl == null ? 'Add picture' : 'Change picture')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.badge_outlined)),
              validator: Validators.fullName,
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: profile.email,
              enabled: false,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<UserRole>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.work_outline_rounded)),
              items: UserRole.values.map((r) => DropdownMenuItem(value: r, child: Text(r.label))).toList(),
              onChanged: (r) => setState(() => _role = r ?? _role),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _clinic,
              textCapitalization: TextCapitalization.words,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Clinic or healthcare facility',
                prefixIcon: Icon(Icons.local_hospital_outlined),
              ),
              validator: (v) => Validators.maxLength(v, 80, field: 'Clinic'),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _department,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Department or specialty',
                prefixIcon: Icon(Icons.medical_information_outlined),
              ),
              validator: (v) => Validators.maxLength(v, 60, field: 'Department'),
            ),
            const SizedBox(height: 6),
            Text('Preferred language', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<AppLanguage>(
              segments: AppLanguage.values.map((l) => ButtonSegment(value: l, label: Text(l.nativeName))).toList(),
              selected: {_language},
              onSelectionChanged: (s) => setState(() => _language = s.first),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _bio,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                labelText: 'Professional bio (optional)',
                alignLabelWithHint: true,
              ),
              validator: (v) => Validators.maxLength(v, 300, field: 'Bio'),
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[ErrorBox(message: _error!), const SizedBox(height: 12)],
            PrimaryButton(label: 'Save changes', loading: _saving, onPressed: () => _save(profile)),
          ],
        ),
      )),
    );
  }
}
