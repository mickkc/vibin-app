import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/pages/column_page.dart';
import 'package:vibin_app/sections/related_tracks_section.dart';
import 'package:vibin_app/sections/similar_tracks_section.dart';
import 'package:vibin_app/utils/hero_id_generator.dart';
import 'package:vibin_app/widgets/bars/track_action_bar.dart';
import 'package:vibin_app/widgets/conditional_hero.dart';
import 'package:vibin_app/widgets/network_image.dart';
import 'package:vibin_app/widgets/row_small_column.dart';
import 'package:vibin_app/widgets/track_info.dart';

class TrackInfoPage extends StatelessWidget {

  final int trackId;

  const TrackInfoPage({
    super.key,
    required this.trackId
  });

  @override
  Widget build(BuildContext context) {

    return ColumnPage(
      children: [
        RowSmallColumn(
          spacing: 32,
          mainAxisAlignment: MainAxisAlignment.start,
          rowChildren: [
            ConditionalHero(
              tag: HeroIdGenerator.getHeroIdFromParameters(context, suffix: "cover"),
              child: NetworkImageWidget(
                url: "/api/tracks/$trackId/cover?quality=256",
                width: 200,
                height: 200,
              ),
            ),
            Expanded(child: TrackInfoView(trackId: trackId))
          ],
          columnChildren: [
            LayoutBuilder(
              builder: (context, constraints) {
                return ConditionalHero(
                  tag: HeroIdGenerator.getHeroIdFromParameters(context, suffix: "cover"),
                  child: NetworkImageWidget(
                    url: "/api/tracks/$trackId/cover",
                    width: constraints.maxWidth * 0.75,
                    height: constraints.maxWidth * 0.75,
                  ),
                );
              }
            ),
            TrackInfoView(trackId: trackId)
          ],
        ),
        TrackActionBar(trackId: trackId),
        SimilarTracksSection(trackId: trackId),
        RelatedTracksSection(trackId: trackId)
      ],
    );
  }
}