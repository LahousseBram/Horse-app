import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/horse.dart';
import '../models/activity.dart';
import '../models/appointment.dart';
import '../services/database_service.dart';

class HorseProvider extends ChangeNotifier {
  List<Horse> _horses = [];
  List<Activity> _activities = [];
  List<Appointment> _appointments = [];
  bool _isLoading = false;
  DateTime _selectedDate = DateTime.now();

  List<Horse> get horses => _horses;
  List<Activity> get activities => _activities;
  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  DateTime get selectedDate => _selectedDate;

  final Uuid _uuid = const Uuid();

  Future<void> loadHorses() async {
    _isLoading = true;
    notifyListeners();

    try {
      _horses = await DatabaseService.getHorses();
    } catch (e) {
      debugPrint('Error loading horses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActivities({DateTime? startDate, DateTime? endDate}) async {
    try {
      _activities = await DatabaseService.getActivities(
        startDate: startDate,
        endDate: endDate,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading activities: $e');
    }
  }

  Future<void> loadAppointments({DateTime? startDate, DateTime? endDate}) async {
    try {
      _appointments = await DatabaseService.getAppointments(
        startDate: startDate,
        endDate: endDate,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading appointments: $e');
    }
  }

  Future<void> addHorse({
    required String naam,
    required String kleur,
    required String ras,
    required DateTime geboortedatum,
    String? afbeelding,
    String? hoefsmidNummer,
    String? dierenartsnummer,
    String? tandartsNummer,
  }) async {
    final horse = Horse(
      id: _uuid.v4(),
      naam: naam,
      kleur: kleur,
      ras: ras,
      geboortedatum: geboortedatum,
      afbeelding: afbeelding,
      hoefsmidNummer: hoefsmidNummer,
      dierenartsnummer: dierenartsnummer,
      tandartsNummer: tandartsNummer,
      aangemaaktOp: DateTime.now(),
      bijgewerktOp: DateTime.now(),
    );

    try {
      await DatabaseService.insertHorse(horse);
      _horses.add(horse);
      _horses.sort((a, b) => a.naam.compareTo(b.naam));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding horse: $e');
      throw Exception('Kon paard niet toevoegen');
    }
  }

  Future<void> updateHorse(Horse horse) async {
    try {
      await DatabaseService.updateHorse(horse);
      final index = _horses.indexWhere((h) => h.id == horse.id);
      if (index != -1) {
        _horses[index] = horse;
        _horses.sort((a, b) => a.naam.compareTo(b.naam));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating horse: $e');
      throw Exception('Kon paard niet bijwerken');
    }
  }

  Future<void> deleteHorse(String horseId) async {
    try {
      await DatabaseService.deleteHorse(horseId);
      _horses.removeWhere((horse) => horse.id == horseId);
      _activities.removeWhere((activity) => activity.horseId == horseId);
      _appointments.removeWhere((appointment) => appointment.horseId == horseId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting horse: $e');
      throw Exception('Kon paard niet verwijderen');
    }
  }

  Future<void> addActivity({
    required String horseId,
    required DateTime datum,
    required ActivityType type,
    String? notities,
  }) async {
    final activity = Activity(
      id: _uuid.v4(),
      horseId: horseId,
      datum: datum,
      type: type,
      notities: notities,
      aangemaaktOp: DateTime.now(),
      bijgewerktOp: DateTime.now(),
    );

    try {
      await DatabaseService.insertActivity(activity);
      _activities.add(activity);
      _activities.sort((a, b) => a.datum.compareTo(b.datum));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding activity: $e');
      throw Exception('Kon activiteit niet toevoegen');
    }
  }

  Future<void> updateActivity(Activity activity) async {
    try {
      await DatabaseService.updateActivity(activity);
      final index = _activities.indexWhere((a) => a.id == activity.id);
      if (index != -1) {
        _activities[index] = activity;
        _activities.sort((a, b) => a.datum.compareTo(b.datum));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating activity: $e');
      throw Exception('Kon activiteit niet bijwerken');
    }
  }

  Future<void> deleteActivity(String activityId) async {
    try {
      await DatabaseService.deleteActivity(activityId);
      _activities.removeWhere((activity) => activity.id == activityId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting activity: $e');
      throw Exception('Kon activiteit niet verwijderen');
    }
  }

  Future<void> addAppointment({
    required String horseId,
    required DateTime datum,
    required AppointmentType type,
    String? persoonNaam,
    String? telefoonnummer,
    String? notities,
  }) async {
    final appointment = Appointment(
      id: _uuid.v4(),
      horseId: horseId,
      datum: datum,
      type: type,
      persoonNaam: persoonNaam,
      telefoonnummer: telefoonnummer,
      notities: notities,
      aangemaaktOp: DateTime.now(),
      bijgewerktOp: DateTime.now(),
    );

    try {
      await DatabaseService.insertAppointment(appointment);
      _appointments.add(appointment);
      _appointments.sort((a, b) => a.datum.compareTo(b.datum));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding appointment: $e');
      throw Exception('Kon afspraak niet toevoegen');
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      await DatabaseService.updateAppointment(appointment);
      final index = _appointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        _appointments[index] = appointment;
        _appointments.sort((a, b) => a.datum.compareTo(b.datum));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating appointment: $e');
      throw Exception('Kon afspraak niet bijwerken');
    }
  }

  Future<void> deleteAppointment(String appointmentId) async {
    try {
      await DatabaseService.deleteAppointment(appointmentId);
      _appointments.removeWhere((appointment) => appointment.id == appointmentId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting appointment: $e');
      throw Exception('Kon afspraak niet verwijderen');
    }
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  List<Activity> getActivitiesForDate(DateTime date) {
    return _activities.where((activity) {
      return activity.datum.year == date.year &&
          activity.datum.month == date.month &&
          activity.datum.day == date.day;
    }).toList();
  }

  List<Appointment> getAppointmentsForDate(DateTime date) {
    return _appointments.where((appointment) {
      return appointment.datum.year == date.year &&
          appointment.datum.month == date.month &&
          appointment.datum.day == date.day;
    }).toList();
  }

  List<Activity> getActivitiesForHorseAndDate(String horseId, DateTime date) {
    return _activities.where((activity) {
      return activity.horseId == horseId &&
          activity.datum.year == date.year &&
          activity.datum.month == date.month &&
          activity.datum.day == date.day;
    }).toList();
  }

  List<Appointment> getAppointmentsForHorseAndDate(String horseId, DateTime date) {
    return _appointments.where((appointment) {
      return appointment.horseId == horseId &&
          appointment.datum.year == date.year &&
          appointment.datum.month == date.month &&
          appointment.datum.day == date.day;
    }).toList();
  }
}