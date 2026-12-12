import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";

class AddReviewScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const AddReviewScreen({super.key, required this.bookingId});
  @override
  ConsumerState<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends ConsumerState<AddReviewScreen> {
  int _rating = 5;
  final _comment = TextEditingController();
  bool _saving = false;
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
        title: const Text("Rate Your Visit"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          const SizedBox(height: 20),
          const Text("How was your experience?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Your review helps other pet owners find the best care",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.ink400, fontSize: 13)),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _rating;
              return GestureDetector(
                onTap: () => setState(() => _rating = i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                      filled ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 44,
                      color: filled ? AppColors.warning : AppColors.border),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
              switch (_rating) {
                1 => "Very Poor",
                2 => "Poor",
                3 => "Fair",
                4 => "Good",
                _ => "Excellent!",
              },
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _rating >= 4
                      ? AppColors.success
                      : _rating == 3
                          ? AppColors.warning
                          : AppColors.error)),
          const SizedBox(height: 32),
          TextField(
            controller: _comment,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
                hintText: "Share your feedback in detail (optional)"),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text("Submit Review"),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ref.read(dioProvider).post("/reviews", data: {
        "bookingId": widget.bookingId,
        "rating": _rating,
        "comment": _comment.text.trim().isEmpty ? null : _comment.text.trim(),
      });
      ref.invalidate(bookingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Thank you for your review!")));
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(parseError(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
