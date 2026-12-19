import 'dart:io';

import 'package:coramdeo/app/search/model.dart';
import 'package:coramdeo/app/search/page.dart';
import 'package:coramdeo/app/search/provider.dart';
import 'package:coramdeo/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SearchProvider unit tests', () {
    test('normalizeForSearch remove acentos e padroniza caixa', () {
      expect(
        SearchProvider.normalizeForSearch('Adoração e Bênção'),
        'adoracao e bencao',
      );
      expect(SearchProvider.normalizeForSearch('Rosário'), 'rosario');
      expect(SearchProvider.normalizeForSearch('Cæli'), 'caeli');
      expect(SearchProvider.normalizeForSearch('Josemaría'), 'josemaria');
    });

    test('formatBookName formata os 7 clássicos corretamente', () {
      expect(SearchProvider.formatBookName('caminho'), 'Caminho');
      expect(SearchProvider.formatBookName('sulco'), 'Sulco');
      expect(SearchProvider.formatBookName('forja'), 'Forja');
      expect(
        SearchProvider.formatBookName('amigos_de_deus'),
        'Amigos de Deus',
      );
      expect(
        SearchProvider.formatBookName('e_cristo_que_passa'),
        'É Cristo que passa',
      );
      expect(
        SearchProvider.formatBookName('santo_rosario_livro'),
        'Santo Rosário',
      );
      expect(SearchProvider.formatBookName('via_sacra_livro'), 'Via Sacra');
    });

    test('busca com menos de 3 caracteres limpa resultados', () async {
      final provider = SearchProvider();
      await provider.search('  ab  ');

      expect(provider.results, isEmpty);
      expect(provider.hasSearched, isFalse);
      expect(provider.isLoading, isFalse);
    });

    test('busca de orações funciona sem acentos', () async {
      final provider = SearchProvider();
      await provider.search('rosario');

      expect(
        provider.results.any(
          (r) =>
              r.type == SearchResultType.oracao && r.title == 'Santo Rosário',
        ),
        isTrue,
      );

      await provider.search('bencao');
      expect(
        provider.results.any(
          (r) =>
              r.type == SearchResultType.oracao &&
              r.title == 'Adoração e Bênção com o Santíssimo',
        ),
        isTrue,
      );
    });

    test('clear() restaura estado inicial', () {
      final provider = SearchProvider();
      provider.setResultsForTesting(
        query: 'Rosário',
        results: const [
          SearchResult(
            title: 'Santo Rosário',
            subtitle: 'Oração',
            type: SearchResultType.oracao,
            data: {'route': 'santo-rosario'},
          ),
        ],
      );
      expect(provider.hasSearched, isTrue);
      expect(provider.results, hasLength(1));

      provider.clear();
      expect(provider.hasSearched, isFalse);
      expect(provider.lastQuery, isEmpty);
      expect(provider.results, isEmpty);
    });

    test('provider.dart não contém interpolações Dart escapadas', () {
      final source = File('lib/app/search/provider.dart').readAsStringSync();
      expect(source, isNot(contains(r'%\$query%')));
      expect(source, isNot(contains(r'\${snippet')));
      expect(source, isNot(contains(r'\$displayTitle')));
      expect(source, isNot(contains(r'\$bookName')));
    });
  });

  group('GlobalSearchPage widget tests', () {
    ThemeData buildLightTheme() {
      return ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
          seedColor: const Color(AppConstants.defaultColorSeed),
          primary: const Color(AppConstants.defaultColorSeed),
          brightness: Brightness.light,
        ),
      );
    }

    testWidgets(
      'estado inicial exibe convite e sugestões sem "Nenhum resultado encontrado"',
      (tester) async {
        final provider = SearchProvider();
        await tester.pumpWidget(
          MaterialApp(
            theme: buildLightTheme(),
            home: GlobalSearchPage(searchProvider: provider),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('O que você quer ler ou rezar?'),
          findsOneWidget,
        );
        expect(find.text('Rosário'), findsOneWidget);
        expect(find.text('Caminho'), findsOneWidget);
        expect(find.textContaining('Nada encontrado'), findsNothing);

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.style?.color, isNot(Colors.white));
      },
    );

    testWidgets('botão limpar restaura o estado inicial', (tester) async {
      final provider = SearchProvider();
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: GlobalSearchPage(searchProvider: provider),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Rosário');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Limpar busca'), findsOneWidget);

      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pumpAndSettle();

      expect(provider.lastQuery, isEmpty);
      expect(find.text('O que você quer ler ou rezar?'), findsOneWidget);
    });

    testWidgets('exibe mensagem contextual quando não há resultados', (
      tester,
    ) async {
      final provider = SearchProvider();
      provider.setResultsForTesting(query: 'xyzabc', results: const []);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: GlobalSearchPage(searchProvider: provider),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nada encontrado para "xyzabc"'), findsOneWidget);
    });

    testWidgets('filtra resultados por categoria usando FilterChips', (
      tester,
    ) async {
      final provider = SearchProvider();
      provider.setResultsForTesting(
        query: 'rosário',
        results: const [
          SearchResult(
            title: 'Santo Rosário',
            subtitle: 'Oração',
            type: SearchResultType.oracao,
            data: {'route': 'santo-rosario'},
          ),
          SearchResult(
            title: 'Caminho - Ponto 562',
            subtitle: 'O Santo Rosário é uma arma poderosa.',
            type: SearchResultType.livro,
            data: {
              'bookName': 'caminho',
              'contentId': 562,
              'title': 'Caminho',
            },
          ),
          SearchResult(
            title: 'São Lucas 1:28',
            subtitle: 'Ave, cheia de graça, o Senhor é contigo.',
            type: SearchResultType.biblia,
            data: {
              'book': 'São Lucas',
              'chapter': 1,
              'verse_id': 28,
              'testament': 'New',
            },
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: GlobalSearchPage(searchProvider: provider),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3 resultados'), findsOneWidget);
      expect(find.text('Santo Rosário'), findsOneWidget);
      expect(find.text('Caminho - Ponto 562'), findsOneWidget);
      expect(find.text('São Lucas 1:28'), findsOneWidget);

      await tester.tap(find.text('Livros (1)'));
      await tester.pumpAndSettle();

      expect(find.text('1 resultado'), findsOneWidget);
      expect(find.text('Caminho - Ponto 562'), findsOneWidget);
      expect(find.text('Santo Rosário'), findsNothing);
      expect(find.text('São Lucas 1:28'), findsNothing);
    });
  });
}
