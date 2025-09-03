class Horse {
  final String id;
  final String naam;
  final String kleur;
  final String ras;
  final DateTime geboortedatum;
  final String? afbeelding;
  final String? hoefsmidNummer;
  final String? dierenartsnummer;
  final String? tandartsNummer;
  final DateTime aangemaaktOp;
  final DateTime bijgewerktOp;

  const Horse({
    required this.id,
    required this.naam,
    required this.kleur,
    required this.ras,
    required this.geboortedatum,
    this.afbeelding,
    this.hoefsmidNummer,
    this.dierenartsnummer,
    this.tandartsNummer,
    required this.aangemaaktOp,
    required this.bijgewerktOp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'naam': naam,
      'kleur': kleur,
      'ras': ras,
      'geboortedatum': geboortedatum.millisecondsSinceEpoch,
      'afbeelding': afbeelding,
      'hoefsmid_nummer': hoefsmidNummer,
      'dierenarts_nummer': dierenartsnummer,
      'tandarts_nummer': tandartsNummer,
      'aangemaakt_op': aangemaaktOp.millisecondsSinceEpoch,
      'bijgewerkt_op': bijgewerktOp.millisecondsSinceEpoch,
    };
  }

  factory Horse.fromMap(Map<String, dynamic> map) {
    return Horse(
      id: map['id'],
      naam: map['naam'],
      kleur: map['kleur'],
      ras: map['ras'],
      geboortedatum: DateTime.fromMillisecondsSinceEpoch(map['geboortedatum']),
      afbeelding: map['afbeelding'],
      hoefsmidNummer: map['hoefsmid_nummer'],
      dierenartsnummer: map['dierenarts_nummer'],
      tandartsNummer: map['tandarts_nummer'],
      aangemaaktOp: DateTime.fromMillisecondsSinceEpoch(map['aangemaakt_op']),
      bijgewerktOp: DateTime.fromMillisecondsSinceEpoch(map['bijgewerkt_op']),
    );
  }

  Horse copyWith({
    String? naam,
    String? kleur,
    String? ras,
    DateTime? geboortedatum,
    String? afbeelding,
    String? hoefsmidNummer,
    String? dierenartsnummer,
    String? tandartsNummer,
  }) {
    return Horse(
      id: id,
      naam: naam ?? this.naam,
      kleur: kleur ?? this.kleur,
      ras: ras ?? this.ras,
      geboortedatum: geboortedatum ?? this.geboortedatum,
      afbeelding: afbeelding ?? this.afbeelding,
      hoefsmidNummer: hoefsmidNummer ?? this.hoefsmidNummer,
      dierenartsnummer: dierenartsnummer ?? this.dierenartsnummer,
      tandartsNummer: tandartsNummer ?? this.tandartsNummer,
      aangemaaktOp: aangemaaktOp,
      bijgewerktOp: DateTime.now(),
    );
  }

  int get leeftijd {
    final nu = DateTime.now();
    int leeftijd = nu.year - geboortedatum.year;
    if (nu.month < geboortedatum.month ||
        (nu.month == geboortedatum.month && nu.day < geboortedatum.day)) {
      leeftijd--;
    }
    return leeftijd;
  }
}