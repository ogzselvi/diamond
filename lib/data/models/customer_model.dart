import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerModel {
  final String id;
  final String firstName;
  final String lastName;
  final String tcNumber;
  final String phoneNumber;
  final String? email;
  final Gender gender;
  final String? address;
  final DateTime? birthDate;
  final DateTime registrationDate;
  final CustomerStatus status;
  final String? notes;
  final DateTime? updatedAt;

  CustomerModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.tcNumber,
    required this.phoneNumber,
    this.email,
    required this.gender,
    this.address,
    this.birthDate,
    required this.registrationDate,
    required this.status,
    this.notes,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory CustomerModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return CustomerModel(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      tcNumber: data['tcNumber'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      email: data['email'],
      gender: Gender.fromString(data['gender'] ?? 'other'),
      address: data['address'],
      birthDate: data['birthDate'] != null
          ? (data['birthDate'] as Timestamp).toDate()
          : null,
      registrationDate: (data['registrationDate'] as Timestamp).toDate(),
      status: CustomerStatus.fromString(data['status'] ?? 'active'),
      notes: data['notes'],
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'tcNumber': tcNumber,
      'phoneNumber': phoneNumber,
      'email': email,
      'gender': gender.value,
      'address': address,
      'birthDate': birthDate != null ? Timestamp.fromDate(birthDate!) : null,
      'registrationDate': Timestamp.fromDate(registrationDate),
      'status': status.value,
      'notes': notes,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  CustomerModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? tcNumber,
    String? phoneNumber,
    String? email,
    Gender? gender,
    String? address,
    DateTime? birthDate,
    DateTime? registrationDate,
    CustomerStatus? status,
    String? notes,
    DateTime? updatedAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      tcNumber: tcNumber ?? this.tcNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      birthDate: birthDate ?? this.birthDate,
      registrationDate: registrationDate ?? this.registrationDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum Gender {
  male('male'),
  female('female'),
  other('other');

  final String value;
  const Gender(this.value);

  static Gender fromString(String value) {
    return Gender.values.firstWhere(
      (e) => e.value == value,
      orElse: () => Gender.other,
    );
  }

  String get displayName {
    switch (this) {
      case Gender.male:
        return 'Erkek';
      case Gender.female:
        return 'Kadın';
      case Gender.other:
        return 'Diğer';
    }
  }
}

enum CustomerStatus {
  active('active'),
  inactive('inactive'),
  suspended('suspended');

  final String value;
  const CustomerStatus(this.value);

  static CustomerStatus fromString(String value) {
    return CustomerStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CustomerStatus.active,
    );
  }

  String get displayName {
    switch (this) {
      case CustomerStatus.active:
        return 'Aktif';
      case CustomerStatus.inactive:
        return 'Pasif';
      case CustomerStatus.suspended:
        return 'Askıda';
    }
  }
}
