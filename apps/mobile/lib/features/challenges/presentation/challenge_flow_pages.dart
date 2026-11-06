import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/neon_button.dart';
import '../data/challenge_repository.dart';
import '../domain/challenge.dart';
import 'challenge_providers.dart';

class ChallengeSubmissionPage extends ConsumerStatefulWidget {
  const ChallengeSubmissionPage({
    required this.challengeId,
    this.pickImage,
    this.pickVideo,
    super.key,
  });

  final String challengeId;
  final Future<XFile?> Function({required ImageSource source})? pickImage;
  final Future<XFile?> Function({required ImageSource source})? pickVideo;

  @override
  ConsumerState<ChallengeSubmissionPage> createState() =>
      _ChallengeSubmissionPageState();
}

class _ChallengeSubmissionPageState
    extends ConsumerState<ChallengeSubmissionPage> {
  XFile? _selectedFile;
  String? _uploadedMediaId;
  var _uploadProgress = 0.0;
  var _isSending = false;
  var _isSent = false;
  var _canResumeSubmission = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final daily = ref.watch(dailyChallengesProvider);
    final challenge = daily.asData?.value.activeChallenges
        .where((item) => item.id == widget.challengeId)
        .firstOrNull;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: Text(
          'Relever le défi',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space16),
          child: daily.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(
              child: Text('Impossible de charger ce défi. Réessaie.'),
            ),
            data: (_) => challenge == null
                ? const Center(child: Text('Ce défi n’est plus disponible.'))
                : _buildChallenge(context, challenge),
          ),
        ),
      ),
    );
  }

  Widget _buildChallenge(BuildContext context, ActiveChallenge challenge) {
    if (_isSent) {
      return Center(
        child: AreneCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: AreneColors.success,
                size: 40,
              ),
              const SizedBox(height: AreneTokens.space8),
              Text(
                'Ta réponse est envoyée',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AreneTokens.space8),
              const Text(
                'Merci d’avoir relevé le défi. Tu recevras une notification pour le vote.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (challenge.phase != 'submission') {
      final isVoting = challenge.phase == 'voting';
      return Center(
        child: AreneCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isVoting
                    ? 'Les réponses sont fermées.'
                    : 'Ce défi est terminé.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AreneTokens.space8),
              Text(
                isVoting
                    ? 'Le vote du public est ouvert.'
                    : 'Le verdict du défi est disponible.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AreneTokens.space16),
              NeonButton(
                label: isVoting ? 'Aller voter' : 'Voir les résultats',
                onPressed: () => context.push('/defis/vote/${challenge.id}'),
              ),
            ],
          ),
        ),
      );
    }

    final isSunday = challenge.kind == 'sunday_photo';
    return ListView(
      children: [
        AreneCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                challenge.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AreneTokens.space8),
              Text(
                isSunday
                    ? 'Choisis une photo de ton plus beau coucher de soleil.'
                    : 'Filme ta réponse ou choisis une vidéo dans ta galerie.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.palette.secondaryText),
              ),
              const SizedBox(height: AreneTokens.space16),
              if (_selectedFile case final file?)
                _ChallengeMediaPreview(file: file, isVideo: !isSunday)
              else
                const Text(
                  'Ton média sera préparé automatiquement avant sa publication.',
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: AreneTokens.space16),
              if (!_isSending && _selectedFile == null) ...[
                NeonButton(
                  label: isSunday ? 'Prendre une photo' : 'Filmer une vidéo',
                  onPressed: () => _pickMedia(
                    isSunday ? ImageSource.camera : ImageSource.camera,
                    isSunday: isSunday,
                  ),
                ),
                const SizedBox(height: AreneTokens.space8),
                OutlinedButton.icon(
                  onPressed: () =>
                      _pickMedia(ImageSource.gallery, isSunday: isSunday),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    isSunday ? 'Choisir une photo' : 'Choisir une vidéo',
                  ),
                ),
              ] else if (!_isSending) ...[
                NeonButton(
                  label: _uploadedMediaId == null
                      ? 'Envoyer ma réponse'
                      : _canResumeSubmission
                      ? 'Vérifier ma réponse'
                      : 'Réessayer l’envoi',
                  onPressed: () => _send(challenge),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _selectedFile = null;
                    _uploadedMediaId = null;
                    _canResumeSubmission = false;
                    _errorMessage = null;
                  }),
                  child: const Text('Choisir un autre média'),
                ),
              ] else ...[
                LinearProgressIndicator(value: _uploadProgress),
                const SizedBox(height: AreneTokens.space8),
                Text(
                  _uploadProgress < 1
                      ? 'Envoi de ta réponse…'
                      : 'Préparation de ta réponse…',
                  textAlign: TextAlign.center,
                ),
              ],
              if (_errorMessage case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: AreneTokens.space8),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AreneColors.error),
                  ),
                ),
            ],
          ),
        ),
        if (!isSunday) ...[
          const SizedBox(height: AreneTokens.space12),
          const Text(
            'Après les 10 minutes, les réponses passeront au vote du public.',
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Future<void> _pickMedia(ImageSource source, {required bool isSunday}) async {
    try {
      final picker = ImagePicker();
      final file = isSunday
          ? await (widget.pickImage ?? picker.pickImage)(source: source)
          : await (widget.pickVideo ?? picker.pickVideo)(source: source);
      if (mounted && file != null) {
        setState(() {
          _selectedFile = file;
          _uploadedMediaId = null;
          _canResumeSubmission = false;
          _errorMessage = null;
        });
      }
    } on Exception catch (error, stackTrace) {
      debugPrint(
        'Échec de la sélection du média du défi : $error\n$stackTrace',
      );
      if (mounted) {
        setState(
          () => _errorMessage = 'Impossible d’ouvrir tes médias. Réessaie.',
        );
      }
    }
  }

  Future<void> _send(ActiveChallenge challenge) async {
    final file = _selectedFile;
    if (file == null || _isSending) return;
    setState(() {
      _isSending = true;
      _errorMessage = null;
      _uploadProgress = _uploadedMediaId == null ? 0 : 1;
    });
    try {
      final repository = ref.read(challengeRepositoryProvider);
      final mediaId =
          _uploadedMediaId ??
          await repository.uploadMedia(
            file,
            onProgress: (sent, total) {
              if (!mounted || total <= 0) return;
              setState(() => _uploadProgress = (sent / total).clamp(0, 1));
            },
          );
      if (mounted && _uploadedMediaId == null) {
        setState(() {
          _uploadedMediaId = mediaId;
          _uploadProgress = 1;
        });
      }
      await repository.submitChallenge(challenge, mediaIds: [mediaId]);
      if (mounted) {
        setState(() {
          _isSent = true;
          _uploadedMediaId = null;
          _canResumeSubmission = false;
        });
      }
    } on ChallengeRepositoryException catch (error, stackTrace) {
      debugPrint(
        'Échec de l’envoi de la réponse au défi : $error\n$stackTrace',
      );
      if (mounted) {
        setState(() {
          _errorMessage = error.message;
          _canResumeSubmission = error.canResume;
          _isSending = false;
        });
        if (error.submissionClosed) {
          ref.invalidate(dailyChallengesProvider);
        }
      }
    }
  }
}

class _ChallengeMediaPreview extends StatefulWidget {
  const _ChallengeMediaPreview({required this.file, required this.isVideo});

  final XFile file;
  final bool isVideo;

  @override
  State<_ChallengeMediaPreview> createState() => _ChallengeMediaPreviewState();
}

class _ChallengeMediaPreviewState extends State<_ChallengeMediaPreview> {
  VideoPlayerController? _controller;
  var _previewUnavailable = false;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo && widget.file.path.isNotEmpty) {
      unawaited(_initializeVideo());
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    final controller = VideoPlayerController.file(File(widget.file.path));
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec de l’aperçu vidéo du défi : $error\n$stackTrace');
      await controller.dispose();
      if (mounted) setState(() => _previewUnavailable = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = _controller;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: palette.card,
          child: widget.isVideo
              ? _videoPreview(controller)
              : widget.file.path.isEmpty
              ? _unavailablePreview('Aperçu photo indisponible.')
              : Image.file(
                  File(widget.file.path),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _unavailablePreview('Aperçu photo indisponible.'),
                ),
        ),
      ),
    );
  }

  Widget _videoPreview(VideoPlayerController? controller) {
    if (_previewUnavailable) {
      return _unavailablePreview('Aperçu vidéo indisponible.');
    }
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return GestureDetector(
      onTap: () =>
          controller.value.isPlaying ? controller.pause() : controller.play(),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),
          Icon(
            controller.value.isPlaying
                ? Icons.pause_circle_outline
                : Icons.play_circle_outline,
            size: 44,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _unavailablePreview(String label) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.broken_image_outlined),
        const SizedBox(height: AreneTokens.space4),
        Text(label, textAlign: TextAlign.center),
      ],
    ),
  );
}

class ChallengeVotePage extends ConsumerStatefulWidget {
  const ChallengeVotePage({required this.challengeId, super.key});

  final String challengeId;

  @override
  ConsumerState<ChallengeVotePage> createState() => _ChallengeVotePageState();
}

class _ChallengeVotePageState extends ConsumerState<ChallengeVotePage> {
  var _loading = true;
  var _sendingVote = false;
  var _hasVoted = false;
  String? _votedSubmissionId;
  String? _errorMessage;
  List<ChallengeEntry> _entries = const [];
  List<ChallengeWinner> _winners = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final challenge = ref
        .watch(dailyChallengesProvider)
        .asData
        ?.value
        .activeChallenges
        .where((item) => item.id == widget.challengeId)
        .firstOrNull;
    final showWinners = challenge?.phase == 'results';
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: Text(
          showWinners ? 'Les gagnants' : 'Vote du public',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_errorMessage!, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: _load,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              )
            : showWinners
            ? _winnerList(context)
            : _entryList(context),
      ),
    );
  }

  Widget _entryList(BuildContext context) {
    if (_entries.isEmpty) {
      return const Center(
        child: Text('Les réponses approuvées apparaîtront ici.'),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        Text(
          _hasVoted
              ? 'Ton vote est enregistré. Merci d’avoir fait vibrer l’arène.'
              : 'Choisis la réponse qui mérite ton vote.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AreneTokens.space12),
        for (final entry in _entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AreneTokens.space12),
            child: _EntryCard(
              entry: entry,
              actionLabel: entry.canVote
                  ? _hasVoted
                        ? (_votedSubmissionId == entry.id
                              ? 'Ton vote est enregistré'
                              : null)
                        : 'Voter pour cette réponse'
                  : 'Ta réponse',
              enabled: entry.canVote && !_sendingVote && !_hasVoted,
              onTap: entry.canVote ? () => _vote(entry) : null,
            ),
          ),
      ],
    );
  }

  Widget _winnerList(BuildContext context) {
    if (_winners.isEmpty) {
      return const Center(child: Text('Aucune réponse gagnante cette fois.'));
    }
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        Text(
          'Les réponses gagnantes',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AreneTokens.space12),
        for (final (index, winner) in _winners.indexed)
          if (winner.entry case final entry?)
            Padding(
              padding: const EdgeInsets.only(bottom: AreneTokens.space12),
              child: _EntryCard(
                entry: entry,
                actionLabel: '${index + 1}ᵉ place · ${winner.votes} voix',
                enabled: false,
              ),
            ),
      ],
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final daily = await ref.read(dailyChallengesProvider.future);
      final challenge = daily.activeChallenges
          .where((item) => item.id == widget.challengeId)
          .firstOrNull;
      if (challenge?.phase == 'results') {
        _winners = await ref
            .read(challengeRepositoryProvider)
            .fetchWinners(widget.challengeId);
      } else {
        final response = await ref
            .read(challengeRepositoryProvider)
            .fetchEntries(widget.challengeId);
        _entries = response.items;
        _votedSubmissionId = response.votedSubmissionId;
        _hasVoted = _votedSubmissionId != null;
      }
    } on ChallengeRepositoryException catch (error, stackTrace) {
      debugPrint(
        'Échec du chargement des réponses du défi : $error\n$stackTrace',
      );
      if (mounted) {
        setState(
          () => _errorMessage = 'Impossible de charger les réponses. Réessaie.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _vote(ChallengeEntry entry) async {
    if (_sendingVote || _hasVoted) return;
    setState(() => _sendingVote = true);
    try {
      await ref
          .read(challengeRepositoryProvider)
          .voteForEntry(widget.challengeId, entry.id);
      if (mounted) setState(() => _hasVoted = true);
    } on ChallengeRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du vote au défi : $error\n$stackTrace');
      if (mounted) {
        setState(
          () =>
              _errorMessage = 'Ton vote n’a pas pu être enregistré. Réessaie.',
        );
      }
    } finally {
      if (mounted) setState(() => _sendingVote = false);
    }
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.actionLabel,
    required this.enabled,
    this.onTap,
  });

  final ChallengeEntry entry;
  final String? actionLabel;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
            child: entry.mediaUrl.isEmpty
                ? _mediaPlaceholder(context, entry.mediaType)
                : Image.network(
                    entry.mediaUrl,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _mediaPlaceholder(context, entry.mediaType),
                  ),
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(entry.ownerName, style: Theme.of(context).textTheme.titleSmall),
          if (entry.body.isNotEmpty) Text(entry.body),
          if (actionLabel != null) ...[
            const SizedBox(height: AreneTokens.space8),
            if (enabled)
              NeonButton(label: actionLabel!, onPressed: onTap)
            else
              Text(
                actionLabel!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
          ],
        ],
      ),
    );
  }

  Widget _mediaPlaceholder(BuildContext context, String mediaType) {
    return Container(
      height: 220,
      color: context.palette.cardRelief,
      alignment: Alignment.center,
      child: Icon(
        mediaType == 'video' ? Icons.play_circle_outline : Icons.photo_outlined,
        size: 44,
        color: context.palette.secondaryText,
      ),
    );
  }
}

String? firstOrNull(Iterable<String> values) =>
    values.isEmpty ? null : values.first;
