import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";
import "admin_reports_screen.dart";
import "clinics/admin_clinics_screen.dart";

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _i = 0;
  final _pages = const [
    AdminDashboard(),
    AdminUsers(),
    AdminBookings(),
    AdminClinicsScreen(),
    AdminAiChats(),
    AdminReportsScreen(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: _pages[_i],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _i,
          onTap: (v) => setState(() => _i = v),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined), label: "لوحة التحكم"),
            BottomNavigationBarItem(
                icon: Icon(Icons.people_outline), label: "المستخدمين"),
            BottomNavigationBarItem(
                icon: Icon(Icons.event_note_outlined), label: "الحجوزات"),
            BottomNavigationBarItem(
                icon: Icon(Icons.local_hospital_outlined), label: "العيادات"),
            BottomNavigationBarItem(
                icon: Icon(Icons.smart_toy_outlined), label: "AI"),
            BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_outlined), label: "التقارير"),
          ],
        ),
      );
}

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(adminDashboardProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text("لوحة التحكم"),
        actions: [
          IconButton(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              icon: const Icon(Icons.logout)),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (d) => GridView.count(
          padding: const EdgeInsets.all(AppSpacing.screen),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            _Stat("المستخدمين", "${d["totalUsers"]}", Icons.people,
                AppColors.info),
            _Stat("الحيوانات", "${d["totalPets"]}", Icons.pets,
                AppColors.primary),
            _Stat("العيادات", "${d["totalClinics"]}", Icons.local_hospital,
                AppColors.accent),
            _Stat("كل الحجوزات", "${d["totalBookings"]}", Icons.event_note,
                AppColors.success),
            _Stat("حجوزات اليوم", "${d["todayBookings"]}", Icons.today,
                AppColors.warning),
            _Stat("في االنتظار", "${d["pendingBookings"]}",
                Icons.pending_actions, AppColors.info),
            _Stat("الإيرادات", "${d["totalRevenue"]} ج", Icons.payments,
                AppColors.success),
            _Stat(" محادثاتAI", "${d["aiConversations"]}", Icons.smart_toy,
                AppColors.primary),
            _Stat("حاالت عاجلة", "${d["urgentAiCases"]}", Icons.warning_amber,
                AppColors.error),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _Stat(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(value,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.ink400)),
          ],
        ),
      );
}

class AdminUsers extends ConsumerWidget {
  const AdminUsers({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(adminUsersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("المستخدمين")),
      body: users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final u = list[i];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                    backgroundColor: AppColors.primaryLite,
                    child: Text(u["fullName"].toString().characters.first,
                        style: const TextStyle(color: AppColors.primary))),
                title: Text(u["fullName"],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("${u["phoneNumber"]}\n"
                    "${u["petsCount"]} حيوان · ${u["bookingsCount"]} حجز"),
                isThreeLine: true,
                trailing: u["isBlocked"] == true
                    ? const Icon(Icons.block, color: AppColors.error)
                    : const Icon(Icons.check_circle_outline,
                        color: AppColors.success),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminBookings extends ConsumerWidget {
  const AdminBookings({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(adminBookingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("كل الحجوزات")),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final b = list[i];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                title: Text("${b["user"]["fullName"]} · ${b["pet"]["name"]}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(
                    "${b["clinic"]} · ${b["service"]}\n${b["bookingNumber"]}"),
                isThreeLine: true,
                trailing:
                    Text(b["status"], style: const TextStyle(fontSize: 11)),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminAiChats extends ConsumerWidget {
  const AdminAiChats({super.key});
  Color _c(String u) => switch (u) {
        "Emergency" => AppColors.error,
        "High" => AppColors.warning,
        "Medium" => AppColors.info,
        _ => AppColors.success,
      };
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(adminAiProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("محادثات المساعد الذكي")),
      body: chats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final c = list[i];
            final urg = (c["urgency"] ?? "Low").toString();
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: _c(urg).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.smart_toy, color: _c(urg), size: 20),
                ),
                title: Text(c["title"] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(
                    "${c["user"]["fullName"]} · ${c["messageCount"]} رسالة"),
                trailing: c["isFlaggedForReview"] == true
                    ? const Icon(Icons.flag, color: AppColors.error, size: 18)
                    : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminAiDetail(id: c["id"].toString()),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminAiDetail extends ConsumerWidget {
  final String id;
  const AdminAiDetail({super.key, required this.id});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(FutureProvider.autoDispose((r) async {
      final res = await r.read(dioProvider).get("/admin/ai-conversations/$id");
      return res.data as Map<String, dynamic>;
    }));
    return Scaffold(
      appBar: AppBar(title: const Text("تفاصيل المحادثة")),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (d) {
          final messages = d["messages"] as List;
          return Column(children: [
            Container(
              width: double.infinity,
              color: AppColors.primarySoft,
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(" المستخدم:${d["user"]["fullName"]}",
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(" الموبايل:${d["user"]["phoneNumber"]}",
                        style: const TextStyle(fontSize: 12)),
                    if (d["pet"] != null)
                      Text(
                          " الحيوان:${d["pet"]["name"]} (${d["pet"]["species"]})",
                          style: const TextStyle(fontSize: 12)),
                  ]),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.screen),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  final isUser = m["sender"] == "User";
                  return Align(
                    alignment:
                        isUser ? Alignment.centerLeft : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78),
                      decoration: BoxDecoration(
                        color: isUser ? AppColors.primary : AppColors.surface,
                        border:
                            isUser ? null : Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(m["content"],
                          style: TextStyle(
                              color: isUser ? Colors.white : AppColors.ink900,
                              height: 1.5)),
                    ),
                  );
                },
              ),
            ),
          ]);
        },
      ),
    );
  }
}
