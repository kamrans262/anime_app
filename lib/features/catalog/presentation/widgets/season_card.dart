import 'package:material_ui/material_ui.dart';

import 'episode_card.dart';

/// Shares the horizontal catalog layout instead of duplicating thumbnail logic.
class SeasonCard extends StatelessWidget {
  const SeasonCard({
    super.key,
    required this.title,
    this.subtitle,
    this.posterUrl,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? posterUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => EpisodeCard(
    title: title,
    subtitle: subtitle,
    imageUrl: posterUrl,
    onTap: onTap,
  );
}
