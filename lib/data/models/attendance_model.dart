import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String id;
  final String customerId;
  final String sessionPlanId;
  final DateTime scheduledDate;
  final DateTime? actualDate;
  final AttendanceStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  AttendanceModel({
    required this.id,
    required this.customerId,
    required this.sessionPlanId,
    required this.scheduledDate,
    this.actualDate,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  bool get wasPresent => status == AttendanceStatus.present;
  bool get wasAbsent => status == AttendanceStatus.absent;
  bool get isScheduled => status == AttendanceStatus.scheduled;

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      sessionPlanId: data['sessionPlanId'] ?? '',
      scheduledDate: (data['scheduledDate'] as Timestamp).toDate(),
      actualDate: data['actualDate'] != null
          ? (data['actualDate'] as Timestamp).toDate()
          : null,
      status: AttendanceStatus.fromString(data['status'] ?? 'scheduled'),
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerId': customerId,
      'sessionPlanId': sessionPlanId,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'actualDate': actualDate != null ? Timestamp.fromDate(actualDate!) : null,
      'status': status.value,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  AttendanceModel copyWith({
    String? id,
    String? customerId,
    String? sessionPlanId,
    DateTime? scheduledDate,
    DateTime? actualDate,
    AttendanceStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      sessionPlanId: sessionPlanId ?? this.sessionPlanId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      actualDate: actualDate ?? this.actualDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum AttendanceStatus {
  scheduled('scheduled'),
  present('present'),
  absent('absent'),
  cancelled('cancelled'),
  rescheduled('rescheduled');

  final String value;
  const AttendanceStatus(this.value);

  static AttendanceStatus fromString(String value) {
    return AttendanceStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AttendanceStatus.scheduled,
    );
  }

  String get displayName {
    switch (this) {
      case AttendanceStatus.scheduled:
        return 'Planlandı';
      case AttendanceStatus.present:
        return 'Geldi';
      case AttendanceStatus.absent:
        return 'Gelmedi';
      case AttendanceStatus.cancelled:
        return 'İptal';
      case AttendanceStatus.rescheduled:
        return 'Ertelendi';
    }
  }
}
