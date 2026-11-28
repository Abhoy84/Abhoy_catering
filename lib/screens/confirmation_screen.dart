import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import '../controllers/locale_controller.dart';
import '../controllers/menu_controller.dart' as menu_ctrl;
import '../utils/app_colors.dart';
import '../services/whatsapp_service.dart';
import '../services/pdf_service.dart';
import 'package:intl/intl.dart';

class ConfirmationScreen extends StatefulWidget {
  final String bookingId;
  final String eventType;
  final Map<String, int> selectedMenuItems;
  final int guestCount;
  final DateTime eventDate;
  final String mealCategory;
  final String venueAddress;
  final String pincode;
  final String customerName;
  final String customerPhone;
  final String customerEmail;

  const ConfirmationScreen({
    super.key,
    required this.bookingId,
    required this.eventType,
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

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  final localeController = Get.find<LocaleController>();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context, l10n, isMobile),
                _buildMainContent(context, l10n, isMobile),
                _buildFooter(context, l10n, isMobile),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 80,
        vertical: isMobile ? 10 : 20,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 6 : 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  color: Colors.white,
                  size: isMobile ? 18 : 24,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n?.appTitle ?? 'Abhay Catering',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isMobile ? 16 : 20,
                  color: AppColors.textBlack,
                ),
              ),
            ],
          ),
          if (!isMobile)
            Row(
              children: [
                _buildNavLink(l10n?.home ?? 'Home'),
                const SizedBox(width: 24),
                _buildNavLink(l10n?.menu ?? 'Menu'),
                const SizedBox(width: 24),
                _buildNavLink(l10n?.services ?? 'Services'),
                const SizedBox(width: 24),
                _buildNavLink(l10n?.about ?? 'About Us'),
                const SizedBox(width: 24),
              ],
            ),
          Obx(() {
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 8 : 12,
                vertical: isMobile ? 4 : 6,
              ),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.primaryOrange.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Locale>(
                  value: localeController.locale,
                  icon: Icon(
                    Icons.language,
                    size: isMobile ? 14 : 16,
                    color: AppColors.primaryOrange,
                  ),
                  style: TextStyle(
                    color: AppColors.primaryOrange,
                    fontSize: isMobile ? 12 : 14,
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
                          SizedBox(width: isMobile ? 2 : 4),
                          Text(
                            isMobile
                                ? locale.languageCode.toUpperCase()
                                : LocaleController.getName(locale.languageCode),
                          ),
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
    );
  }

  Widget _buildNavLink(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        color: AppColors.textBlack,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 32 : 80,
      ),
      child: Column(
        children: [
          // Success Icon
          AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: isMobile ? 80 : 100,
                  height: isMobile ? 80 : 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: const Color(0xFF4ADE80),
                    size: isMobile ? 48 : 60,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          // Success Title
          FadeTransition(
            opacity: _fadeAnimation,
            child: Text(
              l10n?.bookingRequestSent ?? 'Booking Request Sent Successfully!',
              style: TextStyle(
                fontSize: isMobile ? 22 : 36,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          // Booking ID
          Text(
            '${l10n?.bookingId ?? 'Booking ID'}: #DC-${widget.bookingId}',
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: AppColors.textGrey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 20),
          // Description
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 600),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 0),
              child: Text(
                l10n?.bookingConfirmationDesc ??
                    'Thank you for choosing us! We have received your request and our local Digha office will contact you within 24 hours to finalize your special menu.',
                style: TextStyle(
                  fontSize: isMobile ? 13 : 16,
                  color: AppColors.textGrey,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(height: isMobile ? 32 : 60),
          // What happens next
          _buildNextStepsCard(context, l10n, isMobile),
          SizedBox(height: isMobile ? 32 : 60),
          // Action Buttons
          isMobile
              ? Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home, size: 20),
                        label: Text(l10n?.backToHome ?? 'Back to Home'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                             onPressed: () {
                               final menuController = Get.find<menu_ctrl.MenuController>();
                               Map<String, String> nameTranslations = {};
                               for (var item in menuController.menuItems) {
                                 nameTranslations[item.nameEn] = item.nameBn;
                               }
                               PdfService.generateAndDownloadReceipt(
                                 bookingId: widget.bookingId,
                                 customerName: widget.customerName,
                                 customerEmail: widget.customerEmail,
                                 customerPhone: widget.customerPhone,
                                 eventType: widget.eventType,
                                 eventDate: widget.eventDate,
                                 mealCategory: widget.mealCategory,
                                 venueAddress: widget.venueAddress,
                                 pincode: widget.pincode,
                                 guestCount: widget.guestCount,
                                 selectedMenuItems: widget.selectedMenuItems,
                                 itemTranslations: nameTranslations,
                               );
                             },
                            icon: const Icon(Icons.download, size: 18),
                            label: Text(
                              l10n?.pdfReceipt ?? 'PDF',
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textBlack,
                              side: BorderSide(color: Colors.grey.shade300, width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final dateFormatted = DateFormat('dd MMMM, yyyy').format(widget.eventDate);
                              WhatsAppService.launchBookingInquiry(
                                bookingId: widget.bookingId,
                                eventType: widget.eventType,
                                date: dateFormatted,
                              );
                            },
                            icon: const Icon(Icons.chat, size: 18),
                            label: Text(
                              l10n?.whatsappUs ?? 'WhatsApp',
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                       onPressed: () {
                         final menuController = Get.find<menu_ctrl.MenuController>();
                         Map<String, String> nameTranslations = {};
                         for (var item in menuController.menuItems) {
                           nameTranslations[item.nameEn] = item.nameBn;
                         }
                         PdfService.generateAndDownloadReceipt(
                           bookingId: widget.bookingId,
                           customerName: widget.customerName,
                           customerEmail: widget.customerEmail,
                           customerPhone: widget.customerPhone,
                           eventType: widget.eventType,
                           eventDate: widget.eventDate,
                           mealCategory: widget.mealCategory,
                           venueAddress: widget.venueAddress,
                           pincode: widget.pincode,
                           guestCount: widget.guestCount,
                           selectedMenuItems: widget.selectedMenuItems,
                           itemTranslations: nameTranslations,
                         );
                       },
                      icon: const Icon(Icons.download, size: 20),
                      label: Text(l10n?.pdfReceipt ?? 'PDF Receipt'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textBlack,
                        side: BorderSide(color: Colors.grey.shade300, width: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        final dateFormatted = DateFormat('dd MMMM, yyyy').format(widget.eventDate);
                        WhatsAppService.launchBookingInquiry(
                          bookingId: widget.bookingId,
                          eventType: widget.eventType,
                          date: dateFormatted,
                        );
                      },
                      icon: const Icon(Icons.chat, size: 20),
                      label: Text(l10n?.whatsappUs ?? 'WhatsApp Us'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      icon: const Icon(Icons.home, size: 20),
                      label: Text(l10n?.backToHome ?? 'Back to Home'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
          SizedBox(height: isMobile ? 32 : 80),
          // Add-on Services
          _buildAddOnServices(context, l10n, isMobile),
        ],
      ),
    );
  }

  Widget _buildNextStepsCard(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 600),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(isMobile ? 20 : 40),
      child: Column(
        children: [
          Text(
            l10n?.whatHappensNext ?? 'What happens next?',
            style: TextStyle(
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 24),
          _buildNextStep(
            Icons.check_circle,
            l10n?.requestReceived ?? 'Request Received',
            l10n?.requestReceivedDesc ??
                'Our team is reviewing your requirements',
            true,
            isMobile,
          ),
          const SizedBox(height: 20),
          _buildNextStep(
            Icons.phone,
            l10n?.expertVerificationCall ?? 'Expert Verification Call',
            l10n?.expertVerificationCallDesc ??
                'Within 24 hours to finalize guest count & dishes',
            false,
            isMobile,
          ),
          const SizedBox(height: 20),
          _buildNextStep(
            Icons.credit_card,
            l10n?.bookingConfirmation ?? 'Booking Confirmation',
            l10n?.bookingConfirmationDesc ??
                'Pay the advance to secure your dates',
            false,
            isMobile,
          ),
        ],
      ),
    );
  }

  Widget _buildNextStep(
    IconData icon,
    String title,
    String description,
    bool isCompleted,
    bool isMobile,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: isMobile ? 32 : 40,
          height: isMobile ? 32 : 40,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppColors.primaryOrange
                : AppColors.primaryOrange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isCompleted ? Colors.white : AppColors.primaryOrange,
            size: isMobile ? 16 : 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  color: AppColors.textGrey,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddOnServices(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Column(
      children: [
        isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.makeItExtraSpecial ?? 'Make it Extra Special',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n?.addOnServicesDesc ??
                        'Complete your celebration with our popular add-on services',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n?.makeItExtraSpecial ?? 'Make it Extra Special',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textBlack,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Row(
                      children: [
                        Text(
                          l10n?.viewAll ?? 'View all',
                          style: const TextStyle(
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward,
                          color: AppColors.primaryOrange,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        if (!isMobile) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n?.addOnServicesDesc ??
                  'Complete your celebration with our popular add-on services',
              style: TextStyle(fontSize: 14, color: AppColors.textGrey),
            ),
          ),
        ],
        const SizedBox(height: 24),
        isMobile
            ? Column(
                children: [
                  _buildAddOnCard(
                    'https://images.unsplash.com/photo-1490818387583-1baba5e638af?w=400',
                    l10n?.flowerDecoration ?? 'Flower Decoration',
                    l10n?.flowerDecorationDesc ??
                        'Traditional marigold & rose arrangements for your venue.',
                    l10n?.enquireNow ?? 'Enquire Now',
                    isMobile,
                  ),
                  const SizedBox(height: 16),
                  _buildAddOnCard(
                    'https://images.unsplash.com/photo-1542038784456-1ea8e935640e?w=400',
                    l10n?.photographyServices ?? 'Photography Services',
                    l10n?.photographyServicesDesc ??
                        'Capture every smile with our award-winning photographers.',
                    l10n?.enquireNow ?? 'Enquire Now',
                    isMobile,
                  ),
                  const SizedBox(height: 16),
                  _buildAddOnCard(
                    'https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=400',
                    l10n?.liveMusicBand ?? 'Live Music/Band',
                    l10n?.liveMusicBandDesc ??
                        'Sufi, Folk, or Bollywood music to set the festive mood.',
                    l10n?.enquireNow ?? 'Enquire Now',
                    isMobile,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: _buildAddOnCard(
                      'https://images.unsplash.com/photo-1490818387583-1baba5e638af?w=400',
                      l10n?.flowerDecoration ?? 'Flower Decoration',
                      l10n?.flowerDecorationDesc ??
                          'Traditional marigold & rose arrangements for your venue.',
                      l10n?.enquireNow ?? 'Enquire Now',
                      isMobile,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildAddOnCard(
                      'https://images.unsplash.com/photo-1542038784456-1ea8e935640e?w=400',
                      l10n?.photographyServices ?? 'Photography Services',
                      l10n?.photographyServicesDesc ??
                          'Capture every smile with our award-winning photographers.',
                      l10n?.enquireNow ?? 'Enquire Now',
                      isMobile,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildAddOnCard(
                      'https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=400',
                      l10n?.liveMusicBand ?? 'Live Music/Band',
                      l10n?.liveMusicBandDesc ??
                          'Sufi, Folk, or Bollywood music to set the festive mood.',
                      l10n?.enquireNow ?? 'Enquire Now',
                      isMobile,
                    ),
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildAddOnCard(
    String imageUrl,
    String title,
    String description,
    String buttonText,
    bool isMobile,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              imageUrl,
              height: isMobile ? 150 : 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 15 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: AppColors.textGrey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => WhatsAppService.launchServiceInquiry(title),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryOrange,
                      side: const BorderSide(
                        color: AppColors.primaryOrange,
                        width: 2,
                      ),
                      padding: EdgeInsets.symmetric(vertical: isMobile ? 10 : 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 20 : 40),
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 0),
          child: Text(
            l10n?.copyright ??
                '© 2024 Digha Catering Services. All rights reserved.\nPlot 105, New Digha, West Bengal',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textGrey.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
