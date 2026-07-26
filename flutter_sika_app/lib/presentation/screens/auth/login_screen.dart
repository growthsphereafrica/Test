import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/navigation/app_shell.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? referralCode;

  const LoginScreen({super.key, this.referralCode});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _referralController = TextEditingController();
  bool _isSignUp = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.referralCode != null && widget.referralCode!.isNotEmpty) {
      _referralController.text = widget.referralCode!.toUpperCase();
      _isSignUp = true;
    }
  }

  bool get _valid => _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '').length >= 9;

  @override
  void dispose() {
    _phoneController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_valid || _busy) return;
    setState(() => _busy = true);

    final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final refCode = _referralController.text.trim().isEmpty
        ? null
        : _referralController.text.trim().toUpperCase();

    String? error;
    if (_isSignUp) {
      error = await ref.read(authProvider.notifier).signUpPhone(digits, referralCode: refCode);
    } else {
      error = await ref.read(authProvider.notifier).signInPhone(digits, referralCode: refCode);
    }

    if (!mounted) return;
    setState(() => _busy = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: AppTheme.expenseRed,
      ));
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AppShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primaryGreen, width: 2),
                ),
                child: const Icon(Icons.account_balance_wallet, size: 40, color: AppTheme.primaryGreen),
              ),
              const SizedBox(height: 16),
              Text(
                _isSignUp ? 'Yɛ Account / Sign Up' : 'Bra mu / Login',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const Text(
                'BUSINESS PADI',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, letterSpacing: 2),
              ),
              if (_isSignUp && widget.referralCode != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.card_giftcard, size: 16, color: AppTheme.primaryGreen),
                      const SizedBox(width: 8),
                      Text('Referral: ${widget.referralCode}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 30),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Telefon Nɔma / Phone Number',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(fontSize: 18, letterSpacing: 2),
                        decoration: const InputDecoration(
                          hintText: '024 000 0000',
                          prefixIcon: Icon(Icons.phone),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Wo nɔma no yɛ wo password. / Your number is your password.',
                        style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                      ),
                      if (_isSignUp) ...[
                        const SizedBox(height: 16),
                        const Text('Referral Code (optional)',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _referralController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'BP-XXXX',
                            prefixIcon: Icon(Icons.card_giftcard),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Sɛ obi akyɛ wo code a, fa to ha. / Enter a friend\'s code if you have one.',
                          style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: (_valid && !_busy) ? _handleSubmit : null,
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(_isSignUp ? 'Yɛ Account / Sign Up' : 'Bra mu / Login'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => setState(() => _isSignUp = !_isSignUp),
                          child: Text(
                            _isSignUp
                                ? 'Wo wɔ account? Bra mu / Already have account? Login'
                                : 'Yɛ account foforɔ / Create new account',
                            style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 13),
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
      ),
    );
  }
}
