import 'package:flutter/material.dart';
import 'package:vibin_app/api/api_manager.dart';
import 'package:vibin_app/dtos/lyrics_metadata.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/pages/edit/base_metadata_dialog.dart';
import 'package:vibin_app/pages/loading_overlay.dart';
import 'package:vibin_app/settings/setting_definitions.dart';
import 'package:vibin_app/utils/dialogs.dart';
import 'package:vibin_app/utils/error_handler.dart';

import '../../l10n/app_localizations.dart';

class SearchLyricsDialog extends StatefulWidget {
  final String? initialSearch;
  final int? duration;
  final Function(LyricsMetadata) onSelect;

  const SearchLyricsDialog({
    super.key,
    this.initialSearch,
    required this.onSelect,
    this.duration,
  });

  @override
  State<SearchLyricsDialog> createState() => _SearchLyricsDialogState();
}

class _SearchLyricsDialogState extends State<SearchLyricsDialog> {

  final _apiManager = getIt<ApiManager>();
  final _loadingOverlay = getIt<LoadingOverlay>();
  late final _lm = AppLocalizations.of(context)!;

  String? _currentProvider;

  Future<bool> loadContent(LyricsMetadata metadata) async {
    if (metadata.content != null) return true;
    if (metadata.id == null) return false;
    if (_currentProvider == null) return false;

    _loadingOverlay.show(context, message: _lm.edit_track_lyrics_fetching);

    try {
      final content = await _apiManager.service.getLyricsContent(_currentProvider!, metadata.id!);
      metadata.content = content;
      return true;
    }
    catch (e, st) {
      if (!mounted) return false;
      ErrorHandler.showErrorDialog(context, _lm.edit_track_lyrics_fetching_error, error: e, stackTrace: st);
      return false;
    }
    finally {
      _loadingOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiManager = getIt<ApiManager>();
    final lm = AppLocalizations.of(context)!;

    return BaseMetadataDialog(
      onSelect: widget.onSelect,
      fetchMethod: (q, p) {
        setState(() {
          _currentProvider = p;
        });
        return apiManager.service.searchLyricsMetadata(q, p);
      },
      itemBuilder: (context, item, onTap) {

        final durationDiff = widget.duration == null || item.duration == null ? null : (widget.duration! - item.duration!).abs();
        final subtitle = "${item.artistName != null ? "${item.artistName}, " : ""}"
          "${item.albumName != null ? "${item.albumName}, " : ""}"
          "${durationDiff == null ? "" : "${durationDiff < 0 ? "-" : "+"}${durationDiff / 1000}s, "}"
          "${item.synced ? lm.edit_track_lyrics_synced : lm.edit_track_lyrics_unsynced}";

        return ListTile(
          title: Text(item.title),
          subtitle: Text(subtitle),
          onTap: () => onTap(item),
          trailing: IconButton(
            onPressed: () async {
              if (await loadContent(item) && context.mounted) {
                Dialogs.showMessageDialog(context, lm.edit_track_lyrics, item.content!);
              }
            },
            icon: Icon(Icons.read_more),
          tooltip: lm.edit_track_lyrics_open,
        ),);
      },
      sourceSelector: (sources) => sources.lyrics,
      initialSearch: widget.initialSearch,
      defaultProviderSettingKey: Settings.lyricsProvider,
    );
  }
}