class EmergencyContact {
  final String? id;
  final String nomComplet;
  final String telephone;
  final String? relation;
  final bool actif;
  final String dateAjout;
  final String? utilisateurId;

  EmergencyContact({
    this.id,
    required this.nomComplet,
    required this.telephone,
    this.relation,
    this.actif = true,
    String? dateAjout,
    this.utilisateurId,
  }) : dateAjout = dateAjout ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() {
    return {
      'nomComplet': nomComplet,
      'telephone': telephone,
      'relation': relation,
      'actif': actif,
      'dateAjout': dateAjout,
      'utilisateurId': utilisateurId,
    };
  }

  factory EmergencyContact.fromJson(Map<String, dynamic> map, {String? docId}) {
    return EmergencyContact(
      id: docId ?? map['id'] as String?,
      nomComplet: map['nomComplet'] as String? ?? map['nom_complet'] as String,
      telephone: map['telephone'] as String,
      relation: map['relation'] as String?,
      actif: map['actif'] as bool? ?? (map['actif'] as int?) == 1,
      dateAjout: map['dateAjout'] as String? ?? map['date_ajout'] as String?,
      utilisateurId: map['utilisateurId'] as String? ?? map['utilisateur_id'] as String?,
    );
  }
}
