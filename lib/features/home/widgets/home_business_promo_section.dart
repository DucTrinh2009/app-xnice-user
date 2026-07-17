import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradient.dart';

class HomeBusinessPromoSection extends StatelessWidget {
  const HomeBusinessPromoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.maybeOf(context);
    String t(String key) => l10n?.t('home', 'businessPromo.$key') ?? key;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              const Color(0xFFE4F4C8).withValues(alpha: 0.8),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('title'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              t('description'),
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.75),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => context.push('/provider-register'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(t('cta')),
            ),
            const SizedBox(height: 16),
            Container(
              height: 120,
              decoration: onNiceGradientDecoration(),
              alignment: Alignment.center,
              child: Icon(
                Icons.storefront_outlined,
                size: 48,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
