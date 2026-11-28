import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import '../controllers/booking_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/locale_controller.dart';
import '../models/booking.dart';
import '../utils/app_colors.dart';
import 'package:intl/intl.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final BookingController _bookingController = Get.put(BookingController());
  final _authController = Get.find<AuthController>();
  String? _searchPhone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userEmail = _authController.userEmail;
    
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(l10n?.myBookings ?? 'My Bookings'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textBlack,
        elevation: 0,
        centerTitle: true,
        actions: [
          Obx(() {
            final localeController = Get.find<LocaleController>();
            return Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Locale>(
                  value: localeController.locale,
                  icon: const Icon(Icons.language, size: 20, color: AppColors.primaryOrange),
                  style: const TextStyle(
                    color: AppColors.primaryOrange,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  onChanged: (Locale? newValue) {
                    if (newValue != null) {
                      localeController.setLocale(newValue);
                    }
                  },
                  items: LocaleController.supportedLocales
                      .map<DropdownMenuItem<Locale>>((Locale locale) {
                    return DropdownMenuItem<Locale>(
                      value: locale,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(LocaleController.getFlag(locale.languageCode)),
                          const SizedBox(width: 4),
                          Text(locale.languageCode.toUpperCase()),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 80,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchSection(l10n, isMobile),
                const SizedBox(height: 32),
                if (_searchPhone != null && _searchPhone!.isNotEmpty)
                  _buildBookingsList(l10n, _searchPhone!, isMobile, isByPhone: true)
                else if (userEmail != null)
                  _buildBookingsList(l10n, userEmail, isMobile, isByPhone: false)
                else
                  _buildEmptyState(l10n),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchSection(AppLocalizations? l10n, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.trackMyBooking ?? 'Track My Booking',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.enterPhoneToTrack ?? 'Enter your phone number to track your reservation status.',
            style: const TextStyle(color: AppColors.textGrey),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n?.phoneLabel ?? 'Phone Number',
                    hintText: l10n?.phoneHint ?? 'e.g. 9876543210',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.phone, color: AppColors.primaryOrange),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _searchPhone = _phoneController.text.trim();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(l10n?.search ?? 'Search'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsList(AppLocalizations? l10n, String identifier, bool isMobile, {required bool isByPhone}) {
    return StreamBuilder<List<Booking>>(
      stream: isByPhone 
          ? _bookingController.getBookingsByPhoneNumber(identifier)
          : _bookingController.getUserBookings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final bookings = snapshot.data ?? [];
        
        if (bookings.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.noBookingsFound ?? 'No bookings found for this number.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n?.myBookings ?? 'My Bookings'} (${bookings.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bookings.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _buildBookingCard(l10n, bookings[index], isMobile);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildBookingCard(AppLocalizations? l10n, Booking booking, bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getStatusColor(booking.status).withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ID: ${booking.id.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(booking.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(l10n, booking.status).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _getEventIcon(booking.eventType),
                      color: AppColors.primaryOrange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.eventType,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${booking.serviceType} • ${booking.guestCount} ${l10n?.guests ?? 'Guests'}',
                            style: TextStyle(color: Colors.grey[600], fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: AppColors.textGrey),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MMM dd, yyyy').format(booking.eventDate),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: AppColors.textGrey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.venueAddress,
                        style: const TextStyle(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations? l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Icon(Icons.receipt_long, size: 100, color: Colors.grey[200]),
            const SizedBox(height: 24),
            Text(
              l10n?.seeMyBooking ?? 'See My Booking',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  String _getStatusText(AppLocalizations? l10n, String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return l10n?.statusConfirmed ?? 'Confirmed';
      case 'cancelled':
        return l10n?.statusCancelled ?? 'Cancelled';
      case 'pending':
      default:
        return l10n?.statusPending ?? 'Pending';
    }
  }

  IconData _getEventIcon(String type) {
    final t = type.toLowerCase();
    if (t.contains('marriage')) return Icons.favorite;
    if (t.contains('birthday')) return Icons.cake;
    if (t.contains('ring')) return Icons.diamond;
    return Icons.celebration;
  }
}
