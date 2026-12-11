import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";
import "../../models/models.dart";
import "../clinics/clinics_screen.dart";

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});
  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<AiMessage> _messages = [];
  String? _conversationId;
  bool _sending = false;
  String _urgency = "Low";
  bool _shouldBook = false;
  @override
  void initState() {
    super.initState();
    _messages.add(
      AiMessage(
        sender: "Ai",
        content: "أهالً. بك في المساعد الذكي ألليف\n\n"
            " قولي إيه اللي حصل لحيوانك وأنا هساعدك بخطوات اإلسعافات األولية"
            "وأقولك. إذا كان الزم تروح العيادة فورًا\n\n"
            "مثال: قطتي بتترجع من امبارح ومش بتاكل",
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
          ? await dio.post("/ai/conversations", data: {"firstMessage": text})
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
  String get _urgencyAr => switch (_urgency) {
        "Emergency" => "طوارئ",
        "High" => "خطورة عالية",
        "Medium" => "متوسط",
        _ => "بسيط",
      };
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("المساعد الذكي"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _urgencyColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _urgencyAr,
                  style: TextStyle(
                    color: _urgencyColor,
                    fontSize: 12,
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
                      "الحالة تحتاج طبيب",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ClinicsScreen()),
                    ),
                    child: const Text("أقرب عيادة"),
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
                    alignment: Alignment.centerRight,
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
                      m.isUser ? Alignment.centerLeft : Alignment.centerRight,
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
                        hintText: "اكتب... األعراض هنا",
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
