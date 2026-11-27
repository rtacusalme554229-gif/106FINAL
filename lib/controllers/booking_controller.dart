
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/appointment_model.dart';
import '../models/barbershop_model.dart';
import '../models/service_model.dart';
import '../models/barber_model.dart';
import '../utils/booking_availability.dart';
import '../utils/booking_reservation.dart';

class BookingController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static const int slotIntervalMinutes = 15;

  User get _currentUser {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    return user;
  }

  Stream<List<AppointmentModel>> getAppointments() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('appointments')
        .where('customerId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      final appointments = snapshot.docs
          .map(AppointmentModel.fromFirestore)
          .toList();

      appointments.sort(
        (a, b) => b.appointmentDateTime
            .compareTo(a.appointmentDateTime),
      );

      return appointments;
    });
  }

  bool isSlotInPast(DateTime dateTime) {
    return !dateTime.isAfter(DateTime.now());
  }

  DocumentReference<Map<String, dynamic>>
      _reservationReference({
    required String shopId,
    required String barberId,
    required DateTime date,
  }) {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('bookingDays')
        .doc(
          BookingReservation.dayDocumentId(
            barberId: barberId,
            date: date,
          ),
        );
  }

  Map<String, dynamic> _readSlots(
    Map<String, dynamic>? data,
  ) {
    final raw = data?['slots'];

    if (raw is! Map) {
      return {};
    }

    return Map<String, dynamic>.from(raw);
  }

  Map<String, dynamic>? _scheduleFrom(
    Map<String, dynamic>? barberData,
  ) {
    final schedule = barberData?['schedule'];

    if (schedule is Map) {
      return Map<String, dynamic>.from(schedule);
    }

    return null;
  }

  bool _fitsWorkingSchedule({
    required DateTime start,
    required int durationMinutes,
    required Map<String, dynamic>? schedule,
  }) {
    if (schedule == null) {
      return false;
    }

    final available =
        BookingAvailability.calculateAvailableSlots(
      date: start,
      schedule: schedule,
      serviceDurationMinutes: durationMinutes,
      occupiedIntervals: const [],
    );

    return available.any(
      (candidate) =>
          candidate.isAtSameMomentAs(start),
    );
  }

  Stream<List<DateTime>> watchAvailableSlots({
    required String shopId,
    required String barberId,
    required DateTime date,
    required int serviceDurationMinutes,
  }) {
    final barberRef = _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('barbers')
        .doc(barberId);

    final bookingDayRef = _reservationReference(
      shopId: shopId,
      barberId: barberId,
      date: date,
    );

    late StreamController<List<DateTime>> controller;

    StreamSubscription<
        DocumentSnapshot<Map<String, dynamic>>>?
        barberSubscription;

    StreamSubscription<
        DocumentSnapshot<Map<String, dynamic>>>?
        daySubscription;

    DocumentSnapshot<Map<String, dynamic>>?
        barberSnapshot;

    DocumentSnapshot<Map<String, dynamic>>?
        bookingDaySnapshot;

    void emitAvailableSlots() {
      if (barberSnapshot == null ||
          bookingDaySnapshot == null ||
          controller.isClosed) {
        return;
      }

      final barberData = barberSnapshot!.data();

      if (barberData?['isActive'] != true) {
        controller.add([]);
        return;
      }

      final schedule = _scheduleFrom(barberData);

      if (schedule == null) {
        controller.add([]);
        return;
      }

      final reservationData =
          bookingDaySnapshot!.data();

      if (bookingDaySnapshot!.exists &&
          reservationData?['ready'] != true) {
        controller.add([]);
        return;
      }

      final occupiedSlots =
          _readSlots(reservationData);

      final occupiedIntervals =
          <BookingInterval>[];

      for (final key in occupiedSlots.keys) {
        if (key.length != 4) {
          continue;
        }

        final hour =
            int.tryParse(key.substring(0, 2));

        final minute =
            int.tryParse(key.substring(2, 4));

        if (hour == null ||
            minute == null ||
            hour < 0 ||
            hour > 23 ||
            minute < 0 ||
            minute > 59) {
          continue;
        }

        final start = DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );

        occupiedIntervals.add(
          BookingInterval(
            start: start,
            end: start.add(
              const Duration(
                minutes: slotIntervalMinutes,
              ),
            ),
          ),
        );
      }

      final availableSlots =
          BookingAvailability.calculateAvailableSlots(
        date: date,
        schedule: schedule,
        serviceDurationMinutes:
            serviceDurationMinutes,
        occupiedIntervals: occupiedIntervals,
      );

      controller.add(availableSlots);
    }

    controller = StreamController<List<DateTime>>(
      onListen: () {
        barberSubscription =
            barberRef.snapshots().listen(
          (snapshot) {
            barberSnapshot = snapshot;
            emitAvailableSlots();
          },
          onError: controller.addError,
        );

        daySubscription =
            bookingDayRef.snapshots().listen(
          (snapshot) {
            bookingDaySnapshot = snapshot;
            emitAvailableSlots();
          },
          onError: controller.addError,
        );
      },
      onCancel: () async {
        await barberSubscription?.cancel();
        await daySubscription?.cancel();
      },
    );

    return controller.stream;
  }

  Future<bool> isSlotTaken({
    required String shopId,
    required String barberId,
    required DateTime dateTime,
  }) async {
    _currentUser;

    final reservationRef = _reservationReference(
      shopId: shopId,
      barberId: barberId,
      date: dateTime,
    );

    final snapshot = await reservationRef.get();

    final data = snapshot.data();

    if (snapshot.exists &&
        data?['ready'] != true) {
      return true;
    }

    final slots = _readSlots(data);

    return slots.containsKey(
      BookingReservation.timeKey(dateTime),
    );
  }

  Future<void> requestAppointment({
    required BarbershopModel shop,
    required ServiceModel service,
    required BarberModel barber,
    required DateTime dateTime,
  }) async {
    final user = _currentUser;

    if (isSlotInPast(dateTime)) {
      throw Exception(
        'Please choose a future appointment time.',
      );
    }

    if (!BookingReservation.isValidStartTime(
      dateTime,
    )) {
      throw Exception(
        'Please choose a valid 15-minute time slot.',
      );
    }

    final shopRef = _firestore
        .collection('barbershops')
        .doc(shop.id);

    final serviceRef = shopRef
        .collection('services')
        .doc(service.id);

    final barberRef = shopRef
        .collection('barbers')
        .doc(barber.id);

    final reservationRef = _reservationReference(
      shopId: shop.id,
      barberId: barber.id,
      date: dateTime,
    );

    final appointmentRef = _firestore
        .collection('appointments')
        .doc();

    await _firestore.runTransaction(
      (transaction) async {
        // Read all documents before writing.

        final shopSnapshot =
            await transaction.get(shopRef);

        final serviceSnapshot =
            await transaction.get(serviceRef);

        final barberSnapshot =
            await transaction.get(barberRef);

        final reservationSnapshot =
            await transaction.get(reservationRef);

        final shopData = shopSnapshot.data();
        final serviceData = serviceSnapshot.data();
        final barberData = barberSnapshot.data();

        if (!shopSnapshot.exists ||
            shopData?['approvalStatus'] !=
                'approved') {
          throw Exception(
            'This barbershop is not available '
            'for booking.',
          );
        }

        if (!serviceSnapshot.exists) {
          throw Exception(
            'This service is no longer available.',
          );
        }

        if (!barberSnapshot.exists ||
            barberData?['isActive'] != true) {
          throw Exception(
            'This barber is currently unavailable.',
          );
        }

        final duration =
            serviceData?['durationMinutes'];

        if (duration is! int ||
            duration < 5 ||
            duration > 480) {
          throw Exception(
            'This service has an invalid duration.',
          );
        }

        final schedule =
            _scheduleFrom(barberData);

        if (!_fitsWorkingSchedule(
          start: dateTime,
          durationMinutes: duration,
          schedule: schedule,
        )) {
          throw Exception(
            'This time is outside the barber’s '
            'working schedule or overlaps a break.',
          );
        }

        final reservationData =
            reservationSnapshot.data();

        if (reservationSnapshot.exists &&
            reservationData?['ready'] != true) {
          throw Exception(
            'This booking date is unavailable.',
          );
        }

        final requiredSlots =
            BookingReservation.requiredSlots(
          start: dateTime,
          durationMinutes: duration,
        );

        final existingSlots =
            _readSlots(reservationData);

        // Prevent overlapping appointments.

        if (BookingReservation.hasConflict(
          occupiedSlots: existingSlots,
          requestedSlots: requiredSlots,
        )) {
          throw Exception(
            'This time has already been booked. '
            'Please choose another available time.',
          );
        }

        final updatedSlots =
            BookingReservation.reserveSlots(
          existingSlots: existingSlots,
          requestedSlots: requiredSlots,
          appointmentId: appointmentRef.id,
        );

        final endDateTime =
            BookingReservation.endTime(
          start: dateTime,
          durationMinutes: duration,
        );

        final price =
            (serviceData!['price'] as num)
                .toDouble();

        // Automatically create or update
        // the barber's reservation day.

        transaction.set(reservationRef, {
          'ready': true,
          'lastAppointmentId': appointmentRef.id,
          'slots': updatedSlots,
          'updatedAt':
              FieldValue.serverTimestamp(),
        });

        // Save the appointment in the
        // same atomic transaction.

        transaction.set(appointmentRef, {
          'customerId': user.uid,
          'shopId': shop.id,
          'shopName': shopData!['shopName'],
          'serviceId': service.id,
          'serviceName': serviceData['name'],
          'barberId': barber.id,
          'barberName': barberData!['name'],
          'appointmentDateTime':
              Timestamp.fromDate(dateTime),
          'durationMinutes': duration,
          'endDateTime':
              Timestamp.fromDate(endDateTime),
          'reservedSlotIds': requiredSlots,
          'price': price,
          'status': 'pending',
          'createdAt':
              FieldValue.serverTimestamp(),
        });
      },
    );
  }

  Future<void> cancelBooking(
    String appointmentId,
  ) async {
    final user = _currentUser;

    final appointmentRef = _firestore
        .collection('appointments')
        .doc(appointmentId);

    await _firestore.runTransaction(
      (transaction) async {
        final appointmentSnapshot =
            await transaction.get(appointmentRef);

        if (!appointmentSnapshot.exists) {
          throw Exception(
            'Appointment no longer exists.',
          );
        }

        final appointment =
            AppointmentModel.fromFirestore(
          appointmentSnapshot,
        );

        if (appointment.customerId != user.uid) {
          throw Exception(
            'You cannot cancel this appointment.',
          );
        }

        if (appointment.status != 'pending') {
          throw Exception(
            'Only pending appointments '
            'can be cancelled.',
          );
        }

        if (!appointment.hasReservation) {
          transaction.update(appointmentRef, {
            'status': 'cancelled',
          });

          return;
        }

        final reservationRef =
            _reservationReference(
          shopId: appointment.shopId,
          barberId: appointment.barberId,
          date: appointment.appointmentDateTime,
        );

        final reservationSnapshot =
            await transaction.get(reservationRef);

        if (!reservationSnapshot.exists) {
          throw Exception(
            'Booking reservation was not found.',
          );
        }

        final existingSlots = _readSlots(
          reservationSnapshot.data(),
        );

        final updatedSlots =
            BookingReservation.releaseSlots(
          existingSlots: existingSlots,
          reservedSlots:
              appointment.reservedSlotIds,
          appointmentId: appointment.id,
        );

        // Release the reserved time.

        transaction.update(reservationRef, {
          'lastAppointmentId': appointment.id,
          'slots': updatedSlots,
          'updatedAt':
              FieldValue.serverTimestamp(),
        });

        // Cancel the appointment.

        transaction.update(appointmentRef, {
          'status': 'cancelled',
        });
      },
    );
  }
}
