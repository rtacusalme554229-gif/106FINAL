import 'package:flutter/material.dart';

import '../../controllers/booking_controller.dart';
import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../models/service_model.dart';
import '../../models/barber_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/booking_availability.dart';

class BookingScreen extends StatefulWidget {
  final BarbershopModel shop;

  const BookingScreen({
    super.key,
    required this.shop,
  });

  @override
  State<BookingScreen> createState() =>
      _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final BookingController _bookingController =
      BookingController();

  final LiveShopController _shopController =
      LiveShopController();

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

    _servicesStream =
        _shopController.watchServices(widget.shop.id);

    _barbersStream =
        _shopController.watchActiveBarbers(widget.shop.id);
  }

  void _refreshAvailableSlots() {
    _selectedTime = null;

    final service = _selectedService;
    final barber = _selectedBarber;
    final date = _selectedDate;

    if (service == null ||
        barber == null ||
        date == null) {
      _availableSlotsStream = null;
      return;
    }

    _availableSlotsStream =
        _bookingController.watchAvailableSlots(
      shopId: widget.shop.id,
      barberId: barber.id,
      date: date,
      serviceDurationMinutes: service.durationMinutes,
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  Future<void> _pickDate() async {
    if (_isSubmitting) return;

    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(
        now.year,
        now.month,
        now.day,
      ),
      lastDate: now.add(
        const Duration(days: 60),
      ),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _selectedDate = picked;
      _refreshAvailableSlots();
    });
  }

  Future<void> _submitBooking() async {
    if (_isSubmitting) return;

    final service = _selectedService;
    final barber = _selectedBarber;
    final dateTime = _selectedTime;

    if (service == null ||
        barber == null ||
        _selectedDate == null ||
        dateTime == null) {
      _showMessage(
        'Please complete all booking details.',
      );
      return;
    }

    if (_bookingController.isSlotInPast(dateTime)) {
      _showMessage(
        'Please choose a future appointment time.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _bookingController.requestAppointment(
        shop: widget.shop,
        service: service,
        barber: barber,
        dateTime: dateTime,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text(
              'Booking Request Sent!',
            ),
            content: Text(
              'Your appointment has been saved!\n\n'
              'Service: ${service.name}\n'
              'Barber: ${barber.name}\n'
              'Date: ${_formatDate(dateTime)}\n'
              'Time: ${BookingAvailability.formatTime(dateTime)}\n'
              'Status: Pending\n\n'
              'Your request is waiting for approval.\n\n'
              'Payment will be made at the barbershop.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Done'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (error) {
      _showMessage(
        error.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      );

      if (mounted) {
        setState(() {
          _refreshAvailableSlots();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _serviceSelection() {
    return StreamBuilder<List<ServiceModel>>(
      stream: _servicesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Unable to load services: ${snapshot.error}',
          );
        }

        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final services = snapshot.data!;

        if (services.isEmpty) {
          return const Text('No services available.');
        }

        final selectedId = services.any(
          (service) =>
              service.id == _selectedService?.id,
        )
            ? _selectedService?.id
            : null;

        return RadioGroup<String>(
          groupValue: selectedId,
          onChanged: _isSubmitting
              ? (_) {}
              : (serviceId) {
                  if (serviceId == null) return;

                  final selected = services.firstWhere(
                    (service) =>
                        service.id == serviceId,
                  );

                  setState(() {
                    _selectedService = selected;
                    _refreshAvailableSlots();
                  });
                },
          child: Column(
            children: services.map((service) {
              return RadioListTile<String>(
                title: Text(service.name),
                subtitle: Text(
                  '${service.durationMinutes} min • '
                  '₱${service.price.toStringAsFixed(0)}',
                ),
                value: service.id,
                enabled: !_isSubmitting,
                activeColor: AppColors.primary,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _barberSelection() {
    return StreamBuilder<List<BarberModel>>(
      stream: _barbersStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Unable to load barbers: ${snapshot.error}',
          );
        }

        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final barbers = snapshot.data!;

        if (barbers.isEmpty) {
          return const Text(
            'No active barbers available.',
          );
        }

        final selectedId = barbers.any(
          (barber) =>
              barber.id == _selectedBarber?.id,
        )
            ? _selectedBarber?.id
            : null;

        return RadioGroup<String>(
          groupValue: selectedId,
          onChanged: _isSubmitting
              ? (_) {}
              : (barberId) {
                  if (barberId == null) return;

                  final selected = barbers.firstWhere(
                    (barber) => barber.id == barberId,
                  );

                  setState(() {
                    _selectedBarber = selected;
                    _refreshAvailableSlots();
                  });
                },
          child: Column(
            children: barbers.map((barber) {
              return RadioListTile<String>(
                title: Text(barber.name),
                subtitle: Text(barber.specialization),
                value: barber.id,
                enabled: !_isSubmitting,
                activeColor: AppColors.primary,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _timeSelection() {
    if (_selectedService == null) {
      return const Text(
        'Please select a service first.',
      );
    }

    if (_selectedBarber == null) {
      return const Text(
        'Please choose a barber first.',
      );
    }

    if (_selectedDate == null) {
      return const Text(
        'Please select a date first.',
      );
    }

    return StreamBuilder<List<DateTime>>(
      stream: _availableSlotsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Unable to load available times:\n'
            '${snapshot.error}',
            style: const TextStyle(
              color: Colors.red,
            ),
          );
        }

        if (snapshot.connectionState ==
                ConnectionState.waiting ||
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(
              vertical: 20,
            ),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        final slots = snapshot.data!;

        final selectedTime = _selectedTime;

        if (selectedTime != null &&
            !slots.any(
              (slot) =>
                  slot.isAtSameMomentAs(selectedTime),
            )) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) {
              if (!mounted) return;

              if (_selectedTime == selectedTime &&
                  !_isSubmitting) {
                setState(() {
                  _selectedTime = null;
                });

                _showMessage(
                  'The selected time is no longer available.',
                );
              }
            },
          );
        }

        if (slots.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.lightGreen,
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.event_busy_outlined,
                  size: 36,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 10),
                Text(
                  'No available times for this date.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Please try another date or barber.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${slots.length} available start times',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: slots.map((dateTime) {
                final selected =
                    _selectedTime != null &&
                    _selectedTime!
                        .isAtSameMomentAs(dateTime);

                return ChoiceChip(
                  label: Text(
                    BookingAvailability.formatTime(
                      dateTime,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppColors.lightGreen,
                  onSelected: _isSubmitting
                      ? null
                      : (isSelected) {
                          setState(() {
                            _selectedTime = isSelected
                                ? dateTime
                                : null;
                          });
                        },
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _bookingSummary() {
    final service = _selectedService;

    if (service == null) {
      return const SizedBox.shrink();
    }

    final endTime = _selectedTime?.add(
      Duration(
        minutes: service.durationMinutes,
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.lightGreen,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Booking Summary'),
          const SizedBox(height: 12),
          Text('Service: ${service.name}'),
          Text(
            'Barber: '
            '${_selectedBarber?.name ?? "Not selected"}',
          ),
          Text(
            'Date: '
            '${_selectedDate == null ? "Not selected" : _formatDate(_selectedDate!)}',
          ),
          Text(
            'Start Time: '
            '${_selectedTime == null ? "Not selected" : BookingAvailability.formatTime(_selectedTime!)}',
          ),
          Text(
            'End Time: '
            '${endTime == null ? "Not selected" : BookingAvailability.formatTime(endTime)}',
          ),
          Text(
            'Duration: ${service.durationMinutes} minutes',
          ),
          const SizedBox(height: 12),
          Text(
            'Total: '
            '₱${service.price.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Payment at barbershop only',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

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
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  widget.shop.name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose your service, barber, '
                  'and available schedule.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                _title('1. Select Service'),
                const SizedBox(height: 12),
                _serviceSelection(),
                const SizedBox(height: 25),
                _title('2. Choose Barber'),
                const SizedBox(height: 12),
                _barberSelection(),
                const SizedBox(height: 25),
                _title('3. Select Date'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed:
                      _isSubmitting ? null : _pickDate,
                  icon: const Icon(
                    Icons.calendar_month,
                  ),
                  label: Text(
                    _selectedDate == null
                        ? 'Choose Appointment Date'
                        : _formatDate(_selectedDate!),
                  ),
                ),
                const SizedBox(height: 25),
                _title('4. Select Time'),
                const SizedBox(height: 12),
                _timeSelection(),
                const SizedBox(height: 30),
                _bookingSummary(),
                const SizedBox(height: 25),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: ElevatedButton(
                onPressed:
                    canSubmit ? _submitBooking : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(17),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Request Appointment',
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}