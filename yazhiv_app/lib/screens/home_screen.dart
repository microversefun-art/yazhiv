import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/localization_service.dart';
import '../models/user_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
        title: Text(LocalizationService.translate('app_name')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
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
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Приветствие
                Text(
                  'Привет, ${userData.displayName ?? "друг"}! 👋',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),

                // Большая зеленая кнопка "Я жив"
                _buildCheckInButton(userData),
                const SizedBox(height: 40),

                // Стрик
                _buildStreakCard(userData),
                const SizedBox(height: 24),

                // Информация о чек-ине
                _buildCheckInInfo(userData),
                const SizedBox(height: 24),

                // Кнопка шэринга
                _buildShareButton(userData),
                const SizedBox(height: 24),

                // Кнопка контактов
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/contacts'),
                    icon: const Icon(Icons.contacts),
                    label: Text(
                      LocalizationService.translate('emergency_contacts'),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Большая зеленая кнопка для чек-ина
  Widget _buildCheckInButton(UserModel userData) {
    final lastCheckIn = userData.lastCheckIn;
    final now = DateTime.now();
    final nextCheckIn = lastCheckIn.add(
      Duration(hours: userData.checkInIntervalHours),
    );
    final timeUntilNextCheckIn = nextCheckIn.difference(now);

    String timerText = '';
    if (timeUntilNextCheckIn.isNegative) {
      timerText = 'Пора чек-иниться!';
    } else {
      final hours = timeUntilNextCheckIn.inHours;
      final minutes = timeUntilNextCheckIn.inMinutes % 60;
      timerText = 'Осталось: ${hours}ч ${minutes}м';
    }

    return GestureDetector(
      onTap: () => _performCheckIn(userData),
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4CAF50), Color(0xFF45a049)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4CAF50).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.favorite,
              size: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              LocalizationService.translate('im_alive_button'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                timerText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Карточка со стриком
  Widget _buildStreakCard(UserModel userData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocalizationService.translate('streak'),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${userData.streak} ${LocalizationService.translate('days')} 🔥',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          Icon(
            Icons.local_fire_department,
            size: 60,
            color: Colors.orange[300],
          ),
        ],
      ),
    );
  }

  /// Информация о последнем чек-ине
  Widget _buildCheckInInfo(UserModel userData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocalizationService.translate('last_check_in'),
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            LocalizationService.getRelativeTime(userData.lastCheckIn),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Кнопка шэринга
  Widget _buildShareButton(UserModel userData) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          // TODO: Реализовать шэринг в Telegram/VK/TikTok
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Функция шэринга в разработке')),
          );
        },
        icon: const Icon(Icons.share),
        label: Text(LocalizationService.translate('share_streak')),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: Color(0xFF4CAF50)),
          foregroundColor: const Color(0xFF4CAF50),
        ),
      ),
    );
  }

  /// Выполнить чек-ин
  Future<void> _performCheckIn(UserModel userData) async {
    try {
      final now = DateTime.now();
      final lastCheckIn = userData.lastCheckIn;

      // Вычислить новый стрик
      int newStreak = userData.streak;
      if (now.difference(lastCheckIn).inHours >= userData.checkInIntervalHours) {
        newStreak = userData.streak + 1;
      }

      // Обновить данные пользователя
      await _firestore.collection('users').doc(_userId).update({
        'lastCheckIn': Timestamp.now(),
        'streak': newStreak,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Чек-ин выполнен! Стрик: $newStreak дней 🔥'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }
}
