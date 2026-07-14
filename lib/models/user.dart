class User {
  final String? id;
  final String nomComplet;
  final String email;
  final String? telephone;
  final String dateInscription;

  User({
    this.id,
    required this.nomComplet,
    required this.email,
    this.telephone,
    String? dateInscription,
  }) : dateInscription = dateInscription ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() {
    return {
      'nomComplet': nomComplet,
      'email': email,
      'telephone': telephone,
      'dateInscription': dateInscription,
    };
  }

  factory User.fromJson(Map<String, dynamic> map, {String? docId}) {
    return User(
      id: docId ?? map['id'] as String?,
      nomComplet: map['nomComplet'] as String? ?? map['nom_complet'] as String,
      email: map['email'] as String,
      telephone: map['telephone'] as String?,
      dateInscription: map['dateInscription'] as String? ?? map['date_inscription'] as String?,
    );
  }
}
