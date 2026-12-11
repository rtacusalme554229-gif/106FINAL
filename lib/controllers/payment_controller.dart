class PaymentController {
  static const double fixedReservationFee = 50.0;

  static double calculateReservationFee(double price) {
    if (!price.isFinite || price <= 0) {
      return 0;
    }

    return price < fixedReservationFee ? price : fixedReservationFee;
  }

  static double calculateRemainingBalance(double price) {
    if (!price.isFinite || price <= 0) {
      return 0;
    }

    return price - calculateReservationFee(price);
  }

  static bool isValidMobileNumber(String number) {
    return RegExp(r'^09[0-9]{9}$').hasMatch(number.trim());
  }

  Future<bool> simulatePayment({
    required double amount,
    required String mobileNumber,
  }) async {
    if (!isValidMobileNumber(mobileNumber)) {
      throw Exception('Please enter a valid mobile number.');
    }

    if (!amount.isFinite || amount <= 0 || amount > fixedReservationFee) {
      throw Exception('Invalid reservation fee.');
    }

    // Simulate payment processing.
    await Future.delayed(const Duration(seconds: 2));

    return true;
  }
}
