import 'package:coramdeo/app/app_provider.dart';
import 'package:coramdeo/app/exame_de_consciencia/page.dart';
import 'package:coramdeo/app/liturgia_diaria/page.dart';
import 'package:coramdeo/app/liturgia_diaria/provider.dart';
import 'package:coramdeo/widgets/offline_status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'liturgiaDiariaDate': '${now.day}-${now.month}-${now.year}',
      'liturgiaDiaria_date':
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
      'liturgiaDiaria_liturgia': 'Tempo do Advento',
      'liturgiaDiaria_primeiraLeituraReferencia': 'Gn 49,2.8-10',
      'liturgiaDiaria_primeiraLeituraTitulo': 'Leitura do Livro do Gênesis',
      'liturgiaDiaria_primeiraLeituraTexto': 'Texto de leitura.',
      'liturgiaDiaria_salmoReferencia': 'Sl 71',
      'liturgiaDiaria_salmoRefrao': 'Justiça e paz.',
      'liturgiaDiaria_salmoTexto': 'Dai ao rei vossos poderes.',
      'liturgiaDiaria_evangelhoReferencia': 'Mt 1,1-17',
      'liturgiaDiaria_evangelhoTitulo': 'Evangelho segundo Mateus',
      'liturgiaDiaria_evangelhoTexto': 'Livro da origem de Jesus Cristo.',
    });
  });

  group('OfflineStatusBanner', () {
    testWidgets('exibe mensagem e dispara ações de atualizar e dispensar', (
      tester,
    ) async {
      var retried = false;
      var dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OfflineStatusBanner(
              message: 'Sem conexão · exibindo leitura salva',
              onRetry: () => retried = true,
              onDismiss: () => dismissed = true,
            ),
          ),
        ),
      );

      expect(
        find.text('Sem conexão · exibindo leitura salva'),
        findsOneWidget,
      );

      await tester.tap(find.text('Atualizar'));
      expect(retried, isTrue);

      await tester.tap(find.byTooltip('Dispensar aviso'));
      expect(dismissed, isTrue);
    });

    testWidgets(
      'LiturgiaDiariaPage exibe banner inline em vez de AlertDialog bloqueante',
      (tester) async {
        final liturgiaProvider = LiturgiaDiariaProvider();
        final appProvider = AppProvider();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<LiturgiaDiariaProvider>.value(
                value: liturgiaProvider,
              ),
              ChangeNotifierProvider<AppProvider>.value(value: appProvider),
            ],
            child: const MaterialApp(home: LiturgiaDiariaPage()),
          ),
        );
        await tester.pumpAndSettle();

        liturgiaProvider.setError('Erro de conexão');
        await tester.pumpAndSettle();

        expect(find.byType(OfflineStatusBanner), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);

        await tester.tap(find.byTooltip('Dispensar aviso'));
        await tester.pumpAndSettle();

        expect(find.byType(OfflineStatusBanner), findsNothing);
        expect(liturgiaProvider.error, isNull);
      },
    );
  });

  group('ExameDeConscienciaPage lifecycle', () {
    testWidgets('alterna abas sem erro de TabController', (tester) async {
      final appProvider = AppProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: appProvider,
          child: const MaterialApp(home: ExameDeConscienciaPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.text_snippet));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Aumentar fonte'), findsOneWidget);
      expect(find.byTooltip('Diminuir fonte'), findsOneWidget);
    });
  });
}
