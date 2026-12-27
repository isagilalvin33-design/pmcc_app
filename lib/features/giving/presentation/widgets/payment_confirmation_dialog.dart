import 'package:flutter/material.dart';
import '../../../../core/theme/pmcc_colors.dart';
import '../../../../core/theme/pmcc_theme.dart';
import '../../data/giving_repository.dart';
import '../providers/giving_providers.dart';

class PaymentConfirmationDialog extends StatelessWidget {
  final GivingState givingState;

  const PaymentConfirmationDialog({
    super.key,
    required this.givingState,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txId = 'PMCC-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    // Record pending transaction reference in repository
    GivingRepository().recordGivingTransaction(
      GivingRecord(
        id: txId,
        amount: givingState.totalAmount,
        currency: givingState.selectedCurrency,
        givingPurpose: givingState.purposeName,
        paymentMethod: givingState.paymentMethodName,
        paymentReference: txId,
        paymentStatus: 'pending',
        createdAt: DateTime.now(),
      ),
    );

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: PMCCCorners.dialogRadius,
        side: BorderSide(
          color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
          width: 1,
        ),
      ),
      backgroundColor: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
      title: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PMCCColors.brandPurple.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.schedule_send_rounded,
              color: PMCCColors.brandPurple,
              size: 40,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Giving Instruction & Pending Reference',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? PMCCColors.darkSurface : PMCCColors.lightBackground,
                borderRadius: PMCCCorners.cardRadius,
                border: Border.all(
                  color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'TOTAL GIVING AMOUNT (${givingState.selectedCurrency})',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    givingState.formattedTotal,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Transaction Ref:', txId, isDark),
            _buildDetailRow('Purpose:', givingState.purposeName, isDark),
            _buildDetailRow('Currency:', givingState.selectedCurrency, isDark),
            _buildDetailRow('Payment Method:', givingState.paymentMethodName, isDark),
            if (givingState.paymentMethod != PaymentMethod.creditCard)
              _buildDetailRow('Mobile Number:', givingState.phoneNumber.isEmpty ? '+256770001122' : givingState.phoneNumber, isDark),
            _buildDetailRow('Merchant ID:', 'PMCC Church (Code: PMCC01)', isDark),
            _buildDetailRow('Status:', 'Pending Reconciliation', isDark),
            const Divider(height: 24, thickness: 1),
            Text(
              'USSD Payment Steps:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              givingState.paymentMethod == PaymentMethod.mtnMobileMoney
                  ? '1. Dial *165# on your phone.\n2. Select Option 4 (Payments).\n3. Enter Merchant Code: PMCC01.\n4. Enter Amount ${givingState.formattedTotal}.\n5. Enter your PIN to approve.'
                  : givingState.paymentMethod == PaymentMethod.airtelMoney
                      ? '1. Dial *185# on your phone.\n2. Select Pay Merchant.\n3. Enter Merchant Code: PMCC01.\n4. Enter Amount ${givingState.formattedTotal}.\n5. Enter your PIN to approve.'
                      : 'Card payment instruction logged. Final settlement subject to gateway authorization.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody,
              ),
            ),
          ],
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: PMCCColors.brandPurple,
              foregroundColor: PMCCColors.cleanWhite,
              shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
            ),
            child: const Text('I Have Completed Payment', style: TextStyle(color: PMCCColors.cleanWhite, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
