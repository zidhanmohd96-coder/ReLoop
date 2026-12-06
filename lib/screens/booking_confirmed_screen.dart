import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/booking.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'location/live_tracking_screen.dart';

class BookingConfirmedScreen extends StatelessWidget {
  final Booking booking;

  const BookingConfirmedScreen({super.key, required this.booking});

  Future<void> _callPicker(BuildContext context, String phoneNumber) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    final url = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open phone dialer.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picker = booking.assignedPicker;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.mintGreen : AppTheme.forestGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (isDark ? AppTheme.mintGreen : AppTheme.forestGreen)
                                .withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    LucideIcons.checkCircle2,
                    color: isDark ? const Color(0xFF0F172A) : Colors.white,
                    size: 64,
                  ),
                ).animate().scale(
                  delay: 200.ms,
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                ),
                const SizedBox(height: 28),
                Text(
                  'Booking Confirmed!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppTheme.forestGreen,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 12),
                Text(
                  '${booking.bookingCode} • ${booking.scheduledDate} (${booking.scheduledSlot})',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.mintGreen : AppTheme.leafGreen,
                  ),
                ).animate().fadeIn(delay: 450.ms),
                const SizedBox(height: 8),
                Text(
                  '${booking.scrapType} • ${booking.address.addressLine}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    height: 1.4,
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 24),
                if (booking.pickupPin.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.mintGreen.withValues(alpha: 0.12)
                          : AppTheme.leafGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.mintGreen.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.keyRound,
                          size: 16,
                          color: isDark
                              ? AppTheme.mintGreen
                              : AppTheme.forestGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Pickup PIN: ${booking.pickupPin}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppTheme.mintGreen
                                : AppTheme.forestGreen,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 550.ms),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: isDark
                        ? Border.all(color: Colors.white.withValues(alpha: 0.08))
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.3 : 0.02,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'PICKUP EXECUTIVE',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.mintGreen.withValues(alpha: 0.1)
                                  : AppTheme.leafGreen.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              picker != null
                                  ? LucideIcons.user
                                  : LucideIcons.truck,
                              color: isDark
                                  ? AppTheme.mintGreen
                                  : AppTheme.forestGreen,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  picker != null
                                      ? picker.name
                                      : 'Matching Nearby Executive',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : AppTheme.forestGreen,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  picker != null
                                      ? '${picker.vehicleNumber} • ${picker.mobileNumber}'
                                      : 'We will notify you as soon as a driver is assigned.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (picker != null)
                            Container(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.mintGreen
                                    : AppTheme.lightGreen,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  LucideIcons.phone,
                                  color: isDark
                                      ? const Color(0xFF0F172A)
                                      : Colors.white,
                                ),
                                onPressed: () =>
                                    _callPicker(context, picker.mobileNumber),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              LiveTrackingScreen(bookingId: booking.id),
                        ),
                      );
                    },
                    icon: const Icon(LucideIcons.navigation, size: 18),
                    label: const Text(
                      'Track Live Status',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isDark ? AppTheme.mintGreen : AppTheme.forestGreen,
                      side: BorderSide(
                        color:
                            isDark ? AppTheme.mintGreen : AppTheme.forestGreen,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 650.ms),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? AppTheme.mintGreen
                          : AppTheme.forestGreen,
                      foregroundColor: isDark
                          ? const Color(0xFF0F172A)
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
