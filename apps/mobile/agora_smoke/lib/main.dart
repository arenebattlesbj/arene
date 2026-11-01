import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const AgoraSmokeApp());
}

class AgoraSmokeApp extends StatelessWidget {
  const AgoraSmokeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AgoraSmokePage(),
    );
  }
}

class AgoraSmokePage extends StatefulWidget {
  const AgoraSmokePage({super.key});

  @override
  State<AgoraSmokePage> createState() => _AgoraSmokePageState();
}

class _AgoraSmokePageState extends State<AgoraSmokePage> {
  final _appId = TextEditingController();
  final _token = TextEditingController();
  final _channel = TextEditingController(text: 'arene-b011-test');
  final _uid = TextEditingController(text: '1001');
  final _remoteViews = <int, VideoViewController>{};
  RtcEngine? _engine;
  RtcEngineEventHandler? _events;
  final _remoteUids = <int>{};
  bool _isBroadcaster = true;
  bool _joining = false;
  bool _joined = false;
  String _status = 'Prêt pour le test';
  String? _firstFrame;
  String? _stats;

  @override
  void dispose() {
    _appId.dispose();
    _token.dispose();
    _channel.dispose();
    _uid.dispose();
    for (final controller in _remoteViews.values) {
      controller.dispose();
    }
    final engine = _engine;
    final events = _events;
    if (engine != null) {
      if (events != null) engine.unregisterEventHandler(events);
      engine.leaveChannel();
      engine.release();
    }
    super.dispose();
  }

  Future<void> _join() async {
    final appId = _appId.text.trim();
    final token = _token.text.trim();
    final channel = _channel.text.trim();
    final uid = int.tryParse(_uid.text.trim());
    if (appId.length != 32 || token.isEmpty || channel.isEmpty || uid == null || uid <= 0) {
      _setStatus('Vérifie l’App ID, le jeton temporaire, le canal et l’UID.');
      return;
    }
    setState(() {
      _joining = true;
      _status = 'Connexion en cours…';
      _firstFrame = null;
      _stats = null;
    });

    try {
      if (_isBroadcaster) {
        final permissions = await [Permission.camera, Permission.microphone].request();
        if (permissions.values.any((status) => !status.isGranted)) {
          _setStatus('Autorise la caméra et le micro pour tester le rôle créateur.');
          return;
        }
      }

      final engine = createAgoraRtcEngine();
      _engine = engine;
      await engine.initialize(RtcEngineContext(appId: appId));
      final handler = RtcEngineEventHandler(
        onError: (error, message) => _setStatus('Erreur Agora $error : $message'),
        onJoinChannelSuccess: (connection, elapsed) {
          if (!mounted) return;
          setState(() {
            _joined = true;
            _joining = false;
            _status = 'Connecté en $elapsed ms ($_roleName).';
          });
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          final view = VideoViewController.remote(
            rtcEngine: engine,
            canvas: VideoCanvas(uid: remoteUid, renderMode: RenderModeType.renderModeFit),
            connection: connection,
          );
          _remoteViews[remoteUid] = view;
          if (!mounted) return;
          setState(() {
            _remoteUids.add(remoteUid);
            _status = 'Participant $remoteUid connecté.';
          });
        },
        onUserOffline: (connection, remoteUid, reason) {
          _remoteViews.remove(remoteUid)?.dispose();
          if (!mounted) return;
          setState(() {
            _remoteUids.remove(remoteUid);
            _status = 'Participant $remoteUid déconnecté.';
          });
        },
        onFirstRemoteVideoFrame: (connection, remoteUid, width, height, elapsed) {
          if (!mounted) return;
          setState(() {
            _firstFrame = '$width×$height en $elapsed ms';
            _status = 'Première image reçue du participant $remoteUid.';
          });
        },
        onRtcStats: (connection, stats) {
          if (!mounted) return;
          setState(() {
            _stats = 'Délai ${stats.lastmileDelay ?? 0} ms · '
                'émission ${stats.txVideoKBitRate ?? 0} kb/s · '
                'réception ${stats.rxVideoKBitRate ?? 0} kb/s · '
                'pertes ↑ ${stats.txPacketLossRate ?? 0}% / '
                '↓ ${stats.rxPacketLossRate ?? 0}%';
          });
        },
        onConnectionStateChanged: (connection, state, reason) {
          _setStatus('Connexion : ${state.name} (${reason.name}).');
        },
      );
      _events = handler;
      engine.registerEventHandler(handler);
      await engine.enableVideo();
      await engine.enableAudio();
      if (_isBroadcaster) {
        await engine.setVideoEncoderConfiguration(
          const VideoEncoderConfiguration(
            dimensions: VideoDimensions(width: 640, height: 360),
            frameRate: 15,
          ),
        );
        await engine.startPreview();
      }
      await engine.joinChannel(
        token: token,
        channelId: channel,
        uid: uid,
        options: ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: _isBroadcaster
              ? ClientRoleType.clientRoleBroadcaster
              : ClientRoleType.clientRoleAudience,
          publishCameraTrack: _isBroadcaster,
          publishMicrophoneTrack: _isBroadcaster,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );
    } on AgoraRtcException catch (error) {
      _setStatus('Erreur Agora ${error.code}: ${error.message}');
      _joining = false;
      await _releaseEngine();
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _leave() async {
    final engine = _engine;
    if (engine == null) return;
    try {
      await engine.leaveChannel();
      await _releaseEngine();
      if (!mounted) return;
      setState(() {
        _joined = false;
        _remoteUids.clear();
        _firstFrame = null;
        for (final controller in _remoteViews.values) {
          controller.dispose();
        }
        _remoteViews.clear();
        _status = 'Déconnecté.';
      });
    } on AgoraRtcException catch (error) {
      _setStatus('Erreur Agora ${error.code}: ${error.message}');
    }
  }

  Future<void> _releaseEngine() async {
    final engine = _engine;
    final events = _events;
    _engine = null;
    _events = null;
    _joined = false;
    if (engine == null) return;
    if (events != null) engine.unregisterEventHandler(events);
    await engine.release();
    for (final controller in _remoteViews.values) {
      controller.dispose();
    }
    _remoteViews.clear();
    _remoteUids.clear();
  }

  String get _roleName => _isBroadcaster ? 'créateur' : 'spectateur';

  void _setStatus(String status) {
    if (mounted) setState(() => _status = status);
  }

  Widget _videoBox({required Widget child}) {
    return AspectRatio(
      aspectRatio: 9 / 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(color: Colors.black, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final engine = _engine;
    return Scaffold(
      appBar: AppBar(title: const Text('Essai technique Agora · B-011')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Prototype isolé : aucune donnée de production.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ne saisis jamais le certificat App dans l’application. Utilise uniquement un jeton RTC temporaire.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _appId,
            enabled: !_joined && !_joining,
            decoration: const InputDecoration(labelText: 'Agora App ID'),
          ),
          TextField(
            controller: _token,
            enabled: !_joined && !_joining,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Jeton RTC temporaire'),
          ),
          TextField(
            controller: _channel,
            enabled: !_joined && !_joining,
            decoration: const InputDecoration(labelText: 'Canal de test'),
          ),
          TextField(
            controller: _uid,
            enabled: !_joined && !_joining,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'UID (identique à celui du jeton)'),
          ),
          DropdownButtonFormField<bool>(
            initialValue: _isBroadcaster,
            decoration: const InputDecoration(labelText: 'Rôle'),
            items: const [
              DropdownMenuItem(value: true, child: Text('Créateur (publie audio/vidéo)')),
              DropdownMenuItem(value: false, child: Text('Spectateur')),
            ],
            onChanged: _joined || _joining ? null : (value) => setState(() => _isBroadcaster = value ?? true),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _joining ? null : _joined ? _leave : _join,
            child: Text(_joining ? 'Connexion…' : _joined ? 'Quitter le canal' : 'Rejoindre le canal'),
          ),
          const SizedBox(height: 12),
          Text(_status, key: const Key('agora-status')),
          if (_firstFrame != null) Text('Première image distante : $_firstFrame'),
          if (_stats != null) Text(_stats!),
          const SizedBox(height: 12),
          if (engine != null && _joined && _isBroadcaster)
            _videoBox(
              child: AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine: engine,
                  canvas: const VideoCanvas(uid: 0),
                ),
              ),
            ),
          for (final uid in _remoteUids)
            if (engine != null && _remoteViews[uid] != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _videoBox(
                  child: AgoraVideoView(controller: _remoteViews[uid]!),
                ),
              ),
          if (_joined && _remoteUids.isEmpty && !_isBroadcaster)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('En attente d’un créateur dans ce canal…'),
            ),
        ],
      ),
    );
  }
}
