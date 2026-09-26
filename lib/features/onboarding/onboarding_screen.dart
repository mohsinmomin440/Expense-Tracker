import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/biometric_service.dart';
import '../../core/services/notification_service.dart';
import '../../providers/settings_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  String _selectedCurrencyCode = 'INR';
  String _selectedCurrencySymbol = '₹';
  final TextEditingController _budgetController = TextEditingController(text: '50000');
  bool _enableNotifications = true;
  bool _enableBiometrics = false;
  bool _isBiometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final available = await BiometricService().isBiometricsAvailable();
    if (mounted) {
      setState(() {
        _isBiometricsAvailable = available;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _finishOnboarding() async {
    final budget = double.tryParse(_budgetController.text) ?? 50000.0;
    final settingsNotifier = ref.read(settingsProvider.notifier);

    await settingsNotifier.updateCurrency(_selectedCurrencyCode, _selectedCurrencySymbol);
    await settingsNotifier.updateMonthlyBudget(budget);
    await settingsNotifier.updateNotifications(
      dailyReminder: _enableNotifications,
      budgetAlerts: _enableNotifications,
      monthlySummary: _enableNotifications,
    );

    if (_enableNotifications) {
      await NotificationService().requestPermissions();
    }

    if (_enableBiometrics) {
      await settingsNotifier.setAppLock(enabled: true, biometric: true);
    }

    await settingsNotifier.completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> slides = [
      {
        'icon': Icons.account_balance_wallet_rounded,
        'title': 'Track Every Expense',
        'desc': 'Log income and daily spending in seconds with smart category categorization and multi-account tracking.',
        'color': AppColors.primary,
      },
      {
        'icon': Icons.donut_large_rounded,
        'title': 'Understand Your Spending',
        'desc': 'Visualize cash flow, category breakdowns, and monthly financial summaries with interactive fintech charts.',
        'color': AppColors.secondary,
      },
      {
        'icon': Icons.savings_rounded,
        'title': 'Manage Budgets & Save',
        'desc': 'Set category-level and monthly budget targets. Get intelligent warnings before you exceed limits.',
        'color': AppColors.accent,
      },
      {
        'icon': Icons.insights_rounded,
        'title': 'Improve Financial Habits',
        'desc': 'Gain AI-driven spending insights, automate recurring bills, and export comprehensive audit-ready reports.',
        'color': AppColors.primaryLight,
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Top Skip or Page Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                      slides.length + 1,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        height: 6,
                        width: _currentPage == index ? 24 : 6,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? (isDark ? AppColors.secondaryLight : AppColors.primary)
                              : (isDark ? AppColors.borderDark : AppColors.borderLight),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                  if (_currentPage < slides.length)
                    TextButton(
                      onPressed: () {
                        _pageController.animateToPage(
                          slides.length,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Page View
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  ...slides.map((s) => _buildSlide(s, isDark)),
                  _buildSetupSlide(isDark),
                ],
              ),
            ),

            // Bottom Buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentPage < slides.length) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      _finishOnboarding();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.secondaryLight : AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _currentPage < slides.length ? 'Continue' : 'Get Started',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> slide, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: (slide['color'] as Color).withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(
              slide['icon'] as IconData,
              size: 56,
              color: slide['color'] as Color,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            slide['title'] as String,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Text(
            slide['desc'] as String,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupSlide(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Setup',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Personalize your finance preferences to get started.',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 24),

          // Currency Selection
          const Text(
            'Default Currency',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCurrencyCode,
                isExpanded: true,
                items: AppConstants.supportedCurrencies.map((c) {
                  return DropdownMenuItem<String>(
                    value: c['code'],
                    child: Text('${c['symbol']} ${c['code']} - ${c['name']}'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    final curr = AppConstants.supportedCurrencies.firstWhere((c) => c['code'] == val);
                    setState(() {
                      _selectedCurrencyCode = curr['code']!;
                      _selectedCurrencySymbol = curr['symbol']!;
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Monthly Target Budget
          const Text(
            'Monthly Target Budget',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              prefixText: '$_selectedCurrencySymbol ',
              hintText: 'e.g. 50000',
            ),
          ),
          const SizedBox(height: 20),

          // Notification Permission Switch
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Budget & Daily Reminders', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: Text('Receive timely spending warnings and daily recap',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
            value: _enableNotifications,
            activeTrackColor: AppColors.accent,
            onChanged: (val) => setState(() => _enableNotifications = val),
          ),

          // Biometrics Switch
          if (_isBiometricsAvailable)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Biometric Security', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text('Lock ExpenseFlow with fingerprint or Face ID',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
              value: _enableBiometrics,
              activeTrackColor: AppColors.accent,
              onChanged: (val) => setState(() => _enableBiometrics = val),
            ),
        ],
      ),
    );
  }
}
