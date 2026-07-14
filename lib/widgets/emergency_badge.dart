import 'package:flutter/material.dart';

class EmergencyBadge extends StatelessWidget {
  final String statut;
  final double size;

  const EmergencyBadge({super.key, required this.statut, this.size = 40});

  Color _getColor() {
    switch (statut) {
      case 'en_cours':
        return const Color(0xFFE74C3C);
      case 'termine':
        return const Color(0xFF27AE60);
      case 'annule':
        return Colors.grey;
      default:
        return const Color(0xFFE74C3C);
    }
  }

  String _getLabel() {
    switch (statut) {
      case 'en_cours':
        return 'Urgence';
      case 'termine':
        return 'Terminé';
      case 'annule':
        return 'Annulé';
      default:
        return statut;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      alignment: Alignment.center,
      child: Text(
        _getLabel(),
        style: TextStyle(
          fontSize: size * 0.3,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
