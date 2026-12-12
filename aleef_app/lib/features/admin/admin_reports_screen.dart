import "package:fl_chart/fl_chart.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";

class AdminReportsScreen extends ConsumerStatefulWidget {
  final bool embedded;
  const AdminReportsScreen({super.key, this.embedded = false});
  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = TabBar(
      controller: _tab,
      isScrollable: true,
      labelColor: widget.embedded ? AppColors.primary : Colors.white,
      unselectedLabelColor:
          widget.embedded ? AppColors.ink400 : Colors.white70,
      indicatorColor: widget.embedded ? AppColors.primary : Colors.white,
      tabs: const [
        Tab(text: "Bookings"),
        Tab(text: "Services"),
        Tab(text: "AI Assistant"),
        Tab(text: "Species"),
      ],
    );
    final view = TabBarView(
      controller: _tab,
      children: const [
        _DailyTab(),
        _ServicesTab(),
        _AiUrgencyTab(),
        _SpeciesTab(),
      ],
    );
    if (widget.embedded) {
      return Column(
        children: [
          tabs,
          Expanded(child: view),
        ],
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Reports"),
        bottom: tabs,
      ),
      body: view,
    );
  }
}

// -------- Daily bookings bar chart --------
class _DailyTab extends ConsumerWidget {
  const _DailyTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(reportDailyProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("$e")),
      data: (list) {
        final totalBookings =
            list.fold(0, (sum, d) => sum + (d["bookings"] as int));
        final totalRevenue =
            list.fold(0.0, (sum, d) => sum + (d["revenue"] as num).toDouble());
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            Row(children: [
              _KpiCard("Total Bookings", "$totalBookings", AppColors.info),
              const SizedBox(width: 12),
              _KpiCard(
                  "Revenue", "${totalRevenue.toInt()} EGP", AppColors.success),
            ]),
            const SizedBox(height: 24),
            const Text("Daily Bookings (14 days)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 14),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: list
                          .map((d) => (d["bookings"] as int).toDouble())
                          .reduce((a, b) => a > b ? a : b) +
                      2,
                  barGroups: list.asMap().entries.map((e) {
                    return BarChartGroupData(x: e.key, barRods: [
                      BarChartRodData(
                        toY: (e.value["bookings"] as int).toDouble(),
                        color: AppColors.primary,
                        width: 14,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
                    ]);
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, _) => Text(
                            list[value.toInt()]["label"] ?? "",
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.ink400)),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, _) => Text("${v.toInt()}",
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.ink400)),
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: true),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                          "${rod.toY.toInt()} bookings\n"
                          "${list[group.x]["date"]}",
                          const TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// -------- Services pie chart --------
class _ServicesTab extends ConsumerWidget {
  const _ServicesTab();
  static const _colors = [
    AppColors.primary,
    AppColors.accent,
    AppColors.info,
    AppColors.success,
    AppColors.warning,
    Color(0xFF8B5CF6),
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(reportServicesProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("$e")),
      data: (list) {
        final total = list.fold(0, (s, d) => s + (d["count"] as int));
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            SizedBox(
              height: 240,
              child: PieChart(
                PieChartData(
                  sections: list.asMap().entries.map((e) {
                    final pct = total == 0
                        ? 0.0
                        : (e.value["count"] as int) / total * 100;
                    return PieChartSectionData(
                      value: (e.value["count"] as int).toDouble(),
                      title: "${pct.toStringAsFixed(1)}%",
                      color: _colors[e.key % _colors.length],
                      radius: 80,
                      titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ...list.asMap().entries.map((e) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: Row(children: [
                    Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: _colors[e.key % _colors.length],
                            shape: BoxShape.circle)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(e.value["service"] ?? "",
                            style: const TextStyle(fontSize: 14))),
                    Text("${e.value["count"]} bookings",
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.ink400)),
                    const SizedBox(width: 10),
                    Text("${(e.value["revenue"] as num).toInt()} EGP",
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary)),
                  ]),
                )),
          ],
        );
      },
    );
  }
}

// -------- AI urgency donut chart --------
class _AiUrgencyTab extends ConsumerWidget {
  const _AiUrgencyTab();
  static const _urgencyColors = {
    "Emergency": AppColors.error,
    "High": AppColors.warning,
    "Medium": AppColors.info,
    "Low": AppColors.success,
  };
  static const _urgencyLabel = {
    "Emergency": "Emergency",
    "High": "Urgent",
    "Medium": "Moderate",
    "Low": "Low",
  };
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(reportAiUrgencyProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("$e")),
      data: (d) {
        final breakdown = (d["breakdown"] as List?) ?? [];
        final escalated = d["escalatedToBooking"] ?? 0;
        final total = breakdown.fold(0, (s, x) => s + (x["count"] as int));
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            _KpiCard("Chats Converted to Bookings", "$escalated",
                AppColors.primary),
            const SizedBox(height: 20),
            SizedBox(
              height: 240,
              child: PieChart(
                PieChartData(
                  sections: breakdown.map((x) {
                    final u = x["urgency"].toString();
                    final count = x["count"] as int;
                    final pct = total == 0 ? 0.0 : count / total * 100;
                    return PieChartSectionData(
                      value: count.toDouble(),
                      title: "${pct.toStringAsFixed(1)}%",
                      color: _urgencyColors[u] ?? AppColors.ink400,
                      radius: 80,
                      titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    );
                  }).toList(),
                  sectionsSpace: 3,
                  centerSpaceRadius: 50,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ...breakdown.map((x) {
              final u = x["urgency"].toString();
              final c = _urgencyColors[u] ?? AppColors.ink400;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.card)),
                child: Row(children: [
                  Container(
                      width: 12,
                      height: 12,
                      decoration:
                          BoxDecoration(color: c, shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(_urgencyLabel[u] ?? u,
                          style: const TextStyle(fontSize: 14))),
                  Text("${x["count"]} chats",
                      style: TextStyle(
                          fontSize: 13, color: c, fontWeight: FontWeight.bold)),
                ]),
              );
            }),
          ],
        );
      },
    );
  }
}

// -------- Species bar chart --------
class _SpeciesTab extends ConsumerWidget {
  const _SpeciesTab();
  static const _colors = [
    Color(0xFF8B5CF6),
    AppColors.warning,
    AppColors.info,
    AppColors.success,
    AppColors.accent,
    AppColors.primary,
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(reportSpeciesProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("$e")),
      data: (list) {
        final max = list.isEmpty
            ? 1.0
            : list
                    .map((x) => (x["count"] as int).toDouble())
                    .reduce((a, b) => a > b ? a : b) +
                1;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            const Text("Registered Pet Species",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 14),
            SizedBox(
              height: 240,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: max,
                  barGroups: list.asMap().entries.map((e) {
                    return BarChartGroupData(x: e.key, barRods: [
                      BarChartRodData(
                        toY: (e.value["count"] as int).toDouble(),
                        color: _colors[e.key % _colors.length],
                        width: 32,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8)),
                      ),
                    ]);
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i < 0 || i >= list.length) {
                            return const SizedBox.shrink();
                          }
                          return Text(list[i]["species"] ?? "",
                              style: const TextStyle(
                                  fontSize: 10, color: AppColors.ink600));
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (v, _) => Text("${v.toInt()}",
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.ink400)),
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: true),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ...list.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: _colors[e.key % _colors.length],
                            shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.value["species"] ?? "")),
                    Text("${e.value["count"]}",
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                )),
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _KpiCard(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              border: Border.all(color: color.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label,
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.ink600)),
            ],
          ),
        ),
      );
}
