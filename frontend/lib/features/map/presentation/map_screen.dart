import 'package:flutter/material.dart';

/// Carte des observations — flutter_map + clustering.
/// Squelette jour 1, intégration prévue au jour 6 du planning.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carte')),
      body: const Center(child: Text('Carte des observations — à intégrer (jour 6)')),
    );
  }
}
