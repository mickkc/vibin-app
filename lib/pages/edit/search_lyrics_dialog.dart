import 'package:material_ui/material_ui.dart';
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

  Future<bool> _loadContent(LyricsMetadata metadata) async {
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

  String _buildSubtitle(LyricsMetadata metadata) {

    final fields = List<String>.empty(growable: true);
    final durationDiff = widget.duration == null || metadata.duration == null ? null : (widget.duration! - metadata.duration!).abs();

    if (metadata.artistName != null) {
      fields.add(metadata.artistName!);
    }
    if (metadata.albumName != null) {
      fields.add(metadata.albumName!);
    }
    if (durationDiff != null) {
      fields.add("${durationDiff < 0 ? "-" : "+"}${durationDiff / 1000}s");
    }
    if (metadata.synced != null) {
      fields.add(metadata.synced! ? _lm.edit_track_lyrics_synced : _lm.edit_track_lyrics_unsynced);
    }

    return fields.join(", ");
  }

  void _applyLyrics(LyricsMetadata item, Function(LyricsMetadata) done) async {
    if (item.content != null) {
      done(item);
      return;
    }

    if (await _loadContent(item)) {
      done(item);
      return;
    }

    logger.error(_lm.edit_track_lyrics_fetching_error);
    return;
  }

  @override
  Widget build(BuildContext context) {

    return BaseMetadataDialog(
      onSelect: widget.onSelect,
      fetchMethod: (q, p) {
        setState(() {
          _currentProvider = p;
        });
        return _apiManager.service.searchLyricsMetadata(q, p);
      },
      itemBuilder: (context, item, onTap) {
        return ListTile(
          title: Text(item.title),
          subtitle: Text(_buildSubtitle(item)),
          onTap: () => _applyLyrics(item, onTap),
          trailing: IconButton(
            onPressed: () async {
              if (await _loadContent(item) && context.mounted) {
                Dialogs.showMessageDialog(context, _lm.edit_track_lyrics, item.content!);
              }
            },
            icon: Icon(Icons.read_more),
          tooltip: _lm.edit_track_lyrics_open,
        ),);
      },
      sourceSelector: (sources) => sources.lyrics,
      initialSearch: widget.initialSearch,
      defaultProviderSettingKey: Settings.lyricsProvider,
    );
  }
}