import 'dart:io';

import 'package:arene_mobile/features/live/data/live_video_session.dart';
import 'package:flutter/widgets.dart';

class FakeLiveVideoSession implements LiveVideoSession {
  static final videoFrameImage = MemoryImage(
    File(
      '${Directory.current.path}/../../.local/medias-essai/orion-duel.jpg',
    ).readAsBytesSync(),
  );

  @override
  bool isPublisher = false;
  @override
  int? remoteUid;
  @override
  bool connected = false;
  @override
  bool reconnecting = false;
  VoidCallback? _onActiveRemoteVideoFrame;
  ValueChanged<bool>? _onConnectionChanged;
  ValueChanged<String?>? _onStatusChanged;

  @override
  Future<void> connect(
    LiveVideoAccess access, {
    required ValueChanged<int?> onRemoteUserChanged,
    required ValueChanged<bool> onConnectionChanged,
    required ValueChanged<String?> onStatusChanged,
    required VoidCallback onActiveRemoteVideoFrame,
  }) async {
    isPublisher = access.isPublisher;
    _onActiveRemoteVideoFrame = onActiveRemoteVideoFrame;
    _onConnectionChanged = onConnectionChanged;
    _onStatusChanged = onStatusChanged;
    connected = true;
    remoteUid = isPublisher ? null : 101;
    onConnectionChanged(true);
    onRemoteUserChanged(remoteUid);
    onStatusChanged(null);
  }

  @override
  Future<void> setActiveRemoteUser(String? userAccount) async {
    if (userAccount != null && connected) _onActiveRemoteVideoFrame?.call();
  }

  void simulateReconnection() {
    connected = false;
    reconnecting = true;
    _onConnectionChanged?.call(false);
    _onStatusChanged?.call('Connexion faible, on te reconnecte…');
  }

  @override
  Future<void> setPublishing(bool enabled) async {}

  @override
  Widget localVideoView() => _fixedVideoFrame();

  @override
  Widget remoteVideoView() => _fixedVideoFrame();

  @override
  Future<void> dispose() async {
    connected = false;
    remoteUid = null;
    _onActiveRemoteVideoFrame = null;
    _onConnectionChanged = null;
    _onStatusChanged = null;
  }

  Widget _fixedVideoFrame() => Image(image: videoFrameImage, fit: BoxFit.cover);
}
