import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/botanical_background.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../data/models/project.dart';
import '../../providers/project_provider.dart';
import '../camera/camera_screen.dart';

/// Project detail screen, Dark Botanical style. Aurora background replaced
/// with [BotanicalBackground]; warm hero header; subtle staggered photo grid;
/// gold pill "Take New Photo" FAB.
class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final int projectId;

  void _takeNewPhoto(BuildContext context) async {
    Haptics.tap();
    final added = await Navigator.of(context).push<bool>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: CameraScreen(projectId: projectId),
        ),
        transitionsBuilder: (_, animation, __, child) => child,
      ),
    );
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo added to project'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        final project = provider.projectById(projectId);
        if (project == null) {
          return const Scaffold(
            body: Center(child: Text('Project not found')),
          );
        }
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                Haptics.tap();
                Navigator.of(context).pop();
              },
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                Container(
                  width: 1,
                  height: 22,
                  color: AppTheme.gold.withValues(alpha: 0.6),
                  margin: const EdgeInsets.only(right: 12),
                ),
                Expanded(
                  child: Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.italic(
                      size: 24,
                      weight: FontWeight.w600,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: _GoldPillFab(
            onPressed: () => _takeNewPhoto(context),
          )
              .animate()
              .fadeIn(duration: 420.ms, delay: 200.ms)
              .slideY(begin: 0.04, duration: 420.ms, delay: 200.ms),
          body: BotanicalBackground(
            child: SafeArea(
              top: true,
              bottom: false,
              child: project.photos.isEmpty
                  ? _EmptyState(onTake: () => _takeNewPhoto(context))
                  : CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(child: _HeroHeader(project: project)),
                        const SliverToBoxAdapter(child: SizedBox(height: 16)),
                        _PhotoGrid(project: project),
                        const SliverToBoxAdapter(
                            child: SizedBox(height: 120)),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) {
    final baseline = project.baselinePhoto;
    final hasImage = baseline != null && File(baseline.filePath).existsSync();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: GlassCard(
        padding: EdgeInsets.zero,
        radius: 24,
        child: SizedBox(
          height: 180,
          width: double.infinity,
          child: Stack(
            children: [
              if (hasImage)
                Positioned.fill(
                  child: Hero(
                    tag: 'project-${project.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.file(
                        File(baseline.filePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                )
              else
                Positioned.fill(
                  child: Container(
                    color: AppTheme.surfaceVariant,
                    child: const Icon(Icons.photo_camera_rounded,
                        color: AppTheme.premiumGold, size: 44),
                  ),
                ),
              // Warm scrim for legibility.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
              // Thin vertical accent rails inside the header.
              Positioned(
                left: 14,
                top: 14,
                bottom: 14,
                child:
                    VerticalDivider(color: AppTheme.gold.withValues(alpha: 0.5)),
              ),
              Positioned(
                left: 18,
                bottom: 16,
                right: 18,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${project.photoCount} '
                      '${project.photoCount == 1 ? "photo" : "photos"}',
                      style: const TextStyle(
                        color: AppTheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.black.withValues(alpha: 0.35),
                        border: Border.all(color: AppTheme.gold, width: 1),
                      ),
                      child: const Text(
                        'BASELINE',
                        style: TextStyle(
                          color: AppTheme.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
          .animate()
          .fadeIn(duration: 420.ms)
          .slideY(begin: 0.04, duration: 420.ms, curve: Curves.easeOut),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final photo = project.photos[index];
            final isBaseline = index == 0;
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(File(photo.filePath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity),
                ),
                if (isBaseline)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.black.withValues(alpha: 0.4),
                        border: Border.all(color: AppTheme.gold, width: 1),
                      ),
                      child: const Text(
                        'BASELINE',
                        style: TextStyle(
                          color: AppTheme.gold,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            )
                .animate()
                .fadeIn(
                  duration: 420.ms,
                  delay: (80 * index).ms,
                  curve: Curves.easeOut,
                )
                .scale(
                  begin: const Offset(0.98, 0.98),
                  end: const Offset(1.0, 1.0),
                  duration: 420.ms,
                  delay: (80 * index).ms,
                  curve: Curves.easeOut,
                );
          },
          childCount: project.photos.length,
        ),
      ),
    );
  }
}

class _GoldPillFab extends StatefulWidget {
  const _GoldPillFab({required this.onPressed});
  final VoidCallback onPressed;

  @override
  State<_GoldPillFab> createState() => _GoldPillFabState();
}

class _GoldPillFabState extends State<_GoldPillFab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.gold,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_camera_rounded,
                  color: Color(0xFF1A140A), size: 20),
              SizedBox(width: 10),
              Text(
                'Take New Photo',
                style: TextStyle(
                  color: Color(0xFF1A140A),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTake});
  final VoidCallback onTake;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Abstract emblem.
            SizedBox(
              width: 130,
              height: 130,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.terracotta.withValues(alpha: 0.35),
                          AppTheme.terracotta.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.gold,
                    ),
                    child: const Icon(Icons.add_a_photo_rounded,
                        color: Color(0xFF1A140A), size: 34),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .scale(
                  begin: const Offset(0.96, 0.96),
                  end: const Offset(1.0, 1.0),
                  duration: 600.ms,
                  curve: Curves.easeOut,
                ),
            const SizedBox(height: 28),
            Text(
              'Take your first baseline',
              textAlign: TextAlign.center,
              style: AppTheme.italic(
                size: textTheme.headlineSmall?.fontSize ?? 26,
                weight: FontWeight.w600,
                color: AppTheme.onSurface,
              ),
            )
                .animate()
                .fadeIn(duration: 420.ms, delay: 120.ms)
                .slideY(begin: 0.04, duration: 420.ms, delay: 120.ms),
            const SizedBox(height: 12),
            Text(
              'Snap the first photo. Next time, it will appear as a faint ghost '
              'overlay so you can perfectly line up the before & after.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.mutedText,
                height: 1.6,
              ),
            )
                .animate()
                .fadeIn(duration: 420.ms, delay: 200.ms)
                .slideY(begin: 0.04, duration: 420.ms, delay: 200.ms),
            const SizedBox(height: 32),
            FractionallySizedBox(
              widthFactor: 0.75,
              child: GradientButton(
                label: 'Take baseline photo',
                icon: Icons.photo_camera_rounded,
                onPressed: onTake,
              ),
            )
                .animate()
                .fadeIn(duration: 420.ms, delay: 280.ms)
                .slideY(begin: 0.04, duration: 420.ms, delay: 280.ms),
          ],
        ),
      ),
    );
  }
}
