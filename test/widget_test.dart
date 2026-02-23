import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ai_math_game/models/player.dart';
import 'package:ai_math_game/screens/home_screen.dart';
import 'package:ai_math_game/screens/level_select_screen.dart';

void main() {
  testWidgets('Game loads correctly', (WidgetTester tester) async {
    // Créer un player pour le test
    final player = Player();
    
    // Utiliser MultiProvider pour fournir le player
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Player>.value(value: player),
        ],
        child: MaterialApp(
          home: HomeScreen(), // Ou LevelSelectScreen selon votre configuration
        ),
      ),
    );
    
    // Attendre que les animations se terminent
    await tester.pumpAndSettle();
    
    // Vérifier que l'application se lance
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Level select screen displays', (WidgetTester tester) async {
    final player = Player();
    
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Player>.value(value: player),
        ],
        child: MaterialApp(
          home: LevelSelectScreen(),
        ),
      ),
    );
    
    await tester.pumpAndSettle();
    
    // Vérifier la présence des éléments
    expect(find.text('Choisis ta classe'), findsOneWidget);
    expect(find.text('6ème'), findsOneWidget);
    expect(find.text('5ème'), findsOneWidget);
  });

  testWidgets('Home screen displays correctly', (WidgetTester tester) async {
    final player = Player();
    
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Player>.value(value: player),
        ],
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );
    
    await tester.pumpAndSettle();
    
    // Vérifier la présence d'éléments sur l'écran d'accueil
    expect(find.text('MATH'), findsOneWidget);
    expect(find.text('ADVENTURE'), findsOneWidget);
    expect(find.text('COMMENCER'), findsOneWidget);
  });
}

// N'oubliez pas d'importer vos écrans
