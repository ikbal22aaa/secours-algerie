import 'package:flutter/material.dart';
import '../models/emergency_service.dart';
import '../services/firebase_service.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  List<EmergencyService> _services = [];
  List<String> _types = [];
  String? _selectedType;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    final fb = FirebaseService.instance;
    final services = await fb.getServices();
    final types = await fb.getServiceTypes();

    if (mounted) {
      setState(() {
        _services = services;
        _types = types;
        _loading = false;
      });
    }
  }

  Future<void> _filterByType(String? type) async {
    setState(() {
      _selectedType = type;
      _loading = true;
    });

    final fb = FirebaseService.instance;
    final services = await fb.getServices(type: type);

    if (mounted) {
      setState(() {
        _services = services;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Services d\'urgence')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('Tous', null, _selectedType == null),
                  ..._types.map((t) => _filterChip(t, t, _selectedType == t)),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFE74C3C)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: _services.length,
                    itemBuilder: (_, i) => _serviceCard(_services[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? value, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => _filterByType(value),
        selectedColor: const Color(0xFFE74C3C).withValues(alpha: 0.15),
        checkmarkColor: const Color(0xFFE74C3C),
        labelStyle: TextStyle(
          color: selected ? const Color(0xFFE74C3C) : Colors.grey,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _serviceCard(EmergencyService service) {
    IconData icon;
    Color color;
    switch (service.type) {
      case 'Protection Civile':
        icon = Icons.fire_truck;
        color = const Color(0xFFE74C3C);
        break;
      case 'SAMU':
        icon = Icons.local_hospital;
        color = const Color(0xFFE67E22);
        break;
      case 'Police':
        icon = Icons.local_police;
        color = const Color(0xFF3498DB);
        break;
      case 'Gendarmerie':
        icon = Icons.shield;
        color = const Color(0xFF2ECC71);
        break;
      default:
        icon = Icons.medical_services;
        color = const Color(0xFF9B59B6);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.nom,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2C3E50)),
                  ),
                  const SizedBox(height: 4),
                  if (service.wilaya != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(service.wilaya!, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  if (service.description != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        service.description!,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                service.telephone,
                style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
