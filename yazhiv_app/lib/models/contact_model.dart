import 'package:cloud_firestore/cloud_firestore.dart';

/// Тип контакта для уведомлений
enum ContactType {
  email,
  phone,
  telegram,
}

/// Модель для экстренного контакта
/// Включает поля для соответствия 152-ФЗ при передаче ПДн контактам
class ContactModel {
  final String id;
  final String userId;
  final String name;
  final String value; // email, phone, или telegram ID
  final ContactType type;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastNotified;
  
  // ===== 152-ФЗ: Согласие на передачу ПДн этому контакту =====
  /// Дано ли согласие на передачу ПДн этому контакту
  final bool consentToShare;
  
  /// Дата дачи согласия на передачу
  final DateTime? consentToShareDate;
  
  /// IP-адрес при даче согласия на передачу
  final String? consentToShareIp;

  ContactModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.value,
    required this.type,
    this.isActive = true,
    required this.createdAt,
    this.lastNotified,
    this.consentToShare = false,
    this.consentToShareDate,
    this.consentToShareIp,
  });

  /// Конвертирует ContactModel в JSON для Firestore/Yandex Cloud
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'value': value,
      'type': type.toString().split('.').last,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastNotified': lastNotified != null ? Timestamp.fromDate(lastNotified!) : null,
      // 152-ФЗ поля
      'consentToShare': consentToShare,
      'consentToShareDate': consentToShareDate != null 
          ? Timestamp.fromDate(consentToShareDate!) 
          : null,
      'consentToShareIp': consentToShareIp,
    };
  }

  /// Создает ContactModel из JSON документа Firestore/Yandex Cloud
  factory ContactModel.fromMap(Map<String, dynamic> map) {
    ContactType typeFromString(String typeString) {
      switch (typeString) {
        case 'email':
          return ContactType.email;
        case 'phone':
          return ContactType.phone;
        case 'telegram':
          return ContactType.telegram;
        default:
          return ContactType.email;
      }
    }

    return ContactModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      value: map['value'] ?? '',
      type: typeFromString(map['type'] ?? 'email'),
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastNotified: (map['lastNotified'] as Timestamp?)?.toDate(),
      // 152-ФЗ поля
      consentToShare: map['consentToShare'] ?? false,
      consentToShareDate: (map['consentToShareDate'] as Timestamp?)?.toDate(),
      consentToShareIp: map['consentToShareIp'],
    );
  }

  /// Создает копию ContactModel с измененными полями
  ContactModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? value,
    ContactType? type,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastNotified,
    bool? consentToShare,
    DateTime? consentToShareDate,
    String? consentToShareIp,
  }) {
    return ContactModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      value: value ?? this.value,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastNotified: lastNotified ?? this.lastNotified,
      consentToShare: consentToShare ?? this.consentToShare,
      consentToShareDate: consentToShareDate ?? this.consentToShareDate,
      consentToShareIp: consentToShareIp ?? this.consentToShareIp,
    );
  }

  @override
  String toString() {
    return 'ContactModel(id: $id, name: $name, type: $type, value: $value, '
        'consentToShare: $consentToShare)';
  }
}
