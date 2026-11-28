import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import '../controllers/locale_controller.dart';
import '../controllers/booking_event_controller.dart';
import '../utils/app_colors.dart';
import 'service_type_screen.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.put(BookingEventController());

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context, l10n, isMobile),
                _buildProgressBar(context, l10n, isMobile),
                _buildMainContent(context, l10n, controller, isMobile),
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
        vertical: isMobile ? 10 : 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textBlack),
                onPressed: () {
                  Navigator.pop(context);
                },
                tooltip: 'Back',
                iconSize: isMobile ? 20 : 24,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              Container(
                padding: EdgeInsets.all(isMobile ? 6 : 8),
                color: AppColors.primaryOrange,
                child: Icon(
                  Icons.restaurant_menu,
                  color: Colors.white,
                  size: isMobile ? 16 : 20,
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
            Obx(() {
              final localeController = Get.find<LocaleController>();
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
                            Text(
                              LocaleController.getFlag(locale.languageCode),
                            ),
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

  Widget _buildProgressBar(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 16 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.bookingFunnel ?? 'BOOKING FUNNEL',
            style: TextStyle(
              color: AppColors.primaryOrange,
              fontSize: isMobile ? 10 : 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n?.step1EventType ?? 'Step 1: Event Type',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              Text(
                '1 / 5',
                style: TextStyle(fontSize: isMobile ? 12 : 14, color: AppColors.textGrey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 0.2,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    AppLocalizations? l10n,
    BookingEventController controller,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 32 : 60,
      ),
      child: Column(
        children: [
          Text(
            l10n?.planYourOccasion ?? 'Plan Your Special Occasion',
            style: TextStyle(
              fontSize: isMobile ? 24 : 36,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.selectEventType ??
                'Please select the type of event you are hosting in Digha.',
            style: TextStyle(fontSize: isMobile ? 14 : 16, color: AppColors.textGrey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: isMobile ? 32 : 60),
          // Event cards - use GridView for mobile, Row for desktop
          isMobile
              ? GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
                  children: [
                    _buildEventCard(context, l10n, 'marriage', Icons.favorite,
                        l10n?.marriage ?? 'Marriage',
                        l10n?.marriageBengali ?? '(বিবাহ / शादी)', controller, isMobile),
                    _buildEventCard(context, l10n, 'birthday', Icons.cake,
                        l10n?.birthday ?? 'Birthday',
                        l10n?.birthdayBengali ?? '(জন্মদিন / जन्मदिन)', controller, isMobile),
                    _buildEventCard(context, l10n, 'ring_ceremony', Icons.diamond,
                        l10n?.ringCeremony ?? 'Ring Ceremony',
                        l10n?.ringCeremonyBengali ?? '(আংটি অনুষ্ঠান / रिंग)', controller, isMobile),
                    _buildEventCard(context, l10n, 'other', Icons.celebration,
                        l10n?.otherEvent ?? 'Other Event',
                        l10n?.otherEventBengali ?? '(অন্যান্য / अन्य)', controller, isMobile),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildEventCard(context, l10n, 'marriage', Icons.favorite,
                        l10n?.marriage ?? 'Marriage',
                        l10n?.marriageBengali ?? '(বিবাহ / शादी)', controller, isMobile),
                    const SizedBox(width: 24),
                    _buildEventCard(context, l10n, 'birthday', Icons.cake,
                        l10n?.birthday ?? 'Birthday',
                        l10n?.birthdayBengali ?? '(জন্মদিন / जन्मदिन)', controller, isMobile),
                    const SizedBox(width: 24),
                    _buildEventCard(context, l10n, 'ring_ceremony', Icons.diamond,
                        l10n?.ringCeremony ?? 'Ring Ceremony',
                        l10n?.ringCeremonyBengali ?? '(আংটি অনুষ্ঠান / रिंग)', controller, isMobile),
                    const SizedBox(width: 24),
                    _buildEventCard(context, l10n, 'other', Icons.celebration,
                        l10n?.otherEvent ?? 'Other Event',
                        l10n?.otherEventBengali ?? '(অন্যান্য / अन्য)', controller, isMobile),
                  ],
                ),
          SizedBox(height: isMobile ? 32 : 60),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                l10n?.cantFindEvent ?? 'Can\'t find your event? Type it here:',
                style: TextStyle(
                  fontSize: isMobile ? 13 : 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 400),
                child: TextField(
                  controller: controller.customEventController,
                  decoration: InputDecoration(
                    hintText:
                        l10n?.customEventHint ??
                        'e.g. Corporate Meet, Anniversary',
                    hintStyle: TextStyle(
                      color: AppColors.textGrey.withValues(alpha: 0.6),
                      fontSize: isMobile ? 13 : 14,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.primaryOrange,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 32 : 60),
          Obx(
            () => SizedBox(
              width: isMobile ? double.infinity : 300,
              child: ElevatedButton(
                onPressed: controller.isEventSelected
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ServiceTypeScreen(
                              eventType: controller.finalEventType,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primaryOrange.withValues(alpha: 0.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n?.nextStep ?? 'Next Step',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.pleaseSelectEvent ?? 'Please select an event to continue',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textGrey.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(
    BuildContext context,
    AppLocalizations? l10n,
    String eventType,
    IconData icon,
    String title,
    String subtitle,
    BookingEventController controller,
    bool isMobile,
  ) {
    return Obx(() {
      final isSelected = controller.selectedEventType.value == eventType;

      return GestureDetector(
        onTap: () {
          controller.selectEventType(eventType);
        },
        child: Container(
          width: isMobile ? null : 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primaryOrange : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.all(isMobile ? 12 : 24),
                padding: EdgeInsets.all(isMobile ? 16 : 32),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: isMobile ? 32 : 48, color: AppColors.primaryOrange),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 12,
                    color: AppColors.textGrey.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: isMobile ? 8 : 24),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFooter(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 24 : 40),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            l10n?.copyright ??
                '© 2024 Digha Catering Services. All Rights Reserved.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textGrey.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.email_outlined),
                color: AppColors.textGrey,
                iconSize: 20,
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.phone_outlined),
                color: AppColors.textGrey,
                iconSize: 20,
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.location_on_outlined),
                color: AppColors.textGrey,
                iconSize: 20,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
