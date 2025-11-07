import 'package:cloud_firestore/cloud_firestore.dart';

class SessionPlanModel {
  final String id;
  final String customerId;
  final DateTime startDate;
  final DateTime endDate;
  final List<WeeklySession> weeklySessions;
  final int totalSessions;
  final SessionPlanStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SessionPlanModel({
    required this.id,
    required this.customerId,
    required this.startDate,
    required this.endDate,
    required this.weeklySessions,
    required this.totalSessions,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory SessionPlanModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return SessionPlanModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      weeklySessions: (data['weeklySessions'] as List<dynamic>)
          .map((e) => WeeklySession.fromMap(e as Map<String, dynamic>))
          .toList(),
      totalSessions: data['totalSessions'] ?? 0,
      status: SessionPlanStatus.fromString(data['status'] ?? 'active'),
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
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'weeklySessions': weeklySessions.map((e) => e.toMap()).toList(),
      'totalSessions': totalSessions,
      'status': status.value,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}

class WeeklySession {
  final DayOfWeek dayOfWeek;
  final TimeOfDayModel startTime;
  final TimeOfDayModel endTime;

  WeeklySession({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory WeeklySession.fromMap(Map<String, dynamic> map) {
    return WeeklySession(
      dayOfWeek: DayOfWeek.fromInt(map['dayOfWeek'] ?? 1),
      startTime: TimeOfDayModel.fromMap(map['startTime']),
      endTime: TimeOfDayModel.fromMap(map['endTime']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dayOfWeek': dayOfWeek.value,
      'startTime': startTime.toMap(),
      'endTime': endTime.toMap(),
    };
  }
}

class TimeOfDayModel {
  final int hour;
  final int minute;

  TimeOfDayModel({required this.hour, required this.minute});

  factory TimeOfDayModel.fromMap(Map<String, dynamic> map) {
    return TimeOfDayModel(
      hour: map['hour'] ?? 0,
      minute: map['minute'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hour': hour,
      'minute': minute,
    };
  }

  String get displayTime {
    String hourStr = hour.toString().padLeft(2, '0');
    String minuteStr = minute.toString().padLeft(2, '0');
    return '$hourStr:$minuteStr';
  }
}

enum DayOfWeek {
  monday(1, 'Pazartesi'),
  tuesday(2, 'Salı'),
  wednesday(3, 'Çarşamba'),
  thursday(4, 'Perşembe'),
  friday(5, 'Cuma'),
  saturday(6, 'Cumartesi'),
  sunday(7, 'Pazar');

  final int value;
  final String displayName;
  const DayOfWeek(this.value, this.displayName);

  static DayOfWeek fromInt(int value) {
    return DayOfWeek.values.firstWhere(
      (e) => e.value == value,
      orElse: () => DayOfWeek.monday,
    );
  }
}

enum SessionPlanStatus {
  active('active'),
  completed('completed'),
  cancelled('cancelled');

  final String value;
  const SessionPlanStatus(this.value);

  static SessionPlanStatus fromString(String value) {
    return SessionPlanStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SessionPlanStatus.active,
    );
  }

  String get displayName {
    switch (this) {
      case SessionPlanStatus.active:
        return 'Aktif';
      case SessionPlanStatus.completed:
        return 'Tamamlandı';
      case SessionPlanStatus.cancelled:
        return 'İptal';
    }
  }
}
