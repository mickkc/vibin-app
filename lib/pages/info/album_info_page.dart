import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:vibin_app/api/api_manager.dart';
import 'package:vibin_app/dtos/album/album_data.dart';
import 'package:vibin_app/dtos/shuffle_state.dart';
import 'package:vibin_app/extensions.dart';
import 'package:vibin_app/main.dart';
import 'package:vibin_app/mock/mock_album.dart';
import 'package:vibin_app/pages/column_page.dart';
import 'package:vibin_app/utils/hero_id_generator.dart';
import 'package:vibin_app/utils/image_utils.dart';
import 'package:vibin_app/widgets/bars/album_action_bar.dart';
import 'package:vibin_app/widgets/conditional_hero.dart';
import 'package:vibin_app/widgets/date_footer.dart';
import 'package:vibin_app/widgets/future_content.dart';
import 'package:vibin_app/widgets/icon_text.dart';
import 'package:vibin_app/widgets/network_image.dart';
import 'package:vibin_app/widgets/row_small_column.dart';
import 'package:vibin_app/widgets/tracklist/track_list.dart';

import '../../audio/audio_manager.dart';
import '../../l10n/app_localizations.dart';

class AlbumInfoPage extends StatelessWidget {
  final int albumId;

  AlbumInfoPage({
    super.key,
    required this.albumId
  });

  Widget _albumInfo(BuildContext context, AlbumData data) {
    final theme = Theme.of(context);
    final lm = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        ConditionalHero(
          tag: HeroIdGenerator.getHeroIdFromParameters(context, suffix: "title"),
          flightShuttleBuilder: textHeroFlightShuttleBuilder,
          child: Text(
            data.album.title,
            style: theme.textTheme.headlineMedium,
            overflow: TextOverflow.ellipsis,
            maxLines: 1
          ),
        ),
        if (data.album.description.isNotEmpty)
          Text(
            data.album.description,
            style: theme.textTheme.bodyMedium,
            overflow: TextOverflow.ellipsis,
            maxLines: 3
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Icon(Icons.person),
            for (var artist in data.album.artists) ...[
              InkWell(
                onTap: () {
                  GoRouter.of(context).push("/artists/${artist.id}");
                },
                child: Text(artist.name, style: TextStyle(color: theme.colorScheme.primary)),
              ),
              if (artist != data.album.artists.last)
                const Text("•")
            ]
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            IconText(icon: Icons.library_music, text: "${data.album.trackCount} ${data.album.trackCount == 1 ? lm.track : lm.tracks}"),
            IconText(icon: Icons.access_time, text: getTotalDurationString(data.tracks)),
            if (data.album.year != null)
              IconText(icon: Icons.date_range, text: data.album.year.toString()),
          ],
        )
      ],
    );
  }

  final _apiManager = getIt<ApiManager>();
  final _audioManager = getIt<AudioManager>();
  late final _albumFuture = _apiManager.service.getAlbum(albumId);
  final _shuffleState = ShuffleState(isShuffling: false);

  @override
  Widget build(BuildContext context) {

    return ColumnPage(
      children: [
        FutureContent(
          future: _albumFuture,
          mockData: () { return getMockedAlbumData(); },
          builder: (context, data) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return RowSmallColumnBuilder(
                  spacing: 32,
                  rowBuilder: (context, constraints) {
                    return [
                      ConditionalHero(
                        tag: HeroIdGenerator.getHeroIdFromParameters(context, suffix: "cover"),
                        child: NetworkImageWidget(
                          url: ImageUtils.buildUrl(data.album.coverId, ImageType.album, 256),
                          width: 200,
                          height: 200
                        ),
                      ),
                      Expanded(child: _albumInfo(context, data))
                    ];
                  },
                  columnBuilder: (context, constraints) {
                    return [
                      ConditionalHero(
                        tag: HeroIdGenerator.getHeroIdFromParameters(context, suffix: "cover"),
                        child: NetworkImageWidget(
                          url: ImageUtils.buildUrl(data.album.coverId, ImageType.album, null),
                          width: constraints.maxWidth * 0.75,
                          height: constraints.maxWidth * 0.75
                        ),
                      ),
                      SizedBox(
                        width: constraints.maxWidth,
                        child: _albumInfo(context, data)
                      )
                    ];
                  },
                );
              }
            );
          },
        ),
        AlbumActionBar(
          albumId: albumId,
          shuffleState: _shuffleState
        ),
        FutureContent(
          future: _albumFuture,
          mockData: () { return getMockedAlbumData(); },
          builder: (context, data) {
            return TrackList(
              tracks: data.tracks,
              albumId: data.album.id,
              onTrackTapped: (track) {
                _audioManager.playAlbumData(
                  data,
                  preferredTrackId: track.id,
                  shuffle: _shuffleState.isShuffling
                );
              }
            );
          }
        ),

        const Divider(),

        FutureContent(
          future: _albumFuture,
          builder: (context, data) {
            return DateFooter(
              createdAt: data.album.createdAt,
              updatedAt: data.album.updatedAt,
            );
          }
        )
      ],
    );
  }
}