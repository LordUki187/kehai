import 'package:flutter/material.dart';

import '../../../../data/services/desktop_window_service.dart';
import '../../../../domain/art_scene.dart';
import '../../../../domain/models/ambient_line.dart';
import '../../../../domain/models/device_status.dart';
import '../../../../domain/models/mood.dart';
import '../../../../domain/models/partner_status.dart';
import '../../../../domain/models/ping.dart';
import '../../../../domain/models/vitals_line.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/widgets/ambient_line_text.dart';
import '../../../core/widgets/mood_badge.dart';
import '../../../core/widgets/pixel_heart.dart';
import '../../art/art_scene_view.dart';
import '../../pings/ping_button.dart';
import 'device_indicator.dart';

/// The little always-there window: the whole app, shrunk to a glanceable
/// card (kb/platform-desktop.md's mini state).
///
/// It shows exactly what you'd want from the corner of your eye — how
/// they're feeling, what they're up to, whether they're around — and nothing
/// else. Click it to open the panel; drag it anywhere.
class MiniPartnerWindow extends StatefulWidget {
  const MiniPartnerWindow({
    super.key,
    required this.partnerName,
    required this.status,
    required this.phoneOnline,
    required this.desktopOnline,
    this.ambientLine,
    this.artScene = const [],
    this.onExpand,
    this.onDragStart,
    this.transparentCorners = false,
    this.onSendPing,
    this.canSendPing = true,
    this.pingJustSent = false,
    this.receivedPing,
    this.partnerDevices = const [],
  });

  final String partnerName;
  final PartnerStatus? status;
  final bool phoneOnline;
  final bool desktopOnline;
  final AmbientLine? ambientLine;

  /// The ping the partner just sent, while its little moment lasts
  /// ([PingViewModel.lastReceived]). The mini card is what actually sits on
  /// the desktop all day, so an arrival has to show HERE, not only on the
  /// big card — it borrows the bottom line from the ambient text, which is
  /// exactly the right rudeness: "thinking of you" briefly outranks
  /// "listening to …".
  final Ping? receivedPing;

  /// The partner's composited paper-doll scene, already resolved for their
  /// current mood + ambient state ([resolveArtScene]). Empty — the default
  /// — means the couple has no art that fits right now, and the portrait
  /// keeps its mood badge.
  final List<ArtLayer> artScene;

  /// Clicking the card opens the full panel.
  final VoidCallback? onExpand;

  /// Dragging it moves the OS window (the card has no title bar of its own).
  final VoidCallback? onDragStart;

  /// True when the window behind us is actually transparent, in which case
  /// the corner notches read as pixel-stepped corners. Where transparency
  /// isn't available they'd just show the window's own background, so we
  /// leave the card square instead.
  final bool transparentCorners;

  /// Sends the default ping ([PingKind.thinking]) — one tap on the little ♥
  /// beside the device glyphs. No kind picker here: a menu would be bigger
  /// than the 240×150 card it belongs to (the big card's button has that).
  /// Null hides the heart.
  final VoidCallback? onSendPing;

  final bool canSendPing;
  final bool pingJustSent;

  /// The partner's `devices` records — the most compact vitals form (a
  /// beating heart + bpm, no steps: kb/features.md's smartwatch-vitals
  /// wave) via [resolvePartnerVitals]. Defaults to empty, which keeps the
  /// heart hidden exactly like today for any caller that hasn't started
  /// passing it yet.
  final List<DeviceStatus> partnerDevices;

  @override
  State<MiniPartnerWindow> createState() => _MiniPartnerWindowState();
}

class _MiniPartnerWindowState extends State<MiniPartnerWindow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mood = widget.status != null
        ? MoodCatalog.byId(widget.status!.moodId)
        : null;
    final line = widget.ambientLine;
    final transparent = widget.transparentCorners;
    final vitals = resolvePartnerVitals(widget.partnerDevices);

    TextStyle legible(TextStyle style) =>
        transparent ? style.copyWith(shadows: _legibilityHalo) : style;

    final card = Container(
      decoration: BoxDecoration(
        color: transparent ? null : colors.surface,
        border: Border.all(color: _hovered ? colors.accent : colors.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: transparent
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.partnerName.isEmpty
                      ? AppStrings.partnerCardTitleFallback
                      : widget.partnerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: legible(
                    AppTextStyles.caption.copyWith(color: colors.mutedInk),
                  ),
                ),
              ),
              if (widget.onSendPing != null) ...[
                MiniPingHeart(
                  onSend: widget.onSendPing!,
                  canSend: widget.canSendPing,
                  justSent: widget.pingJustSent,
                  legible: transparent,
                ),
                const SizedBox(width: 4),
              ],
              if (vitals.bpm != null) ...[
                Row(
                  key: const Key('mini-vitals-line'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PixelHeart(bpm: vitals.bpm!, size: 10),
                    const SizedBox(width: 2),
                    Text(
                      AppStrings.vitalsBpm(vitals.bpm!),
                      style: legible(
                        AppTextStyles.caption.copyWith(color: colors.accent2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
              ],
              DeviceIndicator(
                phoneOnline: widget.phoneOnline,
                desktopOnline: widget.desktopOnline,
              ),
            ],
          ),
          Expanded(
            child: PartnerPortrait(
              mood: mood,
              scene: widget.artScene,
              legible: transparent,
            ),
          ),
          SizedBox(
            height: 18,
            child: widget.receivedPing != null
                ? MarqueeText(
                    key: const Key('mini-ping-line'),
                    text: AppStrings.pingReceivedLine(
                      widget.receivedPing!.kind,
                    ),
                    style: legible(
                      AppTextStyles.caption.copyWith(color: colors.accent),
                    ),
                  )
                : line != null
                ? AmbientLineText(
                    line: line,
                    marquee: true,
                    style: legible(
                      AppTextStyles.caption.copyWith(
                        color: line.kind == AmbientLineKind.nowPlaying
                            ? colors.accent2
                            : colors.ink,
                        fontStyle: line.kind == AmbientLineKind.away
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  )
                : Text(
                    key: const Key('mini-mood-line'),
                    mood?.label ?? AppStrings.miniNobodyYet,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: legible(
                      AppTextStyles.caption.copyWith(color: colors.mutedInk),
                    ),
                  ),
          ),
        ],
      ),
    );

    return Tooltip(
      message: AppStrings.miniExpandTooltip,
      waitDuration: const Duration(milliseconds: 600),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onExpand,
          onPanStart: (_) => widget.onDragStart?.call(),
          child: Semantics(
            button: true,
            label: AppStrings.miniExpandTooltip,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: card,
                  ),
                ),
                // The click affordance: a corner arrow that lights up under
                // the pointer rather than a button competing with the art.
                Positioned(
                  right: 4,
                  bottom: 2,
                  child: Icon(
                    Icons.open_in_full_rounded,
                    size: 12,
                    color: _hovered ? colors.accent : colors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft dark-under-light halo so the mini card's text and mood badge stay
/// readable when they're sitting directly on an arbitrary desktop
/// background (transparent mode) rather than our own surface fill: the dark
/// layer keeps it legible over bright wallpaper, the light layer keeps it
/// legible over dark wallpaper, and stacked with no offset neither reads as
/// a directional drop shadow.
const List<Shadow> _legibilityHalo = [
  Shadow(color: Color(0xCC000000), blurRadius: 3),
  Shadow(color: Color(0xCCFFFFFF), blurRadius: 6),
];

/// The partner, as art — design-language.md's signature element.
///
/// The slot this widget always was: hand it a composited [scene] (ADR-13's
/// paper-doll layers, resolved by [resolveArtScene]) and it draws the art;
/// hand it nothing and it draws their mood badge at display size, exactly
/// as before. The card around it never moves a pixel either way, which is
/// why the fallback is a real feature rather than a placeholder: a couple
/// who never draws anything still has a complete partner window.
class PartnerPortrait extends StatelessWidget {
  const PartnerPortrait({
    super.key,
    required this.mood,
    this.scene = const [],
    this.legible = false,
  });

  final Mood? mood;

  /// Already-resolved layers, bottom first. Empty = no scene right now.
  final List<ArtLayer> scene;

  /// True when this portrait may be sitting directly over an unknown
  /// desktop background (the mini card is transparent) rather than our own
  /// surface colour — see [_legibilityHalo].
  final bool legible;

  @override
  Widget build(BuildContext context) {
    if (scene.isNotEmpty) return ArtSceneView(scene: scene);

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: MoodBadge(
          mood: mood,
          size: 36,
          textStyle: AppTextStyles.heading,
          shadows: legible ? _legibilityHalo : null,
        ),
      ),
    );
  }
}

/// Wires [MiniPartnerWindow] to the real window: tap expands, drag moves.
class MiniWindowHost extends StatelessWidget {
  const MiniWindowHost({
    super.key,
    required this.partnerName,
    required this.status,
    required this.phoneOnline,
    required this.desktopOnline,
    this.ambientLine,
    this.artScene = const [],
    this.onSendPing,
    this.canSendPing = true,
    this.pingJustSent = false,
    this.receivedPing,
    this.partnerDevices = const [],
  });

  final String partnerName;
  final PartnerStatus? status;
  final bool phoneOnline;
  final bool desktopOnline;
  final AmbientLine? ambientLine;
  final List<ArtLayer> artScene;
  final VoidCallback? onSendPing;
  final bool canSendPing;
  final bool pingJustSent;
  final Ping? receivedPing;
  final List<DeviceStatus> partnerDevices;

  @override
  Widget build(BuildContext context) {
    final service = DesktopWindowService.instance;
    // A second listenable on top of the home screen's ListenableBuilder on
    // windowMode: mode flips to mini synchronously, but whether the window
    // actually went see-through is a runner round-trip that lands slightly
    // later — this is what repaints the card once that answer is in.
    return ValueListenableBuilder<bool>(
      valueListenable: service.wantsTransparentMini,
      builder: (context, transparent, _) => MiniPartnerWindow(
        partnerName: partnerName,
        status: status,
        phoneOnline: phoneOnline,
        desktopOnline: desktopOnline,
        ambientLine: ambientLine,
        artScene: artScene,
        transparentCorners: transparent,
        onSendPing: onSendPing,
        canSendPing: canSendPing,
        pingJustSent: pingJustSent,
        receivedPing: receivedPing,
        partnerDevices: partnerDevices,
        onExpand: service.windowMode.expand,
        onDragStart: service.startDragging,
      ),
    );
  }
}
