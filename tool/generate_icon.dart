import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  print('🎨 Génération de l\'icône...');
  
  // Créer le dossier assets
  Directory('assets').createSync();
  
  // Créer une image 1024x1024
  final image = img.Image(width: 1024, height: 1024);
  
  // Fond violet
  for (int y = 0; y < 1024; y++) {
    for (int x = 0; x < 1024; x++) {
      image.setPixelRgba(x, y, 75, 0, 130, 255); // Violet
    }
  }
  
  // Cercle blanc au centre
  for (int y = 212; y < 812; y++) {
    for (int x = 212; x < 812; x++) {
      int dx = x - 512;
      int dy = y - 512;
      if (dx * dx + dy * dy <= 300 * 300) {
        image.setPixelRgba(x, y, 255, 255, 255, 255); // Blanc
      }
    }
  }
  
  // Rectangle orange (symbole π simplifié)
  for (int y = 400; y < 500; y++) {
    for (int x = 400; x < 700; x++) {
      image.setPixelRgba(x, y, 255, 165, 0, 255); // Orange
    }
  }
  
  for (int y = 500; y < 600; y++) {
    for (int x = 450; x < 500; x++) {
      image.setPixelRgba(x, y, 255, 165, 0, 255); // Orange
    }
    for (int x = 600; x < 650; x++) {
      image.setPixelRgba(x, y, 255, 165, 0, 255); // Orange
    }
  }
  
  // Sauvegarder
  final png = img.encodePng(image);
  File('assets/icon.png').writeAsBytesSync(png);
  
  print('✅ Icône générée dans assets/icon.png');
}