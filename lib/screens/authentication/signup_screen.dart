import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/roles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../navigation/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
import 'auth_scaffold.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.nurse;
  PickedImage? _photo;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      // Read bytes (works on Android and on the web, which has no files).
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = PickedImage(bytes, PickedImage.contentTypeFor(picked.name)));
    } catch (_) {
      if (mounted) showAppSnack(context, 'Could not open the gallery.', type: SnackType.error);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    final result = await context.read<AuthProvider>().signUp(
          fullName: _name.text,
          email: _email.text,
          password: _password.text,
          role: _role,
          photo: _photo,
        );
    if (!mounted) return;
    if (result.error != null) {
      setState(() => _error = result.error);
      return;
    }
    showAppSnack(
      context,
      result.warning ?? 'Account created. Welcome to Clinic Translator!',
      type: result.warning == null ? SnackType.success : SnackType.info,
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().isBusy;
    final scheme = Theme.of(context).colorScheme;
    return AuthScaffold(
      title: 'Create account',
      subtitle: 'Set up your profile. It takes less than a minute.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: scheme.primaryContainer,
                      backgroundImage: _photo != null ? MemoryImage(_photo!.bytes) : null,
                      child: _photo == null
                          ? Icon(Icons.person_rounded, size: 46, color: scheme.onPrimaryContainer)
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: scheme.primary,
                        child: Icon(
                          _photo == null ? Icons.add_a_photo_rounded : Icons.edit_rounded,
                          size: 16,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: _photo == null
                  ? Text('Profile picture (optional)', style: Theme.of(context).textTheme.bodySmall)
                  : TextButton(onPressed: () => setState(() => _photo = null), child: const Text('Remove picture')),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.badge_outlined)),
              validator: Validators.fullName,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<UserRole>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.work_outline_rounded)),
              items: UserRole.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                  .toList(),
              onChanged: (r) => setState(() => _role = r ?? _role),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: 'Password',
                helperText: 'At least 8 characters, with letters and numbers.',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: Icon(Icons.lock_reset_rounded),
              ),
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
            const SizedBox(height: 20),
            if (_error != null) ...[ErrorBox(message: _error!), const SizedBox(height: 12)],
            PrimaryButton(label: 'Create account', loading: busy, onPressed: _submit),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account?'),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, Routes.login),
                  child: const Text('Log in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
