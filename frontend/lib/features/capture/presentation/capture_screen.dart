import 'package:flutter/material.dart';

/// Écran principal — viewfinder caméra + boutons photo/vidéo/micro.
/// Squelette jour 1 : structure et navigation en place, intégration caméra
/// et inférence TFLite prévues aux jours 3-4 du planning.
class CaptureScreen extends StatelessWidget {
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture')),
      body: const Center(
        child: Text('Viewfinder caméra — à intégrer (jours 3-4)'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
