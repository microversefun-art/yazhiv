import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io' show Platform;
import '../services/auth_service.dart';
import '../services/localization_service.dart';

/// Экран согласия на обработку персональных данных (152-ФЗ)
/// Обязателен для всех пользователей перед регистрацией
class OnboardingConsentScreen extends StatefulWidget {
  final VoidCallback onConsentAccepted;

  const OnboardingConsentScreen({
    Key? key,
    required this.onConsentAccepted,
  }) : super(key: key);

  @override
  State<OnboardingConsentScreen> createState() => _OnboardingConsentScreenState();
}

class _OnboardingConsentScreenState extends State<OnboardingConsentScreen> {
  bool _consentAccepted = false;
  bool _privacyPolicyRead = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Согласие на обработку данных'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Text(
                'Соответствие Федеральному закону № 152-ФЗ',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Основной текст согласия
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: const Text(
                  'Я даю согласие на обработку моих персональных данных (ФИО, email, '
                  'телефон, Telegram ID, время чек-ина, IP-адрес, данные устройства) '
                  'в целях работы приложения «ЯЖив». Данные хранятся в России в соответствии '
                  'с Федеральным законом № 152-ФЗ "О защите персональных данных". '
                  'Я понимаю, что могу отозвать согласие в любой момент через настройки приложения.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Чекбокс согласия
              CheckboxListTile(
                value: _consentAccepted,
                onChanged: (value) {
                  setState(() => _consentAccepted = value ?? false);
                },
                title: const Text(
                  'Я согласен с обработкой моих персональных данных',
                  style: TextStyle(fontSize: 14),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              // Чекбокс политики конфиденциальности
              CheckboxListTile(
                value: _privacyPolicyRead,
                onChanged: (value) {
                  setState(() => _privacyPolicyRead = value ?? false);
                },
                title: const Text(
                  'Я прочитал и согласен с Политикой конфиденциальности',
                  style: TextStyle(fontSize: 14),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),

              // Ссылка на политику
              TextButton(
                onPressed: () => _showPrivacyPolicy(context),
                child: const Text(
                  'Прочитать Политику конфиденциальности',
                  style: TextStyle(
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Информация о правах
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ваши права:',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Доступ к своим персональным данным\n'
                      '• Исправление неточных данных\n'
                      '• Удаление данных\n'
                      '• Отзыв согласия на обработку\n'
                      '• Получение информации о целях обработки',
                      style: TextStyle(fontSize: 13, height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Кнопка принятия
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _consentAccepted && _privacyPolicyRead
                      ? () => _acceptConsent()
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    disabledBackgroundColor: Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Принять и продолжить',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Кнопка отказа
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Отказать',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Принять согласие и сохранить в базе
  Future<void> _acceptConsent() async {
    try {
      // Получить информацию об устройстве и IP
      final deviceInfo = _getDeviceInfo();

      // Сохранить согласие в локальное хранилище или в базу
      // (это будет сделано в AuthService при регистрации)

      // Вызвать callback
      widget.onConsentAccepted();

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  /// Получить информацию об устройстве
  Map<String, String> _getDeviceInfo() {
    return {
      'device_type': Platform.isAndroid ? 'Android' : 'iOS',
      'platform': Platform.operatingSystem,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Показать политику конфиденциальности
  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const PrivacyPolicyDialog(),
    );
  }
}

/// Диалог с Политикой конфиденциальности
class PrivacyPolicyDialog extends StatelessWidget {
  const PrivacyPolicyDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Политика конфиденциальности'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection(
                'Оператор персональных данных',
                'Приложение "ЯЖив" (далее — Оператор) осуществляет обработку '
                'персональных данных в соответствии с Федеральным законом № 152-ФЗ '
                '"О защите персональных данных".',
              ),
              _buildSection(
                'Цели обработки данных',
                '• Обеспечение функционирования приложения\n'
                '• Отправка уведомлений о чек-ине\n'
                '• Связь с экстренными контактами при необходимости\n'
                '• Улучшение качества услуг',
              ),
              _buildSection(
                'Виды обрабатываемых данных',
                '• ФИО пользователя\n'
                '• Email адрес\n'
                '• Номер телефона\n'
                '• Telegram ID\n'
                '• Время и дата чек-инов\n'
                '• IP-адрес устройства\n'
                '• Информация об устройстве (модель, ОС)',
              ),
              _buildSection(
                'Сроки хранения',
                'Персональные данные хранятся до отзыва согласия пользователя, '
                'но не менее 3 лет в соответствии с требованиями законодательства РФ.',
              ),
              _buildSection(
                'Передача данных третьим лицам',
                'Данные передаются только указанным Вами экстренным контактам '
                'при возникновении ситуации, требующей их уведомления. '
                'Передача осуществляется только с Вашего явного согласия.',
              ),
              _buildSection(
                'Права субъекта данных',
                '• Получить информацию о своих персональных данных\n'
                '• Исправить неточные или неполные данные\n'
                '• Потребовать удаления данных\n'
                '• Отозвать согласие на обработку\n'
                '• Обратиться с жалобой в надзорные органы',
              ),
              _buildSection(
                'Безопасность данных',
                'Оператор принимает необходимые меры для защиты персональных данных '
                'от несанкционированного доступа, изменения, уничтожения или повреждения.',
              ),
              _buildSection(
                'Контактная информация',
                'По вопросам обработки персональных данных обращайтесь через '
                'форму обратной связи в приложении.',
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Закрыть'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
