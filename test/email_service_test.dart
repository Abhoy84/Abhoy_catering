import 'package:abhoy_catering/services/email_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('skips sending and reports failure when EmailJS is not configured',
      () async {
    // Tests run without --dart-define-from-file, so the config is empty.
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('OK', 200);
    });

    final sent = await EmailService.sendBookingEmails(
      customerName: 'A',
      customerEmail: 'a@example.com',
      mobile: '9999999999',
      eventType: 'Marriage',
      serviceType: 'All Contract',
      eventDate: '25 December, 2026',
      mealType: 'Dinner',
      venueAddress: 'Somewhere',
      pincode: '700001',
      guestCount: '100',
      client: client,
    );

    expect(sent, isFalse);
    expect(calls, 0);
  });
}
