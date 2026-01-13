import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/localization_service.dart';
import '../models/user_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late FirebaseFirestore _firestore;
  late String _userId;
  late AuthService _authService;

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;
    _authService = Provider.of<AuthService>(context, listen: false);
    _userId = _authService.currentUser?.uid ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizationService.translate('settings')),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('users').doc(_userId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Ошибка загрузки данных'));
          }

          final userData = UserModel.fromMap(
            snapshot.data!.data() as Map<String, dynamic>,
          );

          return SingleChildScrollView(
            child: Column(
              children: [
                // Профиль
                _buildProfileSection(userData),
                const Divider(),

                // Интервал чек-ина
                _buildCheckInIntervalSection(userData),
                const Divider(),

                // Язык и тема
                _buildLocalizationSection(userData),
                const Divider(),

                // Премиум
                _buildPremiumSection(userData),
                const Divider(),

                // О приложении
                _buildAboutSection(),
                const Divider(),

                // Выход
                _buildLogoutSection(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Секция профиля
  Widget _buildProfileSection(UserModel userData) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Профиль',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF4CAF50),
              child: Text(
                (userData.displayName?.isNotEmpty ?? false)
                    ? userData.displayName![0].toUpperCase()
                    : 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(userData.displayName ?? 'Пользователь'),
            subtitle: Text(userData.email),
          ),
        ],
      ),
    );
  }

  /// Секция интервала чек-ина
  Widget _buildCheckInIntervalSection(UserModel userData) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocalizationService.translate('check_in_interval'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 24,
                label: Text('24ч'),
              ),
              ButtonSegment(
                value: 48,
                label: Text('48ч'),
              ),
              ButtonSegment(
                value: 72,
                label: Text('72ч'),
              ),
            ],
            selected: {userData.checkInIntervalHours},
            onSelectionChanged: (Set<int> newSelection) {
              _updateCheckInInterval(newSelection.first);
            },
          ),
        ],
      ),
    );
  }

  /// Секция локализации
  Widget _buildLocalizationSection(UserModel userData) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocalizationService.translate('language'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          DropdownButton<String>(
            value: userData.preferredLanguage,
            isExpanded: true,
            items: const [
              DropdownMenuItem(
                value: 'ru',
                child: Text('Русский'),
              ),
              DropdownMenuItem(
                value: 'uk',
                child: Text('Українська'),
              ),
              DropdownMenuItem(
                value: 'kk',
                child: Text('Қазақ'),
              ),
              DropdownMenuItem(
                value: 'en',
                child: Text('English'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                _updateLanguage(value);
              }
            },
          ),
          const SizedBox(height: 24),
          Text(
            LocalizationService.translate('theme'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                label: Text(LocalizationService.translate('light_mode')),
              ),
              ButtonSegment(
                value: true,
                label: Text(LocalizationService.translate('dark_mode')),
              ),
            ],
            selected: {userData.darkMode},
            onSelectionChanged: (Set<bool> newSelection) {
              _updateTheme(newSelection.first);
            },
          ),
        ],
      ),
    );
  }

  /// Секция премиума
  Widget _buildPremiumSection(UserModel userData) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocalizationService.translate('premium'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: userData.isPremium
                      ? Colors.amber[100]
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  userData.isPremium ? 'Активен' : 'Неактивен',
                  style: TextStyle(
                    color: userData.isPremium
                        ? Colors.amber[900]
                        : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!userData.isPremium)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocalizationService.translate('premium_description'),
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showPremiumDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      LocalizationService.translate('buy_premium'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Секция о приложении
  Widget _buildAboutSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocalizationService.translate('about'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ListTile(
            title: Text(LocalizationService.translate('version')),
            trailing: const Text('1.0.0'),
          ),
          ListTile(
            title: Text(LocalizationService.translate('support')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Открыть страницу поддержки
            },
          ),
          ListTile(
            title: const Text('Условия использования'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Открыть условия использования
            },
          ),
          ListTile(
            title: const Text('Политика конфиденциальности'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Открыть политику конфиденциальности
            },
          ),
        ],
      ),
    );
  }

  /// Секция выхода
  Widget _buildLogoutSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton(
            onPressed: () => _showLogoutDialog(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              LocalizationService.translate('logout'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _showDeleteAccountDialog(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              LocalizationService.translate('delete_account'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Показать диалог выхода
  void _showLogoutDialog() {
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
            onPressed: () async {
              await _authService.signOut();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
            child: const Text('Выход'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог удаления аккаунта
  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить аккаунт'),
        content: Text(
          LocalizationService.translate('confirm_delete'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(LocalizationService.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _authService.deleteAccount();
                if (mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/',
                    (route) => false,
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ошибка: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог премиума
  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Купить премиум'),
        content: const Text(
          'Премиум подписка (199 ₽):\n\n'
          '✓ До 5 экстренных контактов\n'
          '✓ SMS уведомления\n'
          '✓ Telegram уведомления\n'
          '✓ Отправка локации контактам',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Реализовать покупку через Tinkoff
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Функция покупки в разработке'),
                ),
              );
            },
            child: const Text('Купить'),
          ),
        ],
      ),
    );
  }

  /// Обновить интервал чек-ина
  Future<void> _updateCheckInInterval(int hours) async {
    try {
      await _firestore.collection('users').doc(_userId).update({
        'checkInIntervalHours': hours,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  /// Обновить язык
  Future<void> _updateLanguage(String language) async {
    try {
      LocalizationService.setLanguage(language);
      await _firestore.collection('users').doc(_userId).update({
        'preferredLanguage': language,
      });
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  /// Обновить тему
  Future<void> _updateTheme(bool darkMode) async {
    try {
      await _firestore.collection('users').doc(_userId).update({
        'darkMode': darkMode,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }
}
