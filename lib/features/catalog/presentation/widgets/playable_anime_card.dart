import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../library/presentation/widgets/local_save_button.dart';
import '../../domain/catalog_models.dart';
import 'anime_card.dart';

class PlayableAnimeCard extends StatelessWidget {
  const PlayableAnimeCard({super.key, required this.anime, this.subtitle});
  final Anime anime;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: AnimeCard(
          title: anime.title,
          posterUrl: anime.posterUrl,
          subtitle: subtitle ?? anime.status,
          onTap: () => context.push(AppRoutes.anime(anime.id)),
        ),
      ),
      Positioned(
        top: 4,
        right: 4,
        child: Material(
          color: Colors.black54,
          shape: const CircleBorder(),
          child: LocalSaveButton(anime: anime),
        ),
      ),
    ],
  );
}
