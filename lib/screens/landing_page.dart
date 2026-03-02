import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/role_selection_card.dart';
import 'login_page.dart';
import 'register_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.surfaceColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.agriculture,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.appName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          _LanguageToggle(),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            child: Text(
              l10n.login,
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(
                        0.2,
                      ), // 20% opacity
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'MARKETPLACE ECOSYSTEM',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      children: [
                        TextSpan(
                          text:
                              l10n.welcomeMessage.split(' ').take(3).join(' ') +
                              ' ',
                        ),
                        TextSpan(
                          text: l10n.welcomeMessage
                              .split(' ')
                              .skip(3)
                              .join(' '),
                          style: const TextStyle(color: AppColors.primaryGreen),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.welcomeSubMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8), // 80% opacity
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Role Selection Header
            Text(
              l10n.chooseRole,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.chooseRoleSub,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Role Cards Grid/List
            LayoutBuilder(
              builder: (context, constraints) {
                // Determine if we should show a grid or a list based on screen width
                bool isWideScreen = constraints.maxWidth > 600;

                final cards = [
                  RoleSelectionCard(
                    title: l10n.farmerRole,
                    description: l10n.farmerDesc,
                    icon: Icons.person_outline,
                    buttonText: l10n.registerFarmer,
                    onTap: () => _navigateToRegister(context, 'farmer'),
                  ),
                  RoleSelectionCard(
                    title: l10n.traderRole,
                    description: l10n.traderDesc,
                    icon: Icons.storefront_outlined,
                    buttonText: l10n.registerTrader,
                    onTap: () => _navigateToRegister(context, 'trader'),
                  ),
                  RoleSelectionCard(
                    title: l10n.consumerRole,
                    description: l10n.consumerDesc,
                    icon: Icons.shopping_cart_outlined,
                    buttonText: l10n.registerConsumer,
                    onTap: () => _navigateToRegister(context, 'consumer'),
                  ),
                  RoleSelectionCard(
                    title: l10n.transporterRole,
                    description: l10n.transporterDesc,
                    icon: Icons.local_shipping_outlined,
                    buttonText: l10n.registerTransporter,
                    onTap: () => _navigateToRegister(context, 'transporter'),
                  ),
                ];

                if (isWideScreen) {
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 24,
                    childAspectRatio: 1.2,
                    children: cards,
                  );
                } else {
                  return Column(
                    children: cards
                        .map(
                          (card) => Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: card,
                          ),
                        )
                        .toList(),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToRegister(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterPage(role: role)),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isAmharic = languageProvider.currentLocale.languageCode == 'am';

    return TextButton.icon(
      onPressed: () {
        final newLocale = isAmharic ? const Locale('en') : const Locale('am');
        languageProvider.changeLanguage(newLocale);
      },
      icon: const Icon(
        Icons.language,
        color: AppColors.textSecondary,
        size: 20,
      ),
      label: Text(
        isAmharic ? 'English' : 'አማርኛ',
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
