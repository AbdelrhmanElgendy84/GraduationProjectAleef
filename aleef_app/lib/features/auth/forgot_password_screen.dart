import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  bool _obscure1 = true;
  bool _obscure2 = true;
  String? _message;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = "Please enter your email address.");
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      await ref.read(dioProvider).post(
        "/auth/forgot-password",
        data: {"email": _email.text.trim()},
      );
      setState(() {
        _codeSent = true;
        _message =
            "If this email is registered, a 6-digit verification code has been sent.";
      });
    } on DioException catch (error) {
      setState(() => _error = parseError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_password.text.length < 8) {
      setState(() => _error = "Password must be at least 8 characters.");
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = "Passwords do not match.");
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      await ref.read(dioProvider).post(
        "/auth/reset-password",
        data: {
          "email": _email.text.trim(),
          "code": _code.text.trim(),
          "newPassword": _password.text,
        },
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AleefSuccessDialog(
          title: "password Save",
          subtitle: "your password has been\nsuccessfully saved",
          primaryLabel: "Continue",
          onPrimary: () {
            Navigator.pop(ctx);
            Navigator.pop(context);
          },
        ),
      );
    } on DioException catch (error) {
      setState(() => _error = parseError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthWaveHeader(
              height: 145,
              topBar: AleefBackCircleButton(
                onTap: () => Navigator.maybePop(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _codeSent ? "Enter New Password" : "Forget Password",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _codeSent
                        ? "Your password must be different from previously used password"
                        : "Enter your email address to receive a verification code.",
                    style:
                        const TextStyle(fontSize: 13, color: AppColors.ink400),
                  ),
                  const SizedBox(height: 22),
                  if (!_codeSent)
                    AleefLabeledField(
                      label: "Email address",
                      controller: _email,
                      hint: "name@example.com",
                      enabled: !_busy,
                      keyboardType: TextInputType.emailAddress,
                      suffixIcon: Icons.mail_outline,
                    )
                  else ...[
                    AleefLabeledField(
                      label: "Verification Code",
                      controller: _code,
                      hint: "6-digit code",
                      keyboardType: TextInputType.number,
                      suffixIcon: Icons.pin_outlined,
                    ),
                    const SizedBox(height: 14),
                    AleefLabeledField(
                      label: "New password",
                      controller: _password,
                      hint: "At least 8 characters",
                      obscureText: _obscure1,
                      suffixIcon: _obscure1
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      onSuffixTap: () => setState(() => _obscure1 = !_obscure1),
                    ),
                    const SizedBox(height: 14),
                    AleefLabeledField(
                      label: "Confirm New password",
                      controller: _confirm,
                      hint: "Re-enter new password",
                      obscureText: _obscure2,
                      suffixIcon: _obscure2
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      onSuffixTap: () => setState(() => _obscure2 = !_obscure2),
                    ),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message!,
                      style: const TextStyle(
                          color: AppColors.success, fontSize: 12.5),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(
                          color: AppColors.error, fontSize: 12.5),
                    ),
                  ],
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: _busy
                        ? null
                        : _codeSent
                            ? _resetPassword
                            : _sendCode,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(_codeSent ? "Save Password" : "Submit"),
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
