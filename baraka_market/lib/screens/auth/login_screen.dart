import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../core/network/api_exception.dart';

/// Telefon raqamni kiritish ekrani - OTP shu raqamga yuboriladi.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController(text: '+998');
  bool _isLoading = false;
  String? _error;

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 13) {
      setState(() => _error = 'To\'liq telefon raqamini kiriting');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Avval LOGIN sifatida uriniladi; agar foydalanuvchi topilmasa REGISTER oqimiga o'tkaziladi.
      String purpose = 'LOGIN';
      try {
        await ref.read(authProvider.notifier).sendOtp(phone, purpose);
      } on ApiException {
        purpose = 'REGISTER';
        await ref.read(authProvider.notifier).sendOtp(phone, purpose);
      }
      if (mounted) {
        context.push('/otp-verify', extra: {'phone': phone, 'purpose': purpose});
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
                alignment: Alignment.center,
                child: const Text('B', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 24),
              const Text('Baraka Market', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                'Davom etish uchun telefon raqamingizni kiriting',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: '+998 90 123 45 67',
                  errorText: _error,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendOtp,
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Davom etish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
