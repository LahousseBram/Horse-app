import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/appointment.dart';
import '../models/horse.dart';
import 'database_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;

    // Schedule check for upcoming appointments
    await _scheduleAppointmentChecks();
  }

  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  static Future<bool> requestPermissions() async {
    bool? result = await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    
    return result ?? false;
  }

  static Future<void> _scheduleAppointmentChecks() async {
    try {
      // Cancel any existing scheduled checks
      await _notifications.cancelAll();

      // Try to schedule daily check at 9 AM - catch permission errors gracefully
      await _notifications.zonedSchedule(
        0,
        'Paardenbeheer Controle',
        'Controleren op aankomende afspraken...',
        _nextInstanceOfTime(9, 0),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'appointment_check',
            'Afspraak Controle',
            channelDescription: 'Dagelijkse controle voor aankomende afspraken',
            importance: Importance.low,
            priority: Priority.low,
            showWhen: false,
          ),
          iOS: DarwinNotificationDetails(
            badgeNumber: 1,
          ),
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_check',
      );
    } catch (e) {
      debugPrint('Warning: Could not schedule exact alarms - $e');
      debugPrint('App will still work, but automatic daily checks are disabled');
    }

    // Immediately check for upcoming appointments
    await checkUpcomingAppointments();
  }

  static Future<void> checkUpcomingAppointments() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final lastCheck = preferences.getInt('last_notification_check') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;

      // Only check once per day
      if (now - lastCheck < 86400000) { // 24 hours in milliseconds
        return;
      }

      // Get appointments in the next 3 days
      final upcomingAppointments = await DatabaseService.getUpcomingAppointments(3);
      
      for (final appointment in upcomingAppointments) {
        await _scheduleAppointmentNotification(appointment);
      }

      // Update last check time
      await preferences.setInt('last_notification_check', now);

    } catch (e) {
      debugPrint('Error checking upcoming appointments: $e');
    }
  }

  static Future<void> _scheduleAppointmentNotification(Appointment appointment) async {
    try {
      final horse = await DatabaseService.getHorse(appointment.horseId);
      if (horse == null) return;

      final daysUntil = _daysBetween(DateTime.now(), appointment.datum);
      
      String title;
      String body;
      
      if (daysUntil == 0) {
        title = 'Afspraak vandaag!';
        body = '${appointment.type.displayName} voor ${horse.naam} staat vandaag op de planning';
      } else if (daysUntil == 1) {
        title = 'Afspraak morgen';
        body = '${appointment.type.displayName} voor ${horse.naam} staat morgen op de planning';
      } else {
        title = 'Aankomende afspraak';
        body = '${appointment.type.displayName} voor ${horse.naam} over $daysUntil dagen';
      }

      if (appointment.persoonNaam != null) {
        body += ' - ${appointment.persoonNaam}';
      }

      // Schedule notification 2 days before
      final notificationTime = appointment.datum.subtract(const Duration(days: 2));
      
      try {
        await _notifications.zonedSchedule(
          appointment.id.hashCode,
          title,
          body,
          _convertToTZDateTime(notificationTime),
          NotificationDetails(
            android: AndroidNotificationDetails(
              'appointments',
              'Afspraken',
              channelDescription: 'Notificaties voor aankomende afspraken',
              importance: Importance.high,
              priority: Priority.high,
              icon: _getNotificationIcon(appointment.type),
              color: _getNotificationColor(appointment.type),
              showWhen: true,
            ),
            iOS: const DarwinNotificationDetails(
              badgeNumber: 1,
              sound: 'default',
            ),
          ),
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'appointment_${appointment.id}',
        );
        
        // Mark notification as sent only if scheduling succeeded
        final updatedAppointment = appointment.copyWith(herinneringVerstuurd: true);
        await DatabaseService.updateAppointment(updatedAppointment);
        
      } catch (e) {
        debugPrint('Warning: Could not schedule appointment notification - $e');
        // Don't mark as sent if scheduling failed
      }

    } catch (e) {
      debugPrint('Error scheduling notification for appointment ${appointment.id}: $e');
    }
  }

  static String _getNotificationIcon(AppointmentType type) {
    switch (type) {
      case AppointmentType.hoefsmid:
        return '@drawable/ic_horseshoe';
      case AppointmentType.dierenarts:
        return '@drawable/ic_medical';
      case AppointmentType.tandarts:
        return '@drawable/ic_dental';
      case AppointmentType.andere:
        return '@drawable/ic_event';
    }
  }

  static Color _getNotificationColor(AppointmentType type) {
    switch (type) {
      case AppointmentType.hoefsmid:
        return const Color(0xFF8D6E63);
      case AppointmentType.dierenarts:
        return const Color(0xFFD32F2F);
      case AppointmentType.tandarts:
        return const Color(0xFF00796B);
      case AppointmentType.andere:
        return const Color(0xFF616161);
    }
  }

  static int _daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final location = tz.getLocation('Europe/Amsterdam');
    final now = tz.TZDateTime.now(location);
    var scheduledDate = tz.TZDateTime(
      location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
  }

  static tz.TZDateTime _convertToTZDateTime(DateTime dateTime) {
    final location = tz.getLocation('Europe/Amsterdam');
    return tz.TZDateTime.from(dateTime, location);
  }

  static Future<void> scheduleAppointmentReminder(
    Appointment appointment,
    Horse horse,
    {int daysBeforeNotification = 2}
  ) async {
    await _scheduleAppointmentNotification(appointment);
  }

  static Future<void> cancelAppointmentNotification(String appointmentId) async {
    await _notifications.cancel(appointmentId.hashCode);
  }

  static Future<void> showTestNotification() async {
    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'test',
        'Test Notificaties',
        channelDescription: 'Test notificaties voor de paardenbeheer app',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        badgeNumber: 1,
      ),
    );

    await _notifications.show(
      999,
      'Test Notificatie',
      'Paardenbeheer notificaties werken!',
      notificationDetails,
      payload: 'test',
    );
  }
}

