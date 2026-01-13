import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Сервис для управления аутентификацией пользователей
class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Получить текущего пользователя
  User? get currentUser => _firebaseAuth.currentUser;

  /// Слушать изменения состояния аутентификации
  Stream<User?> authStateChanges() {
    return _firebaseAuth.authStateChanges();
  }

  /// Регистрация по email и пароль
  Future<UserCredential> registerWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Обновить профиль пользователя
      await userCredential.user?.updateDisplayName(displayName);

      // Создать документ пользователя в Firestore
      await _createUserDocument(userCredential.user!, displayName);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Вход по email и пароль
  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Вход через VK (требует VK SDK)
  Future<UserCredential> signInWithVK() async {
    try {
      // Интеграция с VK SDK
      // TODO: Реализовать после добавления VK SDK
      throw UnimplementedError('VK sign-in not yet implemented');
    } catch (e) {
      rethrow;
    }
  }

  /// Вход через Telegram (требует Telegram Bot API)
  Future<UserCredential> signInWithTelegram(String telegramId) async {
    try {
      // Интеграция с Telegram Bot API
      // TODO: Реализовать после добавления Telegram интеграции
      throw UnimplementedError('Telegram sign-in not yet implemented');
    } catch (e) {
      rethrow;
    }
  }

  /// Вход через Yandex (требует Yandex SDK)
  Future<UserCredential> signInWithYandex() async {
    try {
      // Интеграция с Yandex SDK
      // TODO: Реализовать после добавления Yandex SDK
      throw UnimplementedError('Yandex sign-in not yet implemented');
    } catch (e) {
      rethrow;
    }
  }

  /// Выход из аккаунта
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Получить данные пользователя из Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Слушать изменения данных пользователя в реальном времени
  Stream<UserModel?> getUserDataStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  /// Обновить данные пользователя
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Удалить аккаунт пользователя
  Future<void> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        // Удалить документ пользователя из Firestore
        await _firestore.collection('users').doc(user.uid).delete();
        // Удалить аккаунт Firebase
        await user.delete();
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Создать документ пользователя в Firestore
  Future<void> _createUserDocument(User user, String displayName) async {
    try {
      final userModel = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: displayName,
        photoUrl: user.photoURL,
        createdAt: DateTime.now(),
        lastCheckIn: DateTime.now(),
        checkInIntervalHours: 24,
        streak: 0,
        isPremium: false,
        preferredLanguage: 'ru',
        darkMode: false,
        emergencyContacts: [],
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Обработать исключения аутентификации
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Пароль слишком слабый.';
      case 'email-already-in-use':
        return 'Этот email уже зарегистрирован.';
      case 'invalid-email':
        return 'Некорректный email адрес.';
      case 'user-not-found':
        return 'Пользователь не найден.';
      case 'wrong-password':
        return 'Неправильный пароль.';
      default:
        return 'Ошибка аутентификации: ${e.message}';
    }
  }
}
