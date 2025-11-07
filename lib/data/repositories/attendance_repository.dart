import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'attendance';

  // Get attendance by customer
  Stream<List<AttendanceModel>> getAttendanceByCustomer(String customerId) {
    return _firestore
        .collection(_collection)
        .where('customerId', isEqualTo: customerId)
        .orderBy('scheduledDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList());
  }

  // Get attendance by date range
  Stream<List<AttendanceModel>> getAttendanceByDateRange(
      DateTime startDate, DateTime endDate) {
    return _firestore
        .collection(_collection)
        .where('scheduledDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('scheduledDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('scheduledDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList());
  }

  // Get today's attendance
  Stream<List<AttendanceModel>> getTodayAttendance() {
    DateTime today = DateTime.now();
    DateTime startOfDay = DateTime(today.year, today.month, today.day);
    DateTime endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return getAttendanceByDateRange(startOfDay, endOfDay);
  }

  // Get scheduled sessions
  Stream<List<AttendanceModel>> getScheduledSessions() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: AttendanceStatus.scheduled.value)
        .orderBy('scheduledDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList());
  }

  // Add attendance
  Future<String> addAttendance(AttendanceModel attendance) async {
    try {
      DocumentReference ref = await _firestore
          .collection(_collection)
          .add(attendance.toFirestore());
      return ref.id;
    } catch (e) {
      throw Exception('Yoklama eklenemedi: $e');
    }
  }

  // Update attendance
  Future<void> updateAttendance(AttendanceModel attendance) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(attendance.id)
          .update(attendance.toFirestore());
    } catch (e) {
      throw Exception('Yoklama güncellenemedi: $e');
    }
  }

  // Mark as present
  Future<void> markAsPresent(String attendanceId) async {
    try {
      await _firestore.collection(_collection).doc(attendanceId).update({
        'status': AttendanceStatus.present.value,
        'actualDate': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Yoklama güncellenemedi: $e');
    }
  }

  // Mark as absent
  Future<void> markAsAbsent(String attendanceId, String? notes) async {
    try {
      await _firestore.collection(_collection).doc(attendanceId).update({
        'status': AttendanceStatus.absent.value,
        'notes': notes,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Yoklama güncellenemedi: $e');
    }
  }

  // Delete attendance
  Future<void> deleteAttendance(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Yoklama silinemedi: $e');
    }
  }

  // Get attendance statistics
  Future<Map<String, int>> getAttendanceStats(
      String customerId, DateTime startDate, DateTime endDate) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .where('scheduledDate',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('scheduledDate',
              isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      int present = 0;
      int absent = 0;
      int scheduled = 0;

      for (var doc in snapshot.docs) {
        AttendanceModel attendance = AttendanceModel.fromFirestore(doc);
        if (attendance.status == AttendanceStatus.present) {
          present++;
        } else if (attendance.status == AttendanceStatus.absent) {
          absent++;
        } else if (attendance.status == AttendanceStatus.scheduled) {
          scheduled++;
        }
      }

      return {
        'present': present,
        'absent': absent,
        'scheduled': scheduled,
        'total': snapshot.docs.length,
      };
    } catch (e) {
      throw Exception('İstatistikler alınamadı: $e');
    }
  }
}
