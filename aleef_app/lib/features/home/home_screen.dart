import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../ai/ai_chat_screen.dart";
import "../ai/first_aid_screen.dart";
import "../bookings/bookings_screen.dart";
import "../clinics/clinics_screen.dart";
import "../notifications/notifications_screen.dart";
import "../pets/pet_profile_screen.dart";
import "../pets/pets_screen.dart";
import "../profile/profile_screen.dart";
import "../search/search_screen.dart";
import "../tips/care_guides_screen.dart";

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _guideFilter = "All";
  final _carouselCtrl = ScrollController();

  @override
  void dispose() {
    _carouselCtrl.dispose();
    super.dispose();
  }

  void _go(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _scrollCarousel(double delta) {
    if (!_carouselCtrl.hasClients) return;
    final next = (_carouselCtrl.offset + delta).clamp(
      0.0,
      _carouselCtrl.position.maxScrollExtent,
    );
    _carouselCtrl.animateTo(
      next,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final firstName = (user?.fullName ?? "Friend").split(" ").first;
    final pets = ref.watch(petsProvider);
    final bookings = ref.watch(bookingsProvider(null));
    final vaccines = ref.watch(upcomingVaccinesProvider);
    final unread = ref.watch(unreadCountProvider);
    final reviewsAsync = ref.watch(recentReviewsProvider);

    final filteredGuides = kCareSpeciesGroups.where((g) {
      if (_guideFilter == "All") return true;
      if (_guideFilter == "Bird") {
        return g.species == "Canary" || g.species == "Parrot";
      }
      return g.species == _guideFilter;
    }).toList();

    final opinions = (reviewsAsync.valueOrNull ?? const [])
        .take(3)
        .map((r) => (
              name: (r["userName"] ?? "Customer").toString().split(" ").first,
              rating: (r["rating"] as num?)?.toInt() ?? 5,
              comment: (r["comment"] ?? "Great veterinary care!").toString(),
            ))
        .toList();

    final displayOpinions = opinions.isNotEmpty
        ? opinions
        : const [
            (name: "Sara", rating: 4, comment: "Quick & caring vets"),
            (name: "Ahmed", rating: 4, comment: "Super helpful AI triage"),
            (name: "Mai", rating: 5, comment: "Easy clinic booking!"),
          ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(petsProvider);
            ref.invalidate(bookingsProvider);
            ref.invalidate(upcomingVaccinesProvider);
            ref.invalidate(unreadCountProvider);
            ref.invalidate(recentReviewsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Top greeting bar matching Figma (014247.png)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => _go(context, const ProfileScreen()),
                      borderRadius: BorderRadius.circular(999),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: AppColors.primaryLite,
                            child: Text(
                              firstName.characters.first.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Hi, $firstName 👋",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: "Search",
                      onPressed: () => _go(context, const SearchScreen()),
                      icon: const Icon(
                        Icons.search,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: "Notifications",
                      onPressed: () =>
                          _go(context, const NotificationsScreen()),
                      icon: Badge(
                        isLabelVisible: (unread.valueOrNull ?? 0) > 0,
                        label: Text("${unread.valueOrNull ?? 0}"),
                        child: const Icon(
                          Icons.notifications,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Teal Hero Banner matching Figma
              Container(
                width: double.infinity,
                color: AppColors.primary,
                padding: const EdgeInsets.fromLTRB(16, 16, 18, 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        "https://images.unsplash.com/photo-1583511655857-d19b40a7a54e?auto=format&fit=crop&w=400&q=80",
                        width: 112,
                        height: 92,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 112,
                          height: 92,
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.pets,
                            size: 46,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Aleef is Pet care, made simple.",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _go(context, const AiChatScreen()),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.smart_toy_outlined,
                                      size: 15, color: AppColors.primary),
                                  SizedBox(width: 6),
                                  Text(
                                    "Ask AI Assistant",
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Vaccine reminder alert (when urgent)
              vaccines.maybeWhen(
                data: (list) {
                  final urgent = list
                      .where((v) =>
                          v["isOverdue"] == true ||
                          ((v["daysLeft"] as num?) ?? 999) <= 7)
                      .toList();
                  if (urgent.isEmpty) return const SizedBox.shrink();
                  final first = urgent.first;
                  final text = urgent.length == 1
                      ? "Vaccine ${first["vaccineName"]} for ${first["petName"]} "
                          "${first["isOverdue"] == true ? 'overdue' : 'due in ${first["daysLeft"]} days'}"
                      : "${urgent.length} vaccine reminders need attention";
                  return Container(
                    margin: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warningSoft,
                      border: Border.all(color: AppColors.warning),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.vaccines, color: AppColors.warningText),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            text,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warningText,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _go(context, const ClinicsScreen()),
                          child: const Text(
                            "Book",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),

              // Animal Care Guides Section matching Figma
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
                child: Row(
                  children: [
                    const Text(
                      "Animal Care Guides",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _go(
                        context,
                        const AnimalsCareGuidesScreen(showBack: true),
                      ),
                      child: const Text(
                        "See All",
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: ["Bird", "Cat", "Dog", "All"].map((tag) {
                    final sel = _guideFilter == tag;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => setState(() => _guideFilter = tag),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sel ? AppColors.primary : Colors.white,
                              border: Border.all(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.primary,
                                width: 1.1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 124,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: _CarouselArrow(
                        icon: Icons.chevron_left,
                        onTap: () => _scrollCarousel(-120),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        controller: _carouselCtrl,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        scrollDirection: Axis.horizontal,
                        itemCount: filteredGuides.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final g = filteredGuides[i];
                          return GestureDetector(
                            onTap: () => _go(
                              context,
                              SpeciesCareGuidesScreen(group: g),
                            ),
                            child: Container(
                              width: 92,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  buildCareGuideImage(
                                    g.imageUrl,
                                    fit: BoxFit.cover,
                                    fallbackBuilder: () => Container(
                                      color: g.fallbackTint,
                                      child: Icon(g.fallbackIcon,
                                          color: AppColors.primary, size: 36),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4),
                                      color:
                                          Colors.black.withValues(alpha: 0.45),
                                      child: Text(
                                        g.species,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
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
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _CarouselArrow(
                        icon: Icons.chevron_right,
                        onTap: () => _scrollCarousel(120),
                      ),
                    ),
                  ],
                ),
              ),

              // Our Customers Opinions Section matching Figma
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(34, 14),
                      painter: _SwirlPainter(flip: false),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Our Customers Opinions",
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    CustomPaint(
                      size: const Size(34, 14),
                      painter: _SwirlPainter(flip: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: displayOpinions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final op = displayOpinions[i];
                    return Container(
                      width: 112,
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              5,
                              (s) => Icon(
                                Icons.star,
                                size: 12,
                                color: s < op.rating
                                    ? AppColors.star
                                    : Colors.white54,
                              ),
                            ),
                          ),
                          Text(
                            op.comment,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            op.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Quick Care Services (AI Assessment, First Aid, My Pets, Bookings, Subscriptions)
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  "Care & Services",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    _QuickTile(
                      icon: Icons.health_and_safety_outlined,
                      label: "Symptom\nCheck",
                      onTap: () =>
                          Navigator.pushNamed(context, "/ai-assessment"),
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.healing_outlined,
                      label: "First Aid",
                      onTap: () => _go(context, const FirstAidScreen()),
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.pets_outlined,
                      label: "My Pets",
                      onTap: () => _go(context, const PetsScreen()),
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.event_note_outlined,
                      label: "Bookings",
                      onTap: () => _go(context, const BookingsScreen()),
                    ),
                  ],
                ),
              ),

              // My Pets strip
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    const Text(
                      "My Pets",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _go(context, const PetsScreen()),
                      child: const Text(
                        "Manage",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 92,
                child: pets.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text("$e")),
                  data: (list) => list.isEmpty
                      ? const Center(
                          child: Text(
                            "No pets added yet",
                            style: TextStyle(color: AppColors.ink400),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          scrollDirection: Axis.horizontal,
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 14),
                          itemBuilder: (_, i) {
                            final p = list[i];
                            return GestureDetector(
                              onTap: () => _go(
                                context,
                                PetProfileScreen(petId: p.id),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.primary,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 28,
                                      backgroundColor: AppColors.primaryLite,
                                      backgroundImage: p.imageUrl != null
                                          ? NetworkImage(p.imageUrl!)
                                          : null,
                                      child: p.imageUrl == null
                                          ? Text(
                                              p.name.characters.first
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primaryDark,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),

              // Upcoming Bookings
              const SizedBox(height: 18),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  "Upcoming Bookings",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: bookings.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text("$e"),
                  data: (list) {
                    final upcoming = list
                        .where((b) => b.scheduledAt.isAfter(DateTime.now()))
                        .take(3)
                        .toList();
                    if (upcoming.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: AppColors.primary, width: 1.1),
                        ),
                        child: const Center(
                          child: Text(
                            "No upcoming bookings",
                            style: TextStyle(color: AppColors.ink400),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: upcoming
                          .map(
                            (b) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppColors.primary, width: 1.1),
                              ),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: AppColors.primaryLite,
                                    child: Icon(Icons.event,
                                        color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          b.clinicName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink900,
                                          ),
                                        ),
                                        Text(
                                          "${b.petName} · ${b.serviceName}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.ink600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    b.statusLabel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarouselArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CarouselArrow({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 82,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary, width: 1.15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink900,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwirlPainter extends CustomPainter {
  final bool flip;
  _SwirlPainter({required this.flip});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.save();
    if (flip) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final path = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.1,
          size.width * 0.42, size.height * 0.6)
      ..quadraticBezierTo(size.width * 0.52, size.height * 0.95,
          size.width * 0.66, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.80, size.height * 0.1, size.width,
          size.height * 0.55);
    canvas.drawPath(path, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
