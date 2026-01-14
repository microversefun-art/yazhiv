import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Сервис для отправки SMS через SMS.ru (российский провайдер)
/// Соответствует требованиям 152-ФЗ (локализация в РФ)
class SmsRuService {
  static const String _baseUrl = 'https://sms.ru/sms/send';
  
  final String _apiKey;
  
  SmsRuService({String? apiKey})
      : _apiKey = apiKey ?? dotenv.env['SMS_RU_API_KEY'] ?? '';

  /// Отправить SMS уведомление
  /// [phone] - номер телефона в формате 7XXXXXXXXXX
  /// [message] - текст сообщения
  /// [userId] - ID пользователя для логирования
  Future<bool> sendSms({
    required String phone,
    required String message,
    String? userId,
  }) async {
    try {
      if (_apiKey.isEmpty) {
        throw Exception('SMS.ru API key not configured');
      }

      // Валидация номера телефона
      if (!_isValidPhone(phone)) {
        throw Exception('Invalid phone number format');
      }

      // Подготовка параметров запроса
      final params = {
        'api_id': _apiKey,
        'to': phone,
        'msg': message,
        'json': '1', // Ответ в JSON формате
      };

      // Отправка запроса
      final response = await http.get(
        Uri.parse(_baseUrl).replace(queryParameters: params),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('SMS.ru request timeout'),
      );

      // Обработка ответа
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // SMS.ru возвращает 100 при успехе
        if (data['status'] == '100') {
          print('SMS sent successfully to $phone (SMS ID: ${data['sms'][phone]['sms_id']})');
          return true;
        } else {
          // Обработка ошибок SMS.ru
          final errorMessage = _getErrorMessage(data['status']);
          print('SMS.ru error: $errorMessage');
          return false;
        }
      } else {
        throw Exception('SMS.ru HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending SMS: $e');
      return false;
    }
  }

  /// Отправить SMS уведомление об алерте (день 1 и день 3)
  Future<bool> sendAlertSms({
    required String phone,
    required String userName,
    required int dayNumber,
  }) async {
    String message;
    
    if (dayNumber == 1) {
      message = 'Привет! Это напоминание от приложения ЯЖив. '
          '$userName не отправлял чек-ин 24 часа. '
          'Если это не так, попросите его проверить приложение.';
    } else if (dayNumber == 3) {
      message = 'АЛЕРТ: $userName не отправлял чек-ин более 72 часов! '
          'Это может означать проблему. Рекомендуется проверить его статус.';
    } else {
      message = 'Уведомление от приложения ЯЖив о пользователе $userName';
    }

    return sendSms(
      phone: phone,
      message: message,
    );
  }

  /// Валидация номера телефона (формат: 7XXXXXXXXXX или +7XXXXXXXXXX)
  bool _isValidPhone(String phone) {
    // Удаляем символы форматирования
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Проверяем формат
    if (cleaned.startsWith('+7')) {
      return cleaned.length == 12; // +7XXXXXXXXXX
    } else if (cleaned.startsWith('7')) {
      return cleaned.length == 11; // 7XXXXXXXXXX
    } else if (cleaned.startsWith('8')) {
      // Конвертируем 8 в 7 для совместимости
      return cleaned.length == 11; // 8XXXXXXXXXX
    }
    
    return false;
  }

  /// Нормализация номера телефона к формату 7XXXXXXXXXX
  String normalizePhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    
    if (cleaned.startsWith('+7')) {
      return cleaned.substring(1); // +7... → 7...
    } else if (cleaned.startsWith('8')) {
      return '7' + cleaned.substring(1); // 8... → 7...
    }
    
    return cleaned;
  }

  /// Получить описание ошибки по коду SMS.ru
  String _getErrorMessage(String statusCode) {
    const errorMessages = {
      '100': 'Успешно',
      '200': 'Неправильный api_id',
      '201': 'Не хватает средств на счете',
      '202': 'Неправильно указан номер телефона',
      '203': 'Запрос был добавлен в очередь',
      '204': 'Можно отправлять не чаще, чем раз в секунду',
      '205': 'Используется GET, а не POST',
      '206': 'Текст сообщения не указан',
      '207': 'Указано более 100 номеров в списке получателей',
      '208': 'Неверно указан формат списка номеров',
      '209': 'Отправитель не указан',
      '210': 'Отправитель не согласован',
      '211': 'Отправитель не согласован',
      '220': 'Сервис временно недоступен',
      '230': 'Сообщение содержит запрещенные слова',
      '231': 'Номер в черном списке',
      '232': 'Сообщение слишком длинное',
      '233': 'Неверно указан номер телефона',
      '300': 'Неверный token',
      '301': 'Неверный pin',
      '302': 'Пользователь заблокирован',
    };

    return errorMessages[statusCode] ?? 'Неизвестная ошибка ($statusCode)';
  }

  /// Проверить баланс счета
  Future<double?> getBalance() async {
    try {
      if (_apiKey.isEmpty) {
        throw Exception('SMS.ru API key not configured');
      }

      final response = await http.get(
        Uri.parse('https://sms.ru/my/balance').replace(
          queryParameters: {'api_id': _apiKey, 'json': '1'},
        ),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == '100') {
          return double.parse(data['balance'].toString());
        }
      }
      return null;
    } catch (e) {
      print('Error getting SMS.ru balance: $e');
      return null;
    }
  }

  /// Получить статус доставки SMS
  Future<String?> getSmsStatus(String smsId) async {
    try {
      if (_apiKey.isEmpty) {
        throw Exception('SMS.ru API key not configured');
      }

      final response = await http.get(
        Uri.parse('https://sms.ru/sms/status').replace(
          queryParameters: {
            'api_id': _apiKey,
            'sms_id': smsId,
            'json': '1',
          },
        ),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == '100') {
          // Статусы: -1=не отправлено, 0=в очереди, 1=отправлено, 2=доставлено
          final statusCode = data['sms'][smsId]['status'];
          return _getStatusDescription(statusCode);
        }
      }
      return null;
    } catch (e) {
      print('Error getting SMS status: $e');
      return null;
    }
  }

  String _getStatusDescription(int statusCode) {
    const statuses = {
      -1: 'Не отправлено',
      0: 'В очереди',
      1: 'Отправлено',
      2: 'Доставлено',
      3: 'Ошибка доставки',
      4: 'Отклонено',
    };

    return statuses[statusCode] ?? 'Неизвестный статус';
  }
}
