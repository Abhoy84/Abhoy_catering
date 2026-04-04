import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../controllers/locale_controller.dart';
import '../controllers/new_booking_controller.dart';
import '../utils/app_colors.dart';

class NewBookingScreen extends StatelessWidget {
  const NewBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.put(NewBookingController());

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final isDesktop = constraints.maxWidth > 900;
          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context, l10n, isMobile),
                _buildProgressBar(context, l10n, isMobile),
                _buildFormContent(context, l10n, controller, isMobile, isDesktop),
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
                    color: AppColors.primaryOrange.withOpacity(0.3),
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
            l10n?.newBookingLabel ?? 'NEW BOOKING',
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
                  l10n?.newBookingTitle ?? 'Book Your Catering',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 1.0,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryOrange, Color(0xFFFFB74D)],
                    ),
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

  Widget _buildFormContent(
    BuildContext context,
    AppLocalizations? l10n,
    NewBookingController controller,
    bool isMobile,
    bool isDesktop,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 24 : 48,
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          children: [
            // Title section
            Text(
              l10n?.newBookingHeading ?? 'Fill in Your Details',
              style: TextStyle(
                fontSize: isMobile ? 24 : 36,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n?.newBookingSubheading ??
                  'Please provide your information to book our catering service.',
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                color: AppColors.textGrey,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isMobile ? 32 : 48),

            // Form card
            Container(
              constraints: const BoxConstraints(maxWidth: 700),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 20 : 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section header - Personal Info
                    _buildSectionHeader(
                      Icons.person_outline,
                      l10n?.personalInfoSection ?? 'Personal Information',
                      isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 24),

                    // Full Name
                    _buildLabel(
                      l10n?.fullNameLabel ?? 'Full Name',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.fullNameController,
                      hintText: l10n?.fullNameHint ?? 'Enter your full name',
                      prefixIcon: Icons.person,
                      validator: controller.validateFullName,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Email
                    _buildLabel(
                      l10n?.emailLabel ?? 'Email Address',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.emailController,
                      hintText: l10n?.emailHint ?? 'Enter your email address',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: controller.validateEmail,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Mobile Number
                    _buildLabel(
                      l10n?.mobileLabel ?? 'Mobile Number',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.mobileController,
                      hintText: l10n?.mobileHint ?? 'Enter your mobile number',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: controller.validateMobile,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Venue Address
                    _buildLabel(
                      'Venue Address',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.addressController,
                      hintText: 'Enter venue address',
                      prefixIcon: Icons.location_on_outlined,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter venue address' : null,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Pincode
                    _buildLabel(
                      'Pincode',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.pincodeController,
                      hintText: 'Enter Pincode (e.g. 721463)',
                      prefixIcon: Icons.pin_drop_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter pincode' : null,
                      isMobile: isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Guest Count
                    _buildLabel(
                      'Guest Count / Loksonkhya',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.guestCountController,
                      hintText: 'Estimated number of guests',
                      prefixIcon: Icons.people_outline,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter guest count' : null,
                      isMobile: isMobile,
                    ),

                    SizedBox(height: isMobile ? 28 : 36),
                    // Divider
                    Container(
                      height: 1,
                      color: Colors.grey.shade200,
                    ),
                    SizedBox(height: isMobile ? 28 : 36),

                    // Section header - Event Details
                    _buildSectionHeader(
                      Icons.event_outlined,
                      l10n?.eventDetailsSection ?? 'Event Details',
                      isMobile,
                    ),
                    SizedBox(height: isMobile ? 16 : 24),

                    // Event Type Dropdown
                    _buildLabel(
                      l10n?.eventTypeLabel ?? 'Event Type',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildEventTypeDropdown(context, l10n, controller, isMobile),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Service Type Dropdown
                    _buildLabel(
                      l10n?.serviceTypeLabel ?? 'Service Type',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildServiceTypeDropdown(context, l10n, controller, isMobile),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Meal Type Dropdown
                    _buildLabel(
                      l10n?.mealTypeLabel ?? 'Meal Category',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildMealTypeDropdown(context, l10n, controller, isMobile),
                    SizedBox(height: isMobile ? 16 : 20),

                    // Event Date Picker
                    _buildLabel(
                      l10n?.eventDateLabel ?? 'Event Date',
                      isMobile,
                    ),
                    const SizedBox(height: 8),
                    _buildDatePicker(context, l10n, controller, isMobile),
                  ],
                ),
              ),
            ),

            SizedBox(height: isMobile ? 28 : 40),

            Obx(
              () {
                final canSubmit = controller.isFormValid && !controller.isSubmitting.value;
                return SizedBox(
                  width: isMobile ? double.infinity : 360,
                  child: ElevatedButton(
                    onPressed: canSubmit
                        ? () => controller.submitBooking()
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primaryOrange.withOpacity(0.4),
                      disabledForegroundColor: Colors.white.withOpacity(0.6),
                      padding: EdgeInsets.symmetric(
                        vertical: isMobile ? 16 : 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: canSubmit ? 4 : 0,
                      shadowColor: AppColors.primaryOrange.withOpacity(0.4),
                    ),
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: isMobile ? 20 : 22,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n?.submitBooking ?? 'Submit Booking',
                                style: TextStyle(
                                  fontSize: isMobile ? 16 : 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              l10n?.allFieldsRequired ?? 'All fields are required to submit your booking',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title, bool isMobile) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryOrange,
            size: isMobile ? 20 : 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: isMobile ? 16 : 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textBlack,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text, bool isMobile) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: isMobile ? 13 : 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlack,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '*',
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    required bool isMobile,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: TextStyle(
        fontSize: isMobile ? 14 : 15,
        color: AppColors.textBlack,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColors.textGrey.withOpacity(0.5),
          fontSize: isMobile ? 13 : 14,
        ),
        prefixIcon: Icon(
          prefixIcon,
          color: AppColors.primaryOrange.withOpacity(0.7),
          size: isMobile ? 20 : 22,
        ),
        filled: true,
        fillColor: AppColors.lightBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.primaryOrange,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isMobile ? 14 : 16,
        ),
      ),
    );
  }

  Widget _buildEventTypeDropdown(
    BuildContext context,
    AppLocalizations? l10n,
    NewBookingController controller,
    bool isMobile,
  ) {
    final eventTypes = <String, String>{
      'marriage': l10n?.marriage ?? 'Marriage',
      'reception': l10n?.reception ?? 'Reception (Boubhat)',
      'birthday': l10n?.birthday ?? 'Birthday',
      'ringCeremony': l10n?.ringCeremony ?? 'Ring Ceremony',
      'annaprashan': l10n?.annaprashan ?? 'Rice Ceremony (Annaprashan)',
      'saadh': l10n?.saadh ?? 'Baby Shower (Saadh)',
      'adyashraddha': l10n?.adyashraddha ?? 'Shraddha (Adyashraddha)',
      'batsorik': l10n?.batsorik ?? 'Annual Memorial (Batsorik)',
      'corporateEvents': l10n?.corporateEvents ?? 'Corporate Events',
      'otherEvent': l10n?.otherEvent ?? 'Other Event',
    };

    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: AppColors.lightBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: controller.selectedEventType.value.isNotEmpty
                ? AppColors.primaryOrange.withOpacity(0.5)
                : Colors.grey.shade300,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<String>(
            value: controller.selectedEventType.value.isEmpty
                ? null
                : controller.selectedEventType.value,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.celebration_outlined,
                color: AppColors.primaryOrange.withOpacity(0.7),
                size: isMobile ? 20 : 22,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: isMobile ? 2 : 4,
              ),
            ),
            hint: Text(
              l10n?.selectEventTypeHint ?? 'Select an event type',
              style: TextStyle(
                color: AppColors.textGrey.withOpacity(0.5),
                fontSize: isMobile ? 13 : 14,
              ),
            ),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primaryOrange.withOpacity(0.7),
            ),
            isExpanded: true,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              color: AppColors.textBlack,
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            onChanged: (String? value) {
              if (value != null) {
                controller.selectEventType(value);
              }
            },
            items: eventTypes.entries
                .map(
                  (e) => DropdownMenuItem<String>(
                    value: e.key,
                    child: Text(e.value),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceTypeDropdown(
    BuildContext context,
    AppLocalizations? l10n,
    NewBookingController controller,
    bool isMobile,
  ) {
    final serviceTypes = <String, String>{
      'allContract': l10n?.allContract ?? 'All Contract',
      'cookAndServe': l10n?.cookAndServe ?? 'Cook & Serve',
      'onlyCook': l10n?.onlyCook ?? 'Only Cook',
      'onlyServe': l10n?.onlyServe ?? 'Only Serve',
      'onlyStarter': l10n?.onlyStarter ?? 'Only Starter',
      'mocktail': l10n?.mocktail ?? 'Mocktail Service',
    };

    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: AppColors.lightBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: controller.selectedServiceType.value.isNotEmpty
                ? AppColors.primaryOrange.withOpacity(0.5)
                : Colors.grey.shade300,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<String>(
            value: controller.selectedServiceType.value.isEmpty
                ? null
                : controller.selectedServiceType.value,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.room_service_outlined,
                color: AppColors.primaryOrange.withOpacity(0.7),
                size: isMobile ? 20 : 22,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: isMobile ? 2 : 4,
              ),
            ),
            hint: Text(
              l10n?.selectServiceTypeHint ?? 'Select a service type',
              style: TextStyle(
                color: AppColors.textGrey.withOpacity(0.5),
                fontSize: isMobile ? 13 : 14,
              ),
            ),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primaryOrange.withOpacity(0.7),
            ),
            isExpanded: true,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              color: AppColors.textBlack,
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            onChanged: (String? value) {
              if (value != null) {
                controller.selectServiceType(value);
              }
            },
            items: serviceTypes.entries
                .map(
                  (e) => DropdownMenuItem<String>(
                    value: e.key,
                    child: Text(e.value),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMealTypeDropdown(
    BuildContext context,
    AppLocalizations? l10n,
    NewBookingController controller,
    bool isMobile,
  ) {
    final mealTypes = <String, String>{
      'breakfast': l10n?.breakfast ?? 'Breakfast',
      'lunch': l10n?.lunch ?? 'Lunch',
      'dinner': l10n?.dinner ?? 'Dinner',
    };

    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: AppColors.lightBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: controller.selectedMealType.value.isNotEmpty
                ? AppColors.primaryOrange.withOpacity(0.5)
                : Colors.grey.shade300,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<String>(
            value: controller.selectedMealType.value.isEmpty
                ? null
                : controller.selectedMealType.value,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.restaurant_outlined,
                color: AppColors.primaryOrange.withOpacity(0.7),
                size: isMobile ? 20 : 22,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: isMobile ? 2 : 4,
              ),
            ),
            hint: Text(
              l10n?.selectMealTypeHint ?? 'Select a meal category',
              style: TextStyle(
                color: AppColors.textGrey.withOpacity(0.5),
                fontSize: isMobile ? 13 : 14,
              ),
            ),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primaryOrange.withOpacity(0.7),
            ),
            isExpanded: true,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              color: AppColors.textBlack,
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            onChanged: (String? value) {
              if (value != null) {
                controller.selectMealType(value);
              }
            },
            items: mealTypes.entries
                .map(
                  (e) => DropdownMenuItem<String>(
                    value: e.key,
                    child: Text(e.value),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(
    BuildContext context,
    AppLocalizations? l10n,
    NewBookingController controller,
    bool isMobile,
  ) {
    return Obx(
      () => InkWell(
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: controller.selectedDate.value ?? DateTime.now().add(const Duration(days: 7)),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.primaryOrange,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: AppColors.textBlack,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            controller.selectDate(picked);
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isMobile ? 14 : 16,
          ),
          decoration: BoxDecoration(
            color: AppColors.lightBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: controller.selectedDate.value != null
                  ? AppColors.primaryOrange.withOpacity(0.5)
                  : Colors.grey.shade300,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: AppColors.primaryOrange.withOpacity(0.7),
                size: isMobile ? 20 : 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  controller.selectedDate.value != null
                      ? DateFormat('dd MMMM, yyyy').format(controller.selectedDate.value!)
                      : (l10n?.selectDateHint ?? 'Select event date'),
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 15,
                    color: controller.selectedDate.value != null
                        ? AppColors.textBlack
                        : AppColors.textGrey.withOpacity(0.5),
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primaryOrange.withOpacity(0.7),
              ),
            ],
          ),
        ),
      ),
    );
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
              color: AppColors.textGrey.withOpacity(0.8),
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
