import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/premium_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.bg,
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
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.divider, width: 1),
                        boxShadow: PremiumShadows.subtleCard(colors.isDark),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Image.asset(
                        'asset/app_img/OpenPDF Tools.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.picture_as_pdf_rounded,
                          color: colors.primary,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppConfig.appTitle,
                      style: PremiumTypography.displaySmall.copyWith(
                        color: colors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Offline PDF workspace',
                      style: PremiumTypography.bodyMedium.copyWith(
                        color: colors.textSecondary,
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
                  color: colors.textTertiary,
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
