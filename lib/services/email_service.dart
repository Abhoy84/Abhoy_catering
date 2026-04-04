import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  // ===== 🔧 EMAILJS CONFIGURATION =====
  static const String _serviceId = 'service_uerkpu5'; 
  static const String _templateId = 'template_xxuguax'; // ← Customer template
  static const String _ownerTemplateId = 'template_qolkd7x'; // ← Owner template
  static const String _publicKey = 'o7AzYNLKFU9IXHP0M'; 
  static const String _ownerEmail = 'abhaycatering73@gmail.com'; // ← Your email
  // =====================================

  static const String _url = 'https://api.emailjs.com/api/v1.0/email/send';

  /// Sends two emails: one to the customer and one to the owner.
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
  }) async {
    try {
      // 1. SEND CONFIRMATION TO CUSTOMER ✉️
      final customerResponse = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/json', 'origin': 'http://localhost'},
        body: json.encode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': customerEmail, // ← Send to user's email
            'to_name': customerName,
            'from_name': 'Abhoy Catering',
            'mobile': mobile,
            'event_type': eventType,
            'service_type': serviceType,
            'event_date': eventDate,
            'meal_type': mealType,
            'venue_address': venueAddress,
            'pincode': pincode,
            'guest_count': guestCount,
          },
        }),
      );

      // 2. SEND NOTIFICATION TO OWNER (YOU) 🔔
      final ownerResponse = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/json', 'origin': 'http://localhost'},
        body: json.encode({
          'service_id': _serviceId,
          'template_id': _ownerTemplateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': _ownerEmail, // ← Send to your email
            'to_name': 'Abhoy Catering Team',
            'from_name': customerName,
            'customer_email': customerEmail,
            'mobile': mobile,
            'event_type': eventType,
            'service_type': serviceType,
            'event_date': eventDate,
            'meal_type': mealType,
            'venue_address': venueAddress,
            'pincode': pincode,
            'guest_count': guestCount,
          },
        }),
      );

      bool customerOk = customerResponse.statusCode == 200;
      bool ownerOk = ownerResponse.statusCode == 200;

      print('📧 Customer Email Service: ${customerOk ? "✅ Sent" : "❌ Failed"}');
      print('📧 Owner Email Service: ${ownerOk ? "✅ Sent" : "❌ Failed"}');

      return customerOk && ownerOk;
    } catch (e) {
      print('❌ Network Error: $e');
      return false;
    }
  }
}
