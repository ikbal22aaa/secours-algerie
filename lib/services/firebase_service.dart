import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as model;
import '../models/emergency_contact.dart';
import '../models/emergency_event.dart';
import '../models/emergency_service.dart';

class FirebaseService {
  static final FirebaseService instance = FirebaseService._init();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseService._init();

  model.User? _currentFirebaseUser;
  model.User? get currentFirebaseUser => _currentFirebaseUser;

  // ─── AUTH ───────────────────────────────────────────────────

  Future<model.User?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    _currentFirebaseUser = await _getUserFromFirestore(credential.user!.uid);
    return _currentFirebaseUser;
  }

  Future<model.User> register(model.User user, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: user.email,
      password: password,
    );
    final uid = credential.user!.uid;
    await _firestore.collection('users').doc(uid).set(user.toJson());
    _currentFirebaseUser = model.User(
      id: uid,
      nomComplet: user.nomComplet,
      email: user.email,
      telephone: user.telephone,
      dateInscription: user.dateInscription,
    );
    return _currentFirebaseUser!;
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentFirebaseUser = null;
  }

  Future<model.User?> getUserById(String uid) async {
    return _getUserFromFirestore(uid);
  }

  Future<model.User?> _getUserFromFirestore(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return model.User.fromJson(doc.data()!, docId: doc.id);
  }

  // ─── EMERGENCY CONTACTS ─────────────────────────────────────

  Future<List<EmergencyContact>> getContacts(String userId) async {
    final snapshot = await _firestore
        .collection('contacts_urgence')
        .where('utilisateurId', isEqualTo: userId)
        .where('actif', isEqualTo: true)
        .orderBy('dateAjout', descending: true)
        .get();
    return snapshot.docs.map((doc) => EmergencyContact.fromJson(doc.data(), docId: doc.id)).toList();
  }

  Future<String> addContact(EmergencyContact contact) async {
    final doc = await _firestore.collection('contacts_urgence').add(contact.toJson());
    return doc.id;
  }

  Future<void> updateContact(EmergencyContact contact) async {
    await _firestore.collection('contacts_urgence').doc(contact.id).update(contact.toJson());
  }

  Future<void> deleteContact(String id) async {
    await _firestore.collection('contacts_urgence').doc(id).delete();
  }

  Future<int> getContactCount(String userId) async {
    final snapshot = await _firestore
        .collection('contacts_urgence')
        .where('utilisateurId', isEqualTo: userId)
        .where('actif', isEqualTo: true)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ─── EMERGENCY EVENTS ───────────────────────────────────────

  Future<String> createEvent(EmergencyEvent event) async {
    final doc = await _firestore.collection('evenements_urgence').add(event.toJson());
    return doc.id;
  }

  Future<List<EmergencyEvent>> getUserEvents(String userId) async {
    final snapshot = await _firestore
        .collection('evenements_urgence')
        .where('utilisateurId', isEqualTo: userId)
        .orderBy('dateEvenement', descending: true)
        .get();
    return snapshot.docs.map((doc) => EmergencyEvent.fromJson(doc.data(), docId: doc.id)).toList();
  }

  Future<List<EmergencyEvent>> getAllEvents() async {
    final snapshot = await _firestore
        .collection('evenements_urgence')
        .orderBy('dateEvenement', descending: true)
        .get();
    return snapshot.docs.map((doc) => EmergencyEvent.fromJson(doc.data(), docId: doc.id)).toList();
  }

  Future<int> getEventCount() async {
    final snapshot = await _firestore.collection('evenements_urgence').count().get();
    return snapshot.count ?? 0;
  }

  Future<void> updateEventStatus(String id, String statut) async {
    await _firestore.collection('evenements_urgence').doc(id).update({'statut': statut});
  }

  // ─── EMERGENCY SERVICES ─────────────────────────────────────

  Future<List<EmergencyService>> getServices({String? type, String? wilaya}) async {
    Query query = _firestore.collection('services_urgence');
    if (type != null && type.isNotEmpty) {
      query = query.where('type', isEqualTo: type);
    }
    if (wilaya != null && wilaya.isNotEmpty) {
      query = query.where('wilaya', isEqualTo: wilaya);
    }
    final snapshot = await query.orderBy('type').get();
    return snapshot.docs.map((doc) => EmergencyService.fromJson(doc.data() as Map<String, dynamic>, docId: doc.id)).toList();
  }

  Future<List<String>> getServiceTypes() async {
    final snapshot = await _firestore.collection('services_urgence').get();
    final types = snapshot.docs.map((doc) => doc.data()['type'] as String).toSet().toList();
    types.sort();
    return types;
  }

  Future<void> seedServices() async {
    final existing = await _firestore.collection('services_urgence').limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final services = [
      {'nom': 'Protection Civile - Alger', 'type': 'Protection Civile', 'telephone': '14', 'wilaya': 'Alger', 'adresse': 'Route Nationale 11, Alger Centre', 'description': 'Urgences générales, incendies, accidents'},
      {'nom': 'SAMU - Alger', 'type': 'SAMU', 'telephone': '15', 'wilaya': 'Alger', 'adresse': 'CHU Mustapha, Alger', 'description': 'Urgences médicales - Service d\'Aide Médicale Urgente'},
      {'nom': 'Sûreté Nationale', 'type': 'Police', 'telephone': '17', 'wilaya': 'Alger', 'description': 'Police Secours - Appel d\'urgence'},
      {'nom': 'Gendarmerie Nationale', 'type': 'Gendarmerie', 'telephone': '1055', 'wilaya': 'Alger', 'description': 'Gendarmerie - Zones rurales et autoroutes'},
      {'nom': 'Protection Civile - Oran', 'type': 'Protection Civile', 'telephone': '14', 'wilaya': 'Oran', 'adresse': 'Bd de l\'ALN, Oran', 'description': 'Urgences générales Oran'},
      {'nom': 'SAMU - Oran', 'type': 'SAMU', 'telephone': '15', 'wilaya': 'Oran', 'adresse': 'EHU Oran', 'description': 'Urgences médicales Oran'},
      {'nom': 'Protection Civile - Constantine', 'type': 'Protection Civile', 'telephone': '14', 'wilaya': 'Constantine', 'description': 'Urgences générales Constantine'},
      {'nom': 'SAMU - Constantine', 'type': 'SAMU', 'telephone': '15', 'wilaya': 'Constantine', 'adresse': 'CHU Constantine', 'description': 'Urgences médicales Constantine'},
      {'nom': 'Protection Civile - Annaba', 'type': 'Protection Civile', 'telephone': '14', 'wilaya': 'Annaba', 'description': 'Urgences générales Annaba'},
      {'nom': 'SAMU - Blida', 'type': 'SAMU', 'telephone': '15', 'wilaya': 'Blida', 'adresse': 'Hôpital Frantz Fanon', 'description': 'Urgences médicales Blida'},
      {'nom': 'Centre Anti-Poison', 'type': 'Medical', 'telephone': '021231010', 'wilaya': 'Alger', 'description': 'Centre Anti-Poison et de Pharmacovigilance'},
      {'nom': 'Croissant Rouge Algérien', 'type': 'Secours', 'telephone': '021652222', 'wilaya': 'Alger', 'description': 'Aide humanitaire et secourisme'},
    ];
    for (final s in services) {
      await _firestore.collection('services_urgence').add(s);
    }
  }
}
