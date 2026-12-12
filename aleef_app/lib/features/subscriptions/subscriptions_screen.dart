import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});
  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  List<dynamic> _plans = [];
  Map<String, dynamic>? _current;
  bool _loading = true;
  String? _payingPlan;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final responses = await Future.wait([
        ref.read(dioProvider).get("/subscriptions/plans"),
        ref.read(dioProvider).get("/subscriptions/current"),
      ]);
      setState(() {
        _plans = responses[0].data as List;
        _current = Map<String, dynamic>.from(responses[1].data);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(parseError(e))),
        );
      }
    }
  }

  Future<void> _checkout(Map<String, dynamic> plan) async {
    final planCode = plan["code"].toString();
    setState(() => _payingPlan = planCode);
    try {
      final checkoutResponse = await ref.read(dioProvider).post(
        "/subscriptions/checkout",
        data: {"planCode": planCode},
      );
      final checkout = Map<String, dynamic>.from(checkoutResponse.data);
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text("Demo Payment"),
          content: Text(
            "Plan: ${plan["nameEn"] ?? plan["nameAr"]}\n"
            "Amount: ${plan["price"]} EGP\n\n"
            "This is a demo payment simulation for the graduation project. "
            "No real money will be charged.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Confirm Payment"),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        setState(() => _payingPlan = null);
        return;
      }
      await ref.read(dioProvider).post(
        "/subscriptions/confirm-mock",
        data: {
          "transactionId": checkout["id"],
          "success": true,
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Payment confirmed and subscription activated"),
          backgroundColor: AppColors.success,
        ),
      );
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(parseError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _payingPlan = null);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                child: const Icon(Icons.chevron_left, color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
        title: const Text("Aleef Plans"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                if (_current?["active"] == true)
                  Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.10),
                      border: Border.all(color: AppColors.success),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Your ${_current!["planCode"]} subscription is active\n"
                            "${_current!["daysLeft"]} days remaining",
                          ),
                        ),
                      ],
                    ),
                  ),
                ..._plans.map((rawPlan) {
                  final plan = Map<String, dynamic>.from(rawPlan);
                  final code = plan["code"].toString();
                  final isMonthly = code == "monthly";
                  final features = (plan["features"] as List?) ?? [];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(
                        color: isMonthly ? AppColors.primary : AppColors.border,
                        width: isMonthly ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isMonthly)
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              "Best Value",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        Text(
                          plan["nameEn"] ?? plan["nameAr"] ?? "",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: "${plan["price"]}",
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const TextSpan(text: " EGP"),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...features.map(
                          (feature) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  size: 18,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(feature.toString()),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (code != "free") ...[
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _payingPlan == null
                                ? () => _checkout(plan)
                                : null,
                            child: _payingPlan == code
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    code == "weekly"
                                        ? "Subscribe Weekly"
                                        : "Subscribe Monthly",
                                  ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                const Text(
                  "Current payment is a demo for the graduation project. "
                  "No card details are entered or stored.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.ink400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }
}
