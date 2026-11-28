import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import '../controllers/locale_controller.dart';
import '../controllers/logistics_controller.dart';
import '../utils/app_colors.dart';
import 'review_screen.dart';

class LogisticsScreen extends StatelessWidget {
  final String eventType;
  final String serviceType;
  final Map<String, int> selectedMenuItems;

  const LogisticsScreen({
    super.key,
    required this.eventType,
    required this.serviceType,
    required this.selectedMenuItems,
  });

  Future<void> _selectDate(
    BuildContext context,
    LogisticsController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryOrange,
              onPrimary: Colors.white,
              onSurface: AppColors.textBlack,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.updateDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.put(LogisticsController());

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
                _buildFeatures(context, l10n, isMobile),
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
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textBlack),
            onPressed: () => Navigator.pop(context),
            iconSize: isMobile ? 20 : 24,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.all(isMobile ? 6 : 8),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              Icons.restaurant_menu,
              color: Colors.white,
              size: isMobile ? 16 : 24,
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
          const Spacer(),
          if (!isMobile) ...[
            _buildNavLink('Home'),
            const SizedBox(width: 24),
            _buildNavLink('Menu'),
            const SizedBox(width: 24),
            _buildNavLink('Gallery'),
            const SizedBox(width: 24),
            _buildNavLink('About Us'),
            const SizedBox(width: 24),
          ],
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

  Widget _buildProgressBar(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 16 : 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n?.step3Logistics ?? 'Step 3 of 5: Logistics',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              Text(
                '60%',
                style: TextStyle(
                  fontSize: isMobile ? 12 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryOrange,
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
                  color: AppColors.primaryOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 0.6,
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
          const SizedBox(height: 8),
          Text(
            l10n?.nextMenuCustomization ?? 'Next: Menu Customization',
            style: TextStyle(fontSize: isMobile ? 12 : 14, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    AppLocalizations? l10n,
    LogisticsController controller,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 24 : 60,
      ),
      child: Column(
        children: [
          Text(
            l10n?.eventLogistics ?? 'Event Logistics',
            style: TextStyle(
              fontSize: isMobile ? 24 : 36,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.logisticsDesc ??
                'Tell us when and where the feast begins. We handle the rest.',
            style: TextStyle(fontSize: isMobile ? 13 : 16, color: AppColors.textGrey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: isMobile ? 24 : 60),
          // Guest count, date, time - Column on mobile, Row on desktop
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGuestCountField(l10n, controller),
                    const SizedBox(height: 20),
                    _buildDateField(context, l10n, controller),
                    const SizedBox(height: 20),
                    _buildMealCategoryField(l10n, controller),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildGuestCountField(l10n, controller)),
                    const SizedBox(width: 32),
                    Expanded(child: _buildDateField(context, l10n, controller)),
                    const SizedBox(width: 32),
                    Expanded(child: _buildMealCategoryField(l10n, controller)),
                  ],
                ),
          const SizedBox(height: 32),
          // Venue address
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.venueAddress ?? 'Venue Address in Digha',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.venueController,
                maxLines: 2,
                style: TextStyle(fontSize: isMobile ? 14 : 16),
                decoration: InputDecoration(
                  hintText: l10n?.venueHint ??
                      'Enter location (e.g., Near New Digha Sea Beach)',
                  hintStyle: TextStyle(
                    color: AppColors.textGrey.withValues(alpha: 0.6),
                    fontSize: isMobile ? 13 : 14,
                  ),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.location_on, color: AppColors.primaryOrange),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primaryOrange, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Pincode
          _buildTextField(
            controller: controller.pincodeController,
            label: 'Pincode',
            hint: 'e.g. 721463',
            icon: Icons.pin_drop,
            keyboardType: TextInputType.number,
            isMobile: isMobile,
          ),
          const SizedBox(height: 32),
          // Contact Details
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contact Information',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 20),
              isMobile
                  ? Column(
                      children: [
                        _buildTextField(
                          controller: controller.nameController,
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          icon: Icons.person,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: controller.phoneController,
                          label: 'Phone Number',
                          hint: 'e.g. +91 9876543210',
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: controller.emailController,
                          label: 'Email Address',
                          hint: 'e.g. name@example.com',
                          icon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          isMobile: isMobile,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: controller.nameController,
                            label: 'Full Name',
                            hint: 'Enter your full name',
                            icon: Icons.person,
                            isMobile: isMobile,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildTextField(
                            controller: controller.phoneController,
                            label: 'Phone Number',
                            hint: 'e.g. +91 9876543210',
                            icon: Icons.phone,
                            keyboardType: TextInputType.phone,
                            isMobile: isMobile,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildTextField(
                            controller: controller.emailController,
                            label: 'Email Address',
                            hint: 'e.g. name@example.com',
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                            isMobile: isMobile,
                          ),
                        ),
                      ],
                    ),
            ],
          ),
          SizedBox(height: isMobile ? 32 : 60),
          // Navigation buttons
          isMobile
              ? Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReviewScreen(
                                eventType: eventType,
                                serviceType: serviceType,
                                selectedMenuItems: selectedMenuItems,
                                guestCount: controller.guestCount.value,
                                eventDate: controller.selectedDate.value,
                                mealCategory: controller.selectedMealCategory.value,
                                venueAddress: controller.venueController.text,
                                pincode: controller.pincodeController.text,
                                customerName: controller.nameController.text,
                                customerPhone: controller.phoneController.text,
                                customerEmail: controller.emailController.text,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n?.continueToMenu ?? 'Continue to Menu',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textBlack,
                          side: BorderSide(color: Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.arrow_back, size: 18),
                            const SizedBox(width: 8),
                            Text(l10n?.back ?? 'Back',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textBlack,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.arrow_back, size: 20),
                          const SizedBox(width: 8),
                          Text(l10n?.back ?? 'Back',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                              eventType: eventType,
                              serviceType: serviceType,
                              selectedMenuItems: selectedMenuItems,
                              guestCount: controller.guestCount.value,
                              eventDate: controller.selectedDate.value,
                              mealCategory: controller.selectedMealCategory.value,
                              venueAddress: controller.venueController.text,
                              pincode: controller.pincodeController.text,
                              customerName: controller.nameController.text,
                              customerPhone: controller.phoneController.text,
                              customerEmail: controller.emailController.text,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        children: [
                          Text(l10n?.continueToMenu ?? 'Continue to Menu',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildGuestCountField(AppLocalizations? l10n, LogisticsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.expectedGuestCount ?? 'Expected Guest Count',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textBlack),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove, color: AppColors.primaryOrange, size: 20),
                onPressed: () => controller.updateGuestCount(controller.guestCount.value - 1),
              ),
              Expanded(
                child: TextField(
                  controller: controller.guestCountInputController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: AppColors.primaryOrange, size: 20),
                onPressed: () => controller.updateGuestCount(controller.guestCount.value + 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n?.minimumGuests ?? 'Minimum 20 guests for standard catering',
          style: TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, AppLocalizations? l10n, LogisticsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.eventDate ?? 'Event Date',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textBlack),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _selectDate(context, controller),
          child: Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: AppColors.primaryOrange, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    '${controller.selectedDate.value.month}/${controller.selectedDate.value.day}/${controller.selectedDate.value.year}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMealCategoryField(AppLocalizations? l10n, LogisticsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.mealTypeLabel ?? 'Meal Category',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textBlack),
        ),
        const SizedBox(height: 12),
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.selectedMealCategory.value,
                isExpanded: true,
                icon: const Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 18),
                style: const TextStyle(fontSize: 14, color: AppColors.textBlack),
                onChanged: (String? newValue) {
                  if (newValue != null) controller.updateMealCategory(newValue);
                },
                items: {
                  'Breakfast': l10n?.breakfast ?? 'Breakfast',
                  'Lunch': l10n?.lunch ?? 'Lunch',
                  'Dinner': l10n?.dinner ?? 'Dinner',
                }.entries.map<DropdownMenuItem<String>>((entry) {
                  return DropdownMenuItem<String>(value: entry.key, child: Text(entry.value));
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required bool isMobile,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isMobile ? 14 : 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlack,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(fontSize: isMobile ? 14 : 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textGrey.withValues(alpha: 0.5),
              fontSize: isMobile ? 13 : 14,
            ),
            prefixIcon: Icon(icon, color: AppColors.primaryOrange, size: 18),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              borderSide: const BorderSide(color: AppColors.primaryOrange, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatures(BuildContext context, AppLocalizations? l10n, bool isMobile) {
    return Container(
      color: AppColors.offWhite,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 80,
        vertical: isMobile ? 24 : 60,
      ),
      child: isMobile
          ? GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                _buildFeatureCard(Icons.restaurant, l10n?.freshIngredients ?? 'Fresh Local Ingredients'),
                _buildFeatureCard(Icons.set_meal, l10n?.seafoodSpecialists ?? 'Sea Food Specialists'),
                _buildFeatureCard(Icons.verified, l10n?.licensedCaterers ?? 'Licensed Caterers'),
                _buildFeatureCard(Icons.support_agent, l10n?.localSupport ?? '24/7 Local Support'),
              ],
            )
          : Row(
              children: [
                Expanded(child: _buildFeatureCard(Icons.restaurant, l10n?.freshIngredients ?? 'Fresh Local Ingredients')),
                const SizedBox(width: 32),
                Expanded(child: _buildFeatureCard(Icons.set_meal, l10n?.seafoodSpecialists ?? 'Sea Food Specialists')),
                const SizedBox(width: 32),
                Expanded(child: _buildFeatureCard(Icons.verified, l10n?.licensedCaterers ?? 'Licensed Caterers')),
                const SizedBox(width: 32),
                Expanded(child: _buildFeatureCard(Icons.support_agent, l10n?.localSupport ?? '24/7 Local Support')),
              ],
            ),
    );
  }

  Widget _buildFeatureCard(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryOrange, size: 24),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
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
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              Text(
                l10n?.copyright ?? '© 2023 Digha Catering Services. All rights reserved.',
                style: TextStyle(fontSize: 11, color: AppColors.textGrey.withValues(alpha: 0.8)),
              ),
              Text('|', style: TextStyle(color: AppColors.textGrey.withValues(alpha: 0.8), fontSize: 11)),
              Text(
                'Privacy Policy',
                style: TextStyle(fontSize: 11, color: AppColors.textGrey.withValues(alpha: 0.8)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
