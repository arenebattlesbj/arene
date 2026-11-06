import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/moderation_actions_menu.dart';
import '../../challenges/presentation/challenge_providers.dart';
import '../data/creator_features_repository.dart';
import 'profile_providers.dart';

class CreatorApplicationPage extends ConsumerStatefulWidget {
  const CreatorApplicationPage({super.key});

  @override
  ConsumerState<CreatorApplicationPage> createState() =>
      _CreatorApplicationPageState();
}

class _CreatorApplicationPageState extends ConsumerState<CreatorApplicationPage> {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  XFile? _presentation;
  var _acceptedRules = false;
  var _sending = false;
  double? _progress;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final application = ref.watch(creatorApplicationProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Devenir créateur'),
      ),
      body: application.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(
          onRetry: () => ref.invalidate(creatorApplicationProvider),
        ),
        data: (state) => ListView(
          padding: const EdgeInsets.all(AreneTokens.space16),
          children: [
            if (state.status != 'none') ...[
              _ApplicationStatus(state: state),
              if (state.status == 'pending' || state.status == 'accepted')
                const SizedBox(height: AreneTokens.space16),
              if (state.status == 'pending' || state.status == 'accepted')
                const SizedBox.shrink()
              else
                const SizedBox(height: AreneTokens.space16),
            ],
            if (state.status == 'none' || state.status == 'rejected') ...[
              Text(
                'Présente ton univers à la communauté.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AreneTokens.space16),
              TextField(
                controller: _nameController,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Pseudo de créateur'),
              ),
              const SizedBox(height: AreneTokens.space8),
              TextField(
                controller: _categoryController,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  hintText: 'Danse, musique, humour…',
                ),
              ),
              const SizedBox(height: AreneTokens.space8),
              OutlinedButton.icon(
                onPressed: _sending ? null : _pickPresentation,
                icon: const Icon(Icons.video_library_outlined),
                label: Text(
                  _presentation == null
                      ? 'Choisir une vidéo ou une photo'
                      : _presentation!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_presentation case final file?)
                Padding(
                  padding: const EdgeInsets.only(top: AreneTokens.space8),
                  child: _MediaPreview(file: file),
                ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _acceptedRules,
                onChanged: _sending
                    ? null
                    : (value) => setState(() => _acceptedRules = value ?? false),
                title: const Text(
                  'J’accepte les règles : aucun défi sur le physique, un pays, une ethnie ou une religion.',
                ),
              ),
              if (_progress case final progress?)
                LinearProgressIndicator(value: progress),
              if (_error case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: AreneTokens.space8),
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AreneColors.error),
                  ),
                ),
              const SizedBox(height: AreneTokens.space8),
              FilledButton(
                onPressed: _sending || !_acceptedRules || _presentation == null
                    ? null
                    : _submit,
                child: Text(_sending ? 'Envoi en cours…' : 'Envoyer ma demande'),
              ),
            ],
            const SizedBox(height: AreneTokens.space16),
            OutlinedButton(
              onPressed: () => context.push('/defis-createurs'),
              child: const Text('Mes défis entre créateurs'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPresentation() async {
    final file = await ImagePicker().pickMedia();
    if (file != null && mounted) setState(() => _presentation = file);
  }

  Future<void> _submit() async {
    final file = _presentation;
    final name = _nameController.text.trim();
    final category = _categoryController.text.trim();
    if (file == null || name.isEmpty || category.isEmpty) {
      setState(() => _error = 'Complète le formulaire et choisis un média.');
      return;
    }
    setState(() {
      _sending = true;
      _progress = 0;
      _error = null;
    });
    try {
      final mediaId = await ref
          .read(challengeRepositoryProvider)
          .uploadMedia(file, onProgress: (sent, total) {
            if (mounted && total > 0) {
              setState(() => _progress = sent / total);
            }
          });
      await ref.read(creatorFeaturesRepositoryProvider).submitApplication(
        creatorName: name,
        category: category,
        mediaId: mediaId,
      );
      ref.invalidate(creatorApplicationProvider);
    } catch (error, stackTrace) {
      debugPrint('Échec de la demande créateur : $error\n$stackTrace');
      if (mounted) {
        setState(() => _error = _humanError(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
          _progress = null;
        });
      }
    }
  }
}

class CreatorChallengeCreatePage extends ConsumerStatefulWidget {
  const CreatorChallengeCreatePage({
    required this.creatorId,
    required this.creatorName,
    super.key,
  });

  final String creatorId;
  final String creatorName;

  @override
  ConsumerState<CreatorChallengeCreatePage> createState() =>
      _CreatorChallengeCreatePageState();
}

class _CreatorChallengeCreatePageState
    extends ConsumerState<CreatorChallengeCreatePage> {
  final _questionController = TextEditingController();
  XFile? _media;
  var _sending = false;
  double? _progress;
  String? _error;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.palette.background,
    appBar: AppBar(
      leading: const BackButton(),
      title: const Text('Défier un créateur'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(AreneTokens.space16),
      children: [
        Text('À ${widget.creatorName}', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AreneTokens.space16),
        TextField(
          controller: _questionController,
          maxLength: 200,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Le thème du défi',
            hintText: 'Meilleure danse sur…',
          ),
        ),
        OutlinedButton.icon(
          onPressed: _sending ? null : _pickMedia,
          icon: const Icon(Icons.video_library_outlined),
          label: Text(_media?.name ?? 'Choisir mon média'),
        ),
        if (_media case final file?)
          Padding(
            padding: const EdgeInsets.only(top: AreneTokens.space8),
            child: _MediaPreview(file: file),
          ),
        if (_progress case final progress?)
          LinearProgressIndicator(value: progress),
        if (_error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: AreneTokens.space8),
            child: Text(error, style: const TextStyle(color: AreneColors.error)),
          ),
        const SizedBox(height: AreneTokens.space12),
        FilledButton(
          onPressed: _sending || _media == null ? null : _send,
          child: Text(_sending ? 'Envoi en cours…' : 'Envoyer le défi'),
        ),
      ],
    ),
  );

  Future<void> _pickMedia() async {
    final media = await ImagePicker().pickMedia();
    if (media != null && mounted) setState(() => _media = media);
  }

  Future<void> _send() async {
    final file = _media;
    final question = _questionController.text.trim();
    if (file == null || question.isEmpty) {
      setState(() => _error = 'Ajoute un thème et un média pour continuer.');
      return;
    }
    setState(() {
      _sending = true;
      _progress = 0;
      _error = null;
    });
    try {
      final mediaId = await ref
          .read(challengeRepositoryProvider)
          .uploadMedia(file, onProgress: (sent, total) {
            if (mounted && total > 0) {
              setState(() => _progress = sent / total);
            }
          });
      await ref.read(creatorFeaturesRepositoryProvider).createCreatorChallenge(
        creatorId: widget.creatorId,
        question: question,
        mediaId: mediaId,
      );
      ref.invalidate(creatorChallengesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ton défi a été envoyé.')),
        );
        context.pop();
      }
    } catch (error, stackTrace) {
      debugPrint('Échec de l’envoi du défi : $error\n$stackTrace');
      if (mounted) {
        setState(() => _error = _humanError(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
          _progress = null;
        });
      }
    }
  }
}

class CreatorChallengesPage extends ConsumerWidget {
  const CreatorChallengesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenges = ref.watch(creatorChallengesProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Défis entre créateurs'),
      ),
      body: challenges.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(
          onRetry: () => ref.invalidate(creatorChallengesProvider),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Aucun défi pour le moment.'))
            : ListView(
                padding: const EdgeInsets.all(AreneTokens.space16),
                children: [
                  for (final item in items)
                    _CreatorChallengeCard(item: item),
                ],
              ),
      ),
    );
  }
}

class _CreatorChallengeCard extends ConsumerStatefulWidget {
  const _CreatorChallengeCard({required this.item});

  final CreatorChallengeItem item;

  @override
  ConsumerState<_CreatorChallengeCard> createState() =>
      _CreatorChallengeCardState();
}

class _CreatorChallengeCardState extends ConsumerState<_CreatorChallengeCard> {
  var _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final profileId = ref.watch(myProfileProvider).asData?.value.id;
    final isIncoming = item.challengedId == profileId;
    return Padding(
      padding: const EdgeInsets.only(bottom: AreneTokens.space12),
      child: AreneCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isIncoming ? '${item.challengerName} te défie' : 'Défi envoyé à ${item.challengedName}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AreneTokens.space6),
            Text(item.question),
            Align(
              alignment: Alignment.centerRight,
              child: ModerationActionsMenu(
                targetType: 'challenge',
                targetId: item.id,
              ),
            ),
            const SizedBox(height: AreneTokens.space8),
            Text(_challengeStatus(item.status), style: Theme.of(context).textTheme.labelLarge),
            if (item.status == 'pending' && isIncoming)
              Row(
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => _respond(false),
                    child: const Text('Pas cette fois'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _busy ? null : () => _respond(true),
                    child: Text(_busy ? 'Envoi…' : 'Accepter'),
                  ),
                ],
              ),
            if (_error case final message?)
              Text(message, style: const TextStyle(color: AreneColors.error)),
          ],
        ),
      ),
    );
  }

  Future<void> _respond(bool accept) async {
    String? mediaId;
    if (accept) {
      final file = await ImagePicker().pickMedia();
      if (file == null) return;
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        mediaId = await ref.read(challengeRepositoryProvider).uploadMedia(file);
      } catch (error, stackTrace) {
        debugPrint('Échec de l’ajout au défi : $error\n$stackTrace');
        if (mounted) setState(() => _error = _humanError(error));
        return;
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(creatorFeaturesRepositoryProvider).respondToCreatorChallenge(
        challengeId: widget.item.id,
        accept: accept,
        mediaId: mediaId,
      );
      ref.invalidate(creatorChallengesProvider);
    } catch (error, stackTrace) {
      debugPrint('Échec de la réponse au défi : $error\n$stackTrace');
      if (mounted) setState(() => _error = _humanError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _ApplicationStatus extends StatelessWidget {
  const _ApplicationStatus({required this.state});

  final CreatorApplicationState state;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (state.status) {
      'pending' => ('Demande envoyée', Icons.schedule, context.palette.secondaryText),
      'accepted' => ('Acceptée · créateur vérifié', Icons.verified, context.palette.goldText),
      'rejected' => ('Demande refusée', Icons.info_outline, AreneColors.error),
      _ => ('État de la demande indisponible', Icons.info_outline, context.palette.secondaryText),
    };
    return AreneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AreneTokens.space8),
              Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color))),
            ],
          ),
          if (state.reason case final reason?)
            Padding(
              padding: const EdgeInsets.only(top: AreneTokens.space8),
              child: Text(reason),
            ),
        ],
      ),
    );
  }
}

class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.file});

  final XFile file;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
    child: Image.file(
      File(file.path),
      height: 190,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        height: 80,
        alignment: Alignment.center,
        color: context.palette.cardRelief,
        child: Text(file.name),
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Impossible de charger ces informations.'),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}

String _humanError(Object error) => switch (error) {
  CreatorFeaturesException(:final message) => message,
  _ => areneErrorMessage(error),
};

String _challengeStatus(String status) => switch (status) {
  'pending' => 'En attente',
  'accepted' => 'Accepté · en attente de programmation',
  'scheduled' => 'Programmé',
  'rejected' => 'Refusé',
  'expired' => 'Expiré',
  _ => 'État du défi indisponible',
};
