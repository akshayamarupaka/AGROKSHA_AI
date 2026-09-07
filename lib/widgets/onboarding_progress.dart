import 'package:flutter/material.dart';

/// Shared progress bar widget for all onboarding steps.
class OnboardingProgressBar extends StatelessWidget {
  final int step;
  final int total;
  const OnboardingProgressBar({super.key, required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Step $step of $total', style: const TextStyle(
          fontSize: 12, color: Color(0xFF2E9659), fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: List.generate(total, (i) => Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: i < step ? const Color(0xFF2E9659) : const Color(0xFFDDE8DD),
                ),
              ),
            )),
          ),
        ),
      ],
    );
  }
}

/// Shared green header bar used in all onboarding screens.
class OnboardingHeader extends StatelessWidget {
  final bool showBack;
  const OnboardingHeader({super.key, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: showBack ? 8 : 24,
        right: 24,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B6E3D), Color(0xFF2E9659)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
            ),
          Image.asset(
            'assets/images/agroksha_logo.png',
            width: 34, height: 34,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 10),
          const Text('AGROKSHA AI', style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w900,
            fontSize: 17, letterSpacing: 1.2)),
        ],
      ),
    );
  }
}

/// Green primary action button used across onboarding.
class OnboardingNextButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;
  final String label;
  const OnboardingNextButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
    this.label = 'Next',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2E9659),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(width: 24, height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(label, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
              ]),
      ),
    );
  }
}
