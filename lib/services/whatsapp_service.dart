import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';

class WhatsAppService {
  static const String _phoneNumber = AppConfig.whatsAppNumber;

  /// Launches WhatsApp with a generic message.
  static Future<void> launchGeneralInquiry() async {
    const message = "Hi Abhoy Catering, I'd like to know more about your services.";
    await _launchWhatsApp(message);
  }

  /// Launches WhatsApp with booking details.
  static Future<void> launchBookingInquiry({
    required String bookingId,
    required String eventType,
    required String date,
  }) async {
    final message = "Hi Abhoy Catering, I just made a booking (ID: #DC-$bookingId) for a $eventType on $date. I'd like to discuss the menu details.";
    await _launchWhatsApp(message);
  }

  /// Launches WhatsApp with a service-specific inquiry.
  static Future<void> launchServiceInquiry(String serviceName) async {
    final message = "Hi Abhoy Catering, I'm interested in your '$serviceName' service for my event. Can you provide more details?";
    await _launchWhatsApp(message);
  }

  /// Internal method to handle URL launching.
  static Future<void> _launchWhatsApp(String message) async {
    final encodedMessage = Uri.encodeComponent(message);
    final url = "https://wa.me/$_phoneNumber?text=$encodedMessage";
    final uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Could not launch WhatsApp URL: $url');
        // Fallback for some environments
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('Error launching WhatsApp: $e');
    }
  }
}
