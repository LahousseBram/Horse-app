enum AppointmentType {
  hoefsmid,
  dierenarts,
  tandarts,
  andere,
}

extension AppointmentTypeExtension on AppointmentType {
  String get displayName {
    switch (this) {
      case AppointmentType.hoefsmid:
        return 'Hoefsmid';
      case AppointmentType.dierenarts:
        return 'Dierenarts';
      case AppointmentType.tandarts:
        return 'Tandarts';
      case AppointmentType.andere:
        return 'Andere';
    }
  }

  String get value {
    switch (this) {
      case AppointmentType.hoefsmid:
        return 'hoefsmid';
      case AppointmentType.dierenarts:
        return 'dierenarts';
      case AppointmentType.tandarts:
        return 'tandarts';
      case AppointmentType.andere:
        return 'andere';
    }
  }

  static AppointmentType fromString(String value) {
    switch (value) {
      case 'hoefsmid':
        return AppointmentType.hoefsmid;
      case 'dierenarts':
        return AppointmentType.dierenarts;
      case 'tandarts':
        return AppointmentType.tandarts;
      case 'andere':
        return AppointmentType.andere;
      default:
        return AppointmentType.andere;
    }
  }
}

class Appointment {
  final String id;
  final String horseId;
  final DateTime datum;
  final AppointmentType type;
  final String? persoonNaam;
  final String? telefoonnummer;
  final String? notities;
  final bool herinneringVerstuurd;
  final DateTime aangemaaktOp;
  final DateTime bijgewerktOp;

  const Appointment({
    required this.id,
    required this.horseId,
    required this.datum,
    required this.type,
    this.persoonNaam,
    this.telefoonnummer,
    this.notities,
    this.herinneringVerstuurd = false,
    required this.aangemaaktOp,
    required this.bijgewerktOp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'horse_id': horseId,
      'datum': datum.millisecondsSinceEpoch,
      'type': type.value,
      'persoon_naam': persoonNaam,
      'telefoonnummer': telefoonnummer,
      'notities': notities,
      'herinnering_verstuurd': herinneringVerstuurd ? 1 : 0,
      'aangemaakt_op': aangemaaktOp.millisecondsSinceEpoch,
      'bijgewerkt_op': bijgewerktOp.millisecondsSinceEpoch,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      horseId: map['horse_id'],
      datum: DateTime.fromMillisecondsSinceEpoch(map['datum']),
      type: AppointmentTypeExtension.fromString(map['type']),
      persoonNaam: map['persoon_naam'],
      telefoonnummer: map['telefoonnummer'],
      notities: map['notities'],
      herinneringVerstuurd: map['herinnering_verstuurd'] == 1,
      aangemaaktOp: DateTime.fromMillisecondsSinceEpoch(map['aangemaakt_op']),
      bijgewerktOp: DateTime.fromMillisecondsSinceEpoch(map['bijgewerkt_op']),
    );
  }

  Appointment copyWith({
    DateTime? datum,
    AppointmentType? type,
    String? persoonNaam,
    String? telefoonnummer,
    String? notities,
    bool? herinneringVerstuurd,
  }) {
    return Appointment(
      id: id,
      horseId: horseId,
      datum: datum ?? this.datum,
      type: type ?? this.type,
      persoonNaam: persoonNaam ?? this.persoonNaam,
      telefoonnummer: telefoonnummer ?? this.telefoonnummer,
      notities: notities ?? this.notities,
      herinneringVerstuurd: herinneringVerstuurd ?? this.herinneringVerstuurd,
      aangemaaktOp: aangemaaktOp,
      bijgewerktOp: DateTime.now(),
    );
  }
}