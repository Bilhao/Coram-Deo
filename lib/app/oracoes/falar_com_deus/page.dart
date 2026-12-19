import 'package:coramdeo/widgets/offline_status_banner.dart';
import 'package:flutter/material.dart';
import 'package:coramdeo/app/oracoes/falar_com_deus/provider.dart';
import 'package:provider/provider.dart';

import '../../app_provider.dart';

class FalarComDeusPage extends StatefulWidget {
  const FalarComDeusPage({super.key});

  @override
  State<FalarComDeusPage> createState() => _FalarComDeusPageState();
}

class _FalarComDeusPageState extends State<FalarComDeusPage> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => FalarComDeusProvider(),
      child: Consumer2<FalarComDeusProvider, AppProvider>(
        builder: (context, provider, fs, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("Falar com Deus", maxLines: 2, style: TextStyle(fontSize: 20)),
              actions: [
                IconButton(onPressed: fs.decreaseFontSize, icon: const Icon(Icons.remove)),
                IconButton(onPressed: fs.increaseFontSize, icon: const Icon(Icons.add)),
              ],
              bottom: provider.isLoading ? const PreferredSize(preferredSize: Size.fromHeight(2.0), child: LinearProgressIndicator()) : null,
            ),
            body: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.title.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 56,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Não foi possível carregar a meditação.",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: fs.fontSize + 1),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  provider.retry();
                                },
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text("Tentar novamente"),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SafeArea(
                    child: Column(
                      children: [
                        if (provider.error != null)
                          OfflineStatusBanner(
                            message: 'Sem conexão · meditação salva',
                            onRetry: provider.retry,
                            onDismiss: provider.clearError,
                          ),
                        Expanded(
                    child: SelectionArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(top: 10, bottom: 20, left: 15, right: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (String day in provider.day)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(day, style: TextStyle(fontSize: fs.fontSize - 2)),
                              ),
                            const Divider(height: 15, color: Colors.transparent),
                            for (String title in provider.title)
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  title,
                                  style: TextStyle(fontSize: fs.fontSize + 4, fontWeight: FontWeight.bold),
                                ),
                              ),
                            const Divider(height: 15, color: Colors.transparent),
                            for (String subtitle in provider.subtitle)
                              Text(
                                subtitle,
                                style: TextStyle(fontSize: fs.fontSize, fontWeight: FontWeight.w300),
                              ),
                            const Divider(height: 10, color: Colors.transparent),
                            for (String note in provider.note)
                              Text(
                                note,
                                style: TextStyle(fontSize: fs.fontSize, fontStyle: FontStyle.italic),
                              ),
                            const Divider(height: 15, color: Colors.transparent),
                            for (String content in provider.content) Text("$content\n", style: TextStyle(fontSize: fs.fontSize)),
                            const Divider(height: 15, color: Colors.transparent),
                            for (String reference in provider.reference) Text(reference),
                            const Divider(height: 15, color: Colors.transparent),
                            Text("Fonte: https://www.hablarcondios.org/pt/meditacaodiaria.aspx", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w300)),
                          ],
                        ),
                      ),
                    ),
                  ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}
