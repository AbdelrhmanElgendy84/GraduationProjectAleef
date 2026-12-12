import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _results;
  bool _loading = false;
  String? _error;

  Future<void> _search(String q) async {
    if (q.trim().length < 2) {
      setState(() {
        _results = null;
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await ref
          .read(dioProvider)
          .get("/search", queryParameters: {"q": q.trim()});
      setState(() {
        _results = Map<String, dynamic>.from(r.data);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = parseError(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = <(String, IconData, Color, List)>[
      (
        "Clinics",
        Icons.local_hospital_outlined,
        AppColors.primary,
        (_results?["clinics"] as List?) ?? []
      ),
      (
        "Doctors",
        Icons.person_outline,
        AppColors.info,
        (_results?["doctors"] as List?) ?? []
      ),
      (
        "Services",
        Icons.medical_services_outlined,
        AppColors.accent,
        (_results?["services"] as List?) ?? []
      ),
    ];
    final empty = groups.every((g) => g.$4.isEmpty);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.maybePop(context),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white70, width: 1.4),
                ),
                child: const Icon(Icons.chevron_left,
                    color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
        titleSpacing: 8,
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _ctrl,
            autofocus: true,
            onChanged: _search,
            style: const TextStyle(color: AppColors.ink900, fontSize: 14),
            decoration: const InputDecoration(
              hintText: "Search clinic, doctor, or service...",
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              prefixIcon: Icon(Icons.search, color: AppColors.primary, size: 20),
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _results == null
                  ? const Center(
                      child: Text("Search for a clinic, doctor, or service",
                          style: TextStyle(color: AppColors.ink400)))
                  : empty
                      ? const Center(child: Text("No results found"))
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.screen),
                          children: [
                            for (final g in groups)
                              if (g.$4.isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(g.$1,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold)),
                                ),
                                for (final item in g.$4)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: ListTile(
                                      leading: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                            color: g.$3.withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        child:
                                            Icon(g.$2, color: g.$3, size: 22),
                                      ),
                                      title: Text(item["title"] ?? "",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      subtitle: Text(item["subtitle"] ?? "",
                                          style: const TextStyle(fontSize: 12)),
                                      trailing: ((item["rating"] as num?) ??
                                                  0) >
                                              0
                                          ? Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.star,
                                                    size: 14,
                                                    color: AppColors.warning),
                                                const SizedBox(width: 3),
                                                Text(
                                                    (item["rating"] as num)
                                                        .toStringAsFixed(1),
                                                    style: const TextStyle(
                                                        fontSize: 12)),
                                              ],
                                            )
                                          : null,
                                    ),
                                  ),
                              ],
                          ],
                        ),
    );
  }
}
