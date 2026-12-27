import 'package:flutter_riverpod/flutter_riverpod.dart';

enum GivingPurpose { tithe, offering, buildingFund, missions }

enum PaymentMethod { mtnMobileMoney, airtelMoney, creditCard }

class GivingState {
  final GivingPurpose purpose;
  final String selectedCurrency;
  final double selectedAmount;
  final bool isCustomAmount;
  final double customAmount;
  final PaymentMethod paymentMethod;
  final String phoneNumber;
  final String cardNumber;
  final String cardExpiry;
  final String cardCvc;

  const GivingState({
    this.purpose = GivingPurpose.tithe,
    this.selectedCurrency = 'UGX',
    this.selectedAmount = 50000.0,
    this.isCustomAmount = false,
    this.customAmount = 0.0,
    this.paymentMethod = PaymentMethod.mtnMobileMoney,
    this.phoneNumber = '',
    this.cardNumber = '',
    this.cardExpiry = '',
    this.cardCvc = '',
  });

  double get totalAmount => isCustomAmount ? customAmount : selectedAmount;

  String get currencySymbol {
    switch (selectedCurrency) {
      case 'UGX':
        return 'UGX ';
      case 'USD':
        return '\$';
      case 'KES':
        return 'KSh ';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'PHP':
        return '₱';
      default:
        return '\$';
    }
  }

  String get currencyName {
    switch (selectedCurrency) {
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
      default:
        return selectedCurrency;
    }
  }

  String get formattedTotal => '$currencySymbol${totalAmount >= 1000 ? totalAmount.toStringAsFixed(0) : totalAmount.toStringAsFixed(2)}';

  String get purposeName {
    switch (purpose) {
      case GivingPurpose.tithe:
        return 'Tithe & First Fruits';
      case GivingPurpose.offering:
        return 'Love Offering';
      case GivingPurpose.buildingFund:
        return 'Building & Cathedral Fund';
      case GivingPurpose.missions:
        return 'Global Evangelism & Missions';
    }
  }

  String get paymentMethodName {
    switch (paymentMethod) {
      case PaymentMethod.mtnMobileMoney:
        return 'MTN Mobile Money';
      case PaymentMethod.airtelMoney:
        return 'Airtel Money';
      case PaymentMethod.creditCard:
        return 'Credit / Debit Card';
    }
  }

  String get ussdMerchantCode {
    switch (paymentMethod) {
      case PaymentMethod.mtnMobileMoney:
        return '*165# -> Pay Merchant (PMCC01)';
      case PaymentMethod.airtelMoney:
        return '*185# -> Pay Merchant (PMCC01)';
      case PaymentMethod.creditCard:
        return 'Online Card Payment Gateway';
    }
  }

  GivingState copyWith({
    GivingPurpose? purpose,
    String? selectedCurrency,
    double? selectedAmount,
    bool? isCustomAmount,
    double? customAmount,
    PaymentMethod? paymentMethod,
    String? phoneNumber,
    String? cardNumber,
    String? cardExpiry,
    String? cardCvc,
  }) {
    return GivingState(
      purpose: purpose ?? this.purpose,
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
      selectedAmount: selectedAmount ?? this.selectedAmount,
      isCustomAmount: isCustomAmount ?? this.isCustomAmount,
      customAmount: customAmount ?? this.customAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      cardNumber: cardNumber ?? this.cardNumber,
      cardExpiry: cardExpiry ?? this.cardExpiry,
      cardCvc: cardCvc ?? this.cardCvc,
    );
  }
}

class GivingNotifier extends StateNotifier<GivingState> {
  GivingNotifier() : super(const GivingState());

  void setPurpose(GivingPurpose purpose) {
    state = state.copyWith(purpose: purpose);
  }

  void setCurrency(String currency) {
    // Adjust preset amount according to currency scale
    double defaultPreset = 50000.0;
    if (currency == 'USD' || currency == 'EUR' || currency == 'GBP') {
      defaultPreset = 50.0;
    } else if (currency == 'KES' || currency == 'PHP') {
      defaultPreset = 1000.0;
    }
    state = state.copyWith(
      selectedCurrency: currency,
      selectedAmount: defaultPreset,
      isCustomAmount: false,
    );
  }

  void setPresetAmount(double amount) {
    state = state.copyWith(
      selectedAmount: amount,
      isCustomAmount: false,
    );
  }

  void setCustomAmount(double amount) {
    state = state.copyWith(
      customAmount: amount,
      isCustomAmount: true,
    );
  }

  void setPaymentMethod(PaymentMethod method) {
    state = state.copyWith(paymentMethod: method);
  }

  void setPhoneNumber(String phone) {
    state = state.copyWith(phoneNumber: phone);
  }

  void setCardDetails({
    required String cardNumber,
    required String cardExpiry,
    required String cardCvc,
  }) {
    state = state.copyWith(
      cardNumber: cardNumber,
      cardExpiry: cardExpiry,
      cardCvc: cardCvc,
    );
  }
}

final givingProvider =
    StateNotifierProvider<GivingNotifier, GivingState>((ref) {
  return GivingNotifier();
});
