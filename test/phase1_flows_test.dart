import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:reloop/core/config/business_config.dart';
import 'package:reloop/features/home/presentation/screens/home_tab.dart';
import 'package:reloop/features/rewards/presentation/tabs/rewards_tab.dart';
import 'package:reloop/models/address.dart';
import 'package:reloop/models/booking.dart';
import 'package:reloop/providers/app_state.dart';
import 'package:reloop/screens/booking_confirmed_screen.dart';
import 'package:reloop/screens/booking_flow_screen.dart';
import 'package:reloop/screens/profile/personal_information_screen.dart';
import 'package:reloop/screens/profile/pickups_history_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Address sampleAddress() {
    return Address(
      id: 'addr_kochi',
      fullName: 'Zidhan',
      mobileNumber: '9876543210',
      houseName: 'Green Villa',
      area: 'Kakkanad',
      landmark: 'Near InfoPark',
      city: 'Kochi',
      pincode: '682030',
      latitude: 10.0159,
      longitude: 76.3419,
      isDefault: true,
      label: 'Home',
    );
  }

  group('Phase 1 AppState domain & business logic', () {
    test('unifies ecoPoints and eco impact across completed bookings', () {
      final state = AppState();
      addTearDown(state.dispose);

      expect(state.ecoPoints, BusinessConfig.welcomeBonusPoints);
      expect(state.totalRecycledKg, 0.0);
      expect(state.totalEarnings, 0.0);

      state.addBooking(
        Booking(
          id: 'bk_done',
          userId: state.currentUserId,
          scrapType: 'Newspaper',
          quantityEstimate: 'Medium (5-20kg)',
          pickupDate: DateTime(2026, 11, 20),
          pickupTimeSlot: '09:00 AM - 12:00 PM',
          address: sampleAddress(),
          contactName: 'Zidhan',
          contactNumber: '9876543210',
          status: BookingStatus.completed,
          actualWeightNewspaper: 10.0,
          actualWeightCardboard: 5.0,
          totalPayoutAmount: 220.0,
        ),
      );

      expect(state.totalRecycledKg, 15.0);
      expect(state.totalEarnings, 220.0);
      expect(state.waterSavedLiters, 15.0 * 26.0);
      expect(state.energySavedKwh, 15.0 * 4.0);
      expect(state.co2ReducedKg, 15.0 * 1.5);
      expect(state.ecoPoints, BusinessConfig.welcomeBonusPoints + 2200);
    });

    test('checks zone serviceability by city and pincode', () {
      final state = AppState();
      addTearDown(state.dispose);

      expect(state.isLocationServiceable('Kakkanad, Kochi (682030)'), isTrue);
      expect(state.isLocationServiceable('Thrissur', pincode: '680001'), isTrue);
      expect(state.isLocationServiceable('Calicut', pincode: '673001'), isFalse);
    });

    test('supports reschedule, rating, profile, prefs, support & feedback', () {
      final state = AppState();
      addTearDown(state.dispose);

      final created = state.addBooking(
        Booking(
          id: 'bk_1',
          userId: state.currentUserId,
          scrapType: 'Books',
          quantityEstimate: 'Small (<5kg)',
          pickupDate: DateTime(2026, 12, 1),
          pickupTimeSlot: '09:00 AM - 12:00 PM',
          address: sampleAddress(),
          contactName: 'Zidhan',
          contactNumber: '9876543210',
        ),
      );

      final newDate = DateTime(2026, 12, 5);
      state.rescheduleBooking(created.id, newDate, '03:00 PM - 06:00 PM');
      expect(state.bookings.first.pickupDate, newDate);
      expect(state.bookings.first.pickupTimeSlot, '03:00 PM - 06:00 PM');

      state.rateBooking(created.id, 5, 'Very punctual!');
      expect(state.bookings.first.rating, 5);
      expect(state.bookings.first.reviewText, 'Very punctual!');

      state.updateUserProfile(
        fullName: 'Zidhan Muhammed',
        email: 'zidhan@reloop.in',
        phone: '9876543210',
        upiId: 'zidhan@okaxis',
      );
      expect(state.userName, 'Zidhan Muhammed');
      expect(state.userProfile.upiId, 'zidhan@okaxis');

      state.updateNotificationPreferences(push: false, promoAlerts: true);
      expect(state.userProfile.pushNotifications, isFalse);
      expect(state.userProfile.promoAlerts, isTrue);

      state.submitSupportTicket('Driver delayed', bookingId: created.id);
      expect(state.supportTickets, hasLength(1));
      expect(state.supportTickets.first.bookingId, created.id);

      state.submitFeedback(
        rating: 4,
        category: 'Service Quality',
        comment: 'Smooth pickup!',
      );
      expect(state.feedbackEntries, hasLength(1));
      expect(state.feedbackEntries.first.rating, 4);
    });
  });

  group('Phase 1 Widget Flows', () {
    testWidgets(
      'BookingFlowScreen submits exact selected date, slot, address, and opens BookingConfirmedScreen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final state = AppState();
        addTearDown(state.dispose);
        state.addAddress(sampleAddress());

        await tester.pumpWidget(
          ChangeNotifierProvider<AppState>.value(
            value: state,
            child: const MaterialApp(home: BookingFlowScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));

        // Step 0: Scrap Type
        await tester.ensureVisible(find.text('Newspaper'));
        await tester.tap(find.text('Newspaper'));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text('Continue'));
        await tester.pump(const Duration(milliseconds: 500));

        // Step 1: Quantity
        await tester.tap(find.text('Medium (5-20kg)'));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text('Continue'));
        await tester.pump(const Duration(milliseconds: 500));

        // Step 2: Calendar + Time slot
        final now = DateTime.now();
        final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
        DateTime? chosenDate;
        for (int d = now.day; d <= daysInMonth; d++) {
          final candidate = DateTime(now.year, now.month, d);
          if (candidate.weekday != DateTime.sunday) {
            chosenDate = candidate;
            break;
          }
        }
        if (chosenDate == null) {
          await tester.tap(find.byIcon(LucideIcons.chevronRight).first);
          await tester.pump(const Duration(milliseconds: 200));
          final nextMonth = DateTime(now.year, now.month + 1, 1);
          chosenDate = nextMonth.weekday == DateTime.sunday
              ? DateTime(now.year, now.month + 1, 2)
              : nextMonth;
        }

        await tester.tap(find.text('${chosenDate.day}').first);
        await tester.pump(const Duration(milliseconds: 200));

        const chosenSlot = '12:00 PM - 03:00 PM';
        await tester.drag(find.byType(ListView), const Offset(0, -250));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text(chosenSlot));
        await tester.pump(const Duration(milliseconds: 200));

        await tester.tap(find.text('Continue'));
        await tester.pump(const Duration(milliseconds: 500));

        // Step 3: Address
        expect(find.text('Home'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pump(const Duration(milliseconds: 500));

        // Step 4: Contact Details
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Zidhan');
        await tester.enterText(fields.at(1), '9876543210');
        await tester.tap(find.text('Book Now'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));

        expect(state.bookings, hasLength(1));
        final booked = state.bookings.first;
        expect(booked.scrapType, 'Newspaper');
        expect(booked.pickupDate.year, chosenDate.year);
        expect(booked.pickupDate.month, chosenDate.month);
        expect(booked.pickupDate.day, chosenDate.day);
        expect(booked.pickupTimeSlot, chosenSlot);
        expect(booked.contactName, 'Zidhan');
        expect(booked.bookingCode, 'RL-1001');

        expect(find.byType(BookingConfirmedScreen), findsOneWidget);
        expect(find.text('Booking Confirmed!'), findsOneWidget);
        expect(find.text('Pickup PIN: ${booked.pickupPin}'), findsOneWidget);
        expect(find.text('Rajesh Kumar'), findsNothing);
      },
    );

    testWidgets('PickupsHistoryScreen shows real zero counts when empty', (
      WidgetTester tester,
    ) async {
      final state = AppState();
      addTearDown(state.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const MaterialApp(home: PickupsHistoryScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('₹0'), findsOneWidget);
      expect(find.text('12'), findsNothing);
      expect(find.text('₹2450'), findsNothing);
      expect(find.text('No pickups yet'), findsOneWidget);
    });

    testWidgets('PersonalInformationScreen saves edited name and UPI ID', (
      WidgetTester tester,
    ) async {
      final state = AppState();
      addTearDown(state.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const MaterialApp(
            home: Scaffold(body: PersonalInformationScreen()),
          ),
        ),
      );
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Zidhan Muhammed');
      await tester.enterText(textFields.at(3), 'zidhan@okaxis');

      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pump();

      expect(state.userProfile.fullName, 'Zidhan Muhammed');
      expect(state.userProfile.upiId, 'zidhan@okaxis');
    });

    testWidgets('HomeTab and RewardsTab display identical EcoPoints balance', (
      WidgetTester tester,
    ) async {
      final state = AppState();
      addTearDown(state.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const MaterialApp(home: Scaffold(body: HomeTab())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('150'), findsOneWidget);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const MaterialApp(home: Scaffold(body: RewardsTab())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('150 EcoPoints'), findsOneWidget);
    });
  });
}
