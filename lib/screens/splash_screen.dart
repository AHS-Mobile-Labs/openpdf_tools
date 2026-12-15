import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/premium_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = PremiumColors.bg(isDark);
    final surfaceColor = PremiumColors.surface(isDark);
    final dividerColor = PremiumColors.divider(isDark);
    final primaryText = PremiumColors.textPrimary(isDark);
    final secondaryText = PremiumColors.textSecondary(isDark);
    final tertiaryText = PremiumColors.textTertiary(isDark);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: dividerColor, width: 1),
                        boxShadow: PremiumShadows.subtleCard(isDark),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Image.asset(
                        'asset/app_img/OpenPDF Tools.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: PremiumColors.brandRed,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppConfig.appTitle,
                      style: PremiumTypography.displaySmall.copyWith(
                        color: primaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Offline PDF workspace',
                      style: PremiumTypography.bodyMedium.copyWith(
                        color: secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                'v${AppConfig.appVersion}  \u00b7  Open Source  \u00b7  AHS Mobile Labs',
                style: PremiumTypography.labelSmall.copyWith(
                  color: tertiaryText,
                  fontFeatures: PremiumTypography.tabular,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
