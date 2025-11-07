import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final String customerId;
  final String? sessionPlanId;
  final double amount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final PaymentStatus status;
  final PaymentMethod? paymentMethod;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  PaymentModel({
    required this.id,
    required this.customerId,
    this.sessionPlanId,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    required this.status,
    this.paymentMethod,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isPaid => status == PaymentStatus.paid;
  bool get isOverdue =>
      status == PaymentStatus.pending && DateTime.now().isAfter(dueDate);

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      sessionPlanId: data['sessionPlanId'],
      amount: (data['amount'] ?? 0).toDouble(),
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      paidDate: data['paidDate'] != null
          ? (data['paidDate'] as Timestamp).toDate()
          : null,
      status: PaymentStatus.fromString(data['status'] ?? 'pending'),
      paymentMethod: data['paymentMethod'] != null
          ? PaymentMethod.fromString(data['paymentMethod'])
          : null,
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
      'amount': amount,
      'dueDate': Timestamp.fromDate(dueDate),
      'paidDate': paidDate != null ? Timestamp.fromDate(paidDate!) : null,
      'status': status.value,
      'paymentMethod': paymentMethod?.value,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  PaymentModel copyWith({
    String? id,
    String? customerId,
    String? sessionPlanId,
    double? amount,
    DateTime? dueDate,
    DateTime? paidDate,
    PaymentStatus? status,
    PaymentMethod? paymentMethod,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      sessionPlanId: sessionPlanId ?? this.sessionPlanId,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum PaymentStatus {
  pending('pending'),
  paid('paid'),
  cancelled('cancelled'),
  refunded('refunded');

  final String value;
  const PaymentStatus(this.value);

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'Bekliyor';
      case PaymentStatus.paid:
        return 'Ödendi';
      case PaymentStatus.cancelled:
        return 'İptal';
      case PaymentStatus.refunded:
        return 'İade';
    }
  }
}

enum PaymentMethod {
  cash('cash'),
  creditCard('creditCard'),
  bankTransfer('bankTransfer'),
  other('other');

  final String value;
  const PaymentMethod(this.value);

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }

  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Nakit';
      case PaymentMethod.creditCard:
        return 'Kredi Kartı';
      case PaymentMethod.bankTransfer:
        return 'Havale/EFT';
      case PaymentMethod.other:
        return 'Diğer';
    }
  }
}
