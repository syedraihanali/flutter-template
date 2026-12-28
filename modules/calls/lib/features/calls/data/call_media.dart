import 'dart:async';

import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../core/core.dart';

enum MediaConnection { connecting, connected, interrupted, failed }

/// Sound and video of one call. Two phones agree on it with an offer and an
/// answer, which are texts the server only passes on.
abstract interface class CallMedia {
  /// Switches the microphone and the camera on. Throws a [Failure] with the
  /// type `permission` when the user does not allow it.
  Future<void> open({required bool hasVideo, required List<Json> servers});

  Future<String> createOffer();
  Future<String> createAnswer(String offer);
  Future<void> receiveAnswer(String answer);

  /// Ways to reach this phone. The other one needs them all.
  Stream<Json> get candidates;
  Future<void> addCandidate(Json candidate);

  Stream<MediaConnection> get connection;

  void setMuted({required bool isMuted});
  void setCameraOn({required bool isOn});
  Future<void> switchCamera();
  Future<void> setSpeakerOn({required bool isOn});

  Widget buildOwnVideo();
  Widget buildOtherVideo();

  Future<void> close();
}

/// Makes the media for a new call. Replace it for another service.
final callMediaProvider = Provider<CallMedia Function()>(
  (_) => WebRtcMedia.new,
);

final class WebRtcMedia implements CallMedia {
  final RTCVideoRenderer _own = RTCVideoRenderer();
  final RTCVideoRenderer _other = RTCVideoRenderer();
  final StreamController<Json> _candidates = StreamController();
  final StreamController<MediaConnection> _connection = StreamController();

  /// Candidates often arrive before the phone is ready for them.
  final List<Json> _early = [];

  RTCPeerConnection? _peer;
  MediaStream? _stream;
  bool _isReady = false;
  bool _isClosed = false;

  @override
  Stream<Json> get candidates => _candidates.stream;

  @override
  Stream<MediaConnection> get connection => _connection.stream;

  @override
  Future<void> open({
    required bool hasVideo,
    required List<Json> servers,
  }) async {
    await _own.initialize();
    await _other.initialize();
    final MediaStream stream;
    try {
      stream = _stream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': hasVideo
            ? {
                'facingMode': 'user',
                'width': {'ideal': 1280},
                'height': {'ideal': 720},
              }
            : false,
      });
    } catch (error) {
      final isDenied = '$error'.contains('NotAllowed');
      throw Failure(
        isDenied ? FailureType.permission : FailureType.unknown,
        cause: error,
      );
    }
    _own.srcObject = stream;

    final peer = _peer = await createPeerConnection({
      'iceServers': servers,
      'sdpSemantics': 'unified-plan',
    });
    peer
      ..onIceCandidate = (candidate) {
        if (_isClosed || candidate.candidate == null) return;
        _candidates.add({
          'candidate': candidate.candidate,
          'mid': candidate.sdpMid,
          'index': candidate.sdpMLineIndex,
        });
      }
      ..onTrack = (event) {
        if (event.streams.isNotEmpty) _other.srcObject = event.streams.first;
      }
      ..onConnectionState = (state) {
        if (_isClosed) return;
        final now = switch (state) {
          RTCPeerConnectionState.RTCPeerConnectionStateConnected =>
            MediaConnection.connected,
          RTCPeerConnectionState.RTCPeerConnectionStateDisconnected =>
            MediaConnection.interrupted,
          RTCPeerConnectionState.RTCPeerConnectionStateFailed =>
            MediaConnection.failed,
          RTCPeerConnectionState.RTCPeerConnectionStateNew ||
          RTCPeerConnectionState.RTCPeerConnectionStateConnecting =>
            MediaConnection.connecting,
          RTCPeerConnectionState.RTCPeerConnectionStateClosed => null,
        };
        if (now != null) _connection.add(now);
      };
    for (final track in stream.getTracks()) {
      await peer.addTrack(track, stream);
    }
    await setSpeakerOn(isOn: hasVideo);
  }

  RTCPeerConnection get _open =>
      _peer ?? (throw StateError('Call open() first'));

  @override
  Future<String> createOffer() async {
    final offer = await _open.createOffer();
    await _open.setLocalDescription(offer);
    return offer.sdp!;
  }

  @override
  Future<String> createAnswer(String offer) async {
    await _receive(offer, 'offer');
    final answer = await _open.createAnswer();
    await _open.setLocalDescription(answer);
    return answer.sdp!;
  }

  @override
  Future<void> receiveAnswer(String answer) => _receive(answer, 'answer');

  Future<void> _receive(String text, String type) async {
    await _open.setRemoteDescription(RTCSessionDescription(text, type));
    _isReady = true;
    for (final candidate in _early) {
      await _add(candidate);
    }
    _early.clear();
  }

  @override
  Future<void> addCandidate(Json candidate) async =>
      _isReady ? await _add(candidate) : _early.add(candidate);

  Future<void> _add(Json candidate) => _open.addCandidate(
    RTCIceCandidate(
      candidate.getString('candidate'),
      candidate.getStringOrNull('mid'),
      candidate.getIntOrNull('index'),
    ),
  );

  @override
  void setMuted({required bool isMuted}) {
    for (final track
        in _stream?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      track.enabled = !isMuted;
    }
  }

  @override
  void setCameraOn({required bool isOn}) {
    for (final track
        in _stream?.getVideoTracks() ?? const <MediaStreamTrack>[]) {
      track.enabled = isOn;
    }
  }

  @override
  Future<void> switchCamera() async {
    final track = _stream?.getVideoTracks().firstOrNull;
    if (track != null) await Helper.switchCamera(track);
  }

  @override
  Future<void> setSpeakerOn({required bool isOn}) => isOn
      ? Helper.setSpeakerphoneOnButPreferBluetooth()
      : Helper.setSpeakerphoneOn(false);

  @override
  Widget buildOwnVideo() => RTCVideoView(
    _own,
    mirror: true,
    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
  );

  @override
  Widget buildOtherVideo() => RTCVideoView(
    _other,
    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
  );

  @override
  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    for (final track in _stream?.getTracks() ?? const <MediaStreamTrack>[]) {
      await track.stop();
    }
    _own.srcObject = null;
    _other.srcObject = null;
    await _stream?.dispose();
    await _peer?.dispose();
    await _own.dispose();
    await _other.dispose();
    await _candidates.close();
    await _connection.close();
  }
}
