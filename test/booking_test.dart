import 'package:abhoy_catering/models/booking.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Booking sampleBooking() => Booking(
      id: 'abc-123',
      eventType: 'marriage',
      serviceType: 'allContract',
      selectedMenuItems: const {'item1': 2, 'item2': 1},
      guestCount: 150,
      eventDate: DateTime(2026, 12, 25, 12),
      mealCategory: 'dinner',
      venueAddress: '12 Park Street',
      pincode: '700016',
      createdAt: DateTime(2026, 11, 1, 9, 30),
      customerName: 'Test Customer',
      customerPhone: '9999999999',
      customerEmail: 'test@example.com',
    );

void main() {
  group('Booking', () {
    test('toMap/fromMap round-trips all fields', () {
      final original = sampleBooking();
      final restored = Booking.fromMap(original.toMap(), original.id);

      expect(restored.id, original.id);
      expect(restored.eventType, original.eventType);
      expect(restored.serviceType, original.serviceType);
      expect(restored.selectedMenuItems, original.selectedMenuItems);
      expect(restored.guestCount, original.guestCount);
      expect(restored.eventDate, original.eventDate);
      expect(restored.mealCategory, original.mealCategory);
      expect(restored.venueAddress, original.venueAddress);
      expect(restored.pincode, original.pincode);
      expect(restored.createdAt, original.createdAt);
      expect(restored.status, 'pending');
      expect(restored.customerName, original.customerName);
      expect(restored.customerPhone, original.customerPhone);
      expect(restored.customerEmail, original.customerEmail);
    });

    test('toMap stores dates as Timestamps', () {
      final map = sampleBooking().toMap();
      expect(map['eventDate'], isA<Timestamp>());
      expect(map['createdAt'], isA<Timestamp>());
    });

    test('fromMap tolerates missing and loosely typed fields', () {
      final booking = Booking.fromMap({
        'guestCount': 120.0,
        'selectedMenuItems': {'a': 3.0, 'b': 'bad'},
      }, 'doc-1');

      expect(booking.id, 'doc-1');
      expect(booking.guestCount, 120);
      expect(booking.selectedMenuItems, {'a': 3, 'b': 0});
      expect(booking.eventDate, DateTime(1970));
      expect(booking.createdAt, DateTime(1970));
      expect(booking.status, 'pending');
      expect(booking.customerEmail, isNull);
    });

    test('copyWith overrides only the given fields', () {
      final updated = sampleBooking().copyWith(status: 'confirmed');
      expect(updated.status, 'confirmed');
      expect(updated.id, 'abc-123');
      expect(updated.guestCount, 150);
    });
  });
}
