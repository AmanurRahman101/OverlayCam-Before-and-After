import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../services/purchase_service.dart';

/// Dark Botanical paywall shown when a free user hits the project limit.
///
/// Quiet and premium: abstract warm circle emblem behind a gold crown, Cormorant
/// italic headline, staggered benefit rows, solid gold pill price, and a
/// one-shot gold check on success. No confetti, sparkles, or shimmer sweeps.
class PaywallSheet extends StatefulWidget {
  const PaywallSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const PaywallSheet(),
    );
  }

  @override
  State<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<PaywallSheet> {
  bool _busy = false;
  bool _success = false;

  Future<void> _buy() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await context.read<PurchaseService>().purchasePro();
    if (!mounted) return;
    if (ok) {
      await Haptics.confirm();
      setState(() => _success = true);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (mounted) Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          const _CrownEmblem()
              .animate()
              .fadeIn(duration: 420.ms)
              .scale(
                begin: const Offset(0.96, 0.96),
                end: const Offset(1.0, 1.0),
                duration: 420.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: 18),
          Text(
            'Go Pro',
            style: AppTheme.italic(
              size: 30,
              weight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ).animate().fadeIn(duration: 420.ms, delay: 100.ms).slideY(
                begin: 0.04,
                duration: 420.ms,
                delay: 100.ms,
              ),
          const SizedBox(height: 8),
          Text(
            'Unlock unlimited projects and remove ads with a one-time purchase.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppTheme.mutedText,
              height: 1.6,
            ),
          ).animate().fadeIn(duration: 420.ms, delay: 180.ms),
          const SizedBox(height: 24),
          const _Benefit(text: 'Unlimited progress projects', delay: 260),
          const _Benefit(text: 'Remove all ads', delay: 340),
          const _Benefit(text: 'One-time payment, yours forever', delay: 420),
          const SizedBox(height: 30),
          if (_success)
            const _SuccessCheck()
                .animate()
                .fadeIn(duration: 300.ms)
                .scale(
                  begin: const Offset(0.96, 0.96),
                  end: const Offset(1.0, 1.0),
                  duration: 300.ms,
                )
          else
            GradientButton(
              label: 'Unlock Unlimited - ${AppConstants.proPriceLabel}',
              icon: Icons.bolt_rounded,
              isLoading: _busy,
              onPressed: _buy,
            ).animate().fadeIn(duration: 420.ms, delay: 500.ms).slideY(
                  begin: 0.04,
                  duration: 420.ms,
                  delay: 500.ms,
                ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: Text(
              'Maybe later',
              style: TextStyle(color: AppTheme.mutedText),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrownEmblem extends StatelessWidget {
  const _CrownEmblem();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft pink halo.
          Container(
            width: 120,
            height: 120,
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
          // Gold disc with crown.
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.gold,
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: Color(0xFF1A140A),
              size: 36,
            ),
          ),
          // Small terracotta accent.
          Positioned(
            top: 14,
            right: 18,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.terracotta,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.text, required this.delay});
  final String text;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.gold.withValues(alpha: 0.14),
              border: Border.all(color: AppTheme.gold, width: 1),
            ),
            child: const Icon(Icons.check_rounded,
                color: AppTheme.gold, size: 14),
          )
              .animate()
              .fadeIn(duration: 420.ms, delay: delay.ms)
              .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.0, 1.0),
                duration: 420.ms,
                delay: delay.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 420.ms, delay: delay.ms)
        .slideY(begin: 0.04, duration: 420.ms, delay: delay.ms);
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
            'Welcome to Pro',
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
