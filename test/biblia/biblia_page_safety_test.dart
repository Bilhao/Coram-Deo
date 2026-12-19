import 'package:coramdeo/app/app_provider.dart';
import 'package:coramdeo/app/biblia/data.dart';
import 'package:coramdeo/app/biblia/page_2.dart';
import 'package:coramdeo/app/biblia/provider.dart';
import 'package:coramdeo/app/biblia/widgets/bible_version_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _FakeAppProvider extends ChangeNotifier implements AppProvider {
  _FakeAppProvider({double fontSize = 12.0}) : _fontSize = fontSize;

  final double _fontSize;

  @override
  double get fontSize => _fontSize;

  @override
  Future<void> increaseFontSize() async {}

  @override
  Future<void> decreaseFontSize() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBibleProvider extends ChangeNotifier implements BibleProvider {
  _FakeBibleProvider({
    this.versesId = const ['1', '2', '3'],
    this.verses = const ['No princípio...'],
    this.isFirstChapterOfBible = true,
    this.isLastChapterOfBible = false,
  });

  @override
  final String book = 'Gênesis';

  @override
  final int chapter = 1;

  @override
  final List<String> versesId;

  @override
  final List<String> verses;

  @override
  final bool isFirstChapterOfBible;

  @override
  final bool isLastChapterOfBible;

  @override
  BibleVersion get currentVersion => BibleVersion.defaultVersion;

  @override
  List<BibleVersion> get availableBibleVersions =>
      BibleVersion.availableVersions;

  @override
  bool isVersionInstalled(String versionId) => versionId == 'ave_maria';

  @override
  bool isDownloading(String versionId) => false;

  @override
  double getDownloadProgress(String versionId) => 0.0;

  @override
  Future<void> goToPreviousChapter() async {}

  @override
  Future<void> goToNextChapter() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrapWithProviders({
  required BibleProvider bibleProvider,
  required AppProvider appProvider,
  required Widget child,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<BibleProvider>.value(value: bibleProvider),
      ChangeNotifierProvider<AppProvider>.value(value: appProvider),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('BibliaPage2 handles mismatched verse arrays without RangeError',
      (tester) async {
    final bible = _FakeBibleProvider(
      versesId: const ['1', '2', '3'],
      verses: const ['Primeiro versículo'],
      isFirstChapterOfBible: true,
      isLastChapterOfBible: true,
    );
    final app = _FakeAppProvider(fontSize: 12.0);

    await tester.pumpWidget(
      _wrapWithProviders(
        bibleProvider: bible,
        appProvider: app,
        child: const BibliaPage2(),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Primeiro versículo'), findsOneWidget);
    expect(find.textContaining('2.'), findsNothing);

    // Verse number font size must stay readable (>= 11.0) even at min 12.0.
    final richText = tester.widget<Text>(find.textContaining('1.'));
    final numberSpan = (richText.textSpan as TextSpan).children!.first as TextSpan;
    expect(numberSpan.style!.fontSize, greaterThanOrEqualTo(11.0));

    // Boundary navigation buttons reflect provider getters.
    final prevButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.arrow_back),
    );
    final nextButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.arrow_forward),
    );
    expect(prevButton.onPressed, isNull);
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('BibleVersionBottomSheet ListView is scrollable on small screens',
      (tester) async {
    final bible = _FakeBibleProvider();
    final app = _FakeAppProvider();

    await tester.pumpWidget(
      _wrapWithProviders(
        bibleProvider: bible,
        appProvider: app,
        child: const Scaffold(body: BibleVersionBottomSheet()),
      ),
    );
    await tester.pump();

    final listView = tester.widget<ListView>(find.byType(ListView));
    expect(listView.physics, isNot(isA<NeverScrollableScrollPhysics>()));
  });
}
