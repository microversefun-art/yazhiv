import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io' show Platform;

/// Сервис для управления уведомлениями (FCM и локальные)
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  /// Инициализировать сервис уведомлений
  static Future<void> initialize() async {
    // Запросить разрешение на уведомления
    await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carryForward: true,
      critical: false,
      provisional: false,
      sound: true,
    );

    // Получить FCM токен
    final token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');

    // Инициализировать локальные уведомления
    await _initializeLocalNotifications();

    // Слушать входящие сообщения
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleForegroundMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageOpenedApp(message);
    });
  }

  /// Инициализировать локальные уведомления
  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      onDidReceiveLocalNotification: (id, title, body, payload) async {
        // Обработать нажатие на уведомление
      },
    );

    final InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);
  }

  /// Показать локальное уведомление
  static Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'yazhiv_channel',
      'ЯЖив Уведомления',
      channelDescription: 'Уведомления от приложения ЯЖив',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Отправить напоминание о чек-ине (День 1)
  static Future<void> sendCheckInReminder(String userId, String userName) async {
    await showLocalNotification(
      id: 1,
      title: 'Напоминание о чек-ине',
      body: 'Привет, $userName! Не забудь нажать кнопку "Я жив" 🟢',
      payload: 'check_in_reminder',
    );
  }

  /// Отправить уведомление контактам (День 3)
  static Future<void> sendEmergencyAlert(
    String contactName,
    String contactValue,
    String userName,
    DateTime lastCheckIn,
    String? locationUrl,
  ) async {
    final message = '''
Внимание! Пользователь $userName не проверялся 3 дня.
Последняя активность: $lastCheckIn
${locationUrl != null ? 'Локация: $locationUrl' : ''}
Пожалуйста, проверьте его благополучие.
    ''';

    // TODO: Отправить сообщение в зависимости от типа контакта
    // - Email через SendGrid/SMTP
    // - SMS через SMS.ru
    // - Telegram через Telegram Bot API

    print('Emergency alert for $contactName: $message');
  }

  /// Обработать сообщение в foreground
  static void _handleForegroundMessage(RemoteMessage message) {
    print('Foreground message: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');

    if (message.notification != null) {
      showLocalNotification(
        id: DateTime.now().millisecond,
        title: message.notification!.title ?? 'Уведомление',
        body: message.notification!.body ?? '',
        payload: message.data['payload'],
      );
    }
  }

  /// Обработать открытие сообщения
  static void _handleMessageOpenedApp(RemoteMessage message) {
    print('Message opened app: ${message.notification?.title}');
    // TODO: Навигировать на соответствующий экран
  }

  /// Получить FCM токен
  static Future<String?> getFCMToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  /// Отписаться от уведомлений
  static Future<void> unsubscribeFromNotifications() async {
    try {
      await _firebaseMessaging.deleteToken();
    } catch (e) {
      print('Error deleting FCM token: $e');
    }
  }
}
