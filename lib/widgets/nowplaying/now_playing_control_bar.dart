import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vibin_app/audio/audio_manager.dart';
import 'package:vibin_app/audio/media_item_parser.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/pages/glance_page.dart';
import 'package:vibin_app/widgets/colored_icon_button.dart';
import 'package:vibin_app/widgets/icon_text.dart';
import 'package:vibin_app/widgets/nowplaying/audio_progress_slider.dart';
import 'package:vibin_app/widgets/nowplaying/controls/play_pause_toggle.dart';
import 'package:vibin_app/widgets/nowplaying/controls/repeat_toggle.dart';
import 'package:vibin_app/widgets/nowplaying/controls/shuffle_toggle.dart';
import 'package:vibin_app/widgets/nowplaying/now_playing_queue.dart';

import '../../l10n/app_localizations.dart';
import 'controls/speed_slider.dart';
import 'controls/volume_slider.dart';

class NowPlayingControlBar extends StatefulWidget {

  final MediaItem mediaItem;
  final VoidCallback? onNavigate;

  const NowPlayingControlBar({
    super.key,
    required this.mediaItem,
    this.onNavigate
  });

  @override
  State<NowPlayingControlBar> createState() => _NowPlayingControlBarState();
}

enum ContextAction {
  openGlanceView,
  stop,
  stopAfterTrack
}

class _NowPlayingControlBarState extends State<NowPlayingControlBar> {

  final _audioManager = getIt<AudioManager>();

  late final _lm = AppLocalizations.of(context)!;
  late final _cs = ColorScheme.of(context);

  void _showMobileDialog() {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              const VolumeSlider(),
              const SpeedSlider(),
            ],
          ),
        );
      }
    );
  }

  void _executeContextAction(ContextAction? action) {
    context.pop();
    switch (action) {
      case ContextAction.stop:
        _audioManager.stop();
        break;
      case ContextAction.stopAfterTrack:
        _audioManager.stopAfterTrack = !_audioManager.stopAfterTrack;
        break;
      case ContextAction.openGlanceView:
        _openGlanceView();
        break;
      default:
        break;
    }
  }

  Widget _buildContextActionButton() {
    return PopupMenuButton<ContextAction>(
      position: PopupMenuPosition.over,
      elevation: 1,
      offset: Offset(0, -(3 * 48.0 + 24.0)),
      style: ElevatedButton.styleFrom(
        iconColor: _cs.primary,
        backgroundColor: _cs.surfaceContainerLow,
        overlayColor: _cs.primary,
        minimumSize: Size.zero,
        elevation: 1
      ),
      onSelected: (action) {
        _executeContextAction(action);
      },
      iconSize: 18,
      padding: EdgeInsetsGeometry.all(8),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ContextAction.openGlanceView,
          child: IconText(
            icon: Icons.open_in_new,
            text: _lm.track_actions_glance_view
          )
        ),
        PopupMenuItem(
          value: ContextAction.stop,
          child: IconText(
            icon: Icons.stop_circle_outlined,
            text: _lm.now_playing_stop
          )
        ),
        PopupMenuItem(
          value: ContextAction.stopAfterTrack,
          child: IconText(
            icon: _audioManager.stopAfterTrack
              ? Icons.check_box_outlined
              : Icons.check_box_outline_blank_outlined,
            text: _lm.now_playing_stop_after_track
          )
        )
      ]
    );
  }

  void _showQueue() {
    NowPlayingQueue.show(context);
  }

  void _openCurrentTrack() {
    widget.onNavigate?.call();
    GoRouter.of(context).push('/tracks/${widget.mediaItem.trackId}');
  }

  void _openGlanceView() {
    GlancePage.show(context);
  }

  @override
  Widget build(BuildContext context) {

    final isMobile = MediaQuery.of(context).size.width < 800;

    return Column(
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: const RepeatToggle(showTooltip: false)
            ),
            ColoredIconButton(
              icon: Icons.skip_previous,
              backgroundColor: _cs.secondary,
              iconColor: _cs.onSecondary,
              onPressed: _audioManager.skipToPrevious
            ),
            PlayPauseToggle(
              backgroundColor: _cs.primary,
              iconColor: _cs.onPrimary,
              size: 32,
              showTooltip: false,
            ),
            ColoredIconButton(
              icon: Icons.skip_next,
              backgroundColor: _cs.secondary,
              iconColor: _cs.onSecondary,
              onPressed: _audioManager.skipToNext
            ),
            Expanded(
              child: const ShuffleToggle(showTooltip: false)
            )
          ],
        ),
        const AudioProgressSlider(),

        if (isMobile) ... [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                _buildContextActionButton(),
                ElevatedButton.icon(
                  onPressed: _showMobileDialog,
                  label: Text(_lm.now_plying_volume),
                  icon: const Icon(Icons.volume_up)
                ),
                ElevatedButton.icon(
                  onPressed: _showQueue,
                  label: Text(_lm.now_playing_queue),
                  icon: const Icon(Icons.queue_music)
                ),
                ElevatedButton.icon(
                  onPressed: _openCurrentTrack,
                  label: Text(_lm.track_actions_goto_track),
                  icon: const Icon(Icons.open_in_new)
                ),
              ],
            )
          )
        ]
        else ... [
          Row(
            spacing: 16,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: const VolumeSlider()
              ),
              ElevatedButton.icon(
                onPressed: _showQueue,
                label: Text(_lm.now_playing_queue),
                icon: const Icon(Icons.queue_music)
              ),
              ElevatedButton.icon(
                onPressed: _openCurrentTrack,
                label: Text(_lm.track_actions_goto_track),
                icon: const Icon(Icons.open_in_new)
              ),
              _buildContextActionButton(),
              Expanded(
                child: const SpeedSlider()
              )
            ],
          )
        ]
      ],
    );
  }
}
