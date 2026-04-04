import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../controllers/booking_controller.dart';
import 'confirmation_screen.dart';

class ReviewScreen extends StatelessWidget {
  final String eventType;
  final String serviceType;
  final Map<String, int> selectedMenuItems;
  final int guestCount;
  final DateTime eventDate;
  final String mealCategory;
  final String venueAddress;
  final String pincode;

  final String customerName;
  final String customerPhone;
  final String customerEmail;

  const ReviewScreen({
    super.key,
    required this.eventType,
    required this.serviceType,
    required this.selectedMenuItems,
    required this.guestCount,
    required this.eventDate,
    required this.mealCategory,
    required this.venueAddress,
    required this.pincode,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
  });

  Future<void> _submitBooking() async {
    final bookingController = Get.find<BookingController>();

    // Submit booking directly without requiring sign-in

    // Submit booking
    final success = await bookingController.submitBooking(
      eventType: eventType,
      serviceType: serviceType,
      selectedMenuItems: selectedMenuItems,
      guestCount: guestCount,
      eventDate: eventDate,
      mealCategory: mealCategory,
      venueAddress: venueAddress,
      pincode: pincode,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
    );

    if (success) {
      // Navigate to confirmation screen
      Get.to(
        () => ConfirmationScreen(
          bookingId: bookingController.currentBooking.value!.id
              .substring(0, 8)
              .toUpperCase(),
          eventType: eventType,
          selectedMenuItems: selectedMenuItems,
          guestCount: guestCount,
          eventDate: eventDate,
          mealCategory: mealCategory,
          venueAddress: venueAddress,
          pincode: pincode,
          customerName: customerName,
          customerPhone: customerPhone,
          customerEmail: customerEmail,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bookingController = Get.find<BookingController>();

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: Colors.white,
        title: Text(
          l10n?.reviewAndConfirm ?? 'Review & Confirm',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Details Card
            _buildSectionCard(
              title: l10n?.eventDetails ?? 'Event Details',
              icon: Icons.event,
              children: [
                _buildDetailRow(l10n?.eventType ?? 'Event Type', eventType),
                _buildDetailRow(
                  l10n?.serviceType ?? 'Service Type',
                  serviceType,
                ),
                _buildDetailRow(
                  l10n?.guestCount ?? 'Guest Count',
                  guestCount.toString(),
                ),
                _buildDetailRow(
                  l10n?.eventDate ?? 'Event Date',
                  '${eventDate.day}/${eventDate.month}/${eventDate.year}',
                ),
                _buildDetailRow(
                  l10n?. mealTypeLabel ?? 'Meal Category',
                  mealCategory,
                ),
                _buildDetailRow(l10n?.venue ?? 'Venue', venueAddress),
                _buildDetailRow('Pincode', pincode),
              ],
            ),

            const SizedBox(height: 16),

            // Customer Details Card
            _buildSectionCard(
              title: 'Customer Details',
              icon: Icons.person,
              children: [
                _buildDetailRow('Name', customerName),
                _buildDetailRow('Phone', customerPhone),
                _buildDetailRow('Email', customerEmail),
              ],
            ),

            const SizedBox(height: 16),

            // Menu Items Card
            _buildSectionCard(
              title: l10n?.selectedMenuItems ?? 'Selected Menu Items',
              icon: Icons.restaurant,
              children: selectedMenuItems.entries
                  .map(
                    (entry) =>
                        _buildDetailRow(entry.key, 'Qty: ${entry.value}'),
                  )
                  .toList(),
            ),

            const SizedBox(height: 24),

            // Confirm Button
            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: bookingController.isSubmitting.value
                      ? null
                      : _submitBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: bookingController.isSubmitting.value
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          l10n?.confirmAndSend ?? 'Confirm & Send',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primaryOrange),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textBlack,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
