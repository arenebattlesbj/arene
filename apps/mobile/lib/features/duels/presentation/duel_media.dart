import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../domain/duel.dart';

class DuelMediaPlaybackGroup {
  final _activeCandidateId = ValueNotifier<String?>(null);
  final _pauseCallbacks = <String, Future<bool> Function()>{};

  ValueListenable<String?> get activeCandidateId => _activeCandidateId;

  bool isActive(String candidateId) => _activeCandidateId.value == candidateId;

  void register(String candidateId, Future<bool> Function() pause) {
    _pauseCallbacks[candidateId] = pause;
  }

  void unregister(String candidateId) {
    _pauseCallbacks.remove(candidateId);
  }

  Future<bool> activate(String candidateId) async {
    _activeCandidateId.value = candidateId;
    final paused = await Future.wait([
      for (final entry in _pauseCallbacks.entries)
        if (entry.key != candidateId) entry.value(),
    ]);
    return paused.every((didPause) => didPause);
  }

  Future<void> stop() async {
    _activeCandidateId.value = null;
    await Future.wait(_pauseCallbacks.values.map((pause) => pause()));
  }

  void dispose() {
    _pauseCallbacks.clear();
    _activeCandidateId.dispose();
  }
}

class DuelMedia extends StatefulWidget {
  const DuelMedia({
    super.key,
    required this.initial,
    required this.camp,
    this.height = 112,
    this.expand = false,
    this.mediaType,
    this.imageUrl,
    this.videoUrl,
    this.candidateId,
    this.playbackGroup,
    this.allowVideoPlayback = true,
    this.campColor,
  });

  final String initial;
  final DuelCamp camp;
  final double height;
  final bool expand;
  final DuelMediaType? mediaType;
  final String? imageUrl;
  final String? videoUrl;
  final String? candidateId;
  final DuelMediaPlaybackGroup? playbackGroup;
  final bool allowVideoPlayback;
  final Color? campColor;

  @override
  State<DuelMedia> createState() => _DuelMediaState();
}

class _DuelMediaState extends State<DuelMedia> {
  VideoPlayerController? _controller;
  bool _isInitializing = false;
  bool _lastPlaying = false;
  bool _lastHasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _registerPauseCallback(widget);
  }

  @override
  void didUpdateWidget(covariant DuelMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playbackGroup != widget.playbackGroup ||
        oldWidget.candidateId != widget.candidateId) {
      _unregisterPauseCallback(oldWidget);
      _registerPauseCallback(widget);
    }
    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.candidateId != widget.candidateId) {
      _releaseController();
      _errorMessage = null;
    }
  }

  @override
  void dispose() {
    _unregisterPauseCallback(widget);
    _releaseController();
    super.dispose();
  }

  void _registerPauseCallback(DuelMedia media) {
    final candidateId = media.candidateId;
    final group = media.playbackGroup;
    if (candidateId != null && group != null) {
      group.register(candidateId, _pauseForPlaybackSwitch);
    }
  }

  void _unregisterPauseCallback(DuelMedia media) {
    final candidateId = media.candidateId;
    final group = media.playbackGroup;
    if (candidateId != null && group != null) group.unregister(candidateId);
  }

  Future<bool> _pauseForPlaybackSwitch() async {
    final controller = _controller;
    if (controller == null || !controller.value.isPlaying) return true;
    try {
      await controller.pause();
      return true;
    } on PlatformException {
      _showPauseFailure();
      return false;
    } on MissingPluginException {
      _showPauseFailure();
      return false;
    } on UnimplementedError {
      _showPauseFailure();
      return false;
    }
  }

  void _onControllerChanged() {
    final controller = _controller;
    if (!mounted || controller == null) return;
    final isPlaying = controller.value.isPlaying;
    final hasError = controller.value.hasError;
    if (isPlaying == _lastPlaying && hasError == _lastHasError) return;
    _lastPlaying = isPlaying;
    _lastHasError = hasError;
    setState(() {
      if (hasError) _errorMessage = 'Une erreur est survenue. Réessaie.';
    });
  }

  Future<void> _toggleVideo() async {
    final group = widget.playbackGroup;
    final candidateId = widget.candidateId;
    final uri = _secureVideoUri(widget.videoUrl);
    if (group == null || candidateId == null || uri == null) {
      setState(() => _errorMessage = 'Une erreur est survenue. Réessaie.');
      return;
    }

    final current = _controller;
    if (current != null && current.value.isInitialized) {
      try {
        if (current.value.isPlaying) {
          await current.pause();
        } else {
          final paused = await group.activate(candidateId);
          if (!paused) {
            _showPlaybackError();
            return;
          }
          await current.play();
        }
      } on PlatformException {
        _setVideoError(current);
      } on MissingPluginException {
        _setVideoError(current);
      } on UnimplementedError {
        _setVideoError(current);
      }
      return;
    }
    if (_isInitializing) return;

    final paused = await group.activate(candidateId);
    if (!paused) {
      _showPlaybackError();
      return;
    }
    if (!mounted || !group.isActive(candidateId)) return;
    final controller = VideoPlayerController.networkUrl(uri);
    controller.addListener(_onControllerChanged);
    setState(() {
      _controller = controller;
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted ||
          _controller != controller ||
          !group.isActive(candidateId)) {
        return;
      }
      await controller.play();
    } on PlatformException {
      _setVideoError(controller);
    } on MissingPluginException {
      _setVideoError(controller);
    } on UnimplementedError {
      _setVideoError(controller);
    } finally {
      if (mounted && _controller == controller) {
        setState(() => _isInitializing = false);
      }
    }
  }

  void _setVideoError(VideoPlayerController controller) {
    if (!mounted || _controller != controller) return;
    final group = widget.playbackGroup;
    if (group != null) unawaited(group.stop());
    setState(() {
      _errorMessage = 'Une erreur est survenue. Réessaie.';
      _isInitializing = false;
    });
  }

  void _showPlaybackError() {
    if (!mounted) return;
    final group = widget.playbackGroup;
    if (group != null) unawaited(group.stop());
    setState(() {
      _errorMessage = 'Une erreur est survenue. Réessaie.';
      _isInitializing = false;
    });
  }

  void _showPauseFailure() {
    if (!mounted) return;
    setState(() {
      _errorMessage = 'Une erreur est survenue. Réessaie.';
    });
  }

  void _releaseController() {
    final controller = _controller;
    if (controller == null) return;
    controller.removeListener(_onControllerChanged);
    _controller = null;
    unawaited(controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final campColor =
        widget.campColor ??
        (widget.camp == DuelCamp.a ? AreneColors.campA : AreneColors.campB);
    return Container(
      height: widget.expand ? null : widget.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            campColor.withValues(alpha: .64),
            AreneColors.abyss,
            campColor.withValues(alpha: .24),
          ],
        ),
      ),
      child: _buildMedia(context, campColor),
    );
  }

  Widget _buildMedia(BuildContext context, Color campColor) {
    if (widget.mediaType == DuelMediaType.video) {
      return _buildVideo(context);
    }
    final imageUrl = widget.imageUrl;
    if (imageUrl == null) {
      return widget.mediaType == DuelMediaType.image
          ? _message(context, 'Une erreur est survenue. Réessaie.')
          : Text(
              widget.initial,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: AreneColors.ivory,
                shadows: [
                  Shadow(
                    color: campColor.withValues(alpha: .9),
                    blurRadius: AreneTokens.space12,
                  ),
                ],
              ),
            );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: Image.network(
        imageUrl,
        width: double.infinity,
        height: widget.expand ? double.infinity : widget.height,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.4),
        errorBuilder: (context, error, stackTrace) =>
            _message(context, 'Une erreur est survenue. Réessaie.'),
      ),
    );
  }

  Widget _buildVideo(BuildContext context) {
    final videoUrl = _secureVideoUri(widget.videoUrl);
    if (!widget.allowVideoPlayback ||
        widget.playbackGroup == null ||
        widget.candidateId == null) {
      final posterUrl = widget.imageUrl;
      if (posterUrl != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
          child: Image.network(
            posterUrl,
            width: double.infinity,
            height: widget.expand ? double.infinity : widget.height,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.4),
            errorBuilder: (context, error, stackTrace) =>
                _message(context, 'Une erreur est survenue. Réessaie.'),
          ),
        );
      }
    }
    if (videoUrl == null || widget.videoUrl == null) {
      return _message(context, 'Une erreur est survenue. Réessaie.');
    }
    if (!widget.allowVideoPlayback ||
        widget.playbackGroup == null ||
        widget.candidateId == null) {
      return _message(context, 'Ouvre le duel pour lire la vidéo');
    }
    final controller = _controller;
    if (_errorMessage != null) {
      return _message(context, _errorMessage!);
    }
    if (controller == null || !controller.value.isInitialized) {
      return Center(
        child: FilledButton.icon(
          onPressed: _isInitializing ? null : _toggleVideo,
          style: FilledButton.styleFrom(
            backgroundColor: context.palette.cardRelief,
            foregroundColor: context.palette.text,
          ),
          icon: _isInitializing
              ? const SizedBox(
                  width: AreneTokens.iconSize,
                  height: AreneTokens.iconSize,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.play_arrow),
          label: Text(
            _isInitializing ? 'Chargement…' : 'Lire la vidéo',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.4),
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(AreneTokens.space8),
              child: IconButton.filled(
                tooltip: controller.value.isPlaying
                    ? 'Mettre en pause'
                    : 'Reprendre la vidéo',
                onPressed: _toggleVideo,
                style: IconButton.styleFrom(
                  backgroundColor: context.palette.cardRelief,
                  foregroundColor: context.palette.text,
                ),
                icon: Icon(
                  controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(BuildContext context, String message) => Padding(
    padding: const EdgeInsets.all(AreneTokens.space8),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: AreneColors.ivory),
    ),
  );
}

Uri? _secureVideoUri(String? url) {
  if (url == null) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) return null;
  return uri;
}
