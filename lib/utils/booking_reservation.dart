
class BookingReservation {
  static const int slotMinutes = 15;

  static String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year$month$day';
  }

  static String timeKey(DateTime dateTime) {
    final hour =
        dateTime.hour.toString().padLeft(2, '0');

    final minute =
        dateTime.minute.toString().padLeft(2, '0');

    return '$hour$minute';
  }

  static String dayDocumentId({
    required String barberId,
    required DateTime date,
  }) {
    return '${barberId}_${dateKey(date)}';
  }

  static bool isValidStartTime(DateTime start) {
    return start.minute % slotMinutes == 0 &&
        start.second == 0 &&
        start.millisecond == 0 &&
        start.microsecond == 0;
  }

  static int requiredSlotCount(int durationMinutes) {
    if (durationMinutes < 5 ||
        durationMinutes > 480) {
      throw ArgumentError(
        'Service duration must be between '
        '5 and 480 minutes.',
      );
    }

    return (durationMinutes + slotMinutes - 1) ~/
        slotMinutes;
  }

  static List<String> requiredSlots({
    required DateTime start,
    required int durationMinutes,
  }) {
    if (!isValidStartTime(start)) {
      throw ArgumentError(
        'Appointments must start on a '
        '15-minute interval.',
      );
    }

    final count = requiredSlotCount(
      durationMinutes,
    );

    final result = <String>[];

    for (var index = 0; index < count; index++) {
      final slotStart = start.add(
        Duration(
          minutes: index * slotMinutes,
        ),
      );

      if (slotStart.year != start.year ||
          slotStart.month != start.month ||
          slotStart.day != start.day) {
        throw ArgumentError(
          'Appointments cannot cross midnight.',
        );
      }

      result.add(timeKey(slotStart));
    }

    return result;
  }

  static DateTime endTime({
    required DateTime start,
    required int durationMinutes,
  }) {
    requiredSlotCount(durationMinutes);

    return start.add(
      Duration(minutes: durationMinutes),
    );
  }

  static bool hasConflict({
    required Map<String, dynamic> occupiedSlots,
    required List<String> requestedSlots,
  }) {
    return requestedSlots.any(
      occupiedSlots.containsKey,
    );
  }

  static Map<String, dynamic> reserveSlots({
    required Map<String, dynamic> existingSlots,
    required List<String> requestedSlots,
    required String appointmentId,
  }) {
    if (appointmentId.isEmpty) {
      throw ArgumentError(
        'Appointment ID cannot be empty.',
      );
    }

    if (requestedSlots.toSet().length !=
        requestedSlots.length) {
      throw ArgumentError(
        'Duplicate reservation slots detected.',
      );
    }

    if (hasConflict(
      occupiedSlots: existingSlots,
      requestedSlots: requestedSlots,
    )) {
      throw StateError(
        'One or more requested slots '
        'are already occupied.',
      );
    }

    final updated = Map<String, dynamic>.from(
      existingSlots,
    );

    for (final slot in requestedSlots) {
      updated[slot] = appointmentId;
    }

    return updated;
  }

  static Map<String, dynamic> releaseSlots({
    required Map<String, dynamic> existingSlots,
    required List<String> reservedSlots,
    required String appointmentId,
  }) {
    final updated = Map<String, dynamic>.from(
      existingSlots,
    );

    for (final slot in reservedSlots) {
      if (updated[slot] != appointmentId) {
        throw StateError(
          'Reservation ownership mismatch '
          'for slot $slot.',
        );
      }
    }

    for (final slot in reservedSlots) {
      updated.remove(slot);
    }

    return updated;
  }
}
