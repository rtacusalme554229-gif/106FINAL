import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String id;
  final String customerId;
  final String shopId;
  final String shopName;
  final String serviceId;
  final String serviceName;
  final String barberId;
  final String barberName;
  final DateTime appointmentDateTime;
  final double price;

  String status;

  final int? durationMinutes;
  final DateTime? endDateTime;
  final List<String> reservedSlotIds;

  // PHASE 14D: SIMULATED PAYMENT
  final String paymentStatus;
  final String paymentMethod;
  final double reservationFee;

  AppointmentModel({
    required this.id,
    required this.customerId,
    required this.shopId,
    required this.shopName,
    required this.serviceId,
    required this.serviceName,
    required this.barberId,
    required this.barberName,
    required this.appointmentDateTime,
    required this.price,
    this.status = 'pending',
    this.durationMinutes,
    this.endDateTime,
    this.reservedSlotIds = const [],
    this.paymentStatus = 'unpaid',
    this.paymentMethod = 'none',
    this.reservationFee = 0,
  });

  factory AppointmentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    final rawEndDateTime = data['endDateTime'];
    final rawReservedSlots = data['reservedSlotIds'];

    return AppointmentModel(
      id: document.id,
      customerId: data['customerId'] as String,
      shopId: data['shopId'] as String,
      shopName: data['shopName'] as String,
      serviceId: data['serviceId'] as String,
      serviceName: data['serviceName'] as String,
      barberId: data['barberId'] as String,
      barberName: data['barberName'] as String,
      appointmentDateTime: (data['appointmentDateTime'] as Timestamp).toDate(),
      price: (data['price'] as num).toDouble(),
      status: data['status'] as String? ?? 'pending',

      durationMinutes: data['durationMinutes'] is num
          ? (data['durationMinutes'] as num).toInt()
          : null,

      endDateTime: rawEndDateTime is Timestamp ? rawEndDateTime.toDate() : null,

      reservedSlotIds: rawReservedSlots is List
          ? rawReservedSlots.whereType<String>().toList()
          : const [],

      paymentStatus: data['paymentStatus'] as String? ?? 'unpaid',

      paymentMethod: data['paymentMethod'] as String? ?? 'none',

      reservationFee: data['reservationFee'] is num
          ? (data['reservationFee'] as num).toDouble()
          : 0,
    );
  }

  bool get isPaid => paymentStatus == 'paid' && paymentMethod == 'simulation';

  double get remainingBalance {
    if (!isPaid) return price;

    return (price - reservationFee).clamp(0.0, price).toDouble();
  }

  DateTime? get calculatedEndDateTime {
    if (endDateTime != null) {
      return endDateTime;
    }

    if (durationMinutes != null && durationMinutes! > 0) {
      return appointmentDateTime.add(Duration(minutes: durationMinutes!));
    }

    return null;
  }

  bool get occupiesTime {
    return status == 'pending' || status == 'approved';
  }

  bool get hasReservation {
    return reservedSlotIds.isNotEmpty;
  }

  bool get isPending => status == 'pending';

  bool get isApproved => status == 'approved';

  bool get isCompleted => status == 'completed';

  bool get isCancelled => status == 'cancelled';

  bool get isRejected => status == 'rejected';

  bool get isFinished {
    return isCompleted || isCancelled || isRejected;
  }

  bool get canComplete {
    final end = endDateTime;

    return isApproved && end != null && !DateTime.now().isBefore(end);
  }
}
