import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coramdeo/app/plano_de_vida/provider.dart';
import 'package:coramdeo/utils/notification.dart';
import 'package:provider/provider.dart';

class PlanoDeVidaPage extends StatefulWidget {
  const PlanoDeVidaPage({super.key});

  @override
  State<PlanoDeVidaPage> createState() => _PlanoDeVidaPageState();
}

class _PlanoDeVidaPageState extends State<PlanoDeVidaPage> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PlanoDeVidaProvider(),
      child: Consumer<PlanoDeVidaProvider>(
        builder: (context, provider, child) {
          return DefaultTabController(
            length: 3,
            initialIndex: 1,
            child: Scaffold(
              appBar: AppBar(
                title: const Text("Plano de Vida", maxLines: 2, style: TextStyle(fontSize: 20)),
              ),
              bottomNavigationBar: const SafeArea(
                child: TabBar(
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: "Todos os itens", icon: Icon(Icons.format_list_bulleted)),
                    Tab(text: "Itens do dia", icon: Icon(Icons.watch_later_outlined)),
                    Tab(text: "Progresso", icon: Icon(Icons.analytics_outlined)),
                  ],
                ),
              ),
              body: const SafeArea(child: TabBarView(children: [TodosOsItens(), Selecionados(), Progresso()])),
            ),
          );
        },
      ),
    );
  }
}

class TodosOsItens extends StatefulWidget {
  const TodosOsItens({super.key});

  @override
  State<TodosOsItens> createState() => _TodosOsItensState();
}

class _TodosOsItensState extends State<TodosOsItens> {
  final TextEditingController titleController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanoDeVidaProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  const Divider(height: 20, color: Colors.transparent),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: titleController,
                            decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Novo item'),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const VerticalDivider(width: 10, color: Colors.transparent),
                        IconButton.filledTonal(
                          icon: const Icon(Icons.add),
                          style: ButtonStyle(shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)))),
                          onPressed: titleController.text.isEmpty
                              ? null
                              : () {
                                  provider.addItem(titleController.text, 1, 0, 0, 0);
                                  titleController.text = "";
                                },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 15, color: Colors.transparent),
                  for (int i = 0; i < provider.titles.length; i++)
                    ListTile(
                      title: Text(provider.titles[i], style: const TextStyle(fontSize: 18)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: provider.titlesIsSelected.contains(provider.titles[i]),
                            onChanged: (value) {
                              provider.toggleItemSelection(provider.titles[i]);
                            },
                          ),
                          // Show more options button for all items
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => ChangeNotifierProvider.value(
                                  value: provider,
                                  child: InfoAlertDialog(title: provider.titles[i]),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      onTap: () => provider.toggleItemSelection(provider.titles[i]),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class Selecionados extends StatelessWidget {
  const Selecionados({super.key});

  /// Mapeamento direto entre as normas do Plano de Vida e suas orações/leituras exatas no app
  static const Map<String, String> _normRoutes = {
    'Oferecimento de Obras': '/oferecimento-de-obras',
    'Ângelus/Regina Cæli': '/angelus-regina-caeli',
    'Angelus/Regina Cæli': '/angelus-regina-caeli',
    'Terço': '/santo-rosario',
    'Santo Rosário': '/santo-rosario',
    'Contemplar o Santo Rosário': '/santo-rosario-livro',
    'Visita ao Santíssimo': '/visita-ao-santissimo',
    'Preces': '/preces',
    'Exame de Consciência': '/exame-de-consciencia-oracao',
    'Lembrai-vos': '/lembrai-vos',
    'Lembrai-Vos': '/lembrai-vos',
    'Via Sacra': '/via-sacra-reading',
    'Leitura Espiritual': '/livros',
    'Salmo 2': '/salmo-2',
  };

  static String? getRouteForNorm(String title) {
    return _normRoutes[title.trim()];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanoDeVidaProvider>(
      builder: (context, provider, child) {
        // Get today's items based on weekday selection
        List<String> todaysItems = provider.getTodaysItems();

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: todaysItems.length,
                itemBuilder: (context, index) {
                  String title = todaysItems[index];
                  final String? route = getRouteForNorm(title);
                  final bool isCompleted = provider.titlesIsCompletedToday.contains(title);

                  return ListTile(
                    title: Text(
                      title,
                      style: isCompleted
                          ? const TextStyle(fontSize: 18, decoration: TextDecoration.lineThrough)
                          : const TextStyle(fontSize: 18),
                    ),
                    leading: isCompleted
                        ? const Icon(Icons.check)
                        : const Icon(Icons.watch_later_outlined),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (route != null)
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            tooltip: 'Abrir oração',
                            onPressed: () {
                              Navigator.pushNamed(context, route);
                            },
                          ),
                        Checkbox(
                          value: isCompleted,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            provider.toggleItemCompletion(title);
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      if (route != null) {
                        Navigator.pushNamed(context, route);
                      } else {
                        HapticFeedback.selectionClick();
                        provider.toggleItemCompletion(title);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class InfoAlertDialog extends StatelessWidget {
  InfoAlertDialog({super.key, required this.title});

  final String title;
  final ExpansibleController controller = ExpansibleController();

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanoDeVidaProvider>(
      builder: (context, provider, child) {
        return AlertDialog(
          title: Text(title, textAlign: TextAlign.center),
          scrollable: true,
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Weekday Selector
                const ListTile(title: Text("Dias da semana"), leading: Icon(Icons.calendar_month)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _CustomWeekdaySelector(
                    values: provider.getItemWeekdays(title),
                    onChanged: (int day) {
                      List<bool> currentSelection = provider.getItemWeekdays(title);
                      // day parameter is 0-based (0=Monday, 6=Sunday)
                      currentSelection[day] = !currentSelection[day];
                      provider.updateItemWeekdays(title, currentSelection);
                    },
                    selectedColor: Theme.of(context).colorScheme.primary,
                    unselectedColor: Colors.transparent,
                  ),
                ),
                const SizedBox(height: 10),
                ExpansionTile(
                  title: const Text("Adicionar lembrete"),
                  leading: const Icon(Icons.alarm),
                  trailing: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () async {
                      TimeOfDay? pickedTime = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 7, minute: 0));
                      if (pickedTime != null) {
                        bool? permission = await Notifier.verifyNotificationPermission();
                        if (permission == true) {
                          await provider.activateItemNotification(title);
                          await provider.insertNotificationTime(
                            title,
                            PlanoDeVidaProvider.formatCanonicalTime(pickedTime),
                            timeOfDay: pickedTime,
                          );
                          controller.expand();
                        }
                      }
                    },
                  ),
                  initiallyExpanded: (provider.notificationTimes[title] == null) ? false : true,
                  controller: controller,
                  children: [
                    if (provider.notificationTimes[title] != null)
                      for (String time in (provider.notificationTimes[title] ?? "").split(","))
                        ListTile(
                          title: Text("Lembrete para: $time"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              // Removing from database now also cancels the notification in the provider
                              await provider.deleteNotificationTime(title, time);

                              // Check if this was the last notification time for this title
                              if (provider.notificationTimes[title] == null || (provider.notificationTimes[title] as String).isEmpty) {
                                await provider.deactivateItemNotification(title);
                              }
                            },
                          ),
                        ),
                    if (provider.notificationTimes[title] == null) const ListTile(title: Text("Nenhum lembrete configurado", textAlign: TextAlign.center)),
                  ],
                ),
                ListTile(
                  title: const Text("Excluir"),
                  leading: const Icon(Icons.delete),
                  onTap: () {
                    provider.removeItem(title);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class Progresso extends StatelessWidget {
  const Progresso({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanoDeVidaProvider>(
      builder: (context, provider, child) {
        return Column(children: [Expanded(child: _buildProgressView(context, provider))]);
      },
    );
  }

  Widget _buildProgressView(BuildContext context, PlanoDeVidaProvider provider) {
    List<String> todaysItems = provider.getTodaysItems();
    int completedToday = todaysItems.where((title) => provider.titlesIsCompletedToday.contains(title)).length;
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text(
          "Análise de Progresso",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),

        // Overall Statistics Card
        Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.analytics, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text("Estatísticas Gerais", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildStatRow("Itens do dia", "${todaysItems.length}", Icons.list),
                const SizedBox(height: 8),
                _buildStatRow("Itens completados hoje", "$completedToday", Icons.check_circle),
                const SizedBox(height: 8),
                if (todaysItems.isNotEmpty) _buildStatRow("Taxa de conclusão hoje", "${((completedToday / todaysItems.length) * 100).toStringAsFixed(1)}%", Icons.trending_up),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Individual Item Progress
        Row(
          children: [
            Icon(Icons.insights, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            const Text("Progresso por Item", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 16),

        ...provider.titlesIsSelected.map((title) => _buildItemProgressCard(context, provider, title)),
      ],
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildProgressBar(
    BuildContext context, {
    required double value,
    required double percentage,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final Color fillColor;
    if (percentage >= 80) {
      fillColor = colorScheme.primary;
    } else if (percentage >= 40) {
      fillColor = colorScheme.primary.withValues(alpha: 0.72);
    } else {
      fillColor = colorScheme.secondary.withValues(alpha: 0.55);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 6,
        backgroundColor: colorScheme.surfaceContainerHighest,
        valueColor: AlwaysStoppedAnimation<Color>(fillColor),
      ),
    );
  }

  Widget _buildItemProgressCard(BuildContext context, PlanoDeVidaProvider provider, String title) {
    final colorScheme = Theme.of(context).colorScheme;
    double completionWeek = provider.getItemCompletionPercentageWeek(title);
    double completionMonth = provider.getItemCompletionPercentageMonth(title);
    double completionYear = provider.getItemCompletionPercentageYear(title);
    int currentStreak = provider.getItemCurrentStreak(title);
    int totalCompleted = provider.getItemTotalCompletedDays(title);
    List<Map<String, dynamic>> weekData = provider.getMonthlyWeekCompletionSummary(title);
    List<Map<String, dynamic>> monthData = provider.getLast3MonthsCompletionSummary(title);
    List<Map<String, dynamic>> yearData = provider.getLast2YearsCompletionSummary(title);

    final cardShape = RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12.0)),
      side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.7)),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: cardShape,
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        collapsedShape: cardShape,
        shape: cardShape,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  currentStreak > 0 ? Icons.trending_up : Icons.radio_button_unchecked,
                  color: currentStreak > 0 ? colorScheme.primary : colorScheme.outline,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  "Sequência de $currentStreak ${currentStreak == 1 ? 'dia' : 'dias'}",
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildProgressBar(
              context,
              value: completionWeek / 100,
              percentage: completionWeek,
            ),
            const SizedBox(height: 4),
            Text("Semana: ${completionWeek.toStringAsFixed(1)}%", style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            _buildProgressBar(
              context,
              value: completionMonth / 100,
              percentage: completionMonth,
            ),
            const SizedBox(height: 4),
            Text("Mês: ${completionMonth.toStringAsFixed(1)}%", style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            _buildProgressBar(
              context,
              value: completionYear / 100,
              percentage: completionYear,
            ),
            const SizedBox(height: 4),
            Text("Ano: ${completionYear.toStringAsFixed(1)}%", style: const TextStyle(fontSize: 12)),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(color: colorScheme.primary.withValues(alpha: 0.25), width: 1),
                  ),
                  // Statistics Row
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(context, "Sequência Atual", "$currentStreak ${currentStreak == 1 ? 'dia' : 'dias'}", Icons.trending_up),
                      _buildStatItem(context, "Total Concluído", "$totalCompleted", Icons.check_circle),
                      _buildStatItem(context, "Porcentagem no mês", "${completionMonth.toStringAsFixed(1)}%", Icons.calendar_month),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Weekly Progress (Semana do mês)
                Row(
                  children: [
                    Icon(Icons.bar_chart, color: colorScheme.primary, size: 16),
                    const SizedBox(width: 8),
                    const Text("Progresso por Semana", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                ...weekData.map(
                  (week) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(week['week'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ),
                        Expanded(
                          child: _buildProgressBar(
                            context,
                            value: week['total'] > 0 ? week['completed'] / week['total'] : 0,
                            percentage: (week['percentage'] as num).toDouble(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text("${week['completed']}/${week['total']}", style: const TextStyle(fontSize: 12), textAlign: TextAlign.right),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Monthly Progress
                Row(
                  children: [
                    Icon(Icons.calendar_month, color: colorScheme.primary, size: 16),
                    const SizedBox(width: 8),
                    const Text("Progresso Mensal", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                ...monthData.map(
                  (month) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(month['month'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ),
                        Expanded(
                          child: _buildProgressBar(
                            context,
                            value: month['total'] > 0 ? month['completed'] / month['total'] : 0,
                            percentage: (month['percentage'] as num).toDouble(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text("${month['completed']}/${month['total']}", style: const TextStyle(fontSize: 12), textAlign: TextAlign.right),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Yearly Progress
                Row(
                  children: [
                    Icon(Icons.view_timeline, color: colorScheme.primary, size: 16),
                    const SizedBox(width: 8),
                    const Text("Progresso Anual", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                ...yearData.map(
                  (year) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(year['year'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ),
                        Expanded(
                          child: _buildProgressBar(
                            context,
                            value: year['total'] > 0 ? year['completed'] / year['total'] : 0,
                            percentage: (year['percentage'] as num).toDouble(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text("${year['completed']}/${year['total']}", style: const TextStyle(fontSize: 12), textAlign: TextAlign.right),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 100) / 3,
      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// Simple custom weekday selector to replace the problematic flutter_weekday_selector
class _CustomWeekdaySelector extends StatelessWidget {
  final List<bool> values;
  final Function(int) onChanged;
  final Color selectedColor;
  final Color unselectedColor;

  const _CustomWeekdaySelector({required this.values, required this.onChanged, required this.selectedColor, required this.unselectedColor});

  @override
  Widget build(BuildContext context) {
    final List<String> weekdayLabels = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];
    final List<String> weekdayNames = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(7, (uiIndex) {
        // Map UI index (Domingo=0) to values index (Segunda=0, Domingo=6)
        int valuesIndex = (uiIndex == 0) ? 6 : uiIndex - 1;
        final bool isSelected = valuesIndex < values.length ? values[valuesIndex] : false;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: GestureDetector(
              onTap: () => onChanged(valuesIndex),
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: isSelected ? selectedColor : unselectedColor,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: selectedColor, width: 1.0),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weekdayLabels[uiIndex],
                        style: TextStyle(color: isSelected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      Text(weekdayNames[uiIndex], style: TextStyle(color: isSelected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface, fontSize: 8)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
