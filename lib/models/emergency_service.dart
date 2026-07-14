class EmergencyService {
  final String? id;
  final String nom;
  final String type;
  final String telephone;
  final String? wilaya;
  final String? adresse;
  final String? description;

  EmergencyService({
    this.id,
    required this.nom,
    required this.type,
    required this.telephone,
    this.wilaya,
    this.adresse,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'type': type,
      'telephone': telephone,
      'wilaya': wilaya,
      'adresse': adresse,
      'description': description,
    };
  }

  factory EmergencyService.fromJson(Map<String, dynamic> map, {String? docId}) {
    return EmergencyService(
      id: docId ?? map['id'] as String?,
      nom: map['nom'] as String,
      type: map['type'] as String,
      telephone: map['telephone'] as String,
      wilaya: map['wilaya'] as String?,
      adresse: map['adresse'] as String?,
      description: map['description'] as String?,
    );
  }
}
