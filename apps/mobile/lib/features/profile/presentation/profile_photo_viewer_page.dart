import 'package:flutter/material.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/widgets/toujours_nuit.dart';

class ProfilePhotoViewerPage extends StatelessWidget {
  const ProfilePhotoViewerPage({
    super.key,
    required this.imageUrl,
    required this.title,
  });

  final String imageUrl;
  final String title;

  @override
  Widget build(BuildContext context) => ToujoursNuit(
    child: Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Fermer la photo',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: Text(title),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Text(
              'Impossible de charger cette photo.',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  );
}
