import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/booking_availability.dart';

class BookingSchedule extends StatefulWidget {
  final String shopId;
  final String barberId;
  final DateTime date;
  final DateTime? selectedTime;
  final int durationMinutes;
  final Stream<List<DateTime>> availableSlots;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<DateTime?> onTimeChanged;
  final bool enabled;

  const BookingSchedule({
    super.key,
    required this.shopId,
    required this.barberId,
    required this.date,
    required this.selectedTime,
    required this.durationMinutes,
    required this.availableSlots,
    required this.onDateChanged,
    required this.onTimeChanged,
    this.enabled = true,
  });

  @override
  State<BookingSchedule> createState() => _BookingScheduleState();
}

class _BookingScheduleState extends State<BookingSchedule> {
  late Stream<DocumentSnapshot<Map<String, dynamic>>> _barberStream;

  static const _unavailableColor = Color(0xFFC62828);
  static const _unavailableBackground = Color(0xFFFCE8E8);

  @override
  void initState() {
    super.initState();
    _loadBarber();
  }

  @override
  void didUpdateWidget(covariant BookingSchedule oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.barberId != widget.barberId ||
        oldWidget.shopId != widget.shopId) {
      _loadBarber();
    }
  }

  void _loadBarber() {
    _barberStream = FirebaseFirestore.instance
        .collection('barbershops')
        .doc(widget.shopId)
        .collection('barbers')
        .doc(widget.barberId)
        .snapshots();
  }

  DateTime get _today => DateUtils.dateOnly(DateTime.now());

  String _time(int minute) {
    return BookingAvailability.formatTime(
      DateTime(2026, 1, 1).add(Duration(minutes: minute)),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.date,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: 60)),
    );

    if (!mounted || picked == null) return;

    widget.onDateChanged(picked);
  }

  Widget _dates() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final dates = List.generate(
      7,
      (index) => _today.add(Duration(days: index)),
    );

    if (!dates.any((date) => DateUtils.isSameDay(date, widget.date))) {
      dates.add(widget.date);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Select Date',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton.icon(
              onPressed: widget.enabled ? _pickDate : null,
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Calendar'),
            ),
          ],
        ),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: dates.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final date = dates[index];

              final selected = DateUtils.isSameDay(date, widget.date);

              final color = selected ? Colors.white : AppColors.primary;

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: widget.enabled ? () => widget.onDateChanged(date) : null,
                child: Container(
                  width: 66,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        days[date.weekday - 1],
                        style: TextStyle(color: color),
                      ),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: color,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${date.month}/${date.year}',
                        style: TextStyle(color: color, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          MaterialLocalizations.of(context).formatFullDate(widget.date),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _notice(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _group(
    String title,
    List<DateTime> candidates,
    Set<DateTime> available,
  ) {
    if (candidates.isEmpty) {
      return const SizedBox.shrink();
    }

    final count = candidates.where(available.contains).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$count available',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: candidates.map((time) {
              final free =
                  available.contains(time) && time.isAfter(DateTime.now());

              final selected = free && widget.selectedTime == time;

              final background = !free
                  ? _unavailableBackground
                  : selected
                  ? AppColors.primary
                  : AppColors.lightGreen;

              final foreground = !free
                  ? _unavailableColor
                  : selected
                  ? Colors.white
                  : AppColors.primary;

              return Semantics(
                button: true,
                enabled: free && widget.enabled,
                selected: selected,
                label:
                    '${BookingAvailability.formatTime(time)}, '
                    '${free ? 'Available' : 'Unavailable'}',
                child: Material(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: free && widget.enabled
                        ? () => widget.onTimeChanged(selected ? null : time)
                        : null,
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: !free
                              ? _unavailableColor.withValues(alpha: 0.25)
                              : AppColors.primary.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            !free
                                ? Icons.block
                                : selected
                                ? Icons.check_circle
                                : Icons.schedule,
                            size: 16,
                            color: foreground,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            BookingAvailability.formatTime(time),
                            style: TextStyle(
                              color: foreground,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              decoration: free
                                  ? TextDecoration.none
                                  : TextDecoration.lineThrough,
                              decorationColor: foreground,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            !free
                                ? 'Unavailable'
                                : selected
                                ? 'Selected'
                                : 'Available',
                            style: TextStyle(color: foreground, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _schedule(Map<String, dynamic>? data, List<DateTime> slots) {
    if (data == null || data['isActive'] != true) {
      return _notice('This barber is currently unavailable.');
    }

    final rawSchedule = data['schedule'];

    if (rawSchedule is! Map) {
      return _notice('This barber has not configured a working schedule.');
    }

    final schedule = Map<String, dynamic>.from(rawSchedule);
    final days = schedule['workingDays'];

    if (days is! List || !days.contains(widget.date.weekday)) {
      return _notice('This barber is not working on the selected date.');
    }

    final opening = schedule['startMinute'];
    final closing = schedule['endMinute'];

    if (opening is! int ||
        closing is! int ||
        opening < 0 ||
        closing > 1440 ||
        opening >= closing ||
        widget.durationMinutes <= 0) {
      return _notice('Working schedule is unavailable.');
    }

    final hasBreak = schedule['hasBreak'] == true;
    final breakStart = schedule['breakStartMinute'];
    final breakEnd = schedule['breakEndMinute'];

    final available = slots
        .where((time) => time.isAfter(DateTime.now()))
        .toSet();

    final candidates = <DateTime>[];

    // Display all starting times within working hours.
    // Unavailable times remain visible but cannot be selected.
    for (
      int minute = opening;
      minute < closing;
      minute += BookingAvailability.slotIntervalMinutes
    ) {
      candidates.add(
        DateUtils.dateOnly(widget.date).add(Duration(minutes: minute)),
      );
    }

    final morning = candidates.where((time) => time.hour < 12).toList();

    final afternoon = candidates
        .where((time) => time.hour >= 12 && time.hour < 18)
        .toList();

    final evening = candidates.where((time) => time.hour >= 18).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Working hours: '
                '${_time(opening)} – ${_time(closing)}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (hasBreak && breakStart is int && breakEnd is int)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    'Break: ${_time(breakStart)} – '
                    '${_time(breakEnd)}',
                  ),
                ),
              const SizedBox(height: 5),
              Text(
                'Service duration: '
                '${widget.durationMinutes} minutes',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _legend(AppColors.lightGreen, 'Available'),
            _legend(_unavailableColor, 'Unavailable'),
            _legend(AppColors.primary, 'Selected'),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Red times cannot be booked due to existing '
          'appointments, breaks, past times, or insufficient '
          'time before closing.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),
        if (available.isEmpty) ...[
          _notice(
            'No available times for this service. '
            'Please choose another date or barber.',
          ),
          const SizedBox(height: 16),
        ],
        _group('Morning', morning, available),
        _group('Afternoon', afternoon, available),
        _group('Evening', evening, available),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _dates(),
        const SizedBox(height: 20),
        StreamBuilder<List<DateTime>>(
          stream: widget.availableSlots,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _notice(
                'Unable to load availability. '
                'Please select the date again.',
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting ||
                !snapshot.hasData) {
              return const LinearProgressIndicator();
            }

            final slots = snapshot.data!;
            final selected = widget.selectedTime;
            final stream = widget.availableSlots;

            if (selected != null &&
                (!slots.contains(selected) ||
                    !selected.isAfter(DateTime.now()))) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted &&
                    widget.enabled &&
                    widget.availableSlots == stream &&
                    widget.selectedTime == selected) {
                  widget.onTimeChanged(null);
                }
              });
            }

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _barberStream,
              builder: (context, barberSnapshot) {
                if (barberSnapshot.hasError) {
                  return _notice('Unable to load barber schedule.');
                }

                if (!barberSnapshot.hasData) {
                  return const LinearProgressIndicator();
                }

                return _schedule(barberSnapshot.data!.data(), slots);
              },
            );
          },
        ),
      ],
    );
  }
}
