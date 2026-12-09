import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_widgets.dart';
import '../../providers/profile_provider.dart';
import '../../services/storage_service.dart';

/// Bottom sheet to view, replace or remove the profile picture.
Future<void> showPhotoActions(BuildContext context) {
  final profile = context.read<ProfileProvider>().profile;
  final hasPhoto = profile?.photoUrl != null;
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasPhoto)
            ListTile(
              leading: const Icon(Icons.visibility_rounded),
              title: const Text('View picture'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => _PhotoViewer(url: profile!.photoUrl!),
                ));
              },
            ),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: Text(hasPhoto ? 'Replace from gallery' : 'Choose from gallery'),
            onTap: () {
              Navigator.pop(sheetContext);
              _pickAndPreview(context);
            },
          ),
          if (hasPhoto)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
              title: const Text('Remove picture', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(sheetContext);
                final ok = await confirmDialog(
                  context,
                  title: 'Remove picture?',
                  message: 'Your initials will be shown instead.',
                  confirmLabel: 'Remove',
                  destructive: true,
                );
                if (!ok || !context.mounted) return;
                final error = await context.read<ProfileProvider>().removePhoto();
                if (context.mounted) {
                  showAppSnack(context, error ?? 'Picture removed.',
                      type: error == null ? SnackType.success : SnackType.error);
                }
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

Future<void> _pickAndPreview(BuildContext context) async {
  XFile? picked;
  try {
    picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
  } catch (_) {
    if (context.mounted) showAppSnack(context, 'Could not open the gallery.', type: SnackType.error);
    return;
  }
  if (picked == null || !context.mounted) return;
  // Bytes instead of a File: Image.file and dart:io do not work on the web.
  final image = PickedImage(await picked.readAsBytes(), PickedImage.contentTypeFor(picked.name));
  if (!context.mounted) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Use this picture?'),
      content: ClipOval(
        child: SizedBox(
          width: 220,
          height: 220,
          child: Image.memory(image.bytes, fit: BoxFit.cover),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Upload')),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final error = await context.read<ProfileProvider>().uploadPhoto(image);
  if (context.mounted) {
    showAppSnack(context, error ?? 'Profile picture updated.',
        type: error == null ? SnackType.success : SnackType.error);
  }
}

class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(foregroundColor: Colors.white),
      body: Center(
        child: InteractiveViewer(
          child: Hero(
            tag: 'profile-avatar',
            child: Image.network(url, webHtmlElementStrategy: WebHtmlElementStrategy.fallback),
          ),
        ),
      ),
    );
  }
}
