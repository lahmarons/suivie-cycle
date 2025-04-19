import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:femmeapplication/main.dart';

void main() {
  testWidgets('Application démarre correctement', (WidgetTester tester) async {
    // Construisez notre app et déclenchez un frame.
    await tester.pumpWidget(MyApp());

    // Vérifiez que l'application démarre sans erreur
    expect(find.byType(MaterialApp), findsOneWidget);
    
    // Vérifiez que le titre de l'AppBar est correct
    expect(find.text('Mon Application'), findsOneWidget);
    
    // Vérifiez que CalendrierPage est présent
    expect(find.byType(CalendrierPage), findsOneWidget);
  });
}

mixin CalendrierPage {
}
