/**
 * Yandex Cloud Functions для приложения ЯЖив
 * Проверка чек-инов и отправка алертов (соответствие 152-ФЗ)
 * 
 * Развертывание:
 * yc serverless functions deploy \
 *   --name yazhiv-check-in-monitor \
 *   --runtime nodejs18 \
 *   --entrypoint index.handler \
 *   --source-path ./firebase/functions
 */

const axios = require('axios');
const { Pool } = require('pg');

// Подключение к Yandex Managed Service for PostgreSQL
const pool = new Pool({
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  host: process.env.DB_HOST,
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME,
  ssl: true,
});

// SMS.ru API
const SMS_RU_API_KEY = process.env.SMS_RU_API_KEY;
const SMS_RU_BASE_URL = 'https://sms.ru/sms/send';

// Telegram Bot API
const TELEGRAM_BOT_TOKEN = process.env.TELEGRAM_BOT_TOKEN;
const TELEGRAM_API_URL = `https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}`;

/**
 * Основная функция для проверки чек-инов
 * Вызывается каждый час через Cloud Scheduler
 */
exports.handler = async (event, context) => {
  console.log('Starting check-in monitor function');
  
  try {
    // Получить всех пользователей с активными чек-инами
    const users = await getUsersForChecking();
    
    for (const user of users) {
      await processUserCheckIn(user);
    }
    
    return {
      statusCode: 200,
      body: JSON.stringify({
        message: 'Check-in monitoring completed',
        usersProcessed: users.length,
      }),
    };
  } catch (error) {
    console.error('Error in check-in monitor:', error);
    return {
      statusCode: 500,
      body: JSON.stringify({ error: error.message }),
    };
  }
};

/**
 * Получить всех пользователей для проверки
 */
async function getUsersForChecking() {
  const query = `
    SELECT 
      u.id,
      u.email,
      u.display_name,
      u.check_in_interval_hours,
      u.last_check_in,
      u.consent_given,
      u.consent_withdrawn,
      json_agg(json_build_object(
        'id', c.id,
        'name', c.name,
        'value', c.value,
        'type', c.type,
        'consent_to_share', c.consent_to_share
      )) as contacts
    FROM users u
    LEFT JOIN contacts c ON u.id = c.user_id AND c.is_active = true
    WHERE u.consent_given = true 
      AND u.consent_withdrawn = false
      AND u.is_active = true
    GROUP BY u.id;
  `;
  
  const result = await pool.query(query);
  return result.rows;
}

/**
 * Обработать чек-ин пользователя
 */
async function processUserCheckIn(user) {
  const now = new Date();
  const lastCheckIn = new Date(user.last_check_in);
  const hoursSinceCheckIn = (now - lastCheckIn) / (1000 * 60 * 60);
  const intervalHours = user.check_in_interval_hours;
  
  console.log(`Processing user ${user.id}: ${hoursSinceCheckIn.toFixed(1)} hours since check-in`);
  
  // День 1: отправить первому контакту
  if (hoursSinceCheckIn >= intervalHours && hoursSinceCheckIn < intervalHours + 1) {
    await sendDay1Alert(user);
  }
  
  // День 3: отправить всем контактам
  if (hoursSinceCheckIn >= intervalHours * 3 && hoursSinceCheckIn < intervalHours * 3 + 1) {
    await sendDay3Alert(user);
  }
}

/**
 * Отправить алерт День 1 (первому контакту)
 */
async function sendDay1Alert(user) {
  console.log(`Sending Day 1 alert for user ${user.id}`);
  
  if (!user.contacts || user.contacts.length === 0) {
    console.log(`No contacts for user ${user.id}`);
    return;
  }
  
  const primaryContact = user.contacts[0];
  
  if (!primaryContact.consent_to_share) {
    console.log(`No consent to share for contact ${primaryContact.id}`);
    return;
  }
  
  const message = `Привет! Это напоминание от приложения ЯЖив. ${user.display_name} не отправлял чек-ин ${user.check_in_interval_hours} часов. Если это не так, попросите его проверить приложение.`;
  
  // Отправить SMS
  if (primaryContact.type === 'phone') {
    await sendSms(primaryContact.value, message, user.id, 'day1_alert');
  }
  
  // Отправить Telegram
  if (primaryContact.type === 'telegram') {
    await sendTelegram(primaryContact.value, message, user.id, 'day1_alert');
  }
  
  // Логировать отправку
  await logNotification(user.id, primaryContact.id, 'day1_alert', message);
}

/**
 * Отправить алерт День 3 (всем контактам)
 */
async function sendDay3Alert(user) {
  console.log(`Sending Day 3 alert for user ${user.id}`);
  
  if (!user.contacts || user.contacts.length === 0) {
    console.log(`No contacts for user ${user.id}`);
    return;
  }
  
  const message = `АЛЕРТ: ${user.display_name} не отправлял чек-ин более ${user.check_in_interval_hours * 3} часов! Это может означать проблему. Рекомендуется проверить его статус.`;
  
  for (const contact of user.contacts) {
    if (!contact.consent_to_share) {
      console.log(`No consent to share for contact ${contact.id}`);
      continue;
    }
    
    // Отправить SMS
    if (contact.type === 'phone') {
      await sendSms(contact.value, message, user.id, 'day3_alert');
    }
    
    // Отправить Telegram
    if (contact.type === 'telegram') {
      await sendTelegram(contact.value, message, user.id, 'day3_alert');
    }
    
    // Логировать отправку
    await logNotification(user.id, contact.id, 'day3_alert', message);
  }
}

/**
 * Отправить SMS через SMS.ru
 */
async function sendSms(phone, message, userId, alertType) {
  try {
    const params = new URLSearchParams({
      api_id: SMS_RU_API_KEY,
      to: normalizePhone(phone),
      msg: message,
      json: '1',
    });
    
    const response = await axios.get(`${SMS_RU_BASE_URL}?${params}`);
    
    if (response.data.status === '100') {
      console.log(`SMS sent successfully to ${phone}`);
      return true;
    } else {
      console.error(`SMS.ru error: ${response.data.status}`);
      return false;
    }
  } catch (error) {
    console.error(`Error sending SMS: ${error.message}`);
    return false;
  }
}

/**
 * Отправить сообщение через Telegram
 */
async function sendTelegram(telegramId, message, userId, alertType) {
  try {
    const response = await axios.post(
      `${TELEGRAM_API_URL}/sendMessage`,
      {
        chat_id: telegramId,
        text: message,
        parse_mode: 'HTML',
      }
    );
    
    if (response.data.ok) {
      console.log(`Telegram message sent to ${telegramId}`);
      return true;
    } else {
      console.error(`Telegram error: ${response.data.description}`);
      return false;
    }
  } catch (error) {
    console.error(`Error sending Telegram message: ${error.message}`);
    return false;
  }
}

/**
 * Логировать отправку уведомления (для аудита 152-ФЗ)
 */
async function logNotification(userId, contactId, alertType, message) {
  try {
    const query = `
      INSERT INTO notification_logs (user_id, contact_id, alert_type, message, sent_at)
      VALUES ($1, $2, $3, $4, NOW())
    `;
    
    await pool.query(query, [userId, contactId, alertType, message]);
    console.log(`Notification logged for user ${userId}`);
  } catch (error) {
    console.error(`Error logging notification: ${error.message}`);
  }
}

/**
 * Нормализовать номер телефона (7XXXXXXXXXX)
 */
function normalizePhone(phone) {
  const cleaned = phone.replace(/[^\d+]/g, '');
  
  if (cleaned.startsWith('+7')) {
    return cleaned.substring(1);
  } else if (cleaned.startsWith('8')) {
    return '7' + cleaned.substring(1);
  }
  
  return cleaned;
}

/**
 * Закрыть подключение к БД
 */
process.on('exit', () => {
  pool.end();
});
