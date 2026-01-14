import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Сервис для работы с Yandex Cloud (соответствие 152-ФЗ)
/// Обеспечивает локализацию персональных данных в РФ
class YandexCloudService {
  static const String _baseUrl = 'https://serverless-containers.api.cloud.yandex.net';
  
  final String _apiKey;
  final String _containerId;
  
  YandexCloudService({
    String? apiKey,
    String? containerId,
  })
      : _apiKey = apiKey ?? dotenv.env['YANDEX_CLOUD_API_KEY'] ?? '',
        _containerId = containerId ?? dotenv.env['YANDEX_CONTAINER_ID'] ?? '';

  /// Получить IAM токен для Yandex Cloud
  Future<String?> getIamToken() async {
    try {
      const iamUrl = 'https://iam.api.cloud.yandex.net/iam/v1/tokens';
      
      final response = await http.post(
        Uri.parse(iamUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'yandex_passport_oauth_token': _apiKey,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['iamToken'];
      }
      return null;
    } catch (e) {
      print('Error getting Yandex IAM token: $e');
      return null;
    }
  }

  /// Сохранить данные пользователя в Yandex Cloud (PostgreSQL/YDB)
  /// Все данные остаются в РФ
  Future<bool> saveUserData({
    required String userId,
    required Map<String, dynamic> userData,
  }) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'saveUser',
          'userId': userId,
          'data': userData,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error saving user data to Yandex Cloud: $e');
      return false;
    }
  }

  /// Получить данные пользователя из Yandex Cloud
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'getUser',
          'userId': userId,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['user'];
      }
      return null;
    } catch (e) {
      print('Error getting user data from Yandex Cloud: $e');
      return null;
    }
  }

  /// Сохранить контакт в Yandex Cloud
  Future<bool> saveContact({
    required String userId,
    required String contactId,
    required Map<String, dynamic> contactData,
  }) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'saveContact',
          'userId': userId,
          'contactId': contactId,
          'data': contactData,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error saving contact to Yandex Cloud: $e');
      return false;
    }
  }

  /// Получить все контакты пользователя
  Future<List<Map<String, dynamic>>?> getUserContacts(String userId) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'getContacts',
          'userId': userId,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final contacts = data['contacts'];
        if (contacts is List) {
          return List<Map<String, dynamic>>.from(contacts);
        }
      }
      return null;
    } catch (e) {
      print('Error getting contacts from Yandex Cloud: $e');
      return null;
    }
  }

  /// Сохранить чек-ин в Yandex Cloud
  Future<bool> saveCheckIn({
    required String userId,
    required DateTime checkInTime,
  }) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'saveCheckIn',
          'userId': userId,
          'checkInTime': checkInTime.toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error saving check-in to Yandex Cloud: $e');
      return false;
    }
  }

  /// Удалить все данные пользователя (для GDPR/152-ФЗ)
  Future<bool> deleteUserData(String userId) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'deleteUser',
          'userId': userId,
          'reason': 'User requested data deletion (152-ФЗ)',
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error deleting user data from Yandex Cloud: $e');
      return false;
    }
  }

  /// Сохранить логирование согласия (для аудита 152-ФЗ)
  Future<bool> logConsent({
    required String userId,
    required String consentType, // 'general', 'contact_sharing'
    required bool consentGiven,
    required String? ipAddress,
    required String? deviceInfo,
  }) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'logConsent',
          'userId': userId,
          'consentType': consentType,
          'consentGiven': consentGiven,
          'ipAddress': ipAddress,
          'deviceInfo': deviceInfo,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error logging consent: $e');
      return false;
    }
  }

  /// Получить историю согласий пользователя (для аудита)
  Future<List<Map<String, dynamic>>?> getConsentHistory(String userId) async {
    try {
      final token = await getIamToken();
      if (token == null) {
        throw Exception('Failed to get IAM token');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/containers/$_containerId:invoke'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'action': 'getConsentHistory',
          'userId': userId,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final history = data['history'];
        if (history is List) {
          return List<Map<String, dynamic>>.from(history);
        }
      }
      return null;
    } catch (e) {
      print('Error getting consent history: $e');
      return null;
    }
  }
}
