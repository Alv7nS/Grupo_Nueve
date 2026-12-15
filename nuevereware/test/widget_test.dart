import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nueve_reware/main.dart';

void main() {
  testWidgets('Abre no ecrã de entrada e entra em modo de demonstração', (tester) async {
    // Sem sessão guardada: o ecrã inicial deve levar ao ecrã de entrada.
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const NueveReWareApp());
    // Ecrã de abertura com o logótipo (~2 s) e depois o ecrã de entrada
    expect(find.text('Uma nova vida para o seu tecido'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sessão'), findsWidgets);

    await tester.enterText(find.byType(TextField).at(0), 'maria.silva@exemplo.pt');

    // Os testes não dependem do servidor: usa o modo de demonstração.
    final demo = find.text('Experimentar sem servidor (modo demonstração)');
    await tester.ensureVisible(demo);
    await tester.tap(demo);
    await tester.pumpAndSettle();

    expect(find.text('Olá, Maria!'), findsOneWidget);
    expect(find.text('Catálogo'), findsWidgets);
  });
}
