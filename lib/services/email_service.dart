import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class EmailService {
  static final Uri _url =
      Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  /// Sends a confirmation to the customer and a notification to the owner.
  /// Returns true only if both were accepted.
  static Future<bool> sendBookingEmails({
    required String customerName,
    required String customerEmail,
    required String mobile,
    required String eventType,
    required String serviceType,
    required String eventDate,
    required String mealType,
    required String venueAddress,
    required String pincode,
    required String guestCount,
    http.Client? client,
  }) async {
    if (!AppConfig.isEmailConfigured) {
      debugPrint(
        'EmailJS is not configured; skipping booking emails. '
        'Run with --dart-define-from-file=env.json.',
      );
      return false;
    }

    final details = {
      'mobile': mobile,
      'event_type': eventType,
      'service_type': serviceType,
      'event_date': eventDate,
      'meal_type': mealType,
      'venue_address': venueAddress,
      'pincode': pincode,
      'guest_count': guestCount,
    };

    final httpClient = client ?? http.Client();
    try {
      final results = await Future.wait([
        _send(httpClient, AppConfig.emailJsCustomerTemplateId, {
          'to_email': customerEmail,
          'to_name': customerName,
          'from_name': 'Abhoy Catering',
          ...details,
        }),
        _send(httpClient, AppConfig.emailJsOwnerTemplateId, {
          'to_email': AppConfig.ownerEmail,
          'to_name': 'Abhoy Catering Team',
          'from_name': customerName,
          'customer_email': customerEmail,
          ...details,
        }),
      ]);
      debugPrint('Booking emails: customer=${results[0]}, owner=${results[1]}');
      return results.every((ok) => ok);
    } catch (e) {
      debugPrint('Booking email network error: $e');
      return false;
    } finally {
      if (client == null) httpClient.close();
    }
  }

  static Future<bool> _send(
    http.Client client,
    String templateId,
    Map<String, String> params,
  ) async {
    final response = await client.post(
      _url,
      headers: {
        'Content-Type': 'application/json',
        'origin': 'http://localhost',
      },
      body: json.encode({
        'service_id': AppConfig.emailJsServiceId,
        'template_id': templateId,
        'user_id': AppConfig.emailJsPublicKey,
        'template_params': params,
      }),
    );
    return response.statusCode == 200;
  }
}
