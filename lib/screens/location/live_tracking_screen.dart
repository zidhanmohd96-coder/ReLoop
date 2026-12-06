import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/booking.dart';
import '../../providers/app_state.dart';
import '../../theme.dart';
import '../profile/support_screen.dart';

class LiveTrackingScreen extends StatelessWidget {
  final String bookingId;

  const LiveTrackingScreen({super.key, required this.bookingId});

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

  String _statusHeadline(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Booking Confirmed';
      case BookingStatus.assigned:
        return 'Executive Assigned';
      case BookingStatus.onTheWay:
        return 'Executive On The Way';
      case BookingStatus.pickupStarted:
        return 'Pickup In Progress';
      case BookingStatus.completed:
        return 'Pickup Completed';
      case BookingStatus.cancelled:
        return 'Pickup Cancelled';
    }
  }

  String _statusSubtitle(Booking booking) {
    switch (booking.status) {
      case BookingStatus.pending:
        return 'AWAITING STAFF ASSIGNMENT';
      case BookingStatus.assigned:
        return '${booking.assignedPicker?.name ?? 'Executive'} ASSIGNED';
      case BookingStatus.onTheWay:
        return 'HEADING TO YOUR ADDRESS';
      case BookingStatus.pickupStarted:
        return 'WEIGHING & VERIFYING SCRAP';
      case BookingStatus.completed:
        return 'PAYOUT ₹${booking.totalPayoutAmount.toStringAsFixed(0)}';
      case BookingStatus.cancelled:
        return booking.cancellationReason ?? 'CANCELLED BY USER';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        elevation: 0,
        centerTitle: true,
        title: Consumer<AppState>(
          builder: (context, state, _) {
            final match = state.bookings
                .where((b) => b.id == bookingId)
                .firstOrNull;
            final code = (match?.bookingCode.isNotEmpty ?? false)
                ? match!.bookingCode
                : '#${bookingId.substring(0, bookingId.length < 6 ? bookingId.length : 6).toUpperCase()}';
            return Column(
              children: [
                Text(
                  'Live Status',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppTheme.forestGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  code,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            );
          },
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : Colors.grey.shade200,
              ),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                LucideIcons.chevronLeft,
                color: isDark ? Colors.white : AppTheme.forestGreen,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          final booking = state.bookings
              .where((b) => b.id == bookingId)
              .firstOrNull;
          if (booking == null) {
            return Center(
              child: Text(
                'Booking not found.',
                style: TextStyle(
                  color: isDark ? Colors.white : AppTheme.forestGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          return Stack(
            children: [
              Positioned.fill(child: _buildMap(booking)),
              Positioned(
                left: 20,
                right: 20,
                bottom: 24,
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildStatusCard(context, booking, isDark),
                      const SizedBox(height: 12),
                      if (booking.instructions != null &&
                          booking.instructions!.isNotEmpty) ...[
                        _buildInstructionsCard(booking.instructions!, isDark),
                        const SizedBox(height: 12),
                      ],
                      _buildReportIssueButton(context, booking, isDark),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMap(Booking booking) {
    final pickupPosition = LatLng(
      booking.address.latitude,
      booking.address.longitude,
    );

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup_location'),
        position: pickupPosition,
        infoWindow: InfoWindow(
          title: booking.address.label,
          snippet: booking.address.addressLine,
        ),
      ),
      if (booking.assignedPicker != null)
        Marker(
          markerId: MarkerId('picker_${booking.assignedPicker!.id}'),
          position: LatLng(
            booking.address.latitude - 0.002,
            booking.address.longitude - 0.002,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: InfoWindow(
            title: booking.assignedPicker!.name,
            snippet: booking.assignedPicker!.vehicleNumber,
          ),
        ),
    };

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: pickupPosition,
        zoom: 15.0,
      ),
      markers: markers,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
    );
  }

  Widget _buildStatusCard(BuildContext context, Booking booking, bool isDark) {
    final stepOrder = BookingStatus.values.indexOf(booking.status);
    final picker = booking.assignedPicker;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.leafGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.checkCircle2,
                  color: AppTheme.mintGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusHeadline(booking.status),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppTheme.forestGreen,
                      ),
                    ),
                    Text(
                      _statusSubtitle(booking),
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (booking.pickupPin.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.mintGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'PIN ${booking.pickupPin}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.mintGreen : AppTheme.forestGreen,
                    ),
                  ),
                ),
            ],
          ),
          if (picker != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${picker.name} • ${picker.vehicleNumber}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey.shade200 : AppTheme.forestGreen,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.phone, color: AppTheme.mintGreen),
                  onPressed: () => _callPicker(context, picker.mobileNumber),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          _buildTimelineStep(
            'PENDING',
            isActive: stepOrder >= 0 && booking.status != BookingStatus.cancelled,
            isDark: isDark,
          ),
          _buildTimelineStep(
            'ASSIGNED',
            isActive: stepOrder >= 1 && booking.status != BookingStatus.cancelled,
            isDark: isDark,
          ),
          _buildTimelineStep(
            'ON THE WAY',
            isActive: stepOrder >= 2 && booking.status != BookingStatus.cancelled,
            isDark: isDark,
          ),
          _buildTimelineStep(
            'PICKUP STARTED',
            isActive: stepOrder >= 3 && booking.status != BookingStatus.cancelled,
            isDark: isDark,
          ),
          _buildTimelineStep(
            'COMPLETED',
            isActive: booking.status == BookingStatus.completed,
            isLast: true,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
    String title, {
    bool isActive = false,
    bool isLast = false,
    required bool isDark,
  }) {
    final activeColor = isDark ? AppTheme.mintGreen : AppTheme.forestGreen;
    final inactiveColor = isDark ? const Color(0xFF334155) : Colors.grey.shade300;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isActive ? activeColor : inactiveColor,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 22,
                color: isActive ? activeColor : inactiveColor,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: TextStyle(
            color: isActive
                ? activeColor
                : (isDark ? Colors.grey.shade500 : Colors.grey.shade400),
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionsCard(String instructions, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PICKUP INSTRUCTIONS',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"$instructions"',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: isDark ? Colors.white : AppTheme.forestGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportIssueButton(
    BuildContext context,
    Booking booking,
    bool isDark,
  ) {
    final code = booking.bookingCode.isNotEmpty ? booking.bookingCode : booking.id;
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SupportScreen(
              title: 'Report Pickup Issue',
              description:
                  'Tell us what went wrong with booking $code so our operations desk can assist immediately.',
              initialMessage: 'I need help with pickup booking $code.',
              bookingId: booking.id,
            ),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        foregroundColor: isDark ? AppTheme.mintGreen : AppTheme.forestGreen,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        padding: const EdgeInsets.symmetric(vertical: 18),
      ),
      child: const Text('Report an Issue'),
    );
  }
}
