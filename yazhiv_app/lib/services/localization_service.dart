import 'package:intl/intl.dart';

/// Сервис для управления локализацией и переводами
class LocalizationService {
  static const Map<String, Map<String, String>> _translations = {
    'ru': {
      // Общие
      'app_name': 'ЯЖив',
      'welcome': 'Добро пожаловать в ЯЖив',
      'back': 'Назад',
      'next': 'Далее',
      'save': 'Сохранить',
      'cancel': 'Отмена',
      'delete': 'Удалить',
      'edit': 'Редактировать',
      'add': 'Добавить',
      'ok': 'ОК',
      'error': 'Ошибка',
      'success': 'Успешно',
      'loading': 'Загрузка...',

      // Onboarding
      'onboarding_title': 'Ты не один',
      'onboarding_subtitle': 'Приложение для людей, живущих в одиночестве',
      'onboarding_description': 'Ежедневный чек-ин "Я жив" и автоматические уведомления экстренным контактам',
      'sign_up': 'Создать аккаунт',
      'sign_in': 'Вход',
      'sign_up_with_email': 'Регистрация через Email',
      'sign_in_with_email': 'Вход через Email',
      'sign_in_with_vk': 'Вход через VK',
      'sign_in_with_telegram': 'Вход через Telegram',
      'sign_in_with_yandex': 'Вход через Yandex',
      'email': 'Email',
      'password': 'Пароль',
      'confirm_password': 'Подтвердить пароль',
      'full_name': 'Полное имя',
      'agree_to_terms': 'Я согласен с условиями использования',
      'terms_of_service': 'Условия использования',
      'privacy_policy': 'Политика конфиденциальности',

      // Home Screen
      'im_alive': 'Я жив',
      'im_alive_button': 'Я жив 🟢',
      'streak': 'Твой стрик',
      'days': 'дней',
      'last_check_in': 'Последний чек-ин',
      'next_check_in': 'Следующий чек-ин',
      'share': 'Поделиться',
      'share_streak': 'Поделиться в Telegram',
      'check_in_interval': 'Интервал чек-ина',
      'hours_24': '24 часа',
      'hours_48': '48 часов',
      'hours_72': '72 часа',

      // Contacts Screen
      'emergency_contacts': 'Экстренные контакты',
      'add_contact': 'Добавить контакт',
      'edit_contact': 'Редактировать контакт',
      'contact_name': 'Имя контакта',
      'contact_email': 'Email',
      'contact_phone': 'Номер телефона',
      'contact_telegram': 'Telegram ID',
      'contact_type': 'Тип контакта',
      'max_contacts': 'Максимум 5 контактов',
      'no_contacts': 'Нет контактов',
      'contact_added': 'Контакт добавлен',
      'contact_deleted': 'Контакт удален',
      'contact_updated': 'Контакт обновлен',

      // Settings Screen
      'settings': 'Настройки',
      'language': 'Язык',
      'theme': 'Тема',
      'light_mode': 'Светлая тема',
      'dark_mode': 'Темная тема',
      'system_theme': 'Системная тема',
      'premium': 'Премиум',
      'premium_features': 'Премиум функции',
      'buy_premium': 'Купить премиум (199 ₽)',
      'premium_description': 'Больше контактов, SMS и Telegram уведомления, локация',
      'about': 'О приложении',
      'version': 'Версия',
      'support': 'Поддержка',
      'logout': 'Выход',
      'delete_account': 'Удалить аккаунт',
      'confirm_delete': 'Вы уверены, что хотите удалить аккаунт?',

      // Notifications
      'check_in_reminder': 'Напоминание о чек-ине',
      'check_in_reminder_body': 'Привет! Не забудь нажать кнопку "Я жив" 🟢',
      'emergency_alert': 'Внимание!',
      'emergency_alert_body': 'Пользователь не проверялся 3 дня',
      'user_not_checking_in': 'Пользователь не чек-инился 3 дня',
      'last_activity': 'Последняя активность',
      'check_wellbeing': 'Пожалуйста, проверьте его благополучие',

      // Errors
      'invalid_email': 'Некорректный email',
      'weak_password': 'Пароль слишком слабый',
      'email_already_in_use': 'Этот email уже зарегистрирован',
      'user_not_found': 'Пользователь не найден',
      'wrong_password': 'Неправильный пароль',
      'network_error': 'Ошибка сети',
      'unknown_error': 'Неизвестная ошибка',
    },
    'uk': {
      'app_name': 'ЯЖив',
      'welcome': 'Ласкаво просимо до ЯЖив',
      'im_alive': 'Я живий',
      'im_alive_button': 'Я живий 🟢',
      'streak': 'Твій стрик',
      'days': 'днів',
      'emergency_contacts': 'Екстрені контакти',
      'settings': 'Налаштування',
      'language': 'Мова',
      'theme': 'Тема',
      'logout': 'Вихід',
    },
    'kk': {
      'app_name': 'ЯЖив',
      'welcome': 'ЯЖив-ге қош келдіңіз',
      'im_alive': 'Мен өмірде',
      'im_alive_button': 'Мен өмірде 🟢',
      'streak': 'Сенің сериясың',
      'days': 'күн',
      'emergency_contacts': 'Төтенше контактілер',
      'settings': 'Параметрлер',
      'language': 'Тіл',
      'theme': 'Тақырыпты',
      'logout': 'Шығу',
    },
    'en': {
      'app_name': 'YaZhiv',
      'welcome': 'Welcome to YaZhiv',
      'im_alive': 'I am alive',
      'im_alive_button': 'I am alive 🟢',
      'streak': 'Your streak',
      'days': 'days',
      'emergency_contacts': 'Emergency contacts',
      'settings': 'Settings',
      'language': 'Language',
      'theme': 'Theme',
      'logout': 'Logout',
    },
  };

  static String _currentLanguage = 'ru';

  /// Получить текущий язык
  static String get currentLanguage => _currentLanguage;

  /// Установить язык
  static void setLanguage(String languageCode) {
    if (_translations.containsKey(languageCode)) {
      _currentLanguage = languageCode;
    }
  }

  /// Получить перевод строки
  static String translate(String key) {
    final translation = _translations[_currentLanguage]?[key];
    if (translation != null) {
      return translation;
    }
    // Fallback на английский
    return _translations['en']?[key] ?? key;
  }

  /// Получить перевод с параметрами
  static String translateWithParams(String key, Map<String, String> params) {
    String translation = translate(key);
    params.forEach((paramKey, paramValue) {
      translation = translation.replaceAll('{$paramKey}', paramValue);
    });
    return translation;
  }

  /// Форматировать дату
  static String formatDate(DateTime date, {String? locale}) {
    final dateLocale = locale ?? _currentLanguage;
    try {
      final formatter = DateFormat('d MMMM yyyy', '${dateLocale}_${dateLocale.toUpperCase()}');
      return formatter.format(date);
    } catch (e) {
      return date.toString();
    }
  }

  /// Форматировать время
  static String formatTime(DateTime dateTime, {String? locale}) {
    final dateLocale = locale ?? _currentLanguage;
    try {
      final formatter = DateFormat('HH:mm', '${dateLocale}_${dateLocale.toUpperCase()}');
      return formatter.format(dateTime);
    } catch (e) {
      return dateTime.toString();
    }
  }

  /// Получить относительное время (например, "2 часа назад")
  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return _currentLanguage == 'ru' ? 'только что' : 'just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return _currentLanguage == 'ru'
          ? '$minutes мин. назад'
          : '$minutes min. ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return _currentLanguage == 'ru'
          ? '$hours ч. назад'
          : '$hours h. ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return _currentLanguage == 'ru'
          ? '$days дн. назад'
          : '$days d. ago';
    } else {
      return formatDate(dateTime);
    }
  }
}
