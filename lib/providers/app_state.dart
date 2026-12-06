import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/business_config.dart';
import '../core/constants/app_constants.dart';
import '../models/address.dart';
import '../models/booking.dart';
import '../models/feedback_entry.dart';
import '../models/notification.dart';
import '../models/scrap_item.dart';
import '../models/support_ticket.dart';
import '../models/user_profile.dart';

class AppState extends ChangeNotifier {
  final _notificationStreamController =
      StreamController<AppNotification>.broadcast();
  Stream<AppNotification> get notificationStream =>
      _notificationStreamController.stream;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  UserProfile _userProfile = UserProfile(
    uid: 'guest',
    fullName: 'Guest User',
    memberSince: DateTime(2026, 1, 1),
  );
  UserProfile get userProfile => _userProfile;

  final List<Address> _addresses = [];
  final List<Booking> _bookings = [];
  final List<ScrapItem> _scrapCatalog = List<ScrapItem>.unmodifiable(
    ScrapItem.defaultCatalog,
  );
  final List<Map<String, dynamic>> _coverageZones = [];
  final List<Map<String, dynamic>> _offers = [];
  final List<Map<String, dynamic>> _activeSubscriptions = [];
  final List<SupportTicket> _supportTickets = [];
  final List<FeedbackEntry> _feedbackEntries = [];
  final List<Map<String, String>> _waitlistRequests = [];

  String _currentLocationAddress = 'Kakkanad, Kochi (682030)';
  double _currentLatitude = 10.0159;
  double _currentLongitude = 76.3419;

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Welcome to ReLoop!',
      message:
          'Schedule a doorstep pickup for Newspaper, Cardboard, Books, and Office Paper to earn EcoPoints.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.success,
    ),
  ];

  @override
  void dispose() {
    _notificationStreamController.close();
    super.dispose();
  }

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;
  List<Address> get addresses => List.unmodifiable(_addresses);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<Booking> get completedBookings =>
      _bookings.where((b) => b.status == BookingStatus.completed).toList();
  List<ScrapItem> get scrapCatalog => _scrapCatalog;
  Map<String, double> get scrapPrices => {
        for (final item in _scrapCatalog) item.name: item.pricePerKg,
      };
  List<Map<String, dynamic>> get coverageZones => _coverageZones.isNotEmpty
      ? _coverageZones
      : AppConstants.coverageZones;
  List<Map<String, dynamic>> get offers => _offers;
  List<Map<String, dynamic>> get activeSubscriptions =>
      List.unmodifiable(_activeSubscriptions);
  List<SupportTicket> get supportTickets => List.unmodifiable(_supportTickets);
  List<FeedbackEntry> get feedbackEntries =>
      List.unmodifiable(_feedbackEntries);
  List<Map<String, String>> get waitlistRequests =>
      List.unmodifiable(_waitlistRequests);

  double get totalRecycledKg => completedBookings.fold(
        0.0,
        (sum, b) => sum + b.totalActualWeight,
      );
  double get totalEarnings => completedBookings.fold(
        0.0,
        (sum, b) => sum + b.totalPayoutAmount,
      );
  double get waterSavedLiters => totalRecycledKg * 26.0;
  double get energySavedKwh => totalRecycledKg * 4.0;
  double get co2ReducedKg => totalRecycledKg * 1.5;
  int get ecoPoints =>
      BusinessConfig.welcomeBonusPoints +
      completedBookings.fold(0, (sum, b) => sum + b.pointsEarned);

  String get currentLocationAddress => _currentLocationAddress;
  double get currentLatitude => _currentLatitude;
  double get currentLongitude => _currentLongitude;

  String get currentUserId => _userProfile.uid;
  String get userName => _userProfile.fullName;

  bool isLocationServiceable(String locationText, {String? pincode}) {
    final lower = locationText.toLowerCase();
    const activeAreas = [
      'kochi',
      'cochin',
      'ernakulam',
      'thrissur',
      'kakkanad',
      'palarivattom',
      'edappally',
    ];
    if (activeAreas.any(lower.contains)) {
      return true;
    }

    final pin = (pincode ?? '').trim();
    if (pin.startsWith('682') || pin.startsWith('680')) {
      return true;
    }
    final pinMatch = RegExp(r'\b(682\d{3}|680\d{3})\b').hasMatch(lower);
    return pinMatch;
  }

  void joinWaitlist({required String city, required String pincode}) {
    _waitlistRequests.add({
      'city': city,
      'pincode': pincode,
      'requestedAt': DateTime.now().toIso8601String(),
    });
    notifyListeners();
    addNotification(
      title: 'Waitlist Joined',
      message:
          'We will notify you as soon as ReLoop launches in $city ($pincode).',
      type: NotificationType.info,
    );
  }

  void updateCurrentLocationAddress(String address, double lat, double lng) {
    _currentLocationAddress = address;
    _currentLatitude = lat;
    _currentLongitude = lng;
    notifyListeners();
  }

  bool get isSubscribed => _activeSubscriptions.any(
        (s) => s['userId'] == currentUserId && s['status'] == 'Active',
      );
  String get currentSubscriptionPlan => isSubscribed
      ? _activeSubscriptions.firstWhere(
              (s) => s['userId'] == currentUserId && s['status'] == 'Active',
            )['planType'] as String
      : 'None';

  void subscribeToPlan(String planType, double price) {
    _activeSubscriptions.removeWhere((s) => s['userId'] == currentUserId);
    _activeSubscriptions.add({
      'id': 'sub_${DateTime.now().millisecondsSinceEpoch}',
      'userId': currentUserId,
      'planType': planType,
      'price': price,
      'startDate': DateTime.now().toIso8601String(),
      'status': 'Active',
    });
    notifyListeners();

    addNotification(
      title: 'Subscription Activated!',
      message:
          'You have successfully subscribed to the $planType plan (₹${price.toStringAsFixed(0)}/mo).',
      type: NotificationType.success,
    );
  }

  void cancelSubscription() {
    _activeSubscriptions.removeWhere(
      (s) => s['userId'] == currentUserId,
    );
    notifyListeners();

    addNotification(
      title: 'Subscription Cancelled',
      message: 'Your active subscription has been cancelled.',
      type: NotificationType.warning,
    );
  }

  void markAllNotificationsAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void markNotificationAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
  }) {
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
      type: type,
    );

    _notifications.insert(0, notification);
    if (!_notificationStreamController.isClosed) {
      _notificationStreamController.add(notification);
    }
    notifyListeners();
  }

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> loadPersistedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool('is_dark_mode');
      if (isDark != null) {
        _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      }

      _userProfile = _userProfile.copyWith(
        pushNotifications: prefs.getBool('pref_push') ?? _userProfile.pushNotifications,
        smsNotifications: prefs.getBool('pref_sms') ?? _userProfile.smsNotifications,
        emailNotifications: prefs.getBool('pref_email') ?? _userProfile.emailNotifications,
        pickupAlerts: prefs.getBool('pref_pickup') ?? _userProfile.pickupAlerts,
        rewardAlerts: prefs.getBool('pref_reward') ?? _userProfile.rewardAlerts,
        promoAlerts: prefs.getBool('pref_promo') ?? _userProfile.promoAlerts,
      );
      notifyListeners();
    } catch (_) {
      // Ignore storage failures in environments without platform channels
    }
  }

  Future<void> _persistThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_dark_mode', _themeMode == ThemeMode.dark);
    } catch (_) {}
  }

  Future<void> _persistNotificationPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('pref_push', _userProfile.pushNotifications);
      await prefs.setBool('pref_sms', _userProfile.smsNotifications);
      await prefs.setBool('pref_email', _userProfile.emailNotifications);
      await prefs.setBool('pref_pickup', _userProfile.pickupAlerts);
      await prefs.setBool('pref_reward', _userProfile.rewardAlerts);
      await prefs.setBool('pref_promo', _userProfile.promoAlerts);
    } catch (_) {}
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    _persistThemeMode();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _persistThemeMode();
    notifyListeners();
  }

  void addAddress(Address address) {
    final shouldBeDefault = address.isDefault || _addresses.isEmpty;
    if (shouldBeDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
    _addresses.add(address.copyWith(isDefault: shouldBeDefault));
    notifyListeners();
  }

  void updateAddress(Address address) {
    if (address.isDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
    final index = _addresses.indexWhere((a) => a.id == address.id);
    if (index != -1) {
      _addresses[index] = address;
      notifyListeners();
    }
  }

  void deleteAddress(String id) {
    final index = _addresses.indexWhere((a) => a.id == id);
    if (index == -1) {
      return;
    }
    final wasDefault = _addresses[index].isDefault;
    _addresses.removeAt(index);
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }

  Booking addBooking(Booking booking) {
    final generatedCode = booking.bookingCode.isNotEmpty
        ? booking.bookingCode
        : 'RL-${1001 + _bookings.length}';
    final generatedPin = booking.pickupPin.isNotEmpty
        ? booking.pickupPin
        : (1000 + Random().nextInt(9000)).toString();

    final stored = booking.copyWith(
      bookingCode: generatedCode,
      pickupPin: generatedPin,
    );
    _bookings.insert(0, stored);
    notifyListeners();

    addNotification(
      title: 'Pickup Scheduled!',
      message:
          'Booking $generatedCode scheduled for ${stored.scrapType} on ${stored.scheduledDate}.',
      type: NotificationType.success,
    );
    return stored;
  }

  void cancelBooking(String bookingId, {String? reason}) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        status: BookingStatus.cancelled,
        cancellationReason: reason?.trim().isNotEmpty == true ? reason!.trim() : null,
      );
      notifyListeners();
      addNotification(
        title: 'Pickup Cancelled',
        message: 'Your scheduled pickup has been cancelled.',
        type: NotificationType.warning,
      );
    }
  }

  void rescheduleBooking(
    String bookingId,
    DateTime newDate,
    String newTimeSlot,
  ) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        pickupDate: newDate,
        pickupTimeSlot: newTimeSlot,
      );
      notifyListeners();
      addNotification(
        title: 'Pickup Rescheduled',
        message:
            'Your pickup has been moved to ${_bookings[index].scheduledDate} ($newTimeSlot).',
        type: NotificationType.info,
      );
    }
  }

  void rateBooking(String bookingId, int rating, String review) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        rating: rating,
        reviewText: review.trim(),
      );
      notifyListeners();
      addNotification(
        title: 'Thank You for Rating!',
        message: 'You rated this pickup $rating/5 stars.',
        type: NotificationType.success,
      );
    }
  }

  void updateUserProfile({
    String? fullName,
    String? email,
    String? phone,
    String? dob,
    String? gender,
    String? upiId,
  }) {
    _userProfile = _userProfile.copyWith(
      fullName: fullName?.trim(),
      email: email?.trim(),
      phone: phone?.trim(),
      dob: dob?.trim(),
      gender: gender,
      upiId: upiId?.trim(),
    );
    notifyListeners();
  }

  void updateNotificationPreferences({
    bool? push,
    bool? sms,
    bool? email,
    bool? pickupAlerts,
    bool? rewardAlerts,
    bool? promoAlerts,
  }) {
    _userProfile = _userProfile.copyWith(
      pushNotifications: push,
      smsNotifications: sms,
      emailNotifications: email,
      pickupAlerts: pickupAlerts,
      rewardAlerts: rewardAlerts,
      promoAlerts: promoAlerts,
    );
    _persistNotificationPrefs();
    notifyListeners();
  }

  SupportTicket submitSupportTicket(String message, {String? bookingId}) {
    final ticket = SupportTicket(
      userId: currentUserId,
      message: message.trim(),
      bookingId: bookingId,
    );
    _supportTickets.insert(0, ticket);
    notifyListeners();
    addNotification(
      title: 'Support Ticket Received',
      message: 'Our team will get back to you shortly.',
      type: NotificationType.info,
    );
    return ticket;
  }

  FeedbackEntry submitFeedback({
    required int rating,
    required String category,
    required String comment,
  }) {
    final entry = FeedbackEntry(
      userId: currentUserId,
      rating: rating,
      category: category,
      comment: comment.trim(),
    );
    _feedbackEntries.insert(0, entry);
    notifyListeners();
    addNotification(
      title: 'Feedback Submitted',
      message: 'Thank you for sharing your $rating-star feedback!',
      type: NotificationType.success,
    );
    return entry;
  }

  Future<void> signInWithIdentifierAndPassword(
    String identifier,
    String password,
  ) async {
    final trimmed = identifier.trim();
    final isEmail = trimmed.contains('@');
    final derivedName = isEmail
        ? trimmed.split('@').first
        : 'ReLoop User';
    _userProfile = _userProfile.copyWith(
      uid: 'user_${trimmed.hashCode.abs()}',
      fullName: derivedName,
      email: isEmail ? trimmed : _userProfile.email,
      phone: isEmail ? _userProfile.phone : trimmed,
    );
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> signUpWithIdentifierAndPassword(
    String name,
    String identifier,
    String password,
  ) async {
    final trimmed = identifier.trim();
    final isEmail = trimmed.contains('@');
    _userProfile = _userProfile.copyWith(
      uid: 'user_${trimmed.hashCode.abs()}',
      fullName: name.trim().isNotEmpty ? name.trim() : 'ReLoop User',
      email: isEmail ? trimmed : '',
      phone: isEmail ? '' : trimmed,
      memberSince: DateTime.now(),
    );
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    _isLoggedIn = false;
    _userProfile = UserProfile(
      uid: 'guest',
      fullName: 'Guest User',
      memberSince: DateTime(2026, 1, 1),
    );
    notifyListeners();
  }
}
