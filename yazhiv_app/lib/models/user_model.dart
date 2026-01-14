import 'package:cloud_firestore/cloud_firestore.dart';

/// Модель пользователя для приложения ЯЖив
/// Включает поля для соответствия 152-ФЗ "О защите персональных данных"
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

  // ===== 152-ФЗ: Поля для отслеживания согласия на обработку ПДн =====
  /// Дано ли согласие на обработку персональных данных
  final bool consentGiven;
  
  /// Дата и время дачи согласия
  final DateTime? consentDate;
  
  /// Версия согласия (для отслеживания изменений политики)
  final String consentVersion;
  
  /// IP-адрес при даче согласия (для аудита)
  final String? consentIp;
  
  /// Информация об устройстве при даче согласия
  final String? deviceInfo;
  
  /// Было ли отозвано согласие
  final bool consentWithdrawn;
  
  /// Дата отзыва согласия
  final DateTime? consentWithdrawnDate;
  
  /// Согласие на передачу ПДн экстренным контактам
  final bool consentToShareWithContacts;
  
  /// Дата согласия на передачу контактам
  final DateTime? contactSharingConsentDate;
  
  /// Статус удаления аккаунта (для GDPR/152-ФЗ)
  final bool accountDeletionRequested;
  final DateTime? accountDeletionRequestedDate;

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
    // 152-ФЗ поля
    this.consentGiven = false,
    this.consentDate,
    this.consentVersion = '1.0',
    this.consentIp,
    this.deviceInfo,
    this.consentWithdrawn = false,
    this.consentWithdrawnDate,
    this.consentToShareWithContacts = false,
    this.contactSharingConsentDate,
    this.accountDeletionRequested = false,
    this.accountDeletionRequestedDate,
  });

  /// Конвертирует UserModel в JSON для Firestore/Yandex Cloud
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
      // 152-ФЗ поля
      'consentGiven': consentGiven,
      'consentDate': consentDate != null ? Timestamp.fromDate(consentDate!) : null,
      'consentVersion': consentVersion,
      'consentIp': consentIp,
      'deviceInfo': deviceInfo,
      'consentWithdrawn': consentWithdrawn,
      'consentWithdrawnDate': consentWithdrawnDate != null 
          ? Timestamp.fromDate(consentWithdrawnDate!) 
          : null,
      'consentToShareWithContacts': consentToShareWithContacts,
      'contactSharingConsentDate': contactSharingConsentDate != null
          ? Timestamp.fromDate(contactSharingConsentDate!)
          : null,
      'accountDeletionRequested': accountDeletionRequested,
      'accountDeletionRequestedDate': accountDeletionRequestedDate != null
          ? Timestamp.fromDate(accountDeletionRequestedDate!)
          : null,
    };
  }

  /// Создает UserModel из JSON документа Firestore/Yandex Cloud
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
      // 152-ФЗ поля
      consentGiven: map['consentGiven'] ?? false,
      consentDate: (map['consentDate'] as Timestamp?)?.toDate(),
      consentVersion: map['consentVersion'] ?? '1.0',
      consentIp: map['consentIp'],
      deviceInfo: map['deviceInfo'],
      consentWithdrawn: map['consentWithdrawn'] ?? false,
      consentWithdrawnDate: (map['consentWithdrawnDate'] as Timestamp?)?.toDate(),
      consentToShareWithContacts: map['consentToShareWithContacts'] ?? false,
      contactSharingConsentDate: (map['contactSharingConsentDate'] as Timestamp?)?.toDate(),
      accountDeletionRequested: map['accountDeletionRequested'] ?? false,
      accountDeletionRequestedDate: (map['accountDeletionRequestedDate'] as Timestamp?)?.toDate(),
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
    bool? consentGiven,
    DateTime? consentDate,
    String? consentVersion,
    String? consentIp,
    String? deviceInfo,
    bool? consentWithdrawn,
    DateTime? consentWithdrawnDate,
    bool? consentToShareWithContacts,
    DateTime? contactSharingConsentDate,
    bool? accountDeletionRequested,
    DateTime? accountDeletionRequestedDate,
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
      consentGiven: consentGiven ?? this.consentGiven,
      consentDate: consentDate ?? this.consentDate,
      consentVersion: consentVersion ?? this.consentVersion,
      consentIp: consentIp ?? this.consentIp,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      consentWithdrawn: consentWithdrawn ?? this.consentWithdrawn,
      consentWithdrawnDate: consentWithdrawnDate ?? this.consentWithdrawnDate,
      consentToShareWithContacts: consentToShareWithContacts ?? this.consentToShareWithContacts,
      contactSharingConsentDate: contactSharingConsentDate ?? this.contactSharingConsentDate,
      accountDeletionRequested: accountDeletionRequested ?? this.accountDeletionRequested,
      accountDeletionRequestedDate: accountDeletionRequestedDate ?? this.accountDeletionRequestedDate,
    );
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, email: $email, displayName: $displayName, streak: $streak, '
        'isPremium: $isPremium, consentGiven: $consentGiven)';
  }
}
