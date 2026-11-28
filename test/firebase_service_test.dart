import 'package:abhoy_catering/services/firebase_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'booking_test.dart' show sampleBooking;

void main() {
  late FakeFirebaseFirestore firestore;
  late FirebaseService service;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = FirebaseService(firestore: firestore);
  });

  test('createBooking stores the document under the booking id', () async {
    final booking = sampleBooking();
    final id = await service.createBooking(booking);

    expect(id, booking.id);
    final doc = await firestore.collection('bookings').doc(booking.id).get();
    expect(doc.exists, isTrue);
    expect(doc.data()!['customerEmail'], 'test@example.com');
  });

  test('createBooking writes a slot lock for the email/day/meal', () async {
    final booking = sampleBooking();
    await service.createBooking(booking);

    final slotId = FirebaseService.slotId(
      email: 'test@example.com',
      date: booking.eventDate,
      mealCategory: 'dinner',
    );
    final slot = await firestore.collection('booking_slots').doc(slotId).get();
    expect(slot.data()!['bookingId'], booking.id);
  });

  test('a second booking for the same slot is rejected', () async {
    await service.createBooking(sampleBooking());

    final duplicate = sampleBooking().copyWith(
      id: 'other-id',
      eventDate: DateTime(2026, 12, 25, 20), // same day, different time
      customerEmail: 'TEST@example.com', // case-insensitive
    );
    await expectLater(
      service.createBooking(duplicate),
      throwsA(isA<DuplicateBookingException>()),
    );
    final other = await firestore.collection('bookings').doc('other-id').get();
    expect(other.exists, isFalse);
  });

  test('a different meal on the same day is allowed', () async {
    await service.createBooking(sampleBooking());
    await service.createBooking(
      sampleBooking().copyWith(id: 'lunch-id', mealCategory: 'lunch'),
    );
    final lunch = await firestore.collection('bookings').doc('lunch-id').get();
    expect(lunch.exists, isTrue);
  });

  test('bookings without an email skip the slot lock', () async {
    await service.createBooking(sampleBooking().copyWith(customerEmail: ''));
    final slots = await firestore.collection('booking_slots').get();
    expect(slots.docs, isEmpty);
  });

  test('checkExistingBooking finds legacy bookings by day and meal', () async {
    await firestore
        .collection('bookings')
        .doc('legacy')
        .set(sampleBooking().toMap());

    expect(
      await service.checkExistingBooking(
        email: 'test@example.com',
        date: DateTime(2026, 12, 25),
        mealCategory: 'dinner',
      ),
      isTrue,
    );
    expect(
      await service.checkExistingBooking(
        email: 'test@example.com',
        date: DateTime(2026, 12, 26),
        mealCategory: 'dinner',
      ),
      isFalse,
    );
  });

  test('getBookingsByEmail returns newest first', () async {
    await service.createBooking(sampleBooking());
    await service.createBooking(
      sampleBooking().copyWith(
        id: 'newer',
        mealCategory: 'lunch',
        createdAt: DateTime(2026, 11, 20),
      ),
    );
    final bookings = await service.getBookingsByEmail('test@example.com').first;
    expect(bookings.map((b) => b.id), ['newer', 'abc-123']);
  });

  test('slotId pads dates and normalises email', () {
    expect(
      FirebaseService.slotId(
        email: ' A/B@Example.com ',
        date: DateTime(2026, 3, 7),
        mealCategory: 'Lunch',
      ),
      'a_b@example.com_20260307_lunch',
    );
  });
}
