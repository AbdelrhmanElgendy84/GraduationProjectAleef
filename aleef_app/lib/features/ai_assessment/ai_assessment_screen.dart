import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";

class AiAssessmentScreen extends ConsumerStatefulWidget {
  final String? petId;
  const AiAssessmentScreen({super.key, this.petId});
  @override
  ConsumerState<AiAssessmentScreen> createState() => _AiAssessmentScreenState();
}

class _AiAssessmentScreenState extends ConsumerState<AiAssessmentScreen> {
  final _answer = TextEditingController();
  String? _assessmentId;
  String _question = "";
  int _step = 0;
  int _total = 5;
  bool _loading = true;
  bool _completed = false;
  Map<String, dynamic>? _result;
  final List<Map<String, String>> _messages = [];
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final response = await ref.read(dioProvider).post(
        "/ai-assessments/start",
        data: {"petId": widget.petId},
      );
      final data = Map<String, dynamic>.from(response.data);
      setState(() {
        _assessmentId = data["id"].toString();
        _question = data["question"] ?? "";
        _step = data["currentStep"] ?? 1;
        _total = data["totalSteps"] ?? 5;
        _loading = false;
        _messages.add({
          "sender": "assistant",
          "text": _question,
        });
      });
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      final message = parseError(e);
      if (message.contains("التقييمات المجانية") || message.contains("402")) {
        _showSubscriptionRequired();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  Future<void> _send() async {
    final text = _answer.text.trim();
    if (text.isEmpty || _assessmentId == null || _loading || _completed) {
      return;
    }
    setState(() {
      _messages.add({"sender": "user", "text": text});
      _answer.clear();
      _loading = true;
    });
    try {
      final response = await ref.read(dioProvider).post(
        "/ai-assessments/$_assessmentId/answer",
        data: {"answer": text},
      );
      final data = Map<String, dynamic>.from(response.data);
      if (data["completed"] == true) {
        setState(() {
          _completed = true;
          _result = data;
          _loading = false;
          _messages.add({
            "sender": "assistant",
            "text": data["recommendation"] ?? "تم. االنتهاء من التقييم",
          });
        });
      } else {
        setState(() {
          _question = data["question"] ?? "";
          _step = data["currentStep"] ?? _step + 1;
          _total = data["totalSteps"] ?? _total;
          _loading = false;
          _messages.add({
            "sender": "assistant",
            "text": _question,
          });
        });
      }
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(parseError(e))),
        );
      }
    }
  }

  void _showSubscriptionRequired() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("محتاج اشتراك"),
        content: const Text(
          " استخدمت. التقييمات المجانية المتاحة لهذا الشهر"
          "اشترك. أسبوعيًا أو شهريًا عشان تكمل",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("رجوع"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/subscriptions");
            },
            child: const Text("شوف الخطط"),
          ),
        ],
      ),
    );
  }

  Color _urgencyColor(String urgency) {
    return switch (urgency) {
      "Emergency" => AppColors.error,
      "High" => AppColors.warning,
      "Medium" => AppColors.info,
      _ => AppColors.success,
    };
  }

  String _urgencyText(String urgency) {
    return switch (urgency) {
      "Emergency" => "طوارئ",
      "High" => "خطورة مرتفعة",
      "Medium" => "خطورة متوسطة",
      _ => "خطورة منخفضة",
    };
  }

  @override
  Widget build(BuildContext context) {
    final urgency = _result?["urgency"]?.toString() ?? "Low";
    final urgencyColor = _urgencyColor(urgency);
    return Scaffold(
      appBar: AppBar(
        title: const Text("تقييم األعراض"),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.warning.withValues(alpha: 0.10),
            padding: const EdgeInsets.all(12),
            child: const Text(
              " المساعد يقدم إرشادات أولية عامة وال يستبدل الكشف"
              "عند. طبيب بيطري",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ),
          if (!_completed && !_loading)
            LinearProgressIndicator(
              value: _total == 0 ? 0 : _step / _total,
              minHeight: 5,
            ),
          if (_completed && _result != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: urgencyColor.withValues(alpha: 0.10),
                border: Border.all(color: urgencyColor),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _urgencyText(urgency),
                    style: TextStyle(
                      color: urgencyColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_result!["summary"] ?? ""),
                  const SizedBox(height: 8),
                  Text(
                    _result!["recommendation"] ?? "",
                    style: const TextStyle(height: 1.5),
                  ),
                  if (_result!["shouldBook"] == true) ...[
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, "/clinics"),
                      icon: const Icon(Icons.event_available),
                      label: Text(
                        urgency == "Emergency" ? "اعرض أقرب طوارئ" : "احجز كشف",
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Expanded(
            child: _loading && _messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isUser = message["sender"] == "user";
                      return Align(
                        alignment: isUser
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.80,
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color:
                                isUser ? AppColors.primary : AppColors.surface,
                            border: isUser
                                ? null
                                : Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            message["text"] ?? "",
                            style: TextStyle(
                              color: isUser ? Colors.white : AppColors.ink900,
                              height: 1.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (!_completed)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _answer,
                        minLines: 1,
                        maxLines: 4,
                        enabled: !_loading,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: "اكتب... إجابتك",
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _loading ? null : _send,
                      icon: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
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
