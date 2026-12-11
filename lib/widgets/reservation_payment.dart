import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/payment_controller.dart';
import '../utils/app_colors.dart';

class ReservationPayment extends StatefulWidget {
  final double price;
  final bool isPaid;
  final bool enabled;
  final ValueChanged<bool> onPaymentChanged;

  const ReservationPayment({
    super.key,
    required this.price,
    required this.isPaid,
    required this.onPaymentChanged,
    this.enabled = true,
  });

  @override
  State<ReservationPayment> createState() => _ReservationPaymentState();
}

class _ReservationPaymentState extends State<ReservationPayment> {
  static const Color _gcashBlue = Color(0xFF007DFE);
  static const Color _lightBlue = Color(0xFFEAF4FF);

  final _controller = PaymentController();
  final _mobileController = TextEditingController();

  bool _isProcessing = false;

  double get _fee => PaymentController.calculateReservationFee(widget.price);

  double get _balance =>
      PaymentController.calculateRemainingBalance(widget.price);

  bool get _validNumber =>
      PaymentController.isValidMobileNumber(_mobileController.text);

  String get _maskedNumber {
    final number = _mobileController.text;

    if (number.length != 11) return '';

    return '${number.substring(0, 4)}'
        '•••'
        '${number.substring(7)}';
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (_isProcessing || widget.isPaid || !widget.enabled || !_validNumber) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isProcessing = true);

    try {
      final success = await _controller.simulatePayment(
        amount: _fee,
        mobileNumber: _mobileController.text,
      );

      if (!mounted || !widget.enabled) return;

      widget.onPaymentChanged(success);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'GCash simulation successful!'
                : 'Payment failed. Please try again.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted || !widget.enabled) return;

      widget.onPaymentChanged(false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _simulateFailure() {
    widget.onPaymentChanged(false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simulated payment failed. Please try again.'),
      ),
    );
  }

  Widget _amountRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '₱${amount.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _paymentSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Payment Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _amountRow('Service price', widget.price),
            _amountRow('Reservation deposit', _fee),

            const Divider(),

            _amountRow('Remaining balance', _balance),

            const SizedBox(height: 8),

            const Text(
              'Pay the remaining balance at the barbershop.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gcashHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: _gcashBlue,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet, color: Colors.white, size: 30),

              SizedBox(width: 10),

              Text(
                'GCash',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Spacer(),

              Icon(Icons.verified_user_outlined, color: Colors.white),
            ],
          ),

          const SizedBox(height: 6),

          const Text(
            'SIMULATED PAYMENT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Amount to Pay',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 5),

          Text(
            '₱${_fee.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Trimly Reservation Fee',
            style: TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _paymentForm() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'GCash Mobile Number',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: _mobileController,
            enabled: widget.enabled && !_isProcessing,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: '09XXXXXXXXX',
              prefixIcon: const Icon(Icons.phone_android, color: _gcashBlue),
              suffixIcon: _validNumber
                  ? const Icon(Icons.check_circle, color: AppColors.success)
                  : null,
              filled: true,
              fillColor: _lightBlue,
              errorText: _mobileController.text.isNotEmpty && !_validNumber
                  ? 'Enter an 11-digit number starting with 09'
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _gcashBlue, width: 2),
              ),
            ),
          ),

          const Text(
            'Use a dummy mobile number for this simulation.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _gcashBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: !_validNumber || _isProcessing || !widget.enabled
                ? null
                : _pay,
            icon: _isProcessing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _gcashBlue,
                    ),
                  )
                : const Icon(Icons.payment),
            label: Text(
              _isProcessing
                  ? 'Processing Payment...'
                  : 'Pay ₱${_fee.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 10),

          OutlinedButton(
            onPressed: _isProcessing || !widget.enabled || !_validNumber
                ? null
                : _simulateFailure,
            child: const Text('Simulate Failed Payment'),
          ),
        ],
      ),
    );
  }

  Widget _paymentSuccess() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 52,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Payment Successful!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Your simulated reservation fee has been paid.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 20),

          const Divider(),

          _receiptRow('Payment method', 'GCash (Simulation)'),

          if (_maskedNumber.isNotEmpty)
            _receiptRow('Mobile number', _maskedNumber),

          _receiptRow('Amount paid', '₱${_fee.toStringAsFixed(2)}'),

          _receiptRow('Payment status', 'Successful'),

          const Divider(),

          const SizedBox(height: 10),

          const Text(
            'You may now continue to review your appointment.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),

          const SizedBox(width: 12),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _paymentSummary(),

        const SizedBox(height: 16),

        Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _gcashHeader(),

              if (widget.isPaid) _paymentSuccess() else _paymentForm(),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _lightBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: _gcashBlue, size: 20),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Academic simulation only. '
                  'Not affiliated with GCash. '
                  'No actual money will be deducted.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
