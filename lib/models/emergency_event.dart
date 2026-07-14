class EmergencyEvent {
  final String? id;
  final String typeUrgence;
  final double? latitude;
  final double? longitude;
  final String? adresseComplete;
  final String? audioPath;
  final String statut;
  final String? serviceContacte;
  final String dateEvenement;
  final String? utilisateurId;

  EmergencyEvent({
    this.id,
    required this.typeUrgence,
    this.latitude,
    this.longitude,
    this.adresseComplete,
    this.audioPath,
    this.statut = 'en_cours',
    this.serviceContacte,
    String? dateEvenement,
    this.utilisateurId,
  }) : dateEvenement = dateEvenement ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() {
    return {
      'typeUrgence': typeUrgence,
      'latitude': latitude,
      'longitude': longitude,
      'adresseComplete': adresseComplete,
      'audioPath': audioPath,
      'statut': statut,
      'serviceContacte': serviceContacte,
      'dateEvenement': dateEvenement,
      'utilisateurId': utilisateurId,
    };
  }

  factory EmergencyEvent.fromJson(Map<String, dynamic> map, {String? docId}) {
    return EmergencyEvent(
      id: docId ?? map['id'] as String?,
      typeUrgence: map['typeUrgence'] as String? ?? map['type_urgence'] as String,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      adresseComplete: map['adresseComplete'] as String? ?? map['adresse_complete'] as String?,
      audioPath: map['audioPath'] as String? ?? map['audio_path'] as String?,
      statut: map['statut'] as String? ?? 'en_cours',
      serviceContacte: map['serviceContacte'] as String? ?? map['service_contacte'] as String?,
      dateEvenement: map['dateEvenement'] as String? ?? map['date_evenement'] as String?,
      utilisateurId: map['utilisateurId'] as String? ?? map['utilisateur_id'] as String?,
    );
  }
}
