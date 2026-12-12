import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "cart_screen.dart";

class PharmacyScreen extends ConsumerStatefulWidget {
  final bool showBack;
  const PharmacyScreen({super.key, this.showBack = false});

  @override
  ConsumerState<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends ConsumerState<PharmacyScreen> {
  final _search = TextEditingController();
  String _category = "All";

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _addAndShowModal(MedicineItem med) {
    ref.read(cartProvider.notifier).add(med);
    showDialog<void>(
      context: context,
      builder: (ctx) => AleefSuccessDialog(
        title: "Success! Added to cart",
        subtitle: "Your item has been added to the cart",
        preview: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _MedicineThumb(med: med, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: AppColors.ink900,
                      ),
                    ),
                    Text(
                      "Price: ${med.price.toInt()} EGP",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.ink600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        secondaryLabel: "Continue Shopping",
        onSecondary: () => Navigator.pop(ctx),
        primaryLabel: "Checkout",
        onPrimary: () {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final medsAsync = ref.watch(medicinesProvider);
    final cart = ref.watch(cartProvider);
    final totalQty = cart.fold<int>(0, (s, e) => s + e.quantity);
    final q = _search.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "Pharmacy",
            showBack: widget.showBack,
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: "Cart",
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
                icon: Badge(
                  isLabelVisible: totalQty > 0,
                  backgroundColor: Colors.white,
                  textColor: AppColors.primary,
                  label: Text("$totalQty"),
                  child: const Icon(Icons.shopping_cart_outlined,
                      color: Colors.white),
                ),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(medicinesProvider),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                children: [
                  AleefSearchBar(
                    controller: _search,
                    hint: "Search medicine",
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  AleefFilterChips(
                    items: const [
                      "Antibiotics",
                      "Vitamins",
                      "Parasite Care",
                      "All",
                    ],
                    selected: _category,
                    onSelected: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: 16),
                  medsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Center(
                      child: Column(
                        children: [
                          Text("$e"),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => ref.invalidate(medicinesProvider),
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    ),
                    data: (items) {
                      final filtered = items.where((m) {
                        final catMatch =
                            _category == "All" || m.category == _category;
                        final qMatch = q.isEmpty ||
                            m.name.toLowerCase().contains(q) ||
                            m.subtitle.toLowerCase().contains(q) ||
                            m.category.toLowerCase().contains(q);
                        return catMatch && qMatch;
                      }).toList();

                      return Column(
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Veterinary Catalog",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "${filtered.length} medicine",
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.ink400,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (filtered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(
                                child: Text(
                                  "No medicines match your search.",
                                  style: TextStyle(color: AppColors.ink400),
                                ),
                              ),
                            )
                          else
                            ...filtered.map(
                              (med) => Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 1.15,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    _MedicineThumb(med: med, size: 64),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            med.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.ink900,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            med.subtitle,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.ink400,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            "${med.price.toInt()} EGP",
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        med.inStock
                                            ? AleefStatusBadge.teal("In Stock")
                                            : AleefStatusBadge.danger(
                                                "Out of Stock"),
                                        const SizedBox(height: 10),
                                        SizedBox(
                                          height: 30,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(86, 30),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 14),
                                              textStyle: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            onPressed: med.inStock
                                                ? () => _addAndShowModal(med)
                                                : null,
                                            child: const Text("+ Add"),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicineThumb extends StatelessWidget {
  final MedicineItem med;
  final double size;
  const _MedicineThumb({required this.med, required this.size});

  @override
  Widget build(BuildContext context) {
    if (med.imageUrl != null && med.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          med.imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    final isVit = med.category == "Vitamins";
    final isPar = med.category == "Parasite Care";
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(
        isVit
            ? Icons.local_pharmacy_outlined
            : isPar
                ? Icons.shield_outlined
                : Icons.medication_liquid,
        color: AppColors.primary,
        size: size * 0.5,
      ),
    );
  }
}
