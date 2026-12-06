import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../theme.dart';
import '../../../../core/config/business_config.dart';
import '../../../../providers/app_state.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../screens/profile/address_management_screen.dart';
import '../../../../screens/profile/legal_and_terms_screen.dart';
import '../../../../screens/profile/notification_preferences_screen.dart';
import '../../../../screens/profile/personal_information_screen.dart';
import '../../../../screens/profile/pickups_history_screen.dart';
import '../../../../screens/profile/scrap_prices_screen.dart';
import '../../../../screens/profile/faq_screen.dart';
import '../../../../screens/profile/support_screen.dart';
import '../../../../screens/profile/feedback_screen.dart';
import '../../../../screens/profile/notification_history_screen.dart';
import '../../../../screens/auth_screen.dart';

class ProfileTab extends StatefulWidget {
  final VoidCallback? onViewHistory;

  const ProfileTab({super.key, this.onViewHistory});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final hPad = context.scalePadding(24.0);

        return ListView(
          padding: EdgeInsets.fromLTRB(hPad, hPad, hPad, 120),
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: appState.isSubscribed
                            ? const Color(0xFFF59E0B)
                            : (isDark ? const Color(0xFF1E293B) : Colors.white),
                        width: 4,
                      ),
                      // image: const DecorationImage(
                      //   image: NetworkImage(
                      //     'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
                      //   ),
                      //   fit: BoxFit.cover,
                      // ),
                    ),
                    child: Center(
                      child: Text(
                        appState.userName.isNotEmpty
                            ? appState.userName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
                            : 'U',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppTheme.mintGreen : AppTheme.forestGreen,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: appState.isSubscribed
                            ? const Color(0xFFF59E0B)
                            : AppTheme.mintGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : Colors.white,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        appState.isSubscribed
                            ? LucideIcons.gem
                            : LucideIcons.shieldCheck,
                        color: isDark ? const Color(0xFF0F172A) : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                appState.userName,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: 28,
                  color: isDark ? Colors.white : null,
                ),
              ),
            ),
            // Center(
            //   child: Text(
            //     appState.isSubscribed ? 'Premium: ${appState.currentSubscriptionPlan}' : 'Eco Enthusiast Since 2026',
            //     style: TextStyle(
            //       color: appState.isSubscribed ? const Color(0xFFF59E0B) : AppTheme.mintGreen,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   ),
            // ),
            const SizedBox(height: 32),

            _buildSectionHeader('Account', isDark),
            Container(
              decoration: AppTheme.getClayDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: 24,
              ),
              child: Column(
                children: [
                  _buildMenuRow(
                    context,
                    LucideIcons.user,
                    'Personal Information',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PersonalInformationScreen(),
                      ),
                    ),
                  ),
                  // _buildMenuRow(
                  //   context,
                  //   LucideIcons.gem,
                  //   'Subscription & Plans',
                  //   isDark,
                  //   onTap: () => Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  //       builder: (_) => const SubscriptionScreen(),
                  //     ),
                  //   ),
                  // ),
                  _buildMenuRow(
                    context,
                    LucideIcons.bell,
                    'Notification History',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationHistoryScreen(),
                      ),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.mapPin,
                    'Saved Addresses & Locations',
                    isDark,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddressManagementScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: 24),

            _buildSectionHeader('Information', isDark),
            Container(
              decoration: AppTheme.getClayDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: 24,
              ),
              child: Column(
                children: [
                  _buildMenuRow(
                    context,
                    LucideIcons.package,
                    'Pickups & History',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PickupsHistoryScreen(),
                      ),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.tag,
                    'Scrap Prices',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScrapPricesScreen(),
                      ),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.ticket,
                    'Vouchers & Rewards',
                    isDark,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Coming Soon!!!')),
                      );
                    },
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.truck,
                    'Have bulk scrap?',
                    isDark,
                    onTap: () => _launchWhatsApp(
                      'Hi ReLoop, I have bulk scrap for recycling.',
                      BusinessConfig.supportWhatsApp,
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.helpCircle,
                    'FAQ & How it Works',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FaqScreen()),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: 24),

            _buildSectionHeader('Contact & Support', isDark),
            Container(
              decoration: AppTheme.getClayDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: 24,
              ),
              child: Column(
                children: [
                  _buildMenuRow(
                    context,
                    LucideIcons.headphones,
                    'Help & Support',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SupportScreen(
                          title: 'Help & Support',
                          description:
                              'Our support team is available 24/7 to help you with any issues.\n\nCommon issues:\nâ€¢ Pickup not arriving\nâ€¢ Payment not received\nâ€¢ Account related queries\nâ€¢ App issues',
                          initialMessage: 'I need help with my account.',
                        ),
                      ),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.mail,
                    'Contact Us',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SupportScreen(
                          title: 'Contact Us',
                          description:
                              'Reach out to us anytime!\n\nEmail: ${BusinessConfig.supportEmail}\nWhatsApp: ${BusinessConfig.supportWhatsApp}\n\nWorking Hours: Mon-Sat, 9AM-6PM\nAddress: Kochi, Kerala, India',
                          initialMessage: 'Hi ReLoop, I want to contact you.',
                        ),
                      ),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.messageSquare,
                    'Feedback',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FeedbackScreen()),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.fileText,
                    'Legal & Terms',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LegalAndTermsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: 24),

            _buildSectionHeader('App Settings', isDark),
            Container(
              decoration: AppTheme.getClayDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: 24,
              ),
              child: Column(
                children: [
                  // Dark Mode Toggle
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          appState.themeMode == ThemeMode.dark
                              ? LucideIcons.moon
                              : LucideIcons.sun,
                          color: appState.themeMode == ThemeMode.dark
                              ? Colors.amber
                              : AppTheme.mintGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Dark Mode',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : AppTheme.forestGreen,
                            ),
                          ),
                        ),
                        Switch.adaptive(
                          value: appState.themeMode == ThemeMode.dark,
                          onChanged: (_) => appState.toggleTheme(),
                          activeThumbColor: AppTheme.mintGreen,
                          activeTrackColor: AppTheme.mintGreen.withValues(alpha: 0.3),
                        ),
                      ],
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.bell,
                    'Notification Preferences',
                    isDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationPreferencesScreen(),
                      ),
                    ),
                  ),
                  _buildMenuRow(
                    context,
                    LucideIcons.logOut,
                    'Log Out',
                    isDark,
                    isDestructive: true,
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          title: const Text('Log Out'),
                          content: const Text(
                            'Are you sure you want to log out of your account?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text(
                                'Log Out',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await appState.signOut();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AuthScreen(),
                            ),
                            (route) => false,
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildMenuRow(
    BuildContext context,
    IconData icon,
    String title,
    bool isDark, {
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive
                  ? Colors.red.shade400
                  : (isDark ? AppTheme.mintGreen : AppTheme.leafGreen),
              size: 20,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDestructive
                      ? Colors.red.shade400
                      : (isDark ? Colors.white : AppTheme.forestGreen),
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchWhatsApp(String message, String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final url = Uri.parse(
      'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}',
    );

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WhatsApp is not installed on this device'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error launching WhatsApp: $e')));
    }
  }

}
