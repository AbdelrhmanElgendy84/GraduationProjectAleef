import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../models/models.dart";
import "../clinics/clinics_screen.dart";

class AiChatScreen extends ConsumerStatefulWidget {
  final String? initialPetId;
  const AiChatScreen({super.key, this.initialPetId});
  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<AiMessage> _messages = [];
  String? _conversationId;
  String? _selectedPetId;
  bool _sending = false;
  String _urgency = "Low";
  bool _shouldBook = false;

  @override
  void initState() {
    super.initState();
    _selectedPetId = widget.initialPetId;
    _resetChat();
  }

  void _resetChat() {
    _conversationId = null;
    _urgency = "Low";
    _shouldBook = false;
    _messages
      ..clear()
      ..add(
        AiMessage(
          sender: "Ai",
          content: "Welcome to the Aleef Smart Assistant!\n\n"
              "Tell me what is happening with your pet and I will guide you with first-aid steps "
              "and let you know if you need to visit a clinic right away.\n\n"
              "Example: My cat has been vomiting since yesterday and won't eat.",
          sentAt: DateTime.now(),
        ),
      );
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _messages.add(
        AiMessage(sender: "User", content: text, sentAt: DateTime.now()),
      );
      _input.clear();
      _sending = true;
    });
    _scrollDown();
    try {
      final dio = ref.read(dioProvider);
      final res = _conversationId == null
          ? await dio.post(
              "/ai/conversations",
              data: {
                "petId": _selectedPetId,
                "firstMessage": text,
              },
            )
          : await dio.post(
              "/ai/conversations/$_conversationId/messages",
              data: {"content": text},
            );
      _conversationId ??= res.data["conversationId"]?.toString();
      setState(() {
        _urgency = res.data["urgency"] ?? "Low";
        _shouldBook = res.data["shouldBook"] ?? false;
        _messages.add(
          AiMessage(
            sender: "Ai",
            content: res.data["reply"] ?? "",
            sentAt: DateTime.now(),
          ),
        );
      });
    } catch (e) {
      setState(
        () => _messages.add(
          AiMessage(
            sender: "Ai",
            content: parseError(e),
            sentAt: DateTime.now(),
          ),
        ),
      );
    } finally {
      setState(() => _sending = false);
      _scrollDown();
    }
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });

  Color get _urgencyColor => switch (_urgency) {
        "Emergency" => AppColors.error,
        "High" => AppColors.warning,
        "Medium" => AppColors.info,
        _ => AppColors.success,
      };
  String get _urgencyLabel => switch (_urgency) {
        "Emergency" => "Emergency",
        "High" => "High Risk",
        "Medium" => "Moderate",
        _ => "Low",
      };

  @override
  Widget build(BuildContext context) {
    final pets = ref.watch(petsProvider);
    final petList = pets.valueOrNull ?? const <Pet>[];
    if (_selectedPetId == null && petList.isNotEmpty) {
      _selectedPetId = petList.first.id;
    }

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
        title: const Text("AI Smart Assistant"),
        actions: [
          if (_conversationId != null)
            IconButton(
              tooltip: "New Chat",
              onPressed: () => setState(_resetChat),
              icon: const Icon(Icons.refresh),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _urgencyLabel,
                  style: TextStyle(
                    color: _urgencyColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (petList.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Icon(Icons.pets, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Text(
                      "Pet:",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (final p in petList)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text("${p.name} (${p.species})"),
                          selected: _selectedPetId == p.id,
                          onSelected: _conversationId != null
                              ? null
                              : (_) => setState(() => _selectedPetId = p.id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (_shouldBook)
            Container(
              width: double.infinity,
              color: AppColors.accent.withValues(alpha: 0.12),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "This condition needs a veterinarian",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ClinicsScreen()),
                    ),
                    child: const Text("Nearby Clinics"),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(AppSpacing.screen),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final m = _messages[i];
                return Align(
                  alignment:
                      m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: m.isUser ? AppColors.primary : AppColors.surface,
                      border:
                          m.isUser ? null : Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      m.content,
                      style: TextStyle(
                        color: m.isUser ? Colors.white : AppColors.ink900,
                        height: 1.6,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: "Describe symptoms here...",
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: _send,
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
