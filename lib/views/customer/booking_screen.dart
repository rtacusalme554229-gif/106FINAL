import 'package:flutter/material.dart';

import '../../controllers/booking_controller.dart';
import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../models/service_model.dart';
import '../../models/barber_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/booking_availability.dart';
import '../../widgets/barber_avatar.dart';
import '../../widgets/service_image.dart';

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
  DateTime? _selectedDate;
  DateTime? _selectedTime;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _servicesStream = _shopController.watchServices(widget.shop.id);
    _barbersStream = _shopController.watchActiveBarbers(widget.shop.id);
  }

  String _formatDate(DateTime date) =>
      MaterialLocalizations.of(context).formatMediumDate(date);

  String _formatTime(DateTime date) => BookingAvailability.formatTime(date);

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // REFRESH AVAILABLE TIME SLOTS

  void _refreshAvailableSlots() {
    _selectedTime = null;

    final service = _selectedService;
    final barber = _selectedBarber;
    final date = _selectedDate;

    if (service == null || barber == null || date == null) {
      _availableSlotsStream = null;
      return;
    }

    _availableSlotsStream = _bookingController.watchAvailableSlots(
      shopId: widget.shop.id,
      barberId: barber.id,
      date: date,
      serviceDurationMinutes: service.durationMinutes,
    );
  }

  // DATE PICKER

  Future<void> _pickDate() async {
    if (_isSubmitting) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate != null && !_selectedDate!.isBefore(today)
          ? _selectedDate!
          : today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _selectedDate = picked;
      _refreshAvailableSlots();
    });
  }

  // SUBMIT BOOKING

  Future<void> _submitBooking() async {
    if (_isSubmitting) return;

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
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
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
          size: 50,
        ),
        title: const Text('Booking Request Sent!'),
        content: Text(
          'Service: ${service.name}\n'
          'Barber: ${barber.name}\n'
          'Date: $formattedDate\n'
          'Time: $formattedTime\n\n'
          'Status: Pending approval\n\n'
          'Payment will be made at the barbershop.',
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

    Navigator.pop(context);
  }

  // REUSABLE SECTION

  Widget _section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // REUSABLE SELECTION CARD
  // Supports both service and barber photos.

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

  // SERVICE SELECTION WITH PHOTOS

  Widget _services() {
    return StreamBuilder<List<ServiceModel>>(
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
                  '${service.durationMinutes} min • '
                  '₱${service.price.toStringAsFixed(2)}',

              // PHASE 11F.5: DISPLAY SERVICE PHOTO
              leading: ServiceImage(imageUrl: service.imageUrl, size: 56),

              selected: _selectedService?.id == service.id,

              onTap: () => setState(() {
                _selectedService = service;
                _refreshAvailableSlots();
              }),
            );
          }).toList(),
        );
      },
    );
  }

  // BARBER SELECTION WITH PROFILE PHOTOS

  Widget _barbers() {
    return StreamBuilder<List<BarberModel>>(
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
          return const Text('No active barbers available.');
        }

        return Column(
          children: barbers.map((barber) {
            return _option(
              title: barber.name,
              subtitle: barber.specialization,

              // BARBER PROFILE PHOTO
              leading: BarberAvatar(imageUrl: barber.imageUrl, radius: 23),

              selected: _selectedBarber?.id == barber.id,

              onTap: () => setState(() {
                _selectedBarber = barber;
                _refreshAvailableSlots();
              }),
            );
          }).toList(),
        );
      },
    );
  }

  // AVAILABLE TIME SLOTS

  Widget _timeSlots() {
    final stream = _availableSlotsStream;

    if (stream == null) {
      return const Text('Select a service, barber, and date first.');
    }

    return StreamBuilder<List<DateTime>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Unable to load times. Select the date again.');
        }

        if (snapshot.connectionState == ConnectionState.waiting ||
            !snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final slots = snapshot.data!;
        final selected = _selectedTime;

        // Clear selected time if it becomes unavailable.
        if (selected != null && !slots.contains(selected)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                !_isSubmitting &&
                _availableSlotsStream == stream &&
                _selectedTime == selected) {
              setState(() => _selectedTime = null);

              _showMessage('Selected time is no longer available.');
            }
          });
        }

        if (slots.isEmpty) {
          return const Text('No available times. Try another date or barber.');
        }

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: slots.map((time) {
            final selected = _selectedTime == time;

            return ChoiceChip(
              label: Text(_formatTime(time)),
              selected: selected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.primary,
              ),
              onSelected: _isSubmitting
                  ? null
                  : (value) {
                      setState(() {
                        _selectedTime = value ? time : null;
                      });
                    },
            );
          }).toList(),
        );
      },
    );
  }

  // APPOINTMENT SUMMARY

  Widget _summary() {
    final service = _selectedService;
    final time = _selectedTime;

    final end = time != null && service != null
        ? time.add(Duration(minutes: service.durationMinutes))
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Appointment Summary',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const Divider(height: 24),

            Text('Service: ${service?.name ?? 'Not selected'}'),

            Text('Barber: ${_selectedBarber?.name ?? 'Not selected'}'),

            Text(
              'Date: ${_selectedDate == null ? 'Not selected' : _formatDate(_selectedDate!)}',
            ),

            Text('Time: ${time == null ? 'Not selected' : _formatTime(time)}'),

            if (end != null) Text('End time: ${_formatTime(end)}'),

            const Divider(height: 24),

            Text(
              'Total: ${service == null ? '—' : '₱${service.price.toStringAsFixed(2)}'}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text('Payment at the barbershop only.'),
          ],
        ),
      ),
    );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    final canSubmit =
        _selectedService != null &&
        _selectedBarber != null &&
        _selectedDate != null &&
        _selectedTime != null &&
        !_isSubmitting;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(title: const Text('Book Appointment')),

      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),

            // Keep booking widgets mounted while scrolling.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR SELECTED BARBERSHOP',
                          style: TextStyle(color: AppColors.lightGreen),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          widget.shop.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          widget.shop.location,
                          style: const TextStyle(color: AppColors.lightGreen),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  _section('1. Select Service', _services()),

                  _section('2. Choose Barber', _barbers()),

                  _section(
                    '3. Select Date',
                    OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : _pickDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        _selectedDate == null
                            ? 'Choose Appointment Date'
                            : _formatDate(_selectedDate!),
                      ),
                    ),
                  ),

                  _section('4. Select Time', _timeSlots()),

                  _summary(),
                ],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.center,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: canSubmit ? _submitBooking : null,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    _isSubmitting ? 'Submitting...' : 'Request Appointment',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
