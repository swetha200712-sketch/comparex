import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import 'home_shell.dart';

/// Friendly onboarding welcome screen for CompareX.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _onGetStarted(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              // Brand header pill
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.account_balance_rounded,
                          size: 16, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Citizen Digital Guide',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Simple Government Scheme Comparison Illustration
              const _SchemeComparisonIllustration(),

              const SizedBox(height: 28),

              // App Name
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),

              // Short description
              Text(
                'A simple guide to compare government schemes side-by-side, '
                'check your eligibility, and follow clear next steps — all in one place.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),

              // Feature highlights
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _HighlightChip(
                    icon: Icons.compare_arrows_rounded,
                    label: 'Side-by-Side',
                  ),
                  _HighlightChip(
                    icon: Icons.verified_user_outlined,
                    label: 'Eligibility Check',
                  ),
                  _HighlightChip(
                    icon: Icons.checklist_rounded,
                    label: 'Next Steps',
                  ),
                ],
              ),

              const Spacer(),

              // Get Started CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _onGetStarted(context),
                  icon: const Text('Get Started'),
                  label: const Icon(Icons.arrow_forward_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Free • Easy to understand • No login required',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  const _HighlightChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
          ),
        ],
      ),
    );
  }
}

/// Clean vector-style illustration depicting two government schemes being compared.
class _SchemeComparisonIllustration extends StatelessWidget {
  const _SchemeComparisonIllustration();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.65),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          // Subtle civic building badge at top
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.darkGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.darkGreen.withOpacity(0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),

          // Two mini scheme cards side-by-side with central compare icon
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MiniSchemeCard(
                      label: 'Scheme A',
                      accentColor: AppTheme.darkGreen,
                      lines: const [0.85, 0.6],
                      isRecommended: true,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _MiniSchemeCard(
                      label: 'Scheme B',
                      accentColor: colorScheme.onSurfaceVariant,
                      lines: const [0.7, 0.5],
                      isRecommended: false,
                    ),
                  ),
                ],
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.darkGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(
                  Icons.compare_arrows_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSchemeCard extends StatelessWidget {
  const _MiniSchemeCard({
    required this.label,
    required this.accentColor,
    required this.lines,
    required this.isRecommended,
  });

  final String label;
  final Color accentColor;
  final List<double> lines;
  final bool isRecommended;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRecommended ? AppTheme.darkGreen : colorScheme.outlineVariant,
          width: isRecommended ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
              Icon(
                isRecommended
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                size: 16,
                color: isRecommended ? AppTheme.darkGreen : colorScheme.outlineVariant,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...lines.map(
            (w) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: FractionallySizedBox(
                widthFactor: w,
                child: Container(
                  height: 7,
                  decoration: BoxDecoration(
                    color: isRecommended
                        ? AppTheme.darkGreen.withOpacity(0.18)
                        : colorScheme.outlineVariant.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isRecommended
                  ? AppTheme.lightGreenTint
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isRecommended ? 'Best Fit' : 'Compare',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isRecommended ? AppTheme.darkGreen : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
