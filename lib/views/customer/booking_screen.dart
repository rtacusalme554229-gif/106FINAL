import 'package:flutter/material.dart';

import '../../controllers/booking_controller.dart';
import '../../controllers/live_shop_controller.dart';
import '../../controllers/payment_controller.dart';
import '../../models/barbershop_model.dart';
import '../../models/service_model.dart';
import '../../models/barber_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/booking_availability.dart';
import '../../widgets/barber_avatar.dart';
import '../../widgets/service_image.dart';
import '../../widgets/booking_schedule.dart';
import '../../widgets/reservation_payment.dart';

class BookingScreen extends StatefulWidget {
  final BarbershopModel shop;

  const BookingScreen({super.key, required this.shop});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _bookingController = BookingController();
  final _shopController = LiveShopController();

  late final Stream<List<ServiceModel>> _servicesStream;
  late final Stream<List<BarberModel>> _barbersStream;

  Stream<List<DateTime>>? _availableSlotsStream;

  ServiceModel? _selectedService;
  BarberModel? _selectedBarber;

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  DateTime? _selectedTime;

  int _step = 0;
  int _paymentVersion = 0;

  bool _isSubmitting = false;
  bool _paid = false;

  static const _steps = ['Service', 'Barber', 'Schedule', 'Payment', 'Review'];

  @override
  void initState() {
    super.initState();

    _servicesStream = _shopController.watchServices(widget.shop.id);

    _barbersStream = _shopController.watchActiveBarbers(widget.shop.id);
  }

  void _resetPayment() {
    _paid = false;
    _paymentVersion++;
  }

  String _formatDate(DateTime date) {
    return MaterialLocalizations.of(context).formatFullDate(date);
  }

  String _formatTime(DateTime time) {
    return BookingAvailability.formatTime(time);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _refreshAvailableSlots() {
    _selectedTime = null;
    _resetPayment();

    final service = _selectedService;
    final barber = _selectedBarber;

    if (service == null || barber == null) {
      _availableSlotsStream = null;
      return;
    }

    _availableSlotsStream = _bookingController.watchAvailableSlots(
      shopId: widget.shop.id,
      barberId: barber.id,
      date: _selectedDate,
      serviceDurationMinutes: service.durationMinutes,
    );
  }

  bool get _canContinue {
    if (_isSubmitting) return false;

    switch (_step) {
      case 0:
        return _selectedService != null;

      case 1:
        return _selectedBarber != null;

      case 2:
      case 3:
      case 4:
        return (_step == 2 || _paid) &&
            _selectedService != null &&
            _selectedBarber != null &&
            _selectedTime != null &&
            _selectedTime!.isAfter(DateTime.now());

      default:
        return false;
    }
  }

  void _next() {
    if (!_canContinue) return;

    if (_step == 4) {
      _submitBooking();
      return;
    }

    setState(() => _step++);
  }

  void _back() {
    if (_isSubmitting) return;

    if (_step == 0) {
      Navigator.pop(context);
      return;
    }

    setState(() => _step--);
  }

  Future<void> _submitBooking() async {
    if (_isSubmitting || !_paid) return;

    final service = _selectedService;
    final barber = _selectedBarber;
    final time = _selectedTime;

    if (service == null || barber == null || time == null) {
      _showMessage('Please complete all booking details.');
      return;
    }

    if (!time.isAfter(DateTime.now())) {
      _showMessage('Please select a future appointment time.');
      return;
    }

    final formattedDate = _formatDate(time);
    final formattedTime = _formatTime(time);

    setState(() => _isSubmitting = true);

    try {
      await _bookingController.requestAppointment(
        shop: widget.shop,
        service: service,
        barber: barber,
        dateTime: time,
        simulatedPaymentPaid: _paid,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
        _step = 2;
        _refreshAvailableSlots();
      });

      _showMessage(error.toString().replaceFirst('Exception: ', ''));

      return;
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        icon: const Icon(
          Icons.check_circle_outline,
          color: AppColors.primary,
          size: 54,
        ),
        title: const Text('Booking Request Sent!'),
        content: Text(
          'Service: ${service.name}\n'
          'Barber: ${barber.name}\n'
          'Date: $formattedDate\n'
          'Time: $formattedTime\n\n'
          'Status: Pending approval\n\n'
          'Simulated deposit recorded. '
          'No real money transferred.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);
    Navigator.pop(context);
  }

  Widget _progress() {
    return Row(
      children: List.generate(_steps.length, (index) {
        final active = index <= _step;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 5,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _steps[index],
                  style: TextStyle(
                    fontSize: 11,
                    color: active ? AppColors.primary : AppColors.textMuted,
                    fontWeight: index == _step
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _heading(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _option({
    required String title,
    required String subtitle,
    required Widget leading,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Card(
      color: selected ? AppColors.lightGreen : Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: leading,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: AppColors.primary,
        ),
        onTap: _isSubmitting ? null : onTap,
      ),
    );
  }

  Widget _services() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'Choose your service',
          'Select the treatment or haircut you need.',
        ),
        StreamBuilder<List<ServiceModel>>(
          stream: _servicesStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Unable to load services.');
            }

            if (!snapshot.hasData) {
              return const LinearProgressIndicator();
            }

            final services = snapshot.data!;

            if (services.isEmpty) {
              return const Text('No services available.');
            }

            return Column(
              children: services.map((service) {
                return _option(
                  title: service.name,
                  subtitle:
                      '${service.durationMinutes} mins • '
                      '₱${service.price.toStringAsFixed(2)}',
                  leading: ServiceImage(imageUrl: service.imageUrl, size: 56),
                  selected: _selectedService?.id == service.id,
                  onTap: () {
                    setState(() {
                      _selectedService = service;
                      _refreshAvailableSlots();
                    });
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _barbers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading('Choose your barber', 'Select your preferred barber.'),
        StreamBuilder<List<BarberModel>>(
          stream: _barbersStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Unable to load barbers.');
            }

            if (!snapshot.hasData) {
              return const LinearProgressIndicator();
            }

            final barbers = snapshot.data!;

            if (barbers.isEmpty) {
              return const Text('No available barbers.');
            }

            return Column(
              children: barbers.map((barber) {
                return _option(
                  title: barber.name,
                  subtitle: barber.specialization,
                  leading: BarberAvatar(imageUrl: barber.imageUrl, radius: 25),
                  selected: _selectedBarber?.id == barber.id,
                  onTap: () {
                    setState(() {
                      _selectedBarber = barber;
                      _refreshAvailableSlots();
                    });
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _schedule() {
    final service = _selectedService;
    final barber = _selectedBarber;
    final stream = _availableSlotsStream;

    if (service == null || barber == null || stream == null) {
      return _heading(
        'Choose your schedule',
        'Select a service and barber first.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading('Choose your schedule', 'Select an available date and time.'),
        Card(
          child: ListTile(
            leading: BarberAvatar(imageUrl: barber.imageUrl, radius: 25),
            title: Text(
              barber.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${service.name} • '
              '${service.durationMinutes} minutes',
            ),
          ),
        ),
        const SizedBox(height: 16),
        BookingSchedule(
          shopId: widget.shop.id,
          barberId: barber.id,
          date: _selectedDate,
          selectedTime: _selectedTime,
          durationMinutes: service.durationMinutes,
          availableSlots: stream,
          enabled: !_isSubmitting,
          onDateChanged: (date) {
            if (DateUtils.isSameDay(date, _selectedDate)) {
              return;
            }

            setState(() {
              _selectedDate = date;
              _refreshAvailableSlots();
            });
          },
          onTimeChanged: (time) {
            if (_selectedTime == time) return;

            setState(() {
              _selectedTime = time;
              _resetPayment();

              if (time == null && _step > 2) {
                _step = 2;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _payment() {
    final service = _selectedService;

    if (service == null || _selectedTime == null) {
      return _heading(
        'Schedule unavailable',
        'Choose a valid appointment time first.',
      );
    }

    final version = _paymentVersion;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'Reservation payment',
          'Complete your simulated reservation deposit.',
        ),
        ReservationPayment(
          key: ValueKey(version),
          price: service.price,
          isPaid: _paid,
          enabled: !_isSubmitting && _step == 3,
          onPaymentChanged: (paid) {
            if (!mounted || version != _paymentVersion || _step != 3) {
              return;
            }

            setState(() => _paid = paid);
          },
        ),
      ],
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _review() {
    final service = _selectedService;
    final barber = _selectedBarber;
    final time = _selectedTime;

    if (service == null || barber == null || time == null) {
      return _heading(
        'Schedule unavailable',
        'Please choose another available time.',
      );
    }

    final end = time.add(Duration(minutes: service.durationMinutes));

    final fee = PaymentController.calculateReservationFee(service.price);

    final balance = PaymentController.calculateRemainingBalance(service.price);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'Review your appointment',
          'Double-check your details before booking.',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _summaryRow(
                  Icons.storefront_outlined,
                  'Barbershop',
                  widget.shop.name,
                ),
                _summaryRow(Icons.content_cut, 'Service', service.name),
                _summaryRow(Icons.person_outline, 'Barber', barber.name),
                _summaryRow(
                  Icons.calendar_month_outlined,
                  'Date',
                  _formatDate(time),
                ),
                _summaryRow(
                  Icons.schedule,
                  'Appointment time',
                  '${_formatTime(time)} – '
                      '${_formatTime(end)}',
                ),
                _summaryRow(
                  Icons.timer_outlined,
                  'Duration',
                  '${service.durationMinutes} minutes',
                ),
                const Divider(),
                _summaryRow(
                  Icons.payment,
                  'Simulated reservation deposit',
                  '₱${fee.toStringAsFixed(2)}',
                ),
                _summaryRow(
                  Icons.account_balance_wallet_outlined,
                  'Demo remaining balance',
                  '₱${balance.toStringAsFixed(2)}',
                ),
                _summaryRow(
                  _paid ? Icons.check_circle_outline : Icons.error_outline,
                  'Payment status',
                  _paid ? 'Simulated payment successful' : 'Unpaid',
                ),
                const Divider(height: 28),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total Amount',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '₱${service.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppColors.primary),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your appointment will be pending until '
                  'approved by the barbershop. '
                  'The deposit is simulated. '
                  'No actual money is transferred.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _shopHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined, color: Colors.white, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.shop.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.shop.location,
                  style: const TextStyle(
                    color: AppColors.lightGreen,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Book Appointment'),
          leading: IconButton(
            onPressed: _isSubmitting ? null : _back,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _shopHeader(),
                        const SizedBox(height: 18),
                        Text(
                          'Step ${_step + 1} of ${_steps.length}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _progress(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: IndexedStack(
                      index: _step,
                      children: [
                        _page(_services()),
                        _page(_barbers()),
                        _page(_schedule()),
                        _page(_payment()),
                        _page(_review()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Row(
                  children: [
                    if (_step > 0) ...[
                      OutlinedButton(
                        onPressed: _isSubmitting ? null : _back,
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _canContinue ? _next : null,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _step == 4
                                    ? Icons.event_available
                                    : Icons.arrow_forward,
                              ),
                        label: Text(
                          _isSubmitting
                              ? 'Submitting...'
                              : _step == 4
                              ? 'Request Appointment'
                              : 'Continue',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
