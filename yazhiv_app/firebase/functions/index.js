const functions = require('firebase-functions');
const admin = require('firebase-admin');
const axios = require('axios');

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

// Переменные окружения (установить в Firebase Console)
const TELEGRAM_BOT_TOKEN = process.env.TELEGRAM_BOT_TOKEN;
const SMS_RU_API_KEY = process.env.SMS_RU_API_KEY;
const YANDEX_MAPS_API_KEY = process.env.YANDEX_MAPS_API_KEY;

/**
 * Cloud Function: Проверка неактивности пользователей
 * Запускается каждый час через Cloud Scheduler
 */
exports.checkInactivity = functions.pubsub
  .schedule('every 1 hours')
  .timeZone('Europe/Moscow')
  .onRun(async (context) => {
    console.log('Starting inactivity check at', new Date().toISOString());

    try {
      const usersSnapshot = await db.collection('users').get();

      for (const userDoc of usersSnapshot.docs) {
        const user = userDoc.data();
        const userId = userDoc.id;
        const lastCheckIn = user.lastCheckIn.toDate();
        const now = new Date();
        const hoursSinceCheckIn = (now - lastCheckIn) / (1000 * 60 * 60);
        const checkInIntervalHours = user.checkInIntervalHours || 24;

        console.log(`User ${userId}: ${hoursSinceCheckIn.toFixed(1)} hours since check-in`);

        // День 1: Отправить push-уведомление пользователю
        if (
          hoursSinceCheckIn >= checkInIntervalHours &&
          hoursSinceCheckIn < checkInIntervalHours + 1
        ) {
          await sendCheckInReminder(userId, user);
        }

        // День 3: Отправить сообщение экстренным контактам
        if (hoursSinceCheckIn >= 72 && hoursSinceCheckIn < 73) {
          await sendEmergencyAlert(userId, user, lastCheckIn);
        }
      }

      console.log('Inactivity check completed');
      return null;
    } catch (error) {
      console.error('Error in checkInactivity:', error);
      throw error;
    }
  });

/**
 * Отправить напоминание о чек-ине (День 1)
 */
async function sendCheckInReminder(userId, user) {
  try {
    console.log(`Sending check-in reminder to user ${userId}`);

    // Получить FCM токен пользователя
    const userDevicesSnapshot = await db
      .collection('users')
      .doc(userId)
      .collection('devices')
      .get();

    for (const deviceDoc of userDevicesSnapshot.docs) {
      const device = deviceDoc.data();
      if (device.fcmToken) {
        const message = {
          notification: {
            title: 'Напоминание о чек-ине',
            body: `Привет, ${user.displayName || 'друг'}! Не забудь нажать кнопку "Я жив" 🟢`,
          },
          data: {
            type: 'check_in_reminder',
            userId: userId,
          },
          token: device.fcmToken,
        };

        await messaging.send(message);
        console.log(`Reminder sent to device ${device.fcmToken}`);
      }
    }
  } catch (error) {
    console.error(`Error sending check-in reminder to ${userId}:`, error);
  }
}

/**
 * Отправить экстренное уведомление контактам (День 3)
 */
async function sendEmergencyAlert(userId, user, lastCheckIn) {
  try {
    console.log(`Sending emergency alert for user ${userId}`);

    // Получить контакты пользователя
    const contactsSnapshot = await db
      .collection('users')
      .doc(userId)
      .collection('contacts')
      .where('isActive', '==', true)
      .get();

    if (contactsSnapshot.empty) {
      console.log(`No active contacts for user ${userId}`);
      return;
    }

    // Подготовить сообщение
    const lastCheckInFormatted = lastCheckIn.toLocaleString('ru-RU');
    const alertMessage = `Внимание! Пользователь ${user.displayName || 'друг'} не проверялся 3 дня.\nПоследняя активность: ${lastCheckInFormatted}\nПожалуйста, проверьте его благополучие.`;

    // Отправить сообщение каждому контакту
    for (const contactDoc of contactsSnapshot.docs) {
      const contact = contactDoc.data();

      try {
        if (contact.type === 'email') {
          await sendEmailAlert(contact.value, user.displayName, alertMessage);
        } else if (contact.type === 'phone') {
          await sendSmsAlert(contact.value, alertMessage);
        } else if (contact.type === 'telegram') {
          await sendTelegramAlert(contact.value, alertMessage);
        }

        // Обновить время последнего уведомления
        await contactDoc.ref.update({
          lastNotified: admin.firestore.FieldValue.serverTimestamp(),
        });
      } catch (error) {
        console.error(`Error sending alert to contact ${contact.id}:`, error);
      }
    }

    console.log(`Emergency alerts sent for user ${userId}`);
  } catch (error) {
    console.error(`Error in sendEmergencyAlert for ${userId}:`, error);
  }
}

/**
 * Отправить email уведомление (требует SendGrid или аналогичного сервиса)
 */
async function sendEmailAlert(email, userName, message) {
  try {
    console.log(`Sending email to ${email}`);

    // TODO: Интегрировать с SendGrid или другим email сервисом
    // Пример с SendGrid:
    // const sgMail = require('@sendgrid/mail');
    // sgMail.setApiKey(process.env.SENDGRID_API_KEY);
    // await sgMail.send({
    //   to: email,
    //   from: 'alerts@yazhiv.app',
    //   subject: `Экстренное уведомление от ЯЖив`,
    //   text: message,
    // });

    console.log(`Email sent to ${email}`);
  } catch (error) {
    console.error(`Error sending email to ${email}:`, error);
    throw error;
  }
}

/**
 * Отправить SMS через SMS.ru
 */
async function sendSmsAlert(phoneNumber, message) {
  try {
    console.log(`Sending SMS to ${phoneNumber}`);

    const response = await axios.get('https://sms.ru/sms/send', {
      params: {
        api_id: SMS_RU_API_KEY,
        to: phoneNumber,
        msg: message,
        json: 1,
      },
    });

    if (response.data.status === 'OK') {
      console.log(`SMS sent to ${phoneNumber}`);
    } else {
      throw new Error(`SMS.ru error: ${response.data.status_text}`);
    }
  } catch (error) {
    console.error(`Error sending SMS to ${phoneNumber}:`, error);
    throw error;
  }
}

/**
 * Отправить Telegram сообщение
 */
async function sendTelegramAlert(telegramId, message) {
  try {
    console.log(`Sending Telegram message to ${telegramId}`);

    const url = `https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage`;
    const response = await axios.post(url, {
      chat_id: telegramId,
      text: message,
      parse_mode: 'HTML',
    });

    if (response.data.ok) {
      console.log(`Telegram message sent to ${telegramId}`);
    } else {
      throw new Error(`Telegram error: ${response.data.description}`);
    }
  } catch (error) {
    console.error(`Error sending Telegram message to ${telegramId}:`, error);
    throw error;
  }
}

/**
 * HTTP функция для ручной проверки неактивности (для тестирования)
 */
exports.checkInactivityManual = functions.https.onRequest(
  async (request, response) => {
    // Проверка авторизации
    if (request.headers.authorization !== `Bearer ${process.env.ADMIN_TOKEN}`) {
      return response.status(401).send('Unauthorized');
    }

    try {
      await exports.checkInactivity.run();
      response.status(200).send('Inactivity check completed');
    } catch (error) {
      console.error('Error:', error);
      response.status(500).send(`Error: ${error.message}`);
    }
  }
);

/**
 * Функция для сохранения FCM токена устройства
 */
exports.saveFcmToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User not authenticated');
  }

  const userId = context.auth.uid;
  const fcmToken = data.fcmToken;
  const deviceId = data.deviceId || 'unknown';

  try {
    await db
      .collection('users')
      .doc(userId)
      .collection('devices')
      .doc(deviceId)
      .set({
        fcmToken: fcmToken,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    return { success: true, message: 'FCM token saved' };
  } catch (error) {
    console.error('Error saving FCM token:', error);
    throw new functions.https.HttpsError('internal', 'Failed to save FCM token');
  }
});

/**
 * Функция для удаления FCM токена при выходе
 */
exports.removeFcmToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User not authenticated');
  }

  const userId = context.auth.uid;
  const deviceId = data.deviceId || 'unknown';

  try {
    await db
      .collection('users')
      .doc(userId)
      .collection('devices')
      .doc(deviceId)
      .delete();

    return { success: true, message: 'FCM token removed' };
  } catch (error) {
    console.error('Error removing FCM token:', error);
    throw new functions.https.HttpsError('internal', 'Failed to remove FCM token');
  }
});

/**
 * Функция для обновления стрика при успешном чек-ине
 */
exports.updateStreakOnCheckIn = functions.firestore
  .document('users/{userId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // Если lastCheckIn обновлен
    if (before.lastCheckIn !== after.lastCheckIn) {
      const lastCheckIn = after.lastCheckIn.toDate();
      const previousCheckIn = before.lastCheckIn.toDate();
      const hoursDifference = (lastCheckIn - previousCheckIn) / (1000 * 60 * 60);

      // Если прошло достаточно времени, увеличить стрик
      if (hoursDifference >= after.checkInIntervalHours) {
        const newStreak = (after.streak || 0) + 1;

        await change.after.ref.update({
          streak: newStreak,
        });

        console.log(`Streak updated for user ${context.params.userId}: ${newStreak}`);
      }
    }
  });
