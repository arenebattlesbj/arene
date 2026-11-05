import 'package:flutter/material.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_palette.dart';
import '../../../core/design/tokens.dart';

class ProfilePhotoShare {
  const ProfilePhotoShare({required this.caption, required this.shareInFeed});

  final String caption;
  final bool shareInFeed;
}

class ProfilePhotoCaptionPage extends StatefulWidget {
  const ProfilePhotoCaptionPage({super.key});

  @override
  State<ProfilePhotoCaptionPage> createState() =>
      _ProfilePhotoCaptionPageState();
}

class _ProfilePhotoCaptionPageState extends State<ProfilePhotoCaptionPage> {
  final _captionController = TextEditingController();
  var _shareInFeed = true;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(
      ProfilePhotoShare(
        caption: _captionController.text.trim(),
        shareInFeed: _shareInFeed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.palette.background,
    appBar: AppBar(
      title: const Text('Nouvelle photo'),
      leading: IconButton(
        tooltip: 'Retour',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AreneTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('profile-photo-caption'),
              controller: _captionController,
              maxLength: 500,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Légende (facultatif)',
                hintText: 'Dis quelque chose sur ta nouvelle photo…',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _shareInFeed,
              activeColor: AreneColors.action,
              onChanged: (value) =>
                  setState(() => _shareInFeed = value ?? false),
              title: const Text('Partager dans le fil'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const Spacer(),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AreneColors.action,
                foregroundColor: context.palette.campForeground,
              ),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    ),
  );
}
