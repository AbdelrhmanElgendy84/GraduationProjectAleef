import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  String? _localError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _localError = null);
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _pass.text.isEmpty) {
      setState(() => _localError = "Please complete all required fields.");
      return;
    }
    if (_pass.text.length < 8) {
      setState(() => _localError = "Password must be at least 8 characters.");
      return;
    }
    if (_pass.text != _confirm.text) {
      setState(() => _localError = "Passwords do not match.");
      return;
    }
    final ok = await ref.read(authProvider.notifier).register(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _pass.text,
        );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = _localError ?? auth.error;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthWaveHeader(
              height: 140,
              topBar: AleefBackCircleButton(
                onTap: () => Navigator.maybePop(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 6, 26, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "please complete all information below to create your account",
                    style: TextStyle(fontSize: 12.5, color: AppColors.ink400),
                  ),
                  const SizedBox(height: 18),
                  AleefLabeledField(
                    label: "Name",
                    controller: _name,
                    hint: "Full name",
                    suffixIcon: Icons.person,
                  ),
                  const SizedBox(height: 12),
                  AleefLabeledField(
                    label: "Phone",
                    controller: _phone,
                    hint: "01xxxxxxxxx",
                    keyboardType: TextInputType.phone,
                    suffixIcon: Icons.call,
                  ),
                  const SizedBox(height: 12),
                  AleefLabeledField(
                    label: "Email",
                    controller: _email,
                    hint: "name@example.com",
                    keyboardType: TextInputType.emailAddress,
                    suffixIcon: Icons.mail_outline,
                  ),
                  const SizedBox(height: 12),
                  AleefLabeledField(
                    label: "Password",
                    controller: _pass,
                    hint: "At least 8 characters",
                    obscureText: _obscurePass,
                    suffixIcon: _obscurePass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    onSuffixTap: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                  const SizedBox(height: 12),
                  AleefLabeledField(
                    label: "Confirm Password",
                    controller: _confirm,
                    hint: "Re-enter password",
                    obscureText: _obscureConfirm,
                    suffixIcon: _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    onSuffixTap: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      error,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: auth.loading ? null : _submit,
                    child: auth.loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Sign Up"),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have account? ",
                        style: TextStyle(color: AppColors.ink400, fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          "login",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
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
