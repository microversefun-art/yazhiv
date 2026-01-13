# ЯЖив - Приложение для ежедневного чек-ина

**ЯЖив** — это мобильное приложение для iOS и Android, предназначенное для людей, живущих в одиночестве в России и СНГ. Приложение позволяет пользователям ежедневно отправлять сигнал "я жив", а при пропуске чек-ина автоматически отправляет тревожные уведомления экстренным контактам.

## 🎯 Основные функции

- **Ежедневный чек-ин**: Большая зеленая кнопка "Я жив" с обратным таймером (24–72 часа)
- **Стрик**: Отслеживание количества дней подряд без пропусков
- **Экстренные контакты**: Добавление до 5 контактов (email, SMS, Telegram)
- **Автоматические алерты**:
  - День 1 после пропуска: push-уведомление пользователю
  - День 3: отправка сообщения контактам с информацией о неактивности
- **Локализация**: Поддержка русского, украинского, казахского и английского языков
- **Премиум подписка**: Дополнительные функции (SMS, Telegram, локация)
- **Минималистичный дизайн**: Material Design 3 с зеленым акцентом

## 📱 Требования

- Flutter 3.0+
- Dart 3.0+
- Firebase проект
- Telegram Bot Token (для уведомлений)
- SMS.ru API Key (для SMS)
- Tinkoff Acquiring (для платежей)

## 🚀 Быстрый старт

### 1. Клонирование репозитория

```bash
git clone https://github.com/microversefun-art/yazhiv.git
cd yazhiv
```

### 2. Установка зависимостей

```bash
flutter pub get
```

### 3. Настройка Firebase

#### Шаг 1: Создание Firebase проекта

1. Перейдите на [Firebase Console](https://console.firebase.google.com/)
2. Нажмите "Создать проект"
3. Введите название проекта: `yazhiv`
4. Пройдите все шаги настройки

#### Шаг 2: Добавление приложений iOS и Android

**Для Android:**
1. В Firebase Console нажмите "Добавить приложение" → Android
2. Введите пакет: `com.example.yazhiv`
3. Скачайте `google-services.json`
4. Поместите файл в `android/app/`

**Для iOS:**
1. В Firebase Console нажмите "Добавить приложение" → iOS
2. Введите Bundle ID: `com.example.yazhiv`
3. Скачайте `GoogleService-Info.plist`
4. Откройте `ios/Runner.xcworkspace` в Xcode
5. Добавьте файл в проект (Target: Runner)

#### Шаг 3: Включение сервисов Firebase

В Firebase Console включите:
- **Authentication**: Email/Password, VK, Telegram, Yandex
- **Firestore Database**: Создайте базу данных в режиме разработки
- **Cloud Functions**: Для автоматических алертов
- **Cloud Messaging**: Для push-уведомлений

### 4. Настройка Telegram Bot

1. Найдите [@BotFather](https://t.me/botfather) в Telegram
2. Отправьте команду `/newbot`
3. Следуйте инструкциям и получите **Bot Token**
4. Добавьте токен в `.env` файл:

```env
TELEGRAM_BOT_TOKEN=your_telegram_bot_token
```

### 5. Настройка SMS.ru

1. Зарегистрируйтесь на [SMS.ru](https://sms.ru/)
2. Получите API Key в личном кабинете
3. Добавьте ключ в `.env` файл:

```env
SMS_RU_API_KEY=your_smsru_api_key
```

### 6. Настройка Tinkoff Acquiring

1. Зарегистрируйтесь на [Tinkoff Acquiring](https://www.tinkoff.ru/business/acquiring/)
2. Получите Terminal Key и Password
3. Добавьте в `.env` файл:

```env
TINKOFF_TERMINAL_KEY=your_terminal_key
TINKOFF_PASSWORD=your_password
```

### 7. Создание .env файла

Скопируйте `.env.example` в `.env` и заполните все значения:

```bash
cp .env.example .env
```

### 8. Запуск на эмуляторе

```bash
# Android
flutter emulators --launch Pixel_5_API_30
flutter run

# iOS
open -a Simulator
flutter run
```

## 📁 Структура проекта

```
lib/
├── main.dart                 # Entry point
├── firebase_options.dart     # Firebase конфигурация
├── models/
│   ├── user_model.dart      # Модель пользователя
│   └── contact_model.dart   # Модель контакта
├── services/
│   ├── auth_service.dart           # Аутентификация
│   ├── notification_service.dart   # Уведомления (FCM + локальные)
│   ├── alert_service.dart          # Логика алертов
│   └── localization_service.dart   # Локализация
└── screens/
    ├── onboarding_screen.dart  # Введение и регистрация
    ├── home_screen.dart        # Главный экран с кнопкой чек-ина
    ├── contacts_screen.dart    # Управление контактами
    └── settings_screen.dart    # Настройки

firebase/
├── functions/
│   └── index.js             # Cloud Functions для алертов
└── firestore.rules          # Правила безопасности Firestore
```

## 🔧 Конфигурация

### pubspec.yaml

Основные зависимости:

```yaml
dependencies:
  firebase_core: ^2.24.0
  firebase_auth: ^4.14.0
  cloud_firestore: ^4.13.0
  firebase_messaging: ^14.6.0
  teledart: ^0.3.1
  flutter_local_notifications: ^16.1.0
  intl: ^0.19.0
  provider: ^6.1.0
  http: ^1.1.0
```

## 🔐 Безопасность

### Правила Firestore

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Пользователи могут читать/писать только свои данные
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      
      // Контакты пользователя
      match /contacts/{contactId} {
        allow read, write: if request.auth.uid == userId;
      }
    }
  }
}
```

### Cloud Functions для алертов

```javascript
// functions/index.js
const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Проверка неактивности каждый час
exports.checkInactivity = functions.pubsub
  .schedule('every 1 hours')
  .onRun(async (context) => {
    const db = admin.firestore();
    const users = await db.collection('users').get();
    
    users.forEach(async (userDoc) => {
      const user = userDoc.data();
      const lastCheckIn = user.lastCheckIn.toDate();
      const now = new Date();
      const hoursSinceCheckIn = (now - lastCheckIn) / (1000 * 60 * 60);
      
      // День 1: отправить push-уведомление
      if (hoursSinceCheckIn >= 24 && hoursSinceCheckIn < 25) {
        // Отправить push через FCM
      }
      
      // День 3: отправить сообщение контактам
      if (hoursSinceCheckIn >= 72 && hoursSinceCheckIn < 73) {
        const contacts = await userDoc.ref.collection('contacts').get();
        contacts.forEach(async (contactDoc) => {
          const contact = contactDoc.data();
          // Отправить сообщение в зависимости от типа
          if (contact.type === 'email') {
            // Отправить email
          } else if (contact.type === 'phone') {
            // Отправить SMS через SMS.ru
          } else if (contact.type === 'telegram') {
            // Отправить Telegram сообщение
          }
        });
      }
    });
  });
```

## 📦 Сборка и публикация

### Сборка APK (Android)

```bash
flutter build apk --release
# Файл находится в: build/app/outputs/flutter-apk/app-release.apk
```

### Сборка IPA (iOS)

```bash
flutter build ios --release
# Используйте Xcode для архивирования и публикации
```

### Публикация в RuStore

1. Создайте аккаунт на [RuStore](https://www.rustore.ru/help/work)
2. Подготовьте APK и необходимые материалы
3. Загрузите приложение в консоль RuStore

### Публикация в Google Play

1. Создайте аккаунт на [Google Play Console](https://play.google.com/console)
2. Подготовьте подписанный APK/AAB
3. Загрузите в Google Play Console

### Публикация в App Store

1. Создайте аккаунт на [App Store Connect](https://appstoreconnect.apple.com/)
2. Подготовьте подписанный IPA
3. Используйте Xcode для загрузки

## 🧪 Тестирование

### Unit тесты

```bash
flutter test
```

### Тесты check-in логики

```dart
// test/services/alert_service_test.dart
void main() {
  test('Check-in должен увеличить стрик', () {
    // Тест логики
  });
  
  test('Алерт должен отправиться на день 3', () {
    // Тест алерта
  });
}
```

## 📝 Лицензия

MIT License

## 🤝 Вклад

Мы приветствуем вклад в проект! Пожалуйста:

1. Создайте fork репозитория
2. Создайте feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit изменений (`git commit -m 'Add some AmazingFeature'`)
4. Push в branch (`git push origin feature/AmazingFeature`)
5. Откройте Pull Request

## ⚠️ Дисклеймер

**Важно**: Приложение не несет ответственности за ложные тревоги. Пользователи должны понимать, что приложение может отправить уведомления контактам только на основе отсутствия чек-ина, и не гарантирует немедленное реагирование.

Приложение соответствует ФЗ-152 "О защите персональных данных" и требует явного согласия пользователя на обработку данных.

## 📞 Поддержка

Если у вас есть вопросы или проблемы:

1. Проверьте [Issues](https://github.com/microversefun-art/yazhiv/issues)
2. Создайте новый Issue с описанием проблемы
3. Свяжитесь с нами через email

## 🎨 Дизайн

- **Цветовая схема**: Зеленый (#4CAF50) для основного действия, серый фон
- **Типография**: Roboto (Material Design 3)
- **Иконография**: Material Icons
- **Темы**: Светлая и темная тема с поддержкой системной темы

## 🔄 Обновления

Следите за обновлениями проекта. Планируемые функции:

- [ ] Интеграция с VK, Telegram, Yandex для входа
- [ ] Отправка локации контактам
- [ ] Веб-версия приложения
- [ ] Интеграция с умными часами
- [ ] Расширенная аналитика и статистика

---

**Версия**: 1.0.0  
**Последнее обновление**: Январь 2026
