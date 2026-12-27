import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/pmcc_colors.dart';
import '../../../core/theme/pmcc_theme.dart';
import '../../../shared/widgets/pmcc_app_background.dart';
import '../../../shared/widgets/pmcc_drawer.dart';
import 'providers/giving_providers.dart';
import 'widgets/payment_confirmation_dialog.dart';

class GivingScreen extends ConsumerStatefulWidget {
  const GivingScreen({super.key});

  @override
  ConsumerState<GivingScreen> createState() => _GivingScreenState();
}

class _GivingScreenState extends ConsumerState<GivingScreen> {
  final _customAmountController = TextEditingController();
  final _phoneController = TextEditingController(text: '+256770001122');
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvcController = TextEditingController();

  final List<String> _quickCurrencies = ['UGX', 'USD', 'KES', 'EUR', 'GBP', 'PHP'];
  final List<String> _allCurrencies = [
    'UGX',
    'USD',
    'KES',
    'EUR',
    'GBP',
    'PHP',
    'CAD',
    'AUD',
    'NGN',
    'GHS',
    'ZAR',
  ];

  @override
  void dispose() {
    _customAmountController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvcController.dispose();
    super.dispose();
  }

  void _submitGiving() {
    final state = ref.read(givingProvider);
    if (state.totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter a giving amount.')),
      );
      return;
    }

    ref.read(givingProvider.notifier).setPhoneNumber(_phoneController.text.trim());
    ref.read(givingProvider.notifier).setCardDetails(
          cardNumber: _cardNumberController.text.trim(),
          cardExpiry: _cardExpiryController.text.trim(),
          cardCvc: _cardCvcController.text.trim(),
        );

    showDialog(
      context: context,
      builder: (context) => PaymentConfirmationDialog(
        givingState: ref.read(givingProvider),
      ),
    );
  }

  List<double> _getPresetAmounts(String currency) {
    if (currency == 'UGX') {
      return [10000.0, 50000.0, 100000.0];
    } else if (currency == 'KES' || currency == 'PHP') {
      return [500.0, 1000.0, 5000.0];
    } else if (currency == 'NGN') {
      return [2000.0, 5000.0, 10000.0];
    } else if (currency == 'GHS' || currency == 'ZAR') {
      return [50.0, 100.0, 500.0];
    } else {
      return [10.0, 50.0, 100.0];
    }
  }

  String _getCurrencyFullName(String curr) {
    switch (curr) {
      case 'UGX':
        return 'Ugandan Shilling (UGX)';
      case 'USD':
        return 'US Dollar (\$)';
      case 'KES':
        return 'Kenyan Shilling (KSh)';
      case 'EUR':
        return 'Euro (€)';
      case 'GBP':
        return 'British Pound (£)';
      case 'PHP':
        return 'Philippine Peso (₱)';
      case 'CAD':
        return 'Canadian Dollar (CA\$)';
      case 'AUD':
        return 'Australian Dollar (A\$)';
      case 'NGN':
        return 'Nigerian Naira (₦)';
      case 'GHS':
        return 'Ghanaian Cedi (GH₵)';
      case 'ZAR':
        return 'South African Rand (R)';
      default:
        return curr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final givingState = ref.watch(givingProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final presetAmounts = _getPresetAmounts(givingState.selectedCurrency);

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        drawer: const PMCCDrawer(),
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xEE240A3C) : PMCCColors.cleanWhite,
          leading: Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu_rounded, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
              tooltip: 'Side Navigation Menu',
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: Text('Online Giving & Tithes', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary)),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Scripture Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [PMCCColors.deepAubergine, PMCCColors.royalMagenta]
                        : [PMCCColors.brandPurple, PMCCColors.royalMagenta],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: PMCCCorners.cardRadius,
                  boxShadow: [
                    BoxShadow(
                      color: PMCCColors.brandPurple.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      color: PMCCColors.warmGold,
                      size: 28,
                    ),
                    SizedBox(height: 10),
                    Text(
                      '2 Corinthians 9:7',
                      style: TextStyle(
                        color: PMCCColors.warmGold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '"Every man according as he purposeth in his heart, so let him give; not grudgingly, or of necessity: for God loveth a cheerful giver."',
                      style: TextStyle(
                        color: PMCCColors.cleanWhite,
                        fontSize: 13.5,
                        fontStyle: FontStyle.italic,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // 1. Select Currency
              Text(
                '1. Select Currency',
                style: PMCCTypography.inspirational(
                  fontSize: 16,
                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                  borderRadius: PMCCCorners.cardRadius,
                  border: Border.all(
                    color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.monetization_on_outlined,
                          size: 20,
                          color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Active Currency: ${givingState.currencyName}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: givingState.selectedCurrency,
                      isExpanded: true,
                      dropdownColor: isDark ? const Color(0xEE240A3C) : PMCCColors.cleanWhite,
                      style: TextStyle(
                        color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Choose Currency',
                        labelStyle: TextStyle(color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: PMCCCorners.inputRadius),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: PMCCCorners.inputRadius,
                          borderSide: BorderSide(
                            color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                          ),
                        ),
                      ),
                      items: _allCurrencies.map((curr) {
                        return DropdownMenuItem<String>(
                          value: curr,
                          child: Text('$curr - ${_getCurrencyFullName(curr)}'),
                        );
                      }).toList(),
                      onChanged: (newCurr) {
                        if (newCurr != null) {
                          _customAmountController.clear();
                          ref.read(givingProvider.notifier).setCurrency(newCurr);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Quick Select:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickCurrencies.map((curr) {
                        final isSelected = givingState.selectedCurrency == curr;
                        return ChoiceChip(
                          label: Text(curr),
                          selected: isSelected,
                          selectedColor: PMCCColors.brandPurple,
                          backgroundColor: isDark ? PMCCColors.darkSurface : PMCCColors.paleLavender,
                          shape: RoundedRectangleBorder(borderRadius: PMCCCorners.badgeRadius),
                          side: BorderSide(
                            color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                            width: 1,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? PMCCColors.cleanWhite
                                : (isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 12.5,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              _customAmountController.clear();
                              ref.read(givingProvider.notifier).setCurrency(curr);
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // 2. Select Giving Purpose
              Text(
                '2. Select Purpose',
                style: PMCCTypography.inspirational(
                  fontSize: 16,
                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: GivingPurpose.values.map((p) {
                  final isSelected = givingState.purpose == p;
                  String title;
                  switch (p) {
                    case GivingPurpose.tithe:
                      title = 'Tithe';
                      break;
                    case GivingPurpose.offering:
                      title = 'Offering';
                      break;
                    case GivingPurpose.buildingFund:
                      title = 'Building Fund';
                      break;
                    case GivingPurpose.missions:
                      title = 'Missions';
                      break;
                  }
                  return ChoiceChip(
                    label: Text(title),
                    selected: isSelected,
                    selectedColor: PMCCColors.brandPurple,
                    backgroundColor: isDark ? PMCCColors.darkCard : PMCCColors.paleLavender,
                    shape: RoundedRectangleBorder(borderRadius: PMCCCorners.badgeRadius),
                    side: BorderSide(
                      color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                      width: 1,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? PMCCColors.cleanWhite : (isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (_) {
                      ref.read(givingProvider.notifier).setPurpose(p);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // 3. Select Amount
              Text(
                '3. Select Amount (${givingState.selectedCurrency})',
                style: PMCCTypography.inspirational(
                  fontSize: 16,
                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ...presetAmounts.map((amt) {
                    final isSelected =
                        !givingState.isCustomAmount && givingState.selectedAmount == amt;
                    final displayAmt = amt >= 1000 ? '${amt.toInt() ~/ 1000}k' : '${amt.toInt()}';
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: OutlinedButton(
                          onPressed: () {
                            _customAmountController.clear();
                            ref.read(givingProvider.notifier).setPresetAmount(amt);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: isSelected
                                ? PMCCColors.brandPurple
                                : (isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite),
                            side: BorderSide(
                              color: isSelected
                                  ? PMCCColors.brandPurple
                                  : (isDark ? PMCCColors.borderDark : PMCCColors.borderLight),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: PMCCCorners.buttonRadius,
                            ),
                          ),
                          child: Text(
                            '${givingState.currencySymbol}$displayAmt',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? PMCCColors.cleanWhite
                                  : (isDark
                                      ? PMCCColors.textDarkPrimary
                                      : PMCCColors.textPrimary),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _customAmountController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Custom Amount (${givingState.selectedCurrency})',
                  prefixText: givingState.currencySymbol,
                  prefixStyle: TextStyle(
                    color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                    fontWeight: FontWeight.bold,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: PMCCCorners.inputRadius,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: PMCCCorners.inputRadius,
                    borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: PMCCCorners.inputRadius,
                    borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2.0),
                  ),
                ),
                onChanged: (val) {
                  final amt = double.tryParse(val);
                  if (amt != null && amt > 0) {
                    ref.read(givingProvider.notifier).setCustomAmount(amt);
                  }
                },
              ),
              const SizedBox(height: 28),

              // 3. Payment Method
              Text(
                '3. Payment Method',
                style: PMCCTypography.inspirational(
                  fontSize: 16,
                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildMethodCard(
                    method: PaymentMethod.mtnMobileMoney,
                    label: 'MTN Mobile Money',
                    icon: Icons.phone_android_rounded,
                    accentColor: PMCCColors.warmGold,
                  ),
                  const SizedBox(width: 8),
                  _buildMethodCard(
                    method: PaymentMethod.airtelMoney,
                    label: 'Airtel Money',
                    icon: Icons.smartphone_rounded,
                    accentColor: PMCCColors.red,
                  ),
                  const SizedBox(width: 8),
                  _buildMethodCard(
                    method: PaymentMethod.creditCard,
                    label: 'Card',
                    icon: Icons.credit_card_rounded,
                    accentColor: PMCCColors.brandPurple,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // USSD Instructions & Fields
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                  borderRadius: PMCCCorners.cardRadius,
                  border: Border.all(
                    color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 18, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
                        const SizedBox(width: 8),
                        Text(
                          givingState.paymentMethod == PaymentMethod.creditCard
                              ? 'Credit/Debit Card Details'
                              : 'USSD Merchant Code & Phone Input',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Merchant ID: PMCC Church (PMCC01)\n'
                      'Merchant USSD: ${givingState.ussdMerchantCode}',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (givingState.paymentMethod != PaymentMethod.creditCard)
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Registered Mobile Money Number',
                          prefixIcon: const Icon(Icons.phone_outlined, color: PMCCColors.brandPurple),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                          ),
                        ),
                      )
                    else ...[
                      TextFormField(
                        controller: _cardNumberController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Card Number',
                          prefixIcon: const Icon(Icons.credit_card_outlined, color: PMCCColors.brandPurple),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cardExpiryController,
                              style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                              decoration: InputDecoration(
                                labelText: 'MM/YY',
                                border: OutlineInputBorder(
                                  borderRadius: PMCCCorners.inputRadius,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: PMCCCorners.inputRadius,
                                  borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _cardCvcController,
                              obscureText: true,
                              style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                              decoration: InputDecoration(
                                labelText: 'CVC',
                                border: OutlineInputBorder(
                                  borderRadius: PMCCCorners.inputRadius,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: PMCCCorners.inputRadius,
                                  borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submitGiving,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PMCCColors.brandPurple,
                    foregroundColor: PMCCColors.cleanWhite,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: PMCCCorners.buttonRadius,
                    ),
                  ),
                  icon: const Icon(Icons.lock_outline_rounded, size: 18, color: PMCCColors.cleanWhite),
                  label: Text(
                    'Give ${givingState.formattedTotal} Now',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: PMCCColors.cleanWhite),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMethodCard({
    required PaymentMethod method,
    required String label,
    required IconData icon,
    required Color accentColor,
  }) {
    final givingState = ref.watch(givingProvider);
    final isSelected = givingState.paymentMethod == method;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(givingProvider.notifier).setPaymentMethod(method);
        },
        borderRadius: PMCCCorners.buttonRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? PMCCColors.brandPurple
                : (isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite),
            borderRadius: PMCCCorners.buttonRadius,
            border: Border.all(
              color: isSelected
                  ? PMCCColors.brandPurple
                  : (isDark ? PMCCColors.borderDark : PMCCColors.borderLight),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? PMCCColors.cleanWhite : PMCCColors.brandPurple,
                size: 24,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? PMCCColors.cleanWhite
                      : (isDark
                          ? PMCCColors.textDarkPrimary
                          : PMCCColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
