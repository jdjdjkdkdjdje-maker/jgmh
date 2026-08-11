import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../core/network/api_exception.dart';

/// OTP kodni tasdiqlash ekrani. `purpose == REGISTER` bo'lsa, ism ham so'raladi.
class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String phone;
  final String purpose;
  const OtpVerifyScreen({super.key, required this.phone, required this.purpose});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _verify() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).verifyOtp(
            phone: widget.phone,
            code: _codeController.text.trim(),
            purpose: widget.purpose,
            firstName: widget.purpose == 'REGISTER' ? _nameController.text.trim() : null,
          );
      if (mounted) context.go('/home');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = widget.purpose == 'REGISTER';

    return Scaffold(
      appBar: AppBar(title: const Text('Tasdiqlash')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.phone} raqamiga yuborilgan kodni kiriting',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 20),
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 8),
              textAlign: TextAlign.center,
              decoration: InputDecoration(counterText: '', errorText: _error, hintText: '000000'),
            ),
            if (isRegister) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Ismingiz', prefixIcon: Icon(Icons.person_outline)),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verify,
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Tasdiqlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
