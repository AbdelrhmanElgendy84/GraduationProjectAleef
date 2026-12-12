import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../models/models.dart";

class AiAssessmentScreen extends ConsumerStatefulWidget {
  final String? petId;
  const AiAssessmentScreen({super.key, this.petId});
  @override
  ConsumerState<AiAssessmentScreen> createState() => _AiAssessmentScreenState();
}

class _AiAssessmentScreenState extends ConsumerState<AiAssessmentScreen> {
  final _answer = TextEditingController();
  String? _assessmentId;
  String? _selectedPetId;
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
    _selectedPetId = widget.petId;
    _start();
  }

  Future<void> _start() async {
    try {
      String? petId = _selectedPetId;
      if (petId == null) {
        final pets = await ref.read(petsProvider.future);
        if (pets.isNotEmpty) {
          petId = pets.first.id;
          _selectedPetId = petId;
        }
      }
      final response = await ref.read(dioProvider).post(
        "/ai-assessments/start",
        data: {"petId": petId},
      );
      final data = Map<String, dynamic>.from(response.data);
      setState(() {
        _assessmentId = data["id"].toString();
        _selectedPetId ??= data["petId"]?.toString();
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
      final isPaywall = e is DioException && e.response?.statusCode == 402;
      final message = parseError(e);
      if (isPaywall ||
          message.contains("free assessments") ||
          message.contains("402")) {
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
            "text": data["recommendation"] ?? "Assessment complete.",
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
        title: const Text("Subscription Required"),
        content: const Text(
          "You have used all free assessments available for this month. "
          "Subscribe weekly or monthly to continue.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Back"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/subscriptions");
            },
            child: const Text("View Plans"),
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
      "Emergency" => "Emergency",
      "High" => "High Risk",
      "Medium" => "Moderate Risk",
      _ => "Low Risk",
    };
  }

  @override
  Widget build(BuildContext context) {
    final urgency = _result?["urgency"]?.toString() ?? "Low";
    final urgencyColor = _urgencyColor(urgency);
    final petList = ref.watch(petsProvider).valueOrNull ?? const <Pet>[];
    final activePet = petList
        .where((p) => p.id == _selectedPetId)
        .cast<Pet?>()
        .firstOrNull;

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
        title: const Text("Symptom Assessment"),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.warning.withValues(alpha: 0.10),
            padding: const EdgeInsets.all(12),
            child: const Text(
              "The assistant provides general preliminary guidance and does not replace a licensed veterinarian.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ),
          if (activePet != null)
            Container(
              width: double.infinity,
              color: AppColors.primarySoft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.pets, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    "Assessing: ${activePet.name} (${activePet.species})",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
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
                        urgency == "Emergency"
                            ? "Find Nearest Emergency"
                            : "Book Checkup",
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
                          hintText: "Write your answer...",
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
