import "package:flutter/material.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "../ai/ai_chat_screen.dart";
import "../ai/first_aid_screen.dart";

class CareBreedGuide {
  final String species;
  final String breed;
  final String category; // Nutrition, Grooming, Health
  final String imageUrl;
  final List<String> feeding;
  final List<String> hygiene;
  final List<String> behavior;
  final List<String> warnings;

  const CareBreedGuide({
    required this.species,
    required this.breed,
    required this.category,
    required this.imageUrl,
    required this.feeding,
    required this.hygiene,
    required this.behavior,
    required this.warnings,
  });
}

class CareSpeciesGroup {
  final String species;
  final String buttonLabel;
  final String imageUrl;
  final Color fallbackTint;
  final IconData fallbackIcon;
  final List<CareBreedGuide> breeds;

  const CareSpeciesGroup({
    required this.species,
    required this.buttonLabel,
    required this.imageUrl,
    required this.fallbackTint,
    required this.fallbackIcon,
    required this.breeds,
  });
}

const kCareSpeciesGroups = <CareSpeciesGroup>[
  CareSpeciesGroup(
    species: "Cat",
    buttonLabel: "All Cat",
    imageUrl: "assets/images/cat.jpeg",
    fallbackTint: Color(0xFFE0F2F4),
    fallbackIcon: Icons.pets,
    breeds: [
      CareBreedGuide(
        species: "Cat",
        breed: "Siamese",
        category: "Health",
        imageUrl:
            "https://images.unsplash.com/photo-1513245543132-31f507417b26?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Offer small, regular meals twice to three times daily.",
          "Avoid sudden changes in diet; transition over 7 days.",
          "Provide fresh, clean water at all times.",
        ],
        hygiene: [
          "Clean the litter box daily to prevent urinary stress.",
          "Brush the short sleek coat once a week.",
          "Check ears and teeth weekly for tartar or redness.",
        ],
        behavior: [
          "Daily interactive play satisfies their vocal, social nature.",
          "Sudden hiding or silence can indicate discomfort.",
        ],
        warnings: [
          "Do not give human medications such as paracetamol.",
          "Contact a vet if vomiting or diarrhea lasts more than a day.",
        ],
      ),
      CareBreedGuide(
        species: "Cat",
        breed: "Shirazi",
        category: "Grooming",
        imageUrl: "assets/images/cat22.jpeg",
        feeding: [
          "Choose hairball-control nutrition rich in fiber and omega oils.",
          "Serve meals at room temperature in shallow bowls.",
          "Encourage hydration with wet food or a water fountain.",
        ],
        hygiene: [
          "Brush long fur gently every day to prevent painful mats.",
          "Wipe tear stains around the eyes daily with warm damp cotton.",
          "Trim nail tips every 2-3 weeks.",
        ],
        behavior: [
          "Prefer calm environments and cozy elevated resting spots.",
          "Short gentle play sessions keep weight healthy.",
        ],
        warnings: [
          "Never shave mats with scissors close to skin—use a groomer.",
          "Seek vet care if straining in the litter box.",
        ],
      ),
      CareBreedGuide(
        species: "Cat",
        breed: "Bengali",
        category: "Nutrition",
        imageUrl:
            "https://images.unsplash.com/photo-1592194996308-7b43878e84a6?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "High-protein balanced meals support lean active muscles.",
          "Use puzzle feeders to slow fast eating.",
          "Keep fresh water away from the litter area.",
        ],
        hygiene: [
          "Weekly brushing removes loose hair and keeps coat glossy.",
          "Check paws after outdoor or balcony supervision.",
          "Maintain routine parasite prevention.",
        ],
        behavior: [
          "Provide vertical cat trees and 20+ minutes of active chase play.",
          "Boredom can lead to scratching furniture.",
        ],
        warnings: [
          "Keep toxic plants (lilies, aloe) completely out of reach.",
          "Sudden lethargy in an active Bengal needs prompt vet evaluation.",
        ],
      ),
      CareBreedGuide(
        species: "Cat",
        breed: "Maine Coon",
        category: "Health",
        imageUrl:
            "https://images.unsplash.com/photo-1561948955-570b270e7c36?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Large-breed kibble supports jaw health and joint care.",
          "Monitor portion sizes to protect hips and heart health.",
          "Provide continuous fresh water.",
        ],
        hygiene: [
          "Comb the dense double coat 2-3 times weekly.",
          "Check behind ears and underarms for tangles.",
          "Schedule annual dental and cardiac checkups.",
        ],
        behavior: [
          "Gentle giants who enjoy clicker training and family company.",
          "Watch for difficulty jumping as an early joint sign.",
        ],
        warnings: [
          "Rapid open-mouth breathing at rest is an emergency.",
          "Avoid giving cow's milk or onion/garlic foods.",
        ],
      ),
    ],
  ),
  CareSpeciesGroup(
    species: "Canary",
    buttonLabel: "All Canary",
    imageUrl:
        "https://images.unsplash.com/photo-1536105925999-75f9aba16d49?auto=format&fit=crop&w=500&q=80",
    fallbackTint: Color(0xFFE6F4EE),
    fallbackIcon: Icons.flutter_dash,
    breeds: [
      CareBreedGuide(
        species: "Canary",
        breed: "Canary",
        category: "Nutrition",
        imageUrl:
            "https://images.unsplash.com/photo-1536105925999-75f9aba16d49?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Offer a balanced canary seed mix paired with daily leafy greens like spinach or broccoli.",
          "Provide cuttlebone and mineral grit for strong bones and eggshell health.",
          "Change drinking water every morning and rinse bowls thoroughly.",
        ],
        hygiene: [
          "Line the cage tray daily and disinfect perches once a week.",
          "Offer a shallow lukewarm bird bath 2-3 times weekly during warm weather.",
          "Keep the cage in bright indirect light away from cold drafts and kitchen fumes.",
        ],
        behavior: [
          "Provide multiple natural wood perches of varying thickness to exercise feet.",
          "Ensure 10-12 hours of quiet, covered sleep every night.",
        ],
        warnings: [
          "Never expose birds to Teflon cookware fumes, incense, or aerosol sprays.",
          "Fluffed feathers at the cage bottom or open-mouth breathing requires an avian vet.",
        ],
      ),
      CareBreedGuide(
        species: "Canary",
        breed: "Budgie",
        category: "Health",
        imageUrl:
            "https://images.unsplash.com/photo-1556429345-1a2dd76f924f?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Combine quality budgie pellets (50%) with seeds, fresh herbs, and chopped veggies.",
          "Limit millet sprays to training rewards to prevent obesity.",
          "Remove uneaten fresh food after 3-4 hours.",
        ],
        hygiene: [
          "Wash food and water cups daily with hot water to prevent bacterial growth.",
          "Provide safe misting or shallow bath water twice weekly.",
        ],
        behavior: [
          "Social and playful—keep foraging swings, bells, and chewable wood toys inside the cage.",
          "Daily gentle talking and supervised flight time build strong trust.",
        ],
        warnings: [
          "Never feed avocado, chocolate, onion, garlic, or salty snacks.",
          "Tail bobbing while resting or watery droppings signal respiratory or gut illness.",
        ],
      ),
      CareBreedGuide(
        species: "Canary",
        breed: "Lovebird",
        category: "Grooming",
        imageUrl:
            "https://images.unsplash.com/photo-1533000016032-08cbcad789b0?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Feed formulated small-parrot pellets, sprouted seeds, and crisp vegetables daily.",
          "Offer fresh clean water in stainless-steel bowls rather than plastic.",
        ],
        hygiene: [
          "Keep safe natural branches and mineral blocks available to trim beaks naturally.",
          "Clean cage grates daily and provide regular bathing opportunities.",
        ],
        behavior: [
          "Affectionate and energetic—rotate shreddable paper and balsa toys weekly.",
          "Pair-bonded birds need spacious horizontal cages to fly and climb.",
        ],
        warnings: [
          "Keep mirrors or dark nesting boxes out if hormonal biting develops.",
          "Watch for sudden weight loss or feather plucking and consult an avian vet.",
        ],
      ),
      CareBreedGuide(
        species: "Canary",
        breed: "Sparrow",
        category: "Nutrition",
        imageUrl:
            "https://images.unsplash.com/photo-1485488448524-23e9ea0a94cd?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Provide fine finch/sparrow seed blends along with boiled egg mash for protein.",
          "Keep fresh water and fine grit available daily.",
        ],
        hygiene: [
          "Keep aviary bedding dry and clean droppings from perches regularly.",
          "Offer shallow bathing dishes in the morning so feathers dry before night.",
        ],
        behavior: [
          "Active small flock birds that prefer horizontal flight space and calm surroundings.",
        ],
        warnings: [
          "Sudden lethargy or sitting puffed up in a corner requires warmth and vet care.",
        ],
      ),
    ],
  ),
  CareSpeciesGroup(
    species: "Parrot",
    buttonLabel: "All Parrot",
    imageUrl:
        "https://images.unsplash.com/photo-1552728089-57bdde30beb3?auto=format&fit=crop&w=500&q=80",
    fallbackTint: Color(0xFFFEF3C7),
    fallbackIcon: Icons.flutter_dash,
    breeds: [
      CareBreedGuide(
        species: "Parrot",
        breed: "Macaw",
        category: "Nutrition",
        imageUrl:
            "https://images.unsplash.com/photo-1552728089-57bdde30beb3?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Base diet on quality pellets (60%) plus fresh vegetables and nuts.",
          "Avoid avocado, chocolate, caffeine, and salty snacks.",
          "Replace fresh produce after 3-4 hours.",
        ],
        hygiene: [
          "Mist feathers with clean warm water 2-3 times weekly.",
          "Scrub food and water bowls daily with hot water.",
        ],
        behavior: [
          "Highly intelligent—provide chewable wooden toys and foraging puzzles.",
          "Feather plucking signals boredom, stress, or medical issues.",
        ],
        warnings: [
          "Avocado and non-stick cookware fumes can be rapidly fatal.",
          "Seek avian vet help immediately if sitting at the bottom of the cage.",
        ],
      ),
      CareBreedGuide(
        species: "Parrot",
        breed: "Cockatiel",
        category: "Health",
        imageUrl:
            "https://images.unsplash.com/photo-1606567595334-d39972c85dbe?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Combine pellets, leafy greens, and limited millet seeds.",
          "Provide cuttlebone for calcium.",
        ],
        hygiene: [
          "Change cage liner daily and keep away from cold drafts.",
          "Ensure 10-12 hours of quiet dark sleep nightly.",
        ],
        behavior: [
          "Enjoy gentle whistling and out-of-cage supervised time.",
        ],
        warnings: [
          "Tail bobbing while breathing indicates respiratory distress.",
        ],
      ),
    ],
  ),
  CareSpeciesGroup(
    species: "Dog",
    buttonLabel: "All Dog",
    imageUrl:
        "https://images.unsplash.com/photo-1543466835-00a7907e9de1?auto=format&fit=crop&w=500&q=80",
    fallbackTint: Color(0xFFE0F2FE),
    fallbackIcon: Icons.pets,
    breeds: [
      CareBreedGuide(
        species: "Dog",
        breed: "Golden Retriever",
        category: "Health",
        imageUrl:
            "https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Feed measured twice-daily portions appropriate for age and activity.",
          "Avoid table scraps high in fat or seasoning.",
          "Keep fresh water accessible after walks.",
        ],
        hygiene: [
          "Brush thick coat 3 times weekly, daily during shedding.",
          "Dry ears thoroughly after swimming or bathing.",
          "Brush teeth several times a week.",
        ],
        behavior: [
          "Need 45-60 minutes of daily walks, fetch, and mental enrichment.",
          "Sudden limping or ear scratching requires a clinic check.",
        ],
        warnings: [
          "Never give grapes, raisins, chocolate, xylitol, or cooked bones.",
          "Watch for heat stroke during hot afternoons—walk early or late.",
        ],
      ),
      CareBreedGuide(
        species: "Dog",
        breed: "German Shepherd",
        category: "Nutrition",
        imageUrl:
            "https://images.unsplash.com/photo-1589941013453-ec89f33b5e95?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Feed two smaller meals rather than one large meal to reduce bloat risk.",
          "Rest for 45 minutes before and after meals.",
          "Support joints with omega-3 and balanced protein.",
        ],
        hygiene: [
          "Brush dense undercoat weekly to prevent skin hot spots.",
          "Check paws and nails after outdoor training.",
        ],
        behavior: [
          "Thrive on structured obedience training and scent games.",
        ],
        warnings: [
          "Unproductive retching with a swollen belly is an immediate emergency.",
        ],
      ),
      CareBreedGuide(
        species: "Dog",
        breed: "Siberian Husky",
        category: "Grooming",
        imageUrl:
            "https://images.unsplash.com/photo-1563889362352-b0492c224f62?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Offer high-protein, moderate-fat meals tailored to daily activity.",
          "Keep cool fresh water accessible, especially in warm weather.",
        ],
        hygiene: [
          "Brush the thick double coat 2-3 times weekly (daily during seasonal shedding).",
          "Never shave a Husky's double coat—it insulates against heat and sunburn.",
          "Trim nails every 3 weeks and check paw pads after runs.",
        ],
        behavior: [
          "High-energy sled dogs needing 60+ minutes of brisk exercise daily.",
          "Secure fences and leashes—Huskies love to roam and explore.",
        ],
        warnings: [
          "Avoid midday heat walks to prevent heat exhaustion.",
          "Sudden eye cloudiness or squinting needs prompt vet evaluation.",
        ],
      ),
      CareBreedGuide(
        species: "Dog",
        breed: "Poodle",
        category: "Grooming",
        imageUrl:
            "https://images.unsplash.com/photo-1605244863941-3a3ed921c60d?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Choose small- or medium-breed balanced kibble with omega fatty acids for coat health.",
          "Measure treats carefully to maintain lean joints.",
        ],
        hygiene: [
          "Brush curly hair every 2-3 days down to the skin to prevent mats.",
          "Schedule professional clipping every 4-6 weeks.",
          "Keep ear canals dry and clean to prevent yeast infections.",
        ],
        behavior: [
          "Highly intelligent—enjoy puzzle feeders, trick training, and agility.",
          "Daily mental stimulation prevents separation anxiety.",
        ],
        warnings: [
          "Head shaking or brown ear odor indicates an ear infection.",
          "Avoid toxic foods such as chocolate, onions, and xylitol.",
        ],
      ),
      CareBreedGuide(
        species: "Dog",
        breed: "Beagle",
        category: "Nutrition",
        imageUrl:
            "https://images.unsplash.com/photo-1512546321483-c0468b7b8a95?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Use measured portions twice daily—Beagles gain weight easily if free-fed.",
          "Slow-feeder bowls help prevent gulping and upset stomachs.",
          "Use tiny low-calorie training treats instead of table scraps.",
        ],
        hygiene: [
          "Wipe long floppy ears weekly and dry after baths to prevent trapped moisture.",
          "Brush short coat once a week and brush teeth regularly.",
        ],
        behavior: [
          "Scent hounds love sniff walks and hide-and-seek treat games.",
          "Keep on a leash outdoors since strong scents can distract them.",
        ],
        warnings: [
          "Keep trash bins and human snacks sealed—Beagles follow food scents everywhere.",
          "Sudden back pain or reluctance to jump requires a vet check.",
        ],
      ),
      CareBreedGuide(
        species: "Dog",
        breed: "Pug",
        category: "Health",
        imageUrl:
            "https://images.unsplash.com/photo-1576873689575-e3d860bccdc2?auto=format&fit=crop&w=500&q=80",
        feeding: [
          "Feed small, easily digestible meals in slightly raised bowls.",
          "Keep weight strictly healthy to reduce breathing strain.",
        ],
        hygiene: [
          "Gently clean and dry facial skin folds daily to prevent irritation.",
          "Use a soft cloth around prominent eyes to keep them free of debris.",
        ],
        behavior: [
          "Affectionate companions that prefer short, cool morning or evening walks.",
          "Use a chest harness instead of a neck collar to protect the airway.",
        ],
        warnings: [
          "Very sensitive to heat and humidity—keep indoors in AC during hot hours.",
          "Heavy noisy panting or blue gums is an immediate respiratory emergency.",
        ],
      ),
    ],
  ),
];

/// Renders either a bundled asset image or a network image for care guides.
Widget buildCareGuideImage(
  String imagePathOrUrl, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  required Widget Function() fallbackBuilder,
}) {
  if (imagePathOrUrl.startsWith("assets/")) {
    return Image.asset(
      imagePathOrUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallbackBuilder(),
    );
  }
  return Image.network(
    imagePathOrUrl,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => fallbackBuilder(),
  );
}

/// Main Animals Care Guides screen (also used as the Tips bottom tab).
class AnimalsCareGuidesScreen extends StatefulWidget {
  final bool showBack;
  final String? initialSpecies;
  const AnimalsCareGuidesScreen({
    super.key,
    this.showBack = false,
    this.initialSpecies,
  });

  @override
  State<AnimalsCareGuidesScreen> createState() =>
      _AnimalsCareGuidesScreenState();
}

class _AnimalsCareGuidesScreenState extends State<AnimalsCareGuidesScreen> {
  final _search = TextEditingController();
  String _category = "All";

  @override
  void initState() {
    super.initState();
    if (widget.initialSpecies != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final match = kCareSpeciesGroups.where(
          (g) => g.species.toLowerCase() == widget.initialSpecies!.toLowerCase(),
        );
        if (match.isNotEmpty && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SpeciesCareGuidesScreen(group: match.first),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = kCareSpeciesGroups.where((g) {
      final matchesCat = _category == "All" ||
          g.breeds.any((b) => b.category == _category);
      final matchesSearch = q.isEmpty ||
          g.species.toLowerCase().contains(q) ||
          g.breeds.any((b) =>
              b.breed.toLowerCase().contains(q) ||
              b.category.toLowerCase().contains(q) ||
              b.feeding.any((f) => f.toLowerCase().contains(q)));
      return matchesCat && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "Animals Care Guides",
            showBack: widget.showBack,
            centerTitle: widget.showBack,
            actions: [
              IconButton(
                tooltip: "First Aid Guides",
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FirstAidScreen()),
                ),
                icon: const Icon(Icons.medical_services_outlined,
                    color: Colors.white),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              children: [
                AleefSearchBar(
                  controller: _search,
                  hint: "Search nutrition, grooming, vaccines",
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                AleefFilterChips(
                  items: const ["Nutrition", "Grooming", "Health", "All"],
                  selected: _category,
                  onSelected: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (_, i) {
                    final g = filtered[i];
                    return _SpeciesGridCard(
                      imageUrl: g.imageUrl,
                      fallbackTint: g.fallbackTint,
                      fallbackIcon: g.fallbackIcon,
                      buttonLabel: g.buttonLabel,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SpeciesCareGuidesScreen(group: g),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1.1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.healing,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Emergency First Aid & AI",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Step-by-step emergency actions & instant AI triage",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.ink600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const FirstAidScreen()),
                        ),
                        child: const Text(
                          "First Aid",
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AiChatScreen()),
                        ),
                        child: const Text(
                          "AI Chat",
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeciesGridCard extends StatelessWidget {
  final String imageUrl;
  final Color fallbackTint;
  final IconData fallbackIcon;
  final String? title;
  final String buttonLabel;
  final VoidCallback onTap;

  const _SpeciesGridCard({
    required this.imageUrl,
    required this.fallbackTint,
    required this.fallbackIcon,
    this.title,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary, width: 1.1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: buildCareGuideImage(
                imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                fallbackBuilder: () => Container(
                  color: fallbackTint,
                  alignment: Alignment.center,
                  child: Icon(fallbackIcon, size: 52, color: AppColors.primary),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(110, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: onTap,
                      child: Text(buttonLabel),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Species Breed Care Guides (e.g. "Cat Care Guides": Siamese, Shirazi, Bengali, Maine Coon).
class SpeciesCareGuidesScreen extends StatefulWidget {
  final CareSpeciesGroup group;
  const SpeciesCareGuidesScreen({super.key, required this.group});

  @override
  State<SpeciesCareGuidesScreen> createState() =>
      _SpeciesCareGuidesScreenState();
}

class _SpeciesCareGuidesScreenState extends State<SpeciesCareGuidesScreen> {
  final _search = TextEditingController();
  String _category = "All";

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final items = widget.group.breeds.where((b) {
      final matchesCat = _category == "All" || b.category == _category;
      final matchesQ = q.isEmpty ||
          b.breed.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "${widget.group.species} Care Guides",
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              children: [
                AleefSearchBar(
                  controller: _search,
                  hint: "Search nutrition, grooming, vaccines",
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                AleefFilterChips(
                  items: const ["Nutrition", "Grooming", "Health", "All"],
                  selected: _category,
                  onSelected: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (_, i) {
                    final b = items[i];
                    return _SpeciesGridCard(
                      imageUrl: b.imageUrl,
                      fallbackTint: widget.group.fallbackTint,
                      fallbackIcon: widget.group.fallbackIcon,
                      title: b.breed,
                      buttonLabel: "Guides",
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PetTipsDetailScreen(guide: b),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tips Detail View matching Figma `014302.png` (Cat Tips: Intro, Feeding, Hygiene, Behavior, Important warning).
class PetTipsDetailScreen extends StatelessWidget {
  final CareBreedGuide guide;
  const PetTipsDetailScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(title: "${guide.species} Tips", showBack: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: buildCareGuideImage(
                          guide.imageUrl,
                          width: 62,
                          height: 62,
                          fit: BoxFit.cover,
                          fallbackBuilder: () => Container(
                            width: 62,
                            height: 62,
                            color: AppColors.primaryLite,
                            child: const Icon(Icons.pets,
                                color: AppColors.primary, size: 30),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${guide.breed} Care Tips",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Simple daily tips to keep your ${guide.species.toLowerCase()} healthy & happy.",
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.ink600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _TipCard(
                  icon: Icons.restaurant,
                  title: "Feeding",
                  bullets: guide.feeding,
                ),
                const SizedBox(height: 14),
                _TipCard(
                  title: "Hygiene",
                  bullets: guide.hygiene,
                ),
                const SizedBox(height: 14),
                _TipCard(
                  icon: Icons.pets,
                  title: "Behavior",
                  bullets: guide.behavior,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.error, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning_rounded,
                              color: AppColors.error, size: 22),
                          SizedBox(width: 8),
                          Text(
                            "Important",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...guide.warnings.map(
                        (w) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("•  ",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.ink900)),
                              Expanded(
                                child: Text(
                                  w,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.ink900,
                                    height: 1.4,
                                  ),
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
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData? icon;
  final String title;
  final List<String> bullets;
  const _TipCard({this.icon, required this.title, required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
              ],
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "•  ",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink900,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      b,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.ink900,
                        height: 1.4,
                      ),
                    ),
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
