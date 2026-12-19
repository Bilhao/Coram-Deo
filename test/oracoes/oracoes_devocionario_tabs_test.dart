import 'package:coramdeo/app/app_provider.dart';
import 'package:coramdeo/app/oracoes/catalog.dart';
import 'package:coramdeo/app/oracoes/page.dart';
import 'package:coramdeo/utils/base_provider.dart';
import 'package:coramdeo/utils/constants.dart';
import 'package:coramdeo/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    BaseProvider.resetCachedPrefs();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(BaseProvider.resetCachedPrefs);

  Widget buildApp({Widget home = const OracoesPage()}) {
    return ChangeNotifierProvider<AppProvider>(
      create: (_) => AppProvider(),
      child: MaterialApp(onGenerateRoute: Routes.onGenerateRoute, home: home),
    );
  }

  group('OracoesCatalog integrity', () {
    test('contains 18 unique prayers in strict normalized alphabetical order', () {
      const entries = OracoesCatalog.entries;
      expect(entries.length, 18);

      final routes = entries.map((e) => e.route).toSet();
      expect(routes.length, 18);

      final normalized =
          entries.map((e) => OracoesCatalog.normalizeForSort(e.title)).toList();
      final sorted = [...normalized]..sort();
      expect(normalized, sorted);
    });

    test('every prayer belongs to a valid non-empty category', () {
      final validCategoryIds =
          OracoesCatalog.categories.map((c) => c.id).toSet();

      for (final entry in OracoesCatalog.entries) {
        expect(
          validCategoryIds.contains(entry.categoryId),
          isTrue,
          reason: '${entry.route} has unknown category ${entry.categoryId}',
        );
      }

      var total = 0;
      for (final category in OracoesCatalog.categories) {
        final items = OracoesCatalog.entriesForCategory(category.id);
        expect(items, isNotEmpty, reason: '${category.id} should not be empty');
        total += items.length;
      }
      expect(total, OracoesCatalog.entries.length);
    });
  });

  group('OracoesPage tabs and lazy loading', () {
    testWidgets('switches to Categorias tab and lazily builds expanded cards only',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Both bottom tabs are visible.
      expect(find.widgetWithText(Tab, 'Todas'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Categorias'), findsOneWidget);
      expect(find.textContaining('Acesso rápido'), findsNothing);

      // Navigate to Categorias tab.
      await tester.tap(find.widgetWithText(Tab, 'Categorias'));
      await tester.pumpAndSettle();

      // First category starts expanded, showing its prayers.
      expect(find.text('Orações Diárias'), findsOneWidget);
      expect(find.text('Oferecimento de Obras'), findsOneWidget);

      // Collapsed category children must not be built yet (lazy loading).
      expect(find.text('Nossa Senhora'), findsOneWidget);
      expect(find.text('Santo Rosário'), findsNothing);

      // Expanding Nossa Senhora builds its prayers on demand.
      await tester.tap(find.text('Nossa Senhora'));
      await tester.pumpAndSettle();
      expect(find.text('Angelus/Regina Cæli'), findsOneWidget);
      expect(find.text('Santo Rosário'), findsOneWidget);
      expect(find.text('Lembrai-Vos'), findsOneWidget);

      // Collapsing removes the built children again.
      await tester.tap(find.text('Nossa Senhora'));
      await tester.pumpAndSettle();
      expect(find.text('Santo Rosário'), findsNothing);

      // Selected tab index is persisted.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(AppConstants.prayersViewModeKey), 1);
    });

    testWidgets('restores saved Categorias tab on reopen', (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.prayersViewModeKey: 1,
      });

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Orações Diárias'), findsOneWidget);
      expect(find.text('Eucaristia e Missa'), findsOneWidget);
    });
  });
}
