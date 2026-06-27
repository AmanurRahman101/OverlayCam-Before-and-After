import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/botanical_background.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/shimmer_skeleton.dart';
import '../../data/models/project.dart';
import '../../providers/project_provider.dart';
import '../../services/purchase_service.dart';
import '../project_detail/project_detail_screen.dart';
import 'widgets/create_project_sheet.dart';
import 'widgets/paywall_sheet.dart';
import 'widgets/project_card.dart';

/// The landing screen: a Dark Botanical list of the user's progress projects
/// with a gold pill FAB to create new ones (gated by the freemium paywall).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _onCreatePressed(BuildContext context) async {
    final provider = context.read<ProjectProvider>();
    final purchases = context.read<PurchaseService>();

    if (!provider.canCreateProject(isPro: purchases.isPro)) {
      final unlocked = await PaywallSheet.show(context);
      if (unlocked != true || !context.mounted) return;
    }

    if (!context.mounted) return;
    final name = await CreateProjectSheet.show(context);
    if (name == null || name.isEmpty || !context.mounted) return;

    final project = await provider.createProject(name);
    if (!context.mounted) return;
    _openProject(context, project);
  }

  void _openProject(BuildContext context, Project project) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ProjectDetailScreen(projectId: project.id!),
        ),
        transitionsBuilder: (_, animation, __, child) => child,
      ),
    );
  }

  Future<void> _deleteWithUndo(BuildContext context, Project project) async {
    final provider = context.read<ProjectProvider>();
    await Haptics.deny();
    await provider.deleteProject(project.id!);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${project.name}"'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await provider.createProject(project.name);
              if (context.mounted) _openProject(context, restored);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          AppConstants.appName,
          style: AppTheme.italic(
            size: 30,
            weight: FontWeight.w600,
            color: AppTheme.gold,
          ),
        ),
        actions: [
          Consumer<PurchaseService>(
            builder: (_, purchases, __) {
              if (!purchases.isPro) return const SizedBox(width: 20);
              return Padding(
                padding: const EdgeInsets.only(right: 20),
                child: const _ProPill()
                    .animate()
                    .fadeIn(duration: 420.ms)
                    .slideY(begin: 0.04, duration: 420.ms),
              );
            },
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _GoldPillFab(
        onPressed: () => _onCreatePressed(context),
      )
          .animate()
          .fadeIn(duration: 420.ms, delay: 200.ms)
          .slideY(begin: 0.04, duration: 420.ms, delay: 200.ms),
      body: BotanicalBackground(
        child: SafeArea(
          top: true,
          child: Consumer<ProjectProvider>(
            builder: (context, provider, _) {
              switch (provider.status) {
                case ProjectsStatus.initial:
                case ProjectsStatus.loading:
                  return const ShimmerSkeleton(itemCount: 4);
                case ProjectsStatus.error:
                  return _ErrorState(message: provider.errorMessage);
                case ProjectsStatus.ready:
                  if (provider.projects.isEmpty) {
                    return _EmptyState(
                      onCreate: () => _onCreatePressed(context),
                    );
                  }
                  return _ProjectList(
                    projects: provider.projects,
                    onOpen: (p) {
                      Haptics.tap();
                      _openProject(context, p);
                    },
                    onDelete: (p) => _deleteWithUndo(context, p),
                  );
              }
            },
          ),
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
        onTap: () {
          Haptics.tap();
          widget.onPressed();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.gold,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, color: Color(0xFF1A140A), size: 20),
              SizedBox(width: 10),
              Text(
                'New Project',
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

class _ProPill extends StatelessWidget {
  const _ProPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.gold, width: 1),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded,
              size: 14, color: AppTheme.gold),
          SizedBox(width: 6),
          Text(
            'PRO',
            style: TextStyle(
              color: AppTheme.gold,
              fontWeight: FontWeight.w600,
              fontSize: 11,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectList extends StatelessWidget {
  const _ProjectList({
    required this.projects,
    required this.onOpen,
    required this.onDelete,
  });

  final List<Project> projects;
  final void Function(Project) onOpen;
  final void Function(Project) onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Dismissible(
            key: ValueKey(project.id),
            direction: DismissDirection.endToStart,
            background: const _DismissBackground(),
            confirmDismiss: (_) async {
              onDelete(project);
              return false;
            },
            child: ProjectCard(
              project: project,
              onTap: () => onOpen(project),
              onDelete: () => onDelete(project),
            )
                .animate()
                .fadeIn(
                  duration: 420.ms,
                  delay: (80 * index).ms,
                  curve: Curves.easeOut,
                )
                .slideY(
                  begin: 0.04,
                  end: 0,
                  duration: 420.ms,
                  delay: (80 * index).ms,
                  curve: Curves.easeOut,
                ),
          ),
        );
      },
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.terracotta.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.terracotta.withValues(alpha: 0.4),
        ),
      ),
      child: const Align(
        alignment: Alignment.centerRight,
        child: Icon(Icons.delete_sweep_rounded, color: AppTheme.terracotta),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Abstract gradient circle composition (static).
            const _AbstractEmblem(),
            const SizedBox(height: 32),
            Text(
              'Start your first before & after',
              textAlign: TextAlign.center,
              style: AppTheme.italic(
                size: textTheme.headlineSmall?.fontSize ?? 28,
                weight: FontWeight.w600,
                color: AppTheme.onSurface,
              ),
            )
                .animate()
                .fadeIn(duration: 420.ms, delay: 120.ms)
                .slideY(begin: 0.04, duration: 420.ms, delay: 120.ms),
            const SizedBox(height: 12),
            Text(
              'Create a project, capture a baseline photo, then watch your '
              'progress unfold over time.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.mutedText,
                height: 1.6,
              ),
            )
                .animate()
                .fadeIn(duration: 420.ms, delay: 200.ms)
                .slideY(begin: 0.04, duration: 420.ms, delay: 200.ms),
            const SizedBox(height: 36),
            FractionallySizedBox(
              widthFactor: 0.72,
              child: GradientButton(
                label: 'Create your first project',
                icon: Icons.add_rounded,
                onPressed: onCreate,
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

class _AbstractEmblem extends StatelessWidget {
  const _AbstractEmblem();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer soft pink ring.
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.softPink.withValues(alpha: 0.35),
                  AppTheme.softPink.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          // Middle gold disc.
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.gold,
            ),
            child: const Icon(
              Icons.photo_camera_rounded,
              color: Color(0xFF1A140A),
              size: 36,
            ),
          ),
          // Small terracotta accent dot.
          Positioned(
            top: 18,
            right: 22,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.terracotta,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).scale(
          begin: const Offset(0.96, 0.96),
          end: const Offset(1.0, 1.0),
          duration: 600.ms,
          curve: Curves.easeOut,
        );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 40, color: AppTheme.terracotta),
              const SizedBox(height: 14),
              Text(
                message ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
