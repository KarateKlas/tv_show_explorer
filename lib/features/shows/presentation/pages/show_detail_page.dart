import 'package:material_ui/material_ui.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';

class ShowDetailPage extends StatelessWidget {
  const ShowDetailPage({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = show.originalImageUrl ?? show.mediumImageUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(show.name),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Hero(
                      tag: 'show-poster-${show.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _DetailPoster(imageUrl: imageUrl),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    show.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MetaItem(
                        icon: Icons.star_rounded,
                        iconColor: show.rating != null
                            ? Colors.amber.shade700
                            : theme.colorScheme.outline,
                        label: show.rating != null
                            ? '${show.rating!.toStringAsFixed(1)} / 10'
                            : 'No rating',
                      ),
                      if (show.premiered != null)
                        _MetaItem(
                          icon: Icons.calendar_today_rounded,
                          label: 'Premiered ${show.premiered}',
                        ),
                      if (show.status != null)
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _showStatusInfo(context, show.status!),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: _MetaItem(
                              icon: Icons.info_outline_rounded,
                              iconColor: theme.colorScheme.primary,
                              label: show.status!,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (show.genres.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: show.genres
                          .map((genre) => Chip(label: Text(genre)))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'Summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    show.summary ?? 'No description available.',
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusInfo(BuildContext context, String status) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Status: $status'),
        content: Text(_statusDescription(status)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _statusDescription(String status) {
    return switch (status.toLowerCase()) {
      'ended' => 'This show has concluded and no new episodes are planned.',
      'running' => 'This show is currently airing new episodes or seasons.',
      'to be determined' =>
        'It has not yet been announced whether this show will return.',
      'in development' =>
        'This show is currently in development and has not premiered yet.',
      _ => 'Current broadcast status: $status.',
    };
  }
}

class _DetailPoster extends StatelessWidget {
  const _DetailPoster({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 220,
      height: 310,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.tv_rounded,
        size: 56,
        color: Theme.of(context).colorScheme.outline,
      ),
    );

    if (imageUrl == null) return placeholder;

    return Image.network(
      imageUrl!,
      width: 220,
      height: 310,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder;
      },
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 18,
          color: iconColor ?? theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
