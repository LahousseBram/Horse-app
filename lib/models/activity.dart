enum ActivityType {
  vrij,
  trainen,
  wedstrijd,
  longeren,
  les,
}

extension ActivityTypeExtension on ActivityType {
  String get displayName {
    switch (this) {
      case ActivityType.vrij:
        return 'Vrij';
      case ActivityType.trainen:
        return 'Trainen';
      case ActivityType.wedstrijd:
        return 'Wedstrijd';
      case ActivityType.longeren:
        return 'Longeren';
      case ActivityType.les:
        return 'Les';
    }
  }

  String get value {
    switch (this) {
      case ActivityType.vrij:
        return 'vrij';
      case ActivityType.trainen:
        return 'trainen';
      case ActivityType.wedstrijd:
        return 'wedstrijd';
      case ActivityType.longeren:
        return 'longeren';
      case ActivityType.les:
        return 'les';
    }
  }

  static ActivityType fromString(String value) {
    switch (value) {
      case 'vrij':
        return ActivityType.vrij;
      case 'trainen':
        return ActivityType.trainen;
      case 'wedstrijd':
        return ActivityType.wedstrijd;
      case 'longeren':
        return ActivityType.longeren;
      case 'les':
        return ActivityType.les;
      default:
        return ActivityType.vrij;
    }
  }
}

class Activity {
  final String id;
  final String horseId;
  final DateTime datum;
  final ActivityType type;
  final String? notities;
  final DateTime aangemaaktOp;
  final DateTime bijgewerktOp;

  const Activity({
    required this.id,
    required this.horseId,
    required this.datum,
    required this.type,
    this.notities,
    required this.aangemaaktOp,
    required this.bijgewerktOp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'horse_id': horseId,
      'datum': datum.millisecondsSinceEpoch,
      'type': type.value,
      'notities': notities,
      'aangemaakt_op': aangemaaktOp.millisecondsSinceEpoch,
      'bijgewerkt_op': bijgewerktOp.millisecondsSinceEpoch,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'],
      horseId: map['horse_id'],
      datum: DateTime.fromMillisecondsSinceEpoch(map['datum']),
      type: ActivityTypeExtension.fromString(map['type']),
      notities: map['notities'],
      aangemaaktOp: DateTime.fromMillisecondsSinceEpoch(map['aangemaakt_op']),
      bijgewerktOp: DateTime.fromMillisecondsSinceEpoch(map['bijgewerkt_op']),
    );
  }

  Activity copyWith({
    DateTime? datum,
    ActivityType? type,
    String? notities,
  }) {
    return Activity(
      id: id,
      horseId: horseId,
      datum: datum ?? this.datum,
      type: type ?? this.type,
      notities: notities ?? this.notities,
      aangemaaktOp: aangemaaktOp,
      bijgewerktOp: DateTime.now(),
    );
  }
}