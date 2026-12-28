import 'dart:async';

import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/ui.dart';
import '../controller/call_controller.dart';
import '../model/call.dart';

class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({super.key});

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_keepAwake(isOn: true));
    // Opened with a link, but the call is already over.
    if (ref.read(callProvider) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _close());
    }
  }

  @override
  void dispose() {
    unawaited(_keepAwake(isOn: false));
    super.dispose();
  }

  Future<void> _keepAwake({required bool isOn}) async {
    try {
      await WakelockPlus.toggle(enable: isOn);
    } catch (error) {
      Log.w('The screen may go dark', tag: 'calls', error: error);
    }
  }

  void _close() {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      context.canPop() ? context.pop() : context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(callProvider, (_, call) {
      if (call == null) _close();
    });
    final call = ref.watch(callProvider);
    if (call == null) return const Scaffold();
    final media = ref.read(callProvider.notifier).media;
    final isVideoVisible =
        call.hasVideo && media != null && call.phase == CallPhase.talking;
    final colors = context.colors;
    return Scaffold(
      backgroundColor: isVideoVisible ? Colors.black : colors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (isVideoVisible) media.buildOtherVideo(),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: _close,
                    color: isVideoVisible ? Colors.white : colors.text,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ),
                if (isVideoVisible)
                  _CallTime(call, color: Colors.white)
                else
                  Expanded(child: _Peer(call)),
                if (isVideoVisible) const Spacer(),
                if (call.phase == CallPhase.incoming)
                  const _IncomingButtons()
                else if (call.phase != CallPhase.ended)
                  _Controls(call),
                const Gap(24),
              ],
            ),
          ),
          if (isVideoVisible && call.isCameraOn)
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + 16.h,
              end: 16.w,
              width: 104.w,
              height: 148.h,
              child: ClipRRect(
                borderRadius: context.corners.card,
                child: media.buildOwnVideo(),
              ),
            ),
        ],
      ),
    );
  }
}

class _Peer extends StatelessWidget {
  const _Peer(this.call);

  final Call call;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = switch (call.phase) {
      CallPhase.incoming => l10n.callsIncoming,
      CallPhase.calling => l10n.callsCalling,
      CallPhase.connecting => l10n.callsConnecting,
      CallPhase.talking => null,
      CallPhase.ended => switch (call.end) {
        CallEnd.busy => l10n.callsBusy,
        CallEnd.noAnswer => l10n.callsNoAnswer,
        CallEnd.declined => l10n.callsDeclined,
        CallEnd.failed => l10n.callsFailed,
        CallEnd.hungUp || null => l10n.callsEnded,
      },
    };
    final isWaiting =
        call.phase == CallPhase.incoming || call.phase == CallPhase.calling;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(48.r),
              child: RippleRings(
                isActive: isWaiting,
                child: AppAvatar(
                  name: call.peer.name,
                  image: call.peer.image,
                  size: 112,
                ),
              ),
            ),
            Text(
              call.peer.name,
              textAlign: TextAlign.center,
              style: AppText.headline,
            ),
            const Gap(8),
            if (text == null)
              _CallTime(call, color: context.colors.textMuted)
            else
              Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  style: AppText.subtitle.colored(context.colors.textMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CallTime extends StatefulWidget {
  const _CallTime(this.call, {required this.color});

  final Call call;
  final Color color;

  @override
  State<_CallTime> createState() => _CallTimeState();
}

class _CallTimeState extends State<_CallTime> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startedAt = widget.call.startedAt;
    return Text(
      startedAt == null ? '' : clock.now().difference(startedAt).clockText,
      style: AppText.subtitle.steadyDigits.colored(widget.color),
    );
  }
}

class _IncomingButtons extends ConsumerWidget {
  const _IncomingButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(callProvider.notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RoundButton(
          icon: Icons.call_end_rounded,
          label: l10n.callsDecline,
          color: context.colors.danger,
          onTap: controller.hangUp,
        ),
        _RoundButton(
          icon: Icons.call_rounded,
          label: l10n.callsAccept,
          color: context.colors.success,
          onTap: () => ref.read(messengerProvider).attempt(controller.accept),
        ),
      ],
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls(this.call);

  final Call call;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(callProvider.notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RoundButton(
          icon: call.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
          label: l10n.callsMute,
          isOn: call.isMuted,
          onTap: controller.toggleMuted,
        ),
        if (call.hasVideo) ...[
          _RoundButton(
            icon: call.isCameraOn
                ? Icons.videocam_rounded
                : Icons.videocam_off_rounded,
            label: l10n.callsCamera,
            isOn: !call.isCameraOn,
            onTap: controller.toggleCamera,
          ),
          _RoundButton(
            icon: Icons.cameraswitch_rounded,
            label: l10n.callsSwitchCamera,
            onTap: controller.switchCamera,
          ),
        ] else
          _RoundButton(
            icon: Icons.volume_up_rounded,
            label: l10n.callsSpeaker,
            isOn: call.isSpeakerOn,
            onTap: controller.toggleSpeaker,
          ),
        _RoundButton(
          icon: Icons.call_end_rounded,
          label: l10n.callsHangUp,
          color: context.colors.danger,
          onTap: controller.hangUp,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.isOn = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  /// Shows a switch that is on.
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = color ?? (isOn ? colors.primary : colors.surfaceMuted);
    return IconButton.filled(
      tooltip: label,
      isSelected: color == null ? isOn : null,
      onPressed: () {
        Haptics.tick();
        onTap();
      },
      style: IconButton.styleFrom(
        fixedSize: Size.square(60.r),
        backgroundColor: background,
        foregroundColor:
            ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? Colors.white
            : Colors.black,
      ),
      icon: Icon(icon, size: 26.sp),
    );
  }
}
