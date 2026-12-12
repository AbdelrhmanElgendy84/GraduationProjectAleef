import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "admin_pharmacy_screen.dart";
import "admin_reports_screen.dart";
import "clinics/admin_clinics_screen.dart";
import "wave4/admin_wave4_screen.dart";

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key});
  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  int _i = 0;

  static const _navItems = [
    (Icons.dashboard_outlined, Icons.dashboard, "Dashboard"),
    (Icons.people_outline, Icons.people, "Users"),
    (Icons.event_note_outlined, Icons.event_note, "Bookings"),
    (Icons.local_hospital_outlined, Icons.local_hospital, "Clinics"),
    (Icons.medication_outlined, Icons.medication, "Pharmacy"),
    (Icons.insights_outlined, Icons.insights, "AI & Reports"),
  ];

  final _pages = const [
    AdminDashboard(),
    AdminUsers(),
    AdminBookings(),
    AdminClinicsScreen(),
    AdminPharmacyScreen(),
    AdminAiAndReportsHub(),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 860;
    if (isWide) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Row(
          children: [
            Container(
              width: 240,
              color: AppColors.primary,
              child: SafeArea(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(18, 22, 18, 18),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.pets, color: AppColors.primary),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "ALEEF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Text(
                                  "Admin Console",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Colors.white24, height: 1),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _navItems.length,
                        itemBuilder: (_, idx) {
                          final item = _navItems[idx];
                          final sel = _i == idx;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 3),
                            child: ListTile(
                              selected: sel,
                              selectedTileColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              leading: Icon(
                                sel ? item.$2 : item.$1,
                                color: sel ? AppColors.primary : Colors.white,
                              ),
                              title: Text(
                                item.$3,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: sel ? AppColors.primary : Colors.white,
                                ),
                              ),
                              onTap: () => setState(() => _i = idx),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () {
                          ref.read(authProvider.notifier).logout();
                          ref.invalidate(petsProvider);
                        },
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text("Sign Out"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: _pages[_i]),
          ],
        ),
      );
    }

    return Scaffold(
      body: _pages[_i],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _i,
        onTap: (v) => setState(() => _i = v),
        items: _navItems
            .map(
              (item) => BottomNavigationBarItem(
                icon: Icon(item.$1),
                activeIcon: Icon(item.$2),
                label: item.$3,
              ),
            )
            .toList(),
      ),
    );
  }
}

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(adminDashboardProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "Admin Dashboard",
            showBack: false,
            actions: [
              IconButton(
                tooltip: "Refresh",
                onPressed: () => ref.invalidate(adminDashboardProvider),
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
              IconButton(
                tooltip: "Sign Out",
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  ref.invalidate(petsProvider);
                },
                icon: const Icon(Icons.logout, color: Colors.white),
              ),
            ],
          ),
          Expanded(
            child: data.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("$e")),
              data: (d) {
                final width = MediaQuery.of(context).size.width;
                final cols = width >= 900 ? 4 : 2;
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(adminDashboardProvider),
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.admin_panel_settings,
                                  color: AppColors.primary, size: 26),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Welcome, ${user?.fullName ?? "Admin"}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    "Real-time clinic, pharmacy & AI triage overview",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.38,
                        children: [
                          _Stat("Users", "${d["totalUsers"] ?? 0}",
                              Icons.people, AppColors.primary),
                          _Stat("Pets", "${d["totalPets"] ?? 0}", Icons.pets,
                              AppColors.primary),
                          _Stat("Clinics", "${d["totalClinics"] ?? 0}",
                              Icons.local_hospital, AppColors.primary),
                          _Stat("Total Bookings", "${d["totalBookings"] ?? 0}",
                              Icons.event_note, AppColors.success),
                          _Stat("Today's Bookings", "${d["todayBookings"] ?? 0}",
                              Icons.today, AppColors.warning),
                          _Stat("Pending", "${d["pendingBookings"] ?? 0}",
                              Icons.pending_actions, AppColors.warningText),
                          _Stat("Clinic Revenue", "${d["totalRevenue"] ?? 0} EGP",
                              Icons.payments, AppColors.success),
                          _Stat("AI Chats", "${d["aiConversations"] ?? 0}",
                              Icons.smart_toy, AppColors.primary),
                          _Stat("Urgent AI Cases", "${d["urgentAiCases"] ?? 0}",
                              Icons.warning_amber, AppColors.error),
                          _Stat("Pharmacy Items", "${d["totalMedicines"] ?? 0}",
                              Icons.medication, AppColors.primary),
                          _Stat("Pharmacy Orders", "${d["pharmacyOrders"] ?? 0}",
                              Icons.shopping_bag, AppColors.primary),
                          _Stat(
                              "Pharmacy Revenue",
                              "${d["pharmacyRevenue"] ?? 0} EGP",
                              Icons.receipt_long,
                              AppColors.success),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminWave4Screen()),
                              ),
                              icon: const Icon(Icons.workspace_premium, size: 18),
                              label: const Text("Subscriptions & AI"),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminReportsScreen()),
                              ),
                              icon: const Icon(Icons.bar_chart, size: 18),
                              label: const Text("View Reports"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.primary, width: 1.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.ink900,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.ink600),
            ),
          ],
        ),
      );
}

class AdminUsers extends ConsumerStatefulWidget {
  const AdminUsers({super.key});
  @override
  ConsumerState<AdminUsers> createState() => _AdminUsersState();
}

class _AdminUsersState extends ConsumerState<AdminUsers> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(adminUsersProvider);
    final q = _search.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "Users",
            showBack: false,
            actions: [
              IconButton(
                onPressed: () => ref.invalidate(adminUsersProvider),
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: AleefSearchBar(
              controller: _search,
              hint: "Search users by name or phone...",
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: users.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("$e")),
              data: (list) {
                final filtered = list.where((u) {
                  if (q.isEmpty) return true;
                  return (u["fullName"] ?? "")
                          .toString()
                          .toLowerCase()
                          .contains(q) ||
                      (u["phoneNumber"] ?? "")
                          .toString()
                          .toLowerCase()
                          .contains(q) ||
                      (u["email"] ?? "").toString().toLowerCase().contains(q);
                }).toList();
                return ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final u = filtered[i];
                    final blocked = u["isBlocked"] == true;
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppColors.primary, width: 1.15),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.primaryLite,
                            child: Text(
                              u["fullName"].toString().characters.first,
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        u["fullName"] ?? "",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    blocked
                                        ? AleefStatusBadge.danger("Blocked")
                                        : AleefStatusBadge.teal("Active"),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "${u["phoneNumber"]} · ${u["petsCount"]} pets · ${u["bookingsCount"]} bookings",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.ink600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: blocked ? "Unblock User" : "Block User",
                            icon: Icon(
                              blocked ? Icons.lock_open : Icons.block,
                              color:
                                  blocked ? AppColors.success : AppColors.error,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(dioProvider)
                                  .patch("/admin/users/${u["id"]}/block");
                              ref.invalidate(adminUsersProvider);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminBookings extends ConsumerStatefulWidget {
  const AdminBookings({super.key});
  @override
  ConsumerState<AdminBookings> createState() => _AdminBookingsState();
}

class _AdminBookingsState extends ConsumerState<AdminBookings> {
  String _statusFilter = "All";

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(adminBookingsProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "All Bookings",
            showBack: false,
            actions: [
              IconButton(
                onPressed: () => ref.invalidate(adminBookingsProvider),
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: AleefFilterChips(
              items: const [
                "All",
                "Pending",
                "Confirmed",
                "Completed",
                "Cancelled"
              ],
              selected: _statusFilter,
              onSelected: (v) => setState(() => _statusFilter = v),
            ),
          ),
          Expanded(
            child: items.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("$e")),
              data: (list) {
                final filtered = _statusFilter == "All"
                    ? list
                    : list
                        .where((b) => b["status"] == _statusFilter)
                        .toList();
                return ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final b = filtered[i];
                    final status = (b["status"] ?? "Pending").toString();
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppColors.primary, width: 1.15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${b["user"]["fullName"]} · ${b["pet"]["name"]}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              status == "Confirmed" || status == "Completed"
                                  ? AleefStatusBadge.teal(status)
                                  : status == "Cancelled"
                                      ? AleefStatusBadge.danger(status)
                                      : AleefStatusBadge.amber(status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${b["clinic"]} · ${b["service"]}\n${b["bookingNumber"]} · ${b["totalPrice"]} EGP",
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.ink600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final next in [
                                "Confirmed",
                                "Completed",
                                "Cancelled"
                              ])
                                if (next != status)
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(82, 30),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      textStyle:
                                          const TextStyle(fontSize: 11.5),
                                    ),
                                    onPressed: () async {
                                      await ref.read(dioProvider).patch(
                                        "/admin/bookings/${b["id"]}/status",
                                        data: {"status": next},
                                      );
                                      ref.invalidate(adminBookingsProvider);
                                      ref.invalidate(adminDashboardProvider);
                                    },
                                    child: Text(next),
                                  ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminAiAndReportsHub extends StatefulWidget {
  const AdminAiAndReportsHub({super.key});

  @override
  State<AdminAiAndReportsHub> createState() => _AdminAiAndReportsHubState();
}

class _AdminAiAndReportsHubState extends State<AdminAiAndReportsHub> {
  int _mode = 0; // 0: AI Chats, 1: Reports, 2: Wave4

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "AI & Analytics", showBack: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.searchFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _HubBtn("AI Chats", _mode == 0, () => setState(() => _mode = 0)),
                  _HubBtn("Reports", _mode == 1, () => setState(() => _mode = 1)),
                  _HubBtn("Subscriptions", _mode == 2,
                      () => setState(() => _mode = 2)),
                ],
              ),
            ),
          ),
          Expanded(
            child: switch (_mode) {
              1 => const AdminReportsScreen(embedded: true),
              2 => const AdminWave4Screen(embedded: true),
              _ => const AdminAiChats(embedded: true),
            },
          ),
        ],
      ),
    );
  }
}

class _HubBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _HubBtn(this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.primary : AppColors.ink600,
              ),
            ),
          ),
        ),
      );
}

class AdminAiChats extends ConsumerWidget {
  final bool embedded;
  const AdminAiChats({super.key, this.embedded = false});
  Color _c(String u) => switch (u) {
        "Emergency" => AppColors.error,
        "High" => AppColors.warning,
        "Medium" => AppColors.primary,
        _ => AppColors.success,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(adminAiProvider);
    final body = chats.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("$e")),
      data: (list) => ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final c = list[i];
          final urg = (c["urgency"] ?? "Low").toString();
          return InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminAiDetail(id: c["id"].toString()),
              ),
            ),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary, width: 1.15),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _c(urg).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.smart_toy, color: _c(urg), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c["title"] ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          "${c["user"]["fullName"]} · ${c["messageCount"]} messages",
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.ink600),
                        ),
                      ],
                    ),
                  ),
                  if (c["isFlaggedForReview"] == true)
                    const Icon(Icons.flag, color: AppColors.error, size: 18),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (embedded) return body;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "AI Conversations", showBack: true),
          Expanded(child: body),
        ],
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
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "Conversation Details", showBack: true),
          Expanded(
            child: detail.when(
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
                          Text("User: ${d["user"]["fullName"]}",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text("Phone: ${d["user"]["phoneNumber"]}",
                              style: const TextStyle(fontSize: 12)),
                          if (d["pet"] != null)
                            Text(
                                "Pet: ${d["pet"]["name"]} (${d["pet"]["species"]})",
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
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.78),
                            decoration: BoxDecoration(
                              color:
                                  isUser ? AppColors.primary : AppColors.surface,
                              border: isUser
                                  ? null
                                  : Border.all(color: AppColors.primary),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(m["content"],
                                style: TextStyle(
                                    color:
                                        isUser ? Colors.white : AppColors.ink900,
                                    height: 1.5)),
                          ),
                        );
                      },
                    ),
                  ),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
