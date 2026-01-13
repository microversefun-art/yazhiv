import 'package:cloud_firestore/cloud_firestore.dart';

/// Модель пользователя для приложения ЯЖив
class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime lastCheckIn;
  final int checkInIntervalHours; // 24, 48, или 72 часа
  final int streak; // Количество дней подряд
  final bool isPremium;
  final String preferredLanguage; // ru, uk, kz, en
  final bool darkMode;
  final List<String> emergencyContacts; // IDs контактов

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    required this.lastCheckIn,
    this.checkInIntervalHours = 24,
    this.streak = 0,
    this.isPremium = false,
    this.preferredLanguage = 'ru',
    this.darkMode = false,
    this.emergencyContacts = const [],
  });

  /// Конвертирует UserModel в JSON для Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastCheckIn': Timestamp.fromDate(lastCheckIn),
      'checkInIntervalHours': checkInIntervalHours,
      'streak': streak,
      'isPremium': isPremium,
      'preferredLanguage': preferredLanguage,
      'darkMode': darkMode,
      'emergencyContacts': emergencyContacts,
    };
  }

  /// Создает UserModel из JSON документа Firestore
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastCheckIn: (map['lastCheckIn'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkInIntervalHours: map['checkInIntervalHours'] ?? 24,
      streak: map['streak'] ?? 0,
      isPremium: map['isPremium'] ?? false,
      preferredLanguage: map['preferredLanguage'] ?? 'ru',
      darkMode: map['darkMode'] ?? false,
      emergencyContacts: List<String>.from(map['emergencyContacts'] ?? []),
    );
  }

  /// Создает копию UserModel с измененными полями
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastCheckIn,
    int? checkInIntervalHours,
    int? streak,
    bool? isPremium,
    String? preferredLanguage,
    bool? darkMode,
    List<String>? emergencyContacts,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastCheckIn: lastCheckIn ?? this.lastCheckIn,
      checkInIntervalHours: checkInIntervalHours ?? this.checkInIntervalHours,
      streak: streak ?? this.streak,
      isPremium: isPremium ?? this.isPremium,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      darkMode: darkMode ?? this.darkMode,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
    );
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, email: $email, displayName: $displayName, streak: $streak, isPremium: $isPremium)';
  }
}
