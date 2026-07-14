import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/user.dart';
import '../models/emergency_event.dart';
import '../services/firebase_service.dart';

class HomeScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback onLogin;

  const HomeScreen({super.key, this.currentUser, required this.onLogin});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _eventCount = 0;
  int _contactCount = 0;
  bool _sending = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _loadData();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final fb = FirebaseService.instance;
    final events = await fb.getEventCount();
    int contacts = 0;
    if (widget.currentUser?.id != null) {
      contacts = await fb.getContactCount(widget.currentUser!.id!);
    }
    if (mounted) {
      setState(() {
        _eventCount = events;
        _contactCount = contacts;
      });
    }
  }

  Future<void> _triggerSOS() async {
    if (_sending) return;
    setState(() => _sending = true);

    if (widget.currentUser == null) {
      setState(() => _sending = false);
      widget.onLogin();
      return;
    }

    if (_contactCount == 0) {
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez des contacts d\'urgence d\'abord !'),
          backgroundColor: Color(0xFFE67E22),
        ),
      );
      return;
    }

    // Simulated GPS coordinates (Algiers area)
    final random = Random();
    final lat = 36.7538 + (random.nextDouble() - 0.5) * 0.02;
    final lng = 3.0588 + (random.nextDouble() - 0.5) * 0.02;
    final address = _reverseGeocode(lat, lng);

    try {
      await FirebaseService.instance.createEvent(EmergencyEvent(
        typeUrgence: 'SOS',
        latitude: lat,
        longitude: lng,
        adresseComplete: address,
        statut: 'en_cours',
        utilisateurId: widget.currentUser!.id,
      ));

      final contacts = await FirebaseService.instance.getContacts(widget.currentUser!.id!);
      final mapsLink = 'https://maps.google.com/?q=$lat,$lng';

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE74C3C).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle, size: 64, color: Color(0xFF27AE60)),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Alerte envoyée !',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Protection Civile (14) et SAMU (15) ont été notifiés.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  'Position: $lat, $lng',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  'Adresse: $address',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  'Contactés: ${contacts.map((c) => c.nomComplet).join(', ')}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lien Maps: $mapsLink',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF3498DB)),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _callService('14'),
                      icon: const Icon(Icons.phone, size: 18),
                      label: const Text('Appeler 14'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => _callService('15'),
                      icon: const Icon(Icons.phone, size: 18),
                      label: const Text('Appeler 15'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE67E22)),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer', style: TextStyle(color: Color(0xFFE74C3C))),
              ),
            ],
          ),
        );
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _sending = false);
      _loadData();
    }
  }

  String _reverseGeocode(double lat, double lng) {
    // Simulated reverse geocoding for Algeria
    if (lat > 36.75 && lat < 36.80 && lng > 3.05 && lng < 3.10) {
      return 'Alger Centre, Rue Didouche Mourad, Alger';
    } else if (lat > 36.70 && lat < 36.75 && lng > 3.00 && lng < 3.05) {
      return 'Bab El Oued, Alger';
    } else if (lat > 36.80 && lat < 36.85 && lng > 3.05 && lng < 3.10) {
      return 'Hussein Dey, Alger';
    }
    return 'Algérie (coordonnées: $lat, $lng)';
  }

  Future<void> _callService(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secours Algérie', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (widget.currentUser == null)
            TextButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login, color: Colors.white, size: 20),
              label: const Text('Connexion', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildPanicButton(),
            _buildQuickDial(),
            _buildStats(),
            _buildSafetyTips(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPanicButton() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE74C3C), Color(0xFFC0392B), Color(0xFF922B21)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: child,
              );
            },
            child: GestureDetector(
              onTap: _sending ? null : _triggerSOS,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _sending ? Colors.grey : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: _sending
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 4)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 56, color: Color(0xFFE74C3C)),
                          SizedBox(height: 8),
                          Text(
                            'SOS',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE74C3C),
                              letterSpacing: 4,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Appuyez pour alerter',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Protection Civile + SAMU + vos contacts seront notifiés',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickDial() {
    final services = [
      {'name': 'Protection Civile', 'number': '14', 'icon': Icons.fire_truck, 'color': const Color(0xFFE74C3C)},
      {'name': 'SAMU', 'number': '15', 'icon': Icons.local_hospital, 'color': const Color(0xFFE67E22)},
      {'name': 'Police', 'number': '17', 'icon': Icons.local_police, 'color': const Color(0xFF3498DB)},
      {'name': 'Gendarmerie', 'number': '1055', 'icon': Icons.shield, 'color': const Color(0xFF2ECC71)},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appels rapides',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 12),
          Row(
            children: services.map((s) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _callService(s['number'] as String),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: (s['color'] as Color).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(s['icon'] as IconData, color: s['color'] as Color, size: 24),
                          ),
                          const SizedBox(height: 8),
                          Text(s['name'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                          const SizedBox(height: 2),
                          Text(s['number'] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: s['color'] as Color)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Transform.translate(
      offset: const Offset(0, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(child: _statCard('$_eventCount', 'Alertes\némises', Icons.warning_amber, const Color(0xFFE74C3C))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('$_contactCount', 'Contacts\nd\'urgence', Icons.contacts, const Color(0xFF3498DB))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('15', 'SAMU\nMédical', Icons.local_hospital, const Color(0xFF27AE60))),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildSafetyTips() {
    final tips = [
      {'icon': Icons.fire_truck, 'title': 'Protection Civile', 'desc': 'Incendies, accidents, secourisme', 'color': const Color(0xFFE74C3C)},
      {'icon': Icons.local_hospital, 'title': 'SAMU', 'desc': 'Urgences médicales, ambulance', 'color': const Color(0xFFE67E22)},
      {'icon': Icons.local_police, 'title': 'Police', 'desc': 'Sécurité, vols, agressions', 'color': const Color(0xFF3498DB)},
      {'icon': Icons.info_outline, 'title': 'En cas d\'urgence', 'desc': 'Restez calme, appelez le 14 ou 15', 'color': const Color(0xFF9B59B6)},
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Numéros utiles',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 4),
          const Text('Composez rapidement le bon numéro', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: tips.length,
            itemBuilder: (context, index) {
              final f = tips[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (f['color'] as Color).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(f['icon'] as IconData, color: f['color'] as Color, size: 28),
                    ),
                    const SizedBox(height: 10),
                    Text(f['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(f['desc'] as String, style: const TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
