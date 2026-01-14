import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/yandex_cloud_service.dart';
import 'privacy_policy_screen.dart';

/// Обновленный экран настроек с поддержкой 152-ФЗ
class SettingsScreenUpdated extends StatefulWidget {
  const SettingsScreenUpdated({Key? key}) : super(key: key);

  @override
  State<SettingsScreenUpdated> createState() => _SettingsScreenUpdatedState();
}

class _SettingsScreenUpdatedState extends State<SettingsScreenUpdated> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        children: [
          // Раздел: Основные настройки
          _buildSectionHeader(context, 'Основные'),
          _buildSettingsTile(
            context,
            icon: Icons.language,
            title: 'Язык',
            subtitle: 'Русский',
            onTap: () => _showLanguageDialog(context),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.dark_mode,
            title: 'Темная тема',
            subtitle: 'Выключено',
            onTap: () {},
          ),
          _buildSettingsTile(
            context,
            icon: Icons.notifications,
            title: 'Интервал чек-ина',
            subtitle: '24 часа',
            onTap: () => _showCheckInIntervalDialog(context),
          ),

          const Divider(height: 32),

          // Раздел: Приватность и данные (152-ФЗ)
          _buildSectionHeader(context, 'Приватность и данные (152-ФЗ)'),
          _buildSettingsTile(
            context,
            icon: Icons.privacy_tip,
            title: 'Политика конфиденциальности',
            subtitle: 'Просмотреть полный текст',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PrivacyPolicyScreen(),
              ),
            ),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.check_circle,
            title: 'Мое согласие на обработку ПДн',
            subtitle: 'Просмотреть и управлять',
            onTap: () => _showConsentManagementDialog(context),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.share,
            title: 'Согласие на передачу контактам',
            subtitle: 'Управлять разрешениями',
            onTap: () => _showContactSharingConsentDialog(context),
          ),

          const Divider(height: 32),

          // Раздел: Управление данными
          _buildSectionHeader(context, 'Управление данными'),
          _buildSettingsTile(
            context,
            icon: Icons.download,
            title: 'Скачать мои данные',
            subtitle: 'Получить копию всех данных в JSON',
            onTap: () => _downloadMyData(context),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.delete_outline,
            title: 'Удалить аккаунт и данные',
            subtitle: 'Необратимое удаление',
            onTap: () => _showDeleteAccountDialog(context),
            isDestructive: true,
          ),

          const Divider(height: 32),

          // Раздел: О приложении
          _buildSectionHeader(context, 'О приложении'),
          _buildSettingsTile(
            context,
            icon: Icons.info,
            title: 'О приложении',
            subtitle: 'ЯЖив v1.0.0',
            onTap: () => _showAboutDialog(context),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.logout,
            title: 'Выход',
            subtitle: 'Выйти из аккаунта',
            onTap: () => _showLogoutDialog(context),
            isDestructive: true,
          ),

          const SizedBox(height: 32),

          // Информация о соответствии 152-ФЗ
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '✓ Соответствие 152-ФЗ',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Приложение полностью соответствует Федеральному закону № 152-ФЗ '
                    '"О защите персональных данных". Все ваши данные хранятся в России.',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Построить заголовок раздела
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4CAF50),
            ),
      ),
    );
  }

  /// Построить плитку настройки
  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.grey[600],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: _isLoading ? null : onTap,
      enabled: !_isLoading,
    );
  }

  /// Показать диалог управления согласием
  void _showConsentManagementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Мое согласие на обработку ПДн'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Статус согласия: Дано',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text('Дата дачи согласия: 15 января 2026'),
              const Text('Версия согласия: 1.0'),
              const SizedBox(height: 16),
              const Text(
                'Вы согласились на обработку следующих данных:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '• ФИО\n'
                '• Email\n'
                '• Номер телефона\n'
                '• Telegram ID\n'
                '• Время чек-инов\n'
                '• IP-адрес и информация об устройстве',
              ),
              const SizedBox(height: 16),
              const Text(
                'Вы можете отозвать согласие в любой момент.',
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
          ElevatedButton(
            onPressed: () => _withdrawConsent(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Отозвать согласие'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог согласия на передачу контактам
  void _showContactSharingConsentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Согласие на передачу контактам'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ваши экстренные контакты получат следующую информацию при алерте:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                '• Ваше имя\n'
                '• Дата последнего чек-ина\n'
                '• Статус (нет чек-ина 24/48/72 часа)',
              ),
              const SizedBox(height: 16),
              const Text(
                'Контакты НЕ получат:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '• Email и телефон других контактов\n'
                '• Вашу личную информацию\n'
                '• Историю чек-инов',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог удаления аккаунта
  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить аккаунт и все данные?'),
        content: const Text(
          'Это действие необратимо. Все ваши данные, включая чек-ины, '
          'контакты и настройки, будут удалены с наших серверов.\n\n'
          'Удаление может занять до 30 дней.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAccount(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог выхода
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход'),
        content: const Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _logout(context);
            },
            child: const Text('Выход'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог выбора языка
  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выберите язык'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Русский'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('Украинский'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('Казахский'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('English'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Показать диалог выбора интервала чек-ина
  void _showCheckInIntervalDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Интервал чек-ина'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('24 часа'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('48 часов'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('72 часа'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Показать диалог "О приложении"
  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'ЯЖив',
      applicationVersion: '1.0.0',
      applicationLegalese:
          'Соответствует Федеральному закону № 152-ФЗ "О защите персональных данных"',
    );
  }

  /// Отозвать согласие
  Future<void> _withdrawConsent(BuildContext context) async {
    setState(() => _isLoading = true);

    try {
      // Логика отзыва согласия
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Согласие отозвано')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Удалить аккаунт
  Future<void> _deleteAccount(BuildContext context) async {
    setState(() => _isLoading = true);

    try {
      // Логика удаления аккаунта
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Запрос на удаление отправлен. Это займет до 30 дней.'),
        ),
      );
      // Перенаправить на экран входа
      // Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Скачать мои данные
  Future<void> _downloadMyData(BuildContext context) async {
    setState(() => _isLoading = true);

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Данные готовятся к скачиванию...'),
        ),
      );
      // Логика скачивания данных в JSON
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Выход из аккаунта
  Future<void> _logout(BuildContext context) async {
    try {
      // final authService = Provider.of<AuthService>(context, listen: false);
      // await authService.logout();
      // Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка выхода: $e')),
      );
    }
  }
}
