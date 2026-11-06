import 'dart:async';
import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LiveVideoAccess {
  const LiveVideoAccess({
    required this.appId,
    required this.channelName,
    required this.userAccount,
    required this.token,
    required this.isPublisher,
  });

  final String appId;
  final String channelName;
  final String userAccount;
  final String token;
  final bool isPublisher;
}

class LiveVideoSessionException implements Exception {
  const LiveVideoSessionException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class LiveVideoSession {
  bool get isPublisher;
  int? get remoteUid;
  bool get connected;
  bool get reconnecting;

  Future<void> setActiveRemoteUser(String? userAccount);

  Future<void> connect(
    LiveVideoAccess access, {
    required ValueChanged<int?> onRemoteUserChanged,
    required ValueChanged<bool> onConnectionChanged,
    required ValueChanged<String?> onStatusChanged,
    required VoidCallback onActiveRemoteVideoFrame,
  });

  Future<void> setPublishing(bool enabled);
  Widget localVideoView();
  Widget remoteVideoView();
  Future<void> dispose();
}

typedef LiveVideoSessionFactory = LiveVideoSession Function();

class AgoraLiveVideoSession implements LiveVideoSession {
  RtcEngine? _engine;
  RtcEngineEventHandler? _events;
  VideoViewController? _localView;
  final Map<int, VideoViewController> _remoteViews = {};
  final Map<int, String> _remoteAccounts = {};
  final Set<int> _remoteFrameUids = {};
  String? _activeRemoteAccount;
  ValueChanged<int?>? _onRemoteUserChanged;
  ValueChanged<bool>? _onConnectionChanged;
  ValueChanged<String?>? _onStatusChanged;
  VoidCallback? _onActiveRemoteVideoFrame;
  int? _remoteUid;
  var _publisher = false;
  var _connected = false;
  var _reconnecting = false;
  bool? _lowVideoQuality;

  @override
  bool get isPublisher => _publisher;
  @override
  int? get remoteUid => _remoteUid;
  @override
  bool get connected => _connected;
  @override
  bool get reconnecting => _reconnecting;

  @override
  Future<void> setActiveRemoteUser(String? userAccount) async {
    _activeRemoteAccount = userAccount;
    int? uid;
    for (final entry in _remoteAccounts.entries) {
      if (entry.value == userAccount) {
        uid = entry.key;
        break;
      }
    }
    _remoteUid = uid;
    _onRemoteUserChanged?.call(uid);
    if (uid != null && _remoteFrameUids.contains(uid)) {
      _onActiveRemoteVideoFrame?.call();
    }
  }

  @override
  Future<void> connect(
    LiveVideoAccess access, {
    required ValueChanged<int?> onRemoteUserChanged,
    required ValueChanged<bool> onConnectionChanged,
    required ValueChanged<String?> onStatusChanged,
    required VoidCallback onActiveRemoteVideoFrame,
  }) async {
    if (_engine != null) return;
    _publisher = access.isPublisher;
    _onRemoteUserChanged = onRemoteUserChanged;
    _onConnectionChanged = onConnectionChanged;
    _onStatusChanged = onStatusChanged;
    _onActiveRemoteVideoFrame = onActiveRemoteVideoFrame;
    try {
      if (_publisher) await _requestCameraAndMicrophone();
      final engine = createAgoraRtcEngine();
      _engine = engine;
      await engine.initialize(RtcEngineContext(appId: access.appId));
      final handler = RtcEngineEventHandler(
        onUserJoined: (connection, remoteUid, elapsed) {
          _remoteViews[remoteUid] = VideoViewController.remote(
            rtcEngine: engine,
            canvas: VideoCanvas(
              uid: remoteUid,
              renderMode: RenderModeType.renderModeHidden,
            ),
            connection: connection,
          );
          if (_remoteAccounts[remoteUid] == _activeRemoteAccount) {
            _remoteUid = remoteUid;
            _onRemoteUserChanged?.call(remoteUid);
          }
        },
        onFirstRemoteVideoFrame:
            (connection, remoteUid, width, height, elapsed) {
              _remoteFrameUids.add(remoteUid);
              if (_remoteAccounts[remoteUid] == _activeRemoteAccount) {
                _remoteUid = remoteUid;
                _onRemoteUserChanged?.call(remoteUid);
                _onActiveRemoteVideoFrame?.call();
              }
            },
        onUserOffline: (connection, remoteUid, reason) {
          final view = _remoteViews.remove(remoteUid);
          if (view != null) unawaited(view.dispose());
          _remoteAccounts.remove(remoteUid);
          _remoteFrameUids.remove(remoteUid);
          if (_remoteUid == remoteUid) {
            _remoteUid = null;
            _onRemoteUserChanged?.call(null);
          }
        },
        onUserInfoUpdated: (uid, info) {
          final account = info.userAccount;
          if (account == null) return;
          _remoteAccounts[uid] = account;
          if (account == _activeRemoteAccount) {
            _remoteUid = uid;
            _onRemoteUserChanged?.call(uid);
            if (_remoteFrameUids.contains(uid)) {
              _onActiveRemoteVideoFrame?.call();
            }
          }
        },
        onConnectionStateChanged: (connection, state, reason) {
          _connected = state == ConnectionStateType.connectionStateConnected;
          _reconnecting =
              state == ConnectionStateType.connectionStateConnecting ||
              state == ConnectionStateType.connectionStateReconnecting;
          _onConnectionChanged?.call(_connected);
          _onStatusChanged?.call(
            _reconnecting
                ? 'Connexion faible, on te reconnecte…'
                : state == ConnectionStateType.connectionStateFailed
                ? 'Connexion vidéo interrompue. Réessaie.'
                : null,
          );
        },
        onNetworkQuality: (connection, remoteUid, txQuality, rxQuality) {
          final weak =
              txQuality.index >= QualityType.qualityPoor.index ||
              rxQuality.index >= QualityType.qualityPoor.index;
          if (_publisher && remoteUid == 0) {
            unawaited(_setAdaptiveVideoQuality(weak));
          }
          _onStatusChanged?.call(
            weak ? 'Connexion faible, on te reconnecte…' : null,
          );
        },
        onError: (error, message) {
          _onStatusChanged?.call('Connexion vidéo interrompue. Réessaie.');
        },
        onJoinChannelSuccess: (connection, elapsed) {
          _connected = true;
          _reconnecting = false;
          _onConnectionChanged?.call(true);
          _onStatusChanged?.call(null);
        },
      );
      _events = handler;
      engine.registerEventHandler(handler);
      await engine.enableVideo();
      await engine.enableAudio();
      if (_publisher) {
        await engine.setAINSMode(
          enabled: true,
          mode: AudioAinsMode.ainsModeBalanced,
        );
        await engine.setLowlightEnhanceOptions(
          enabled: true,
          options: const LowlightEnhanceOptions(
            mode: LowLightEnhanceMode.lowLightEnhanceManual,
            level: LowLightEnhanceLevel.lowLightEnhanceLevelHighQuality,
          ),
        );
        await engine.setVideoDenoiserOptions(
          enabled: true,
          options: const VideoDenoiserOptions(
            mode: VideoDenoiserMode.videoDenoiserManual,
            level: VideoDenoiserLevel.videoDenoiserLevelHighQuality,
          ),
        );
        await engine.setColorEnhanceOptions(
          enabled: true,
          options: const ColorEnhanceOptions(
            strengthLevel: .6,
            skinProtectLevel: .8,
          ),
        );
        await engine.setVideoEncoderConfiguration(
          const VideoEncoderConfiguration(
            dimensions: VideoDimensions(width: 640, height: 360),
            frameRate: 15,
          ),
        );
        await engine.startPreview();
        _localView = VideoViewController(
          rtcEngine: engine,
          canvas: const VideoCanvas(uid: 0),
        );
      }
      await engine.joinChannelWithUserAccount(
        token: access.token,
        channelId: access.channelName,
        userAccount: access.userAccount,
        options: ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: _publisher
              ? ClientRoleType.clientRoleBroadcaster
              : ClientRoleType.clientRoleAudience,
          publishCameraTrack: false,
          publishMicrophoneTrack: false,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );
    } on Exception {
      await dispose();
      rethrow;
    }
  }

  Future<void> _requestCameraAndMicrophone() async {
    if (!Platform.isAndroid) {
      throw const LiveVideoSessionException(
        'La diffusion caméra est disponible sur Android.',
      );
    }
    final granted = await const MethodChannel('com.arene/live_permissions')
        .invokeMethod<bool>('requestCameraAndMicrophone');
    if (granted != true) {
      throw const LiveVideoSessionException(
        'Autorise la caméra et le micro pour diffuser.',
      );
    }
  }

  Future<void> _setAdaptiveVideoQuality(bool lowQuality) async {
    final engine = _engine;
    if (!_publisher || engine == null || _lowVideoQuality == lowQuality) {
      return;
    }
    try {
      await engine.setVideoEncoderConfiguration(
        VideoEncoderConfiguration(
          dimensions: lowQuality
              ? const VideoDimensions(width: 426, height: 240)
              : const VideoDimensions(width: 640, height: 360),
          frameRate: lowQuality ? 10 : 15,
        ),
      );
      _lowVideoQuality = lowQuality;
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'adaptation de la qualité vidéo',
        ),
      );
      _onStatusChanged?.call(
        'La qualité vidéo ne peut pas encore être adaptée.',
      );
    }
  }

  @override
  Future<void> setPublishing(bool enabled) async {
    final engine = _engine;
    if (!_publisher || engine == null) return;
    await engine.updateChannelMediaOptions(
      ChannelMediaOptions(
        publishCameraTrack: enabled,
        publishMicrophoneTrack: enabled,
      ),
    );
  }

  @override
  Widget localVideoView() {
    final view = _localView;
    return view == null
        ? const SizedBox.shrink()
        : AgoraVideoView(controller: view);
  }

  @override
  Widget remoteVideoView() {
    final uid = _remoteUid;
    final view = uid == null ? null : _remoteViews[uid];
    return view == null
        ? const SizedBox.shrink()
        : AgoraVideoView(controller: view);
  }

  @override
  Future<void> dispose() async {
    final engine = _engine;
    final events = _events;
    _engine = null;
    _events = null;
    final localView = _localView;
    _localView = null;
    if (localView != null) await localView.dispose();
    for (final view in _remoteViews.values) {
      await view.dispose();
    }
    _remoteViews.clear();
    _remoteAccounts.clear();
    _remoteFrameUids.clear();
    _activeRemoteAccount = null;
    _remoteUid = null;
    _connected = false;
    _reconnecting = false;
    if (engine == null) return;
    if (events != null) engine.unregisterEventHandler(events);
    await engine.leaveChannel();
    await engine.release();
  }
}
