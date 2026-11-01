import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../domain/live_battle.dart';

abstract interface class GiftCryPlayer {
  Future<void> play(LiveGiftConfirmed confirmation);

  Future<void> stop();

  Future<void> dispose();
}

class DeviceGiftCryPlayer implements GiftCryPlayer {
  DeviceGiftCryPlayer({AudioPlayer? player, FlutterTts? speech})
    : _player = player ?? AudioPlayer(),
      _speech = speech ?? FlutterTts();

  static const _sampleRate = 16000;
  static const _durationSeconds = .82;
  static const _androidContext = AudioContextAndroid(
    contentType: AndroidContentType.sonification,
    usageType: AndroidUsageType.assistanceSonification,
    audioFocus: AndroidAudioFocus.none,
  );
  static final _audioContext = AudioContext(
    android: _androidContext,
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  final AudioPlayer _player;
  final FlutterTts _speech;
  var _configured = false;
  Completer<void>? _activeCancellation;

  @override
  Future<void> play(LiveGiftConfirmed confirmation) async {
    final cancellation = Completer<void>();
    _activeCancellation = cancellation;
    try {
      await _configure();
      if (cancellation.isCompleted) return;

      final completionSignal = Completer<void>();
      final completionSubscription = _player.onPlayerComplete.listen((_) {
        if (!completionSignal.isCompleted) completionSignal.complete();
      });
      try {
        await _player.play(
          BytesSource(GiftCryWaveform.forGift(confirmation.gift.id)),
          volume: .35,
          ctx: _audioContext,
        );
        await Future.any<void>([completionSignal.future, cancellation.future])
            .timeout(const Duration(seconds: 2));
      } finally {
        await completionSubscription.cancel();
      }
      if (cancellation.isCompleted) return;

      await Future.any<void>([
        _speech
            .speak(
              '${confirmation.donorName} offre ${confirmation.gift.name} !',
            )
            .then<void>((_) {}),
        cancellation.future,
      ]);
    } finally {
      if (identical(_activeCancellation, cancellation)) {
        _activeCancellation = null;
      }
    }
  }

  @override
  Future<void> stop() async {
    final cancellation = _activeCancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
    await _player.stop();
    await _speech.stop();
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }

  Future<void> _configure() async {
    if (_configured) return;
    await _speech.awaitSpeakCompletion(true);
    await _speech.setLanguage('fr-FR');
    await _speech.setSpeechRate(.48);
    await _speech.setVolume(.75);
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _speech.setAudioAttributesForNavigation();
    }
    await _speech.setIosAudioCategory(
      IosTextToSpeechAudioCategory.ambient,
      const [],
    );
    _configured = true;
  }
}

class GiftCryWaveform {
  const GiftCryWaveform._();

  static Uint8List forGift(String giftId) {
    const sampleRate = DeviceGiftCryPlayer._sampleRate;
    const durationSeconds = DeviceGiftCryPlayer._durationSeconds;
    final sampleCount = (sampleRate * durationSeconds).round();
    final dataLength = sampleCount * 2;
    final bytes = Uint8List(44 + dataLength);
    final header = ByteData.sublistView(bytes);
    _writeAscii(bytes, 0, 'RIFF');
    header.setUint32(4, 36 + dataLength, Endian.little);
    _writeAscii(bytes, 8, 'WAVE');
    _writeAscii(bytes, 12, 'fmt ');
    header
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, sampleRate, Endian.little)
      ..setUint32(28, sampleRate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little);
    _writeAscii(bytes, 36, 'data');
    header.setUint32(40, dataLength, Endian.little);

    var noiseSeed = 17 + giftId.hashCode.abs() % 997;
    for (var index = 0; index < sampleCount; index++) {
      final time = index / sampleRate;
      final progress = time / durationSeconds;
      noiseSeed = (noiseSeed * 1103515245 + 12345) & 0x7fffffff;
      final noise = (noiseSeed / 1073741823.5) - 1;
      final sample = _sampleForGift(giftId, time, progress, noise);
      final bounded = sample.clamp(-1.0, 1.0);
      header.setInt16(44 + index * 2, (bounded * 32767).round(), Endian.little);
    }
    return bytes;
  }

  static double _sampleForGift(
    String giftId,
    double time,
    double progress,
    double noise,
  ) {
    final fade = math.pow(1 - progress, 1.3).toDouble();
    switch (giftId) {
      case 'applaudissements' || 'sponsor-applaudissements':
        final pulses = math.pow((math.sin(progress * math.pi * 24)).abs(), 5);
        return noise * pulses * fade * .42;
      case 'tambour':
        final pitch = 145 - 90 * progress;
        return (math.sin(2 * math.pi * pitch * time) +
                .32 * math.sin(4 * math.pi * pitch * time)) *
            fade *
            .55;
      case 'flamme':
        final swell = math.sin(math.pi * progress).abs();
        return (noise * .55 +
                math.sin(2 * math.pi * (180 + 500 * progress) * time) * .2) *
            swell *
            .48;
      case 'projecteur':
        return (math.sin(2 * math.pi * 660 * time) +
                .55 * math.sin(2 * math.pi * 880 * time) +
                .28 * math.sin(2 * math.pi * 1320 * time)) *
            fade *
            .22;
      case 'ola':
        final pitch = 360 + 500 * progress;
        final swell = math.sin(math.pi * progress);
        return math.sin(2 * math.pi * pitch * time) * swell * .42;
      case 'echarpe':
        final clap = math.pow((math.sin(progress * math.pi * 10)).abs(), 12);
        return noise * clap * fade * .58;
      case 'couronne':
        return (_bell(time, 784) + _bell(time, 988) + _bell(time, 1175)) *
            fade *
            .28;
      case 'trophee-or':
        final notes = _bell(time, 523) + _bell(time, 659) + _bell(time, 784);
        return notes * fade * .32;
      case 'grande-arene':
        final rise = math.sin(math.pi * progress / 2);
        final crowdPulse = math.pow(
          (math.sin(progress * math.pi * 20)).abs(),
          2,
        );
        final bass = math.sin(2 * math.pi * (65 + 35 * progress) * time);
        return (noise * crowdPulse * .55 + bass * .35) * rise * fade * .65;
      default:
        return math.sin(2 * math.pi * 440 * time) * fade * .3;
    }
  }

  static double _bell(double time, double frequency) =>
      math.sin(2 * math.pi * frequency * time) * math.exp(-time * 4.2);

  static void _writeAscii(Uint8List bytes, int offset, String value) {
    for (var index = 0; index < value.length; index++) {
      bytes[offset + index] = value.codeUnitAt(index);
    }
  }
}
