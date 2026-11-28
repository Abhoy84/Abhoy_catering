import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:abhoy_catering/l10n/app_localizations.dart';
import '../controllers/locale_controller.dart';
import '../controllers/service_type_controller.dart';
import '../utils/app_colors.dart';
import 'menu_selection_screen.dart';
import 'logistics_screen.dart';

class ServiceTypeScreen extends StatelessWidget {
  final String eventType;

  ServiceTypeScreen({super.key, required this.eventType});

  final List<ServiceTypeOption> serviceTypes = [
    ServiceTypeOption(
      id: 'all_contract',
      icon: Icons.restaurant,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF8C00), Color(0xFFFF6B00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    ServiceTypeOption(
      id: 'cook_and_serve',
      icon: Icons.room_service,
      gradient: const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    ServiceTypeOption(
      id: 'only_cook',
      icon: Icons.soup_kitchen,
      gradient: const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF1565C0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    ServiceTypeOption(
      id: 'only_serve',
      icon: Icons.delivery_dining,
      gradient: const LinearGradient(
        colors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    ServiceTypeOption(
      id: 'only_starter',
      icon: Icons.local_dining,
      gradient: const LinearGradient(
        colors: [Color(0xFFE91E63), Color(0xFFC2185B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    ServiceTypeOption(
      id: 'mocktail',
      icon: Icons.local_bar,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ServiceTypeController());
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
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange,
                  borderRadius: BorderRadius.circular(4),
                ),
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
                  l10n?.step2ServiceType ?? 'Step 2: Service Type',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              Text(
                '2 / 5',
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
                widthFactor: 0.4,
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
    ServiceTypeController controller,
    bool isMobile,
  ) {
    return FadeTransition(
      opacity: controller.fadeAnimation,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 80,
          vertical: isMobile ? 32 : 60,
        ),
        child: Column(
          children: [
            Text(
              l10n?.selectServiceType ?? 'Select Your Service Type',
              style: TextStyle(
                fontSize: isMobile ? 22 : 36,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n?.serviceTypeDesc ??
                  'Choose the type of service that best fits your $eventType celebration',
              style: TextStyle(fontSize: isMobile ? 13 : 16, color: AppColors.textGrey),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isMobile ? 24 : 60),
            // Service cards - GridView on mobile, Rows on desktop
            isMobile
                ? GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.7,
                    children: serviceTypes.asMap().entries.map((entry) {
                      final option = entry.value;
                      return _buildServiceCard(
                        context, l10n, option,
                        _getServiceTitle(l10n, option.id),
                        _getServiceDesc(l10n, option.id),
                        _getServiceSubtitle(l10n, option.id),
                        controller, isMobile,
                      );
                    }).toList(),
                  )
                : Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildServiceCard(context, l10n, serviceTypes[0],
                              l10n?.allContract ?? 'All Contract',
                              l10n?.allContractDesc ?? 'Complete catering solution with cooking, serving, and cleanup',
                              l10n?.allContractBengali ?? '(সম্পূর্ণ চুক্তি / पूर्ण अनुबंध)',
                              controller, isMobile),
                          const SizedBox(width: 24),
                          _buildServiceCard(context, l10n, serviceTypes[1],
                              l10n?.cookAndServe ?? 'Cook & Serve',
                              l10n?.cookAndServeDesc ?? 'Professional cooking and serving staff for your event',
                              l10n?.cookAndServeBengali ?? '(রান্না ও পরিবেশন / खाना बनाना और परोसना)',
                              controller, isMobile),
                          const SizedBox(width: 24),
                          _buildServiceCard(context, l10n, serviceTypes[2],
                              l10n?.onlyCook ?? 'Only Cook',
                              l10n?.onlyCookDesc ?? 'Expert chefs to prepare delicious meals at your venue',
                              l10n?.onlyCookBengali ?? '(শুধুমাত্র রান্না / केवल खाना बनाना)',
                              controller, isMobile),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildServiceCard(context, l10n, serviceTypes[3],
                              l10n?.onlyServe ?? 'Only Serve',
                              l10n?.onlyServeDesc ?? 'Professional serving staff for your prepared food',
                              l10n?.onlyServeBengali ?? '(শুধুমাত্র পরিবেশন / केवल परोसना)',
                              controller, isMobile),
                          const SizedBox(width: 24),
                          _buildServiceCard(context, l10n, serviceTypes[4],
                              l10n?.onlyStarter ?? 'Only Starter',
                              l10n?.onlyStarterDesc ?? 'Delicious appetizers and starters for your guests',
                              l10n?.onlyStarterBengali ?? '(শুধুমাত্র স্টার্টার / केवल स्टार्टर)',
                              controller, isMobile),
                          const SizedBox(width: 24),
                          _buildServiceCard(context, l10n, serviceTypes[5],
                              l10n?.mocktail ?? 'Mocktail Service',
                              l10n?.mocktailDesc ?? 'Refreshing mocktails and beverages for your celebration',
                              l10n?.mocktailBengali ?? '(মকটেল / मॉकटेल)',
                              controller, isMobile),
                        ],
                      ),
                    ],
                  ),
            SizedBox(height: isMobile ? 32 : 60),
            Obx(
              () => SizedBox(
                width: isMobile ? double.infinity : 300,
                child: ElevatedButton(
                  onPressed: controller.isServiceSelected
                      ? () {
                          final selectedServiceType =
                              controller.selectedServiceType.value;
                          if (selectedServiceType == 'only_serve') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LogisticsScreen(
                                  eventType: eventType,
                                  serviceType: selectedServiceType,
                                  selectedMenuItems: const {},
                                ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MenuSelectionScreen(
                                  eventType: eventType,
                                  serviceType: selectedServiceType,
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primaryOrange
                        .withValues(alpha: 0.5),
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
                        l10n?.nextStep ?? 'Next: Menu Selection',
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
              l10n?.pleaseSelectService ??
                  'Please select a service type to continue',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getServiceTitle(AppLocalizations? l10n, String id) {
    switch (id) {
      case 'all_contract': return l10n?.allContract ?? 'All Contract';
      case 'cook_and_serve': return l10n?.cookAndServe ?? 'Cook & Serve';
      case 'only_cook': return l10n?.onlyCook ?? 'Only Cook';
      case 'only_serve': return l10n?.onlyServe ?? 'Only Serve';
      case 'only_starter': return l10n?.onlyStarter ?? 'Only Starter';
      case 'mocktail': return l10n?.mocktail ?? 'Mocktail Service';
      default: return id;
    }
  }

  String _getServiceDesc(AppLocalizations? l10n, String id) {
    switch (id) {
      case 'all_contract': return l10n?.allContractDesc ?? 'Complete catering solution';
      case 'cook_and_serve': return l10n?.cookAndServeDesc ?? 'Professional cooking and serving';
      case 'only_cook': return l10n?.onlyCookDesc ?? 'Expert chefs for your venue';
      case 'only_serve': return l10n?.onlyServeDesc ?? 'Professional serving staff';
      case 'only_starter': return l10n?.onlyStarterDesc ?? 'Appetizers and starters';
      case 'mocktail': return l10n?.mocktailDesc ?? 'Refreshing mocktails';
      default: return '';
    }
  }

  String _getServiceSubtitle(AppLocalizations? l10n, String id) {
    switch (id) {
      case 'all_contract': return l10n?.allContractBengali ?? '(সম্পূর্ণ চুক্তি)';
      case 'cook_and_serve': return l10n?.cookAndServeBengali ?? '(রান্না ও পরিবেশন)';
      case 'only_cook': return l10n?.onlyCookBengali ?? '(শুধুমাত্র রান্না)';
      case 'only_serve': return l10n?.onlyServeBengali ?? '(শুধুমাত্র পরিবেশন)';
      case 'only_starter': return l10n?.onlyStarterBengali ?? '(শুধুমাত্র স্টার্টার)';
      case 'mocktail': return l10n?.mocktailBengali ?? '(মকটেল)';
      default: return '';
    }
  }

  Widget _buildServiceCard(
    BuildContext context,
    AppLocalizations? l10n,
    ServiceTypeOption option,
    String title,
    String description,
    String subtitle,
    ServiceTypeController controller,
    bool isMobile,
  ) {
    return Obx(() {
      final isSelected = controller.selectedServiceType.value == option.id;

      return GestureDetector(
        onTap: () {
          controller.selectServiceType(option.id);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: isMobile ? null : 240,
          padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primaryOrange : Colors.transparent,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColors.primaryOrange.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.08),
                blurRadius: isSelected ? 20 : 10,
                offset: const Offset(0, 4),
                spreadRadius: isSelected ? 2 : 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: isMobile ? 56 : 100,
                height: isMobile ? 56 : 100,
                decoration: BoxDecoration(
                  gradient: option.gradient,
                  borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
                  boxShadow: [
                    BoxShadow(
                      color: option.gradient.colors.first.withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(option.icon, size: isMobile ? 28 : 50, color: Colors.white),
              ),
              SizedBox(height: isMobile ? 10 : 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 13 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isMobile ? 9 : 11,
                    color: AppColors.textGrey.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n?.selected ?? 'Selected',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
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
                '© 2024 Abhay Catering Services. All Rights Reserved.',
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

class ServiceTypeOption {
  final String id;
  final IconData icon;
  final Gradient gradient;

  ServiceTypeOption({
    required this.id,
    required this.icon,
    required this.gradient,
  });
}
