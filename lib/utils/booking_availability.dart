
class BookingInterval {
  final DateTime start;
  final DateTime end;

  const BookingInterval({
    required this.start,
    required this.end,
  });

  bool overlaps(BookingInterval other) {
    return start.isBefore(other.end) &&
        end.isAfter(other.start);
  }
}

class BookingAvailability {
  static const int slotIntervalMinutes = 15;

  static List<DateTime> calculateAvailableSlots({
    required DateTime date,
    required Map<String, dynamic>? schedule,
    required int serviceDurationMinutes,
    required List<BookingInterval> occupiedIntervals,
    DateTime? currentTime,
  }) {
    if (schedule == null ||
        serviceDurationMinutes <= 0) {
      return [];
    }

    final now = currentTime ?? DateTime.now();

    final rawDays = schedule['workingDays'];

    if (rawDays is! List) {
      return [];
    }

    final workingDays = rawDays
        .whereType<int>()
        .toSet();

    if (!workingDays.contains(date.weekday)) {
      return [];
    }

    final opening = schedule['startMinute'];
    final closing = schedule['endMinute'];

    if (opening is! int || closing is! int) {
      return [];
    }

    if (opening < 0 ||
        closing > 1440 ||
        opening >= closing) {
      return [];
    }

    final hasBreak =
        schedule['hasBreak'] == true;

    final breakStart =
        schedule['breakStartMinute'] as int? ?? 0;

    final breakEnd =
        schedule['breakEndMinute'] as int? ?? 0;

    final results = <DateTime>[];

    for (
      int minute = opening;
      minute + serviceDurationMinutes <= closing;
      minute += slotIntervalMinutes
    ) {
      final start = DateTime(
        date.year,
        date.month,
        date.day,
      ).add(Duration(minutes: minute));

      final end = start.add(
        Duration(minutes: serviceDurationMinutes),
      );

      if (!start.isAfter(now)) {
        continue;
      }

      if (hasBreak) {
        final startsBeforeBreak =
            minute < breakEnd;

        final endsAfterBreakStarts =
            minute + serviceDurationMinutes >
                breakStart;

        if (startsBeforeBreak &&
            endsAfterBreakStarts) {
          continue;
        }
      }

      final requestedInterval = BookingInterval(
        start: start,
        end: end,
      );

      final conflicts = occupiedIntervals.any(
        (occupied) =>
            requestedInterval.overlaps(occupied),
      );

      if (!conflicts) {
        results.add(start);
      }
    }

    return results;
  }

  static List<DateTime> intervalStarts({
    required DateTime start,
    required int durationMinutes,
  }) {
    if (durationMinutes <= 0) {
      return [];
    }

    final intervals = <DateTime>[];

    final end = start.add(
      Duration(minutes: durationMinutes),
    );

    var cursor = start;

    while (cursor.isBefore(end)) {
      intervals.add(cursor);

      cursor = cursor.add(
        const Duration(
          minutes: slotIntervalMinutes,
        ),
      );
    }

    return intervals;
  }

  static String formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0
        ? 12
        : dateTime.hour % 12;

    final minute = dateTime.minute
        .toString()
        .padLeft(2, '0');

    final period =
        dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }
}
