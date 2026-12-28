import 'dart:async';

import '../../../core/core.dart';
import '../data/call_media.dart';
import '../model/call.dart';

/// The call of this moment, or null. There is only one at a time.
final callProvider = NotifierProvider<CallController, Call?>(
  CallController.new,
);

/// Brings two people together. The phones talk to each other directly, only the
/// messages that lead to that go over the live connection.
class CallController extends Notifier<Call?> {
  /// After this the call counts as not answered.
  static const Duration ringTime = Duration(seconds: 45);

  /// A tunnel or a change from Wi-Fi to mobile data may take that long.
  static const Duration _breakTime = Duration(seconds: 15);
  static const Duration _goodbyeTime = Duration(seconds: 2);

  /// Enough while you build the app. See the steps of this module.
  static const List<Json> _publicServers = [
    {'urls': 'stun:stun.l.google.com:19302'},
  ];

  /// Null while it rings and after the end. Shows the videos.
  CallMedia? media;

  /// What the other phone offered.
  String? _offer;

  /// Arrived while it still rings.
  final List<Json> _early = [];
  Timer? _timer;

  LiveController get _live => ref.read(liveProvider.notifier);

  @override
  Call? build() {
    final me = ref.watch(sessionProvider.select((session) => session.userId));
    if (me != null) {
      final messages = ref
          .watch(liveProvider.notifier)
          .channel('user-$me')
          .listen((message) => unawaited(_receive(message)));
      ref.onDispose(messages.cancel);
    }
    ref.onDispose(_release);
    return null;
  }

  /// Calls somebody. Throws a [Failure] when the user does not allow the
  /// microphone or the camera.
  Future<void> start(CallPeer peer, {bool hasVideo = false}) async {
    if (state != null) return;
    final call = state = Call(
      id: Id.create(),
      peer: peer,
      hasVideo: hasVideo,
      phase: CallPhase.calling,
      isSpeakerOn: hasVideo,
    );
    await _guard(call, () async {
      final media = await _open(call);
      final offer = await media.createOffer();
      if (!_isCurrent(call)) return;
      _send('invite', {
        'video': hasVideo,
        'offer': offer,
        'from': {'id': ref.read(sessionProvider).userId},
      });
      _timer = Timer(ringTime, () => _finish(CallEnd.noAnswer));
    });
  }

  Future<void> accept() async {
    final call = state;
    final offer = _offer;
    if (call == null || offer == null || call.phase != CallPhase.incoming) {
      return;
    }
    _timer?.cancel();
    state = call.copyWith(phase: CallPhase.connecting);
    await _guard(call, () async {
      final media = await _open(call);
      final answer = await media.createAnswer(offer);
      for (final candidate in _early) {
        await media.addCandidate(candidate);
      }
      _early.clear();
      if (_isCurrent(call)) _send('answer', {'answer': answer});
    });
  }

  /// Ends the call, declines it or stops calling.
  void hangUp() => _finish(
    state?.phase == CallPhase.incoming ? CallEnd.declined : CallEnd.hungUp,
  );

  void toggleMuted() => _change((call) {
    media?.setMuted(isMuted: !call.isMuted);
    return call.copyWith(isMuted: !call.isMuted);
  });

  void toggleCamera() => _change((call) {
    media?.setCameraOn(isOn: !call.isCameraOn);
    return call.copyWith(isCameraOn: !call.isCameraOn);
  });

  void toggleSpeaker() => _change((call) {
    unawaited(media?.setSpeakerOn(isOn: !call.isSpeakerOn));
    return call.copyWith(isSpeakerOn: !call.isSpeakerOn);
  });

  Future<void> switchCamera() async => media?.switchCamera();

  void _change(Call Function(Call call) change) {
    if (state case final call? when call.phase != CallPhase.ended) {
      state = change(call);
    }
  }

  bool _isCurrent(Call call) =>
      ref.mounted && state?.id == call.id && state?.phase != CallPhase.ended;

  /// Something that goes wrong ends the call for both.
  Future<void> _guard(Call call, Future<void> Function() job) async {
    try {
      await job();
    } catch (_) {
      if (_isCurrent(call)) _finish(CallEnd.failed);
      rethrow;
    }
  }

  Future<CallMedia> _open(Call call) async {
    final media = ref.read(callMediaProvider)();
    await media.open(hasVideo: call.hasVideo, servers: await _servers());
    if (!_isCurrent(call)) {
      await media.close();
      throw const Failure(FailureType.cancelled);
    }
    this.media = media;
    media.candidates.listen((candidate) {
      if (_isCurrent(call)) _send('candidate', candidate);
    });
    media.connection.listen((connection) {
      if (_isCurrent(call)) _follow(connection);
    });
    return media;
  }

  Future<List<Json>> _servers() async {
    try {
      final json = await ref.read(apiClientProvider).get('/calls/servers');
      final servers = json.getList('servers', (server) => server);
      return servers.isEmpty ? _publicServers : servers;
    } on Failure catch (failure) {
      Log.w('Uses the public servers', tag: 'calls', error: failure);
      return _publicServers;
    }
  }

  void _follow(MediaConnection connection) {
    switch (connection) {
      case MediaConnection.connecting:
        break;
      case MediaConnection.connected:
        _timer?.cancel();
        _change(
          (call) => call.copyWith(
            phase: CallPhase.talking,
            startedAt: call.startedAt ?? clock.now(),
          ),
        );
      case MediaConnection.interrupted:
        _timer?.cancel();
        _timer = Timer(_breakTime, () => _finish(CallEnd.failed));
        _change((call) => call.copyWith(phase: CallPhase.connecting));
      case MediaConnection.failed:
        _finish(CallEnd.failed);
    }
  }

  Future<void> _receive(LiveMessage message) async {
    final data = message.data;
    final id = data.getString('call');
    final call = state;
    if (message.event == 'call.invite') {
      final peer = data.getObjectOrNull('from', CallPeer.fromJson);
      if (peer == null || call?.id == id) return;
      if (call != null) {
        return _sendTo(peer.id, id, 'end', {'reason': CallEnd.busy.name});
      }
      _offer = data.getString('offer');
      state = Call(
        id: id,
        peer: peer,
        hasVideo: data.getBool('video'),
        phase: CallPhase.incoming,
        isSpeakerOn: data.getBool('video'),
      );
      _timer = Timer(
        ringTime,
        () => _finish(CallEnd.noAnswer, tellOther: false),
      );
      return;
    }
    // Everything else has to belong to this call.
    if (call == null || call.id != id || call.phase == CallPhase.ended) return;
    switch (message.event) {
      case 'call.answer':
        if (call.phase != CallPhase.calling) return;
        _timer?.cancel();
        state = call.copyWith(phase: CallPhase.connecting);
        await media?.receiveAnswer(data.getString('answer'));
      case 'call.candidate':
        await (media?.addCandidate(data) ??
            Future.sync(() => _early.add(data)));
      case 'call.end':
        _finish(
          data.getEnum('reason', CallEnd.values, or: CallEnd.hungUp),
          tellOther: false,
        );
    }
  }

  void _send(String event, Json data) {
    final call = state;
    if (call != null) _sendTo(call.peer.id, call.id, event, data);
  }

  void _sendTo(String peerId, String callId, String event, Json data) =>
      _live.send(
        'call.$event',
        channel: 'user-$peerId',
        data: {...data, 'call': callId},
      );

  void _finish(CallEnd end, {bool tellOther = true}) {
    final call = state;
    if (call == null || call.phase == CallPhase.ended) return;
    if (tellOther) _send('end', {'reason': end.name});
    _release();
    state = call.copyWith(phase: CallPhase.ended, end: end);
    _timer = Timer(_goodbyeTime, () => state = null);
  }

  void _release() {
    _timer?.cancel();
    _offer = null;
    _early.clear();
    unawaited(media?.close());
    media = null;
  }
}
