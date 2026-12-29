import 'package:material_ui/material_ui.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';

class ShowCard extends StatelessWidget {
  const ShowCard({
    super.key,
    required this.show,
    required this.onTap,
  });

  final Show show;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'show-poster-${show.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _ShowPoster(imageUrl: show.mediumImageUrl),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      show.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: show.rating != null
                              ? Colors.amber.shade700
                              : theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          show.rating != null
                              ? show.rating!.toStringAsFixed(1)
                              : 'No rating',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (show.genres.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        show.genres.take(3).join(' • '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShowPoster extends StatelessWidget {
  const _ShowPoster({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 64,
      height: 92,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.tv_rounded,
        color: Theme.of(context).colorScheme.outline,
      ),
    );

    if (imageUrl == null) return placeholder;

    return Image.network(
      imageUrl!,
      width: 64,
      height: 92,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder;
      },
    );
  }
}
