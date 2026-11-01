import 'dart:async';
import 'dart:collection';

import 'live_battle.dart';

typedef GiftCryPlayback = Future<void> Function(LiveGiftConfirmed gift);
typedef GiftCryErrorHandler = void Function(
  LiveGiftConfirmed gift,
  Object error,
  StackTrace stackTrace,
);
typedef GiftCryOverflowHandler = void Function(LiveGiftConfirmed gift);

class GiftCryQueue {
  GiftCryQueue({
    required this.play,
    required this.onError,
    required this.onOverflow,
    this.maxPending = 3,
  }) : assert(maxPending > 0);

  final GiftCryPlayback play;
  final GiftCryErrorHandler onError;
  final GiftCryOverflowHandler onOverflow;
  final int maxPending;
  final Queue<LiveGiftConfirmed> _pending = Queue<LiveGiftConfirmed>();
  Completer<void>? _drainCompleter;
  var _isPlaying = false;

  int get pendingCount => _pending.length;
  bool get isPlaying => _isPlaying;

  bool enqueue(LiveGiftConfirmed gift) {
    if (_isPlaying && _pending.length >= maxPending) {
      onOverflow(gift);
      return false;
    }

    _pending.addLast(gift);
    if (!_isPlaying) {
      _isPlaying = true;
      _drainCompleter = Completer<void>();
      unawaited(_drain());
    }
    return true;
  }

  void clearPending() => _pending.clear();

  Future<void> get drained => _drainCompleter?.future ?? Future<void>.value();

  Future<void> _drain() async {
    try {
      while (_pending.isNotEmpty) {
        final gift = _pending.removeFirst();
        try {
          await play(gift);
        } on Exception catch (error, stackTrace) {
          onError(gift, error, stackTrace);
        }
      }
    } finally {
      _isPlaying = false;
      _drainCompleter?.complete();
      _drainCompleter = null;
      if (_pending.isNotEmpty) {
        _isPlaying = true;
        _drainCompleter = Completer<void>();
        unawaited(_drain());
      }
    }
  }
}
