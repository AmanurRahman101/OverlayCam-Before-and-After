import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/gradient_button.dart';

/// Bottom sheet for naming a new project, in the Dark Botanical style.
///
/// Subtle entrance (fade + small slide, no spring), warm card, Cormorant
/// italic title, gold pill submit, and a one-shot gold check success state.
class CreateProjectSheet extends StatefulWidget {
  const CreateProjectSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const CreateProjectSheet(),
    );
  }

  @override
  State<CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<CreateProjectSheet> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Haptics.confirm();
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (mounted) Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'New Project',
              style: AppTheme.italic(
                size: 28,
                weight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ).animate().fadeIn(duration: 420.ms).slideY(
                  begin: 0.04,
                  duration: 420.ms,
                  curve: Curves.easeOut,
                ),
            const SizedBox(height: 6),
            Text(
              'Name your progress series.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.mutedText,
              ),
            ).animate().fadeIn(duration: 420.ms, delay: 80.ms),
            const SizedBox(height: 22),
            TextFormField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              decoration: const InputDecoration(
                hintText: 'e.g. Gym Progress',
                counterStyle: TextStyle(color: AppTheme.onSurfaceMuted),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a project name';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ).animate().fadeIn(duration: 420.ms, delay: 120.ms),
            const SizedBox(height: 24),
            if (_submitting)
              const _SuccessCheck()
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .scale(
                    begin: const Offset(0.96, 0.96),
                    end: const Offset(1.0, 1.0),
                    duration: 300.ms,
                    curve: Curves.easeOut,
                  )
            else
              GradientButton(
                label: 'Create Project',
                icon: Icons.add_rounded,
                onPressed: _submit,
              ).animate().fadeIn(duration: 420.ms, delay: 200.ms),
          ],
        ),
      ),
    );
  }
}

class _SuccessCheck extends StatelessWidget {
  const _SuccessCheck();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: AppTheme.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_rounded, color: Color(0xFF1A140A), size: 20),
          SizedBox(width: 10),
          Text(
            'Creating...',
            style: TextStyle(
              color: Color(0xFF1A140A),
              fontWeight: FontWeight.w600,
              fontSize: 15,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
