import '../../../core/core.dart';

/// The other person.
@immutable
final class CallPeer {
  const CallPeer({required this.id, required this.name, this.image});

  factory CallPeer.fromJson(Json json) => CallPeer(
    id: json.requireString('id'),
    name: json.getString('name'),
    image: json.getStringOrNull('image'),
  );

  final String id;
  final String name;
  final String? image;

  Json toJson() => {'id': id, 'name': name, 'image': ?image};
}

enum CallPhase {
  /// Somebody calls this user.
  incoming,

  /// This user calls and waits.
  calling,
  connecting,
  talking,

  /// Stays visible for a moment, so the user sees why.
  ended;

  bool get isRunning => this != incoming && this != ended;
}

enum CallEnd { hungUp, declined, busy, noAnswer, failed }

@immutable
final class Call {
  const Call({
    required this.id,
    required this.peer,
    required this.hasVideo,
    required this.phase,
    this.startedAt,
    this.end,
    this.isMuted = false,
    this.isCameraOn = true,
    this.isSpeakerOn = false,
  });

  final String id;
  final CallPeer peer;
  final bool hasVideo;
  final CallPhase phase;

  /// When both could hear each other.
  final DateTime? startedAt;
  final CallEnd? end;
  final bool isMuted;
  final bool isCameraOn;
  final bool isSpeakerOn;

  Call copyWith({
    CallPhase? phase,
    DateTime? startedAt,
    CallEnd? end,
    bool? isMuted,
    bool? isCameraOn,
    bool? isSpeakerOn,
  }) => Call(
    id: id,
    peer: peer,
    hasVideo: hasVideo,
    phase: phase ?? this.phase,
    startedAt: startedAt ?? this.startedAt,
    end: end ?? this.end,
    isMuted: isMuted ?? this.isMuted,
    isCameraOn: isCameraOn ?? this.isCameraOn,
    isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
  );
}
