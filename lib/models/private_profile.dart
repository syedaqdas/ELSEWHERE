import 'app_user.dart';

/// Strictly on-device private date-of-birth record.
/// Never transmitted off the device in standalone mode.
class PrivateProfile {
  const PrivateProfile({
    required this.uid,
    required this.email,
    required this.dateOfBirthIso,
    required this.birthMonthDay,
    required this.adultConfirmed,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String email;
  final String dateOfBirthIso;
  final String birthMonthDay;
  final bool adultConfirmed;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'dateOfBirth': dateOfBirthIso,
      'birthMonthDay': birthMonthDay,
      'adultConfirmed': adultConfirmed,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory PrivateProfile.fromMap(Map<String, dynamic> map) {
    return PrivateProfile(
      uid: map['uid'] as String? ?? '',
      email: map['email'] as String? ?? '',
      dateOfBirthIso: map['dateOfBirth'] as String? ?? '',
      birthMonthDay: map['birthMonthDay'] as String? ?? '',
      adultConfirmed: map['adultConfirmed'] as bool? ?? false,
      createdAt: parseTimestamp(map['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: parseTimestamp(map['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }
}
