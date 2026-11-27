
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class BarberScheduleScreen extends StatefulWidget {
  final String shopId;
  final String barberId;
  final String barberName;

  const BarberScheduleScreen({
    super.key,
    required this.shopId,
    required this.barberId,
    required this.barberName,
  });

  @override
  State<BarberScheduleScreen> createState() =>
      _BarberScheduleScreenState();
}

class _BarberScheduleScreenState
    extends State<BarberScheduleScreen> {
  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final Set<int> _days = {1, 2, 3, 4, 5, 6};

  int _startMinute = 9 * 60;
  int _endMinute = 17 * 60;
  int _breakStartMinute = 12 * 60;
  int _breakEndMinute = 13 * 60;

  bool _hasBreak = true;
  bool _loading = true;
  bool _saving = false;

  DocumentReference<Map<String, dynamic>> get _barberRef =>
      FirebaseFirestore.instance
          .collection('barbershops')
          .doc(widget.shopId)
          .collection('barbers')
          .doc(widget.barberId);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final snapshot = await _barberRef.get();

      if (!snapshot.exists) {
        throw Exception('Barber no longer exists.');
      }

      final schedule = snapshot.data()?['schedule'];

      if (schedule is Map) {
        final days = schedule['workingDays'];

        if (days is List) {
          _days
            ..clear()
            ..addAll(days.whereType<int>());
        }

        _startMinute =
            schedule['startMinute'] as int? ?? _startMinute;
        _endMinute =
            schedule['endMinute'] as int? ?? _endMinute;
        _hasBreak =
            schedule['hasBreak'] as bool? ?? _hasBreak;
        _breakStartMinute =
            schedule['breakStartMinute'] as int? ??
                _breakStartMinute;
        _breakEndMinute =
            schedule['breakEndMinute'] as int? ??
                _breakEndMinute;
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to load schedule: $error'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _formatMinute(int minutes) {
    final hour = minutes ~/ 60;
    final minute =
        (minutes % 60).toString().padLeft(2, '0');
    final displayHour =
        hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:$minute '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  Future<void> _pickTime({
    required int current,
    required ValueChanged<int> onPick,
  }) async {
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current ~/ 60,
        minute: current % 60,
      ),
    );

    if (result == null || !mounted) return;

    final minutes = result.hour * 60 + result.minute;

    if (minutes % 15 != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please choose a time at a 15-minute interval.',
          ),
        ),
      );
      return;
    }

    setState(() => onPick(minutes));
  }

  Widget _timeField(
    String label,
    int value,
    ValueChanged<int> onPick,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: OutlinedButton(
        onPressed: _saving
            ? null
            : () => _pickTime(
                  current: value,
                  onPick: onPick,
                ),
        child: Text(_formatMinute(value)),
      ),
    );
  }

  Future<void> _save() async {
    if (_saving) return;

    if (_days.isEmpty) {
      _showError('Choose at least one working day.');
      return;
    }

    if (_startMinute >= _endMinute) {
      _showError(
        'Closing time must be after opening time.',
      );
      return;
    }

    if (_hasBreak &&
        !(_startMinute < _breakStartMinute &&
            _breakStartMinute < _breakEndMinute &&
            _breakEndMinute < _endMinute)) {
      _showError(
        'The break must fit strictly inside working hours.',
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final days = _days.toList()..sort();

      await _barberRef.update({
        'schedule': {
          'workingDays': days,
          'startMinute': _startMinute,
          'endMinute': _endMinute,
          'hasBreak': _hasBreak,
          'breakStartMinute': _breakStartMinute,
          'breakEndMinute': _breakEndMinute,
        },
      });

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (error) {
      _showError('Unable to save schedule: $error');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${widget.barberName} Schedule'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Working Days',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                ...List.generate(7, (index) {
                  final day = index + 1;

                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_dayNames[index]),
                    value: _days.contains(day),
                    activeColor: AppColors.primary,
                    onChanged: _saving
                        ? null
                        : (selected) {
                            setState(() {
                              if (selected == true) {
                                _days.add(day);
                              } else {
                                _days.remove(day);
                              }
                            });
                          },
                  );
                }),

                const Divider(height: 32),

                const Text(
                  'Working Hours',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                _timeField(
                  'Opening time',
                  _startMinute,
                  (value) => _startMinute = value,
                ),

                _timeField(
                  'Closing time',
                  _endMinute,
                  (value) => _endMinute = value,
                ),

                const Divider(height: 32),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Scheduled Break'),
                  subtitle: const Text(
                    'Customers will not be able to book '
                    'during this period.',
                  ),
                  value: _hasBreak,
                  activeThumbColor: AppColors.primary,
                  onChanged: _saving
                      ? null
                      : (value) {
                          setState(() => _hasBreak = value);
                        },
                ),

                if (_hasBreak) ...[
                  _timeField(
                    'Break starts',
                    _breakStartMinute,
                    (value) =>
                        _breakStartMinute = value,
                  ),
                  _timeField(
                    'Break ends',
                    _breakEndMinute,
                    (value) =>
                        _breakEndMinute = value,
                  ),
                ],

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    _saving
                        ? 'Saving...'
                        : 'Save Working Schedule',
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Schedule times use the barbershop’s '
                  'local time. Existing appointments '
                  'are not changed by editing a schedule.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
    );
  }
}
