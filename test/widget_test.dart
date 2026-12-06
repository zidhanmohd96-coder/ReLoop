import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:reloop/main.dart';
import 'package:reloop/models/address.dart';
import 'package:reloop/models/booking.dart';
import 'package:reloop/models/notification.dart';
import 'package:reloop/providers/app_state.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppState baseline unit tests', () {
    test('initializes cleanly without hardcoded user addresses', () {
      final state = AppState();
      addTearDown(state.dispose);

      expect(state.isLoggedIn, isFalse);
      expect(state.addresses, isEmpty);
      expect(state.bookings, isEmpty);
      expect(state.themeMode, ThemeMode.light);
    });

    test('address CRUD maintains single default address', () {
      final state = AppState();
      addTearDown(state.dispose);

      final first = Address(
        id: 'addr_1',
        fullName: 'First User',
        mobileNumber: '9876543210',
        houseName: 'Green Villa',
        area: 'Kakkanad',
        landmark: 'InfoPark',
        city: 'Kochi',
        pincode: '682030',
        latitude: 10.0159,
        longitude: 76.3419,
        isDefault: true,
        label: 'Home',
      );
      final second = Address(
        id: 'addr_2',
        fullName: 'Test User',
        mobileNumber: '9876543210',
        houseName: 'Eco House',
        area: 'Palarivattom',
        landmark: 'Metro',
        city: 'Kochi',
        pincode: '682025',
        latitude: 9.9986,
        longitude: 76.3052,
        isDefault: true,
        label: 'Office',
      );

      state.addAddress(first);
      state.addAddress(second);
      expect(state.addresses, hasLength(2));
      expect(state.addresses.first.isDefault, isFalse);
      expect(state.addresses.last.isDefault, isTrue);

      state.updateAddress(second.copyWith(area: 'Edappally', isDefault: true));
      expect(state.addresses.last.area, 'Edappally');

      state.deleteAddress('addr_2');
      expect(state.addresses, hasLength(1));
      expect(state.addresses.first.isDefault, isTrue);
    });

    test('addBooking and cancelBooking update state and emit notifications', () async {
      final state = AppState();
      addTearDown(state.dispose);

      final emitted = <AppNotification>[];
      final sub = state.notificationStream.listen(emitted.add);
      addTearDown(sub.cancel);

      final address = Address(
        id: 'addr_1',
        fullName: 'Test User',
        mobileNumber: '9876543210',
        houseName: 'Green Villa',
        area: 'Kakkanad',
        landmark: 'InfoPark',
        city: 'Kochi',
        pincode: '682030',
        latitude: 10.0159,
        longitude: 76.3419,
        isDefault: true,
      );

      final booking = Booking(
        id: 'bk_test_1',
        userId: state.currentUserId,
        scrapType: 'Newspaper',
        quantityEstimate: 'Medium (5-20kg)',
        pickupDate: DateTime(2026, 12, 1),
        pickupTimeSlot: '12:00 PM - 03:00 PM',
        address: address,
        contactName: 'Test User',
        contactNumber: '9876543210',
      );

      final created = state.addBooking(booking);
      expect(state.bookings, hasLength(1));
      expect(created.status, BookingStatus.pending);
      expect(created.bookingCode, 'RL-1001');
      expect(created.pickupPin.length, 4);

      state.cancelBooking('bk_test_1', reason: 'Schedule conflict');
      expect(state.bookings.first.status, BookingStatus.cancelled);
      expect(state.bookings.first.cancellationReason, 'Schedule conflict');

      await Future<void>.delayed(Duration.zero);
      expect(
        emitted.map((n) => n.title),
        containsAll(['Pickup Scheduled!', 'Pickup Cancelled']),
      );
    });

    test('toggleTheme switches between light and dark mode', () {
      final state = AppState();
      addTearDown(state.dispose);

      expect(state.isDarkMode, isFalse);
      state.toggleTheme();
      expect(state.isDarkMode, isTrue);
      state.toggleTheme();
      expect(state.isDarkMode, isFalse);
    });
  });

  testWidgets('App boots to SplashScreen and transitions to OnboardingScreen', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    addTearDown(appState.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: const MyApp(),
      ),
    );
    await tester.pump();

    expect(find.text('ReLoop'), findsOneWidget);
    expect(find.text('RECYCLING REDEFINED'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Join the Loop'), findsOneWidget);
  });
}
