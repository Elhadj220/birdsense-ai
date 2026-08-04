import 'package:flutter/material.dart';

/// Dashboard — 3 métriques (observations, espèces, courbe) + export CSV.
/// Squelette jour 1, intégration prévue au jour 8 du planning.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: const Center(child: Text('Dashboard — à intégrer (jour 8)')),
    );
  }
}
