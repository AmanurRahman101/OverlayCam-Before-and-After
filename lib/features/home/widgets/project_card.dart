import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/project.dart';

/// A single project row in the home list, in the Dark Botanical style.
///
/// Warm card with a Cormorant title, IBM Plex Sans meta, a thin gold ring
/// around the thumbnail (when a photo exists), and a gold-outlined photo-count
/// pill. Entrance is handled by the parent list (subtle fade + slide).
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.onDelete,
  });

  final Project project;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dateLabel = DateFormat.yMMMd().format(project.createdAt);
    final baseline = project.baselinePhoto;
    final heroTag = 'project-${project.id}';

    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          _Thumbnail(filePath: baseline?.filePath, heroTag: heroTag),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dateLabel.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppTheme.mutedText,
                  ),
                ),
                const SizedBox(height: 12),
                _CountPill(count: project.photoCount),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.close_rounded, size: 20),
              color: AppTheme.mutedText,
              tooltip: 'Remove project',
              visualDensity: VisualDensity.compact,
            )
          else
            const Icon(Icons.chevron_right_rounded,
                color: AppTheme.premiumGold),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({this.filePath, this.heroTag});
  final String? filePath;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    const size = 72.0;
    final hasImage = filePath != null && File(filePath!).existsSync();

    final content = hasImage
        ? Image.file(File(filePath!), fit: BoxFit.cover,
            width: size, height: size)
        : Container(
            width: size,
            height: size,
            color: AppTheme.surfaceVariant,
            child: const Icon(
              Icons.photo_camera_rounded,
              color: AppTheme.premiumGold,
              size: 26,
            ),
          );

    return Hero(
      tag: heroTag ?? Object(),
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.gold, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final hasPhotos = count > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hasPhotos
            ? AppTheme.gold.withValues(alpha: 0.10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: hasPhotos
              ? AppTheme.gold.withValues(alpha: 0.6)
              : AppTheme.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasPhotos ? Icons.photo_library_rounded : Icons.add_a_photo_rounded,
            size: 12,
            color: hasPhotos ? AppTheme.gold : AppTheme.mutedText,
          ),
          const SizedBox(width: 6),
          Text(
            hasPhotos
                ? '$count ${count == 1 ? "photo" : "photos"}'
                : 'No photos yet',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: hasPhotos ? AppTheme.gold : AppTheme.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
