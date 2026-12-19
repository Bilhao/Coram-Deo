import 'dart:math' as math;

import 'package:coramdeo/app/app_provider.dart';
import 'package:coramdeo/app/livros/provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookReadingPage extends StatefulWidget {
  final String bookName;
  final List<int>? points;
  final String? title;

  const BookReadingPage({
    super.key,
    required this.bookName,
    this.points,
    this.title,
  });

  @override
  State<BookReadingPage> createState() => _BookReadingPageState();
}

class _BookReadingPageState extends State<BookReadingPage> {
  final Map<int, GlobalKey> _pointKeys = {};
  String _lastPointContext = '';

  GlobalKey _keyForIndex(int index) =>
      _pointKeys.putIfAbsent(index, () => GlobalKey());

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => BookIndexProvider(
        bookName: widget.bookName,
        initialPoints: widget.points,
        initialTitle: widget.title,
      ),
      child: Consumer2<BookIndexProvider, AppProvider>(
        builder: (context, provider, fs, child) {
          final pointContext =
              '${provider.currentChapterId}:${provider.currentChapterName}';
          if (_lastPointContext != pointContext) {
            _lastPointContext = pointContext;
            _pointKeys.clear();
          }
          final itemCount = math.min(
            provider.contentIds.length,
            provider.content.length,
          );
          return Scaffold(
            appBar: AppBar(
              title: Text(
                widget.title ??
                    switch (widget.bookName) {
                      "caminho" => "Caminho",
                      "sulco" => "Sulco",
                      "forja" => "Forja",
                      "amigos_de_deus" => "Amigos de Deus",
                      "e_cristo_que_passa" => "É Cristo que passa",
                      "santo_rosario_livro" => "Santo Rosário",
                      "via_sacra_livro" => "Via Sacra",
                      _ => widget.bookName,
                    },
                maxLines: 2,
                style: const TextStyle(fontSize: 20),
              ),
              actions: [
                IconButton(
                  tooltip: 'Diminuir fonte',
                  onPressed: fs.decreaseFontSize,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  tooltip: 'Aumentar fonte',
                  onPressed: fs.increaseFontSize,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            body: SafeArea(
              child: SelectionArea(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  itemCount != 1 && widget.points == null
                                      ? ExpansionTile(
                                          title: const Text(
                                            "Pontos do capítulo",
                                            style: TextStyle(fontSize: 18),
                                          ),
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Wrap(
                                                spacing: 5,
                                                children: [
                                                  for (
                                                    int i = 0;
                                                    i < itemCount;
                                                    i++
                                                  ) ...[
                                                    FilledButton.tonal(
                                                      onPressed: () {
                                                        final targetContext =
                                                            _pointKeys[i]
                                                                ?.currentContext;
                                                        if (targetContext !=
                                                            null) {
                                                          Scrollable.ensureVisible(
                                                            targetContext,
                                                            duration:
                                                                const Duration(
                                                                  milliseconds:
                                                                      700,
                                                                ),
                                                            curve: Curves
                                                                .decelerate,
                                                          );
                                                        }
                                                      },
                                                      style: ButtonStyle(
                                                        shape:
                                                            WidgetStateProperty.all<
                                                              RoundedRectangleBorder
                                                            >(
                                                              RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      10.0,
                                                                    ),
                                                              ),
                                                            ),
                                                        fixedSize:
                                                            WidgetStateProperty.all<
                                                              Size
                                                            >(
                                                              const Size(40, 40),
                                                            ),
                                                        padding:
                                                            WidgetStateProperty.all<
                                                              EdgeInsetsGeometry
                                                            >(EdgeInsets.zero),
                                                      ),
                                                      child: Text(
                                                        "${provider.contentIds[i]}",
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        )
                                      : const SizedBox.shrink(),
                                  for (int i = 0; i < itemCount; i++) ...[
                                    const Divider(
                                      height: 15,
                                      color: Colors.transparent,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      child: Text.rich(
                                        key: _keyForIndex(i),
                                        TextSpan(
                                          children: [
                                            itemCount != 1 ||
                                                    widget.points != null
                                                ? TextSpan(
                                                    text:
                                                        provider
                                                                .titles
                                                                .isNotEmpty &&
                                                            i <
                                                                provider
                                                                    .titles
                                                                    .length &&
                                                            provider
                                                                .titles[i]
                                                                .isNotEmpty
                                                        ? "${provider.titles[i]}\n"
                                                        : (provider
                                                                      .contentIds[i] ==
                                                                  0
                                                              ? ""
                                                              : "${provider.contentIds[i]}\n"),
                                                    style: TextStyle(
                                                      fontSize: fs.fontSize + 3,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  )
                                                : const TextSpan(),
                                            TextSpan(
                                              text: provider.content[i],
                                              style: TextStyle(
                                                fontSize: fs.fontSize,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  const Divider(
                                    height: 15,
                                    color: Colors.transparent,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (widget.points == null)
                            Container(
                              padding: const EdgeInsets.only(
                                right: 8.0,
                                left: 8.0,
                                top: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                border: Border(
                                  top: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outline
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    tooltip: 'Capítulo anterior',
                                    onPressed:
                                        provider.currentChapterId ==
                                            provider.fistChapterId
                                        ? null
                                        : () {
                                            provider.changeChapter(
                                              provider.currentChapterId -
                                                  provider.fistChapterId -
                                                  1,
                                            );
                                          },
                                    icon: const Icon(Icons.arrow_back),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    style: IconButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 6.0,
                                        bottom: 2.0,
                                      ),
                                      child: Text(
                                        "${provider.currentChapterId} - ${provider.currentChapterName}",
                                        style: const TextStyle(fontSize: 16.0),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Próximo capítulo',
                                    onPressed:
                                        provider.currentChapterId ==
                                            provider.chapterIds.length +
                                                provider.fistChapterId -
                                                1
                                        ? null
                                        : () {
                                            provider.changeChapter(
                                              provider.currentChapterId -
                                                  provider.fistChapterId +
                                                  1,
                                            );
                                          },
                                    icon: const Icon(Icons.arrow_forward),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    style: IconButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ),
                      ],
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}
