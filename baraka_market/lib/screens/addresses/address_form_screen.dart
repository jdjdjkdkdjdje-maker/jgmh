import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/address_provider.dart';

/// Yangi yetkazib berish manzili qo'shish shakli.
/// Demo uchun soddalashtirilgan: shahar/tuman tanlash o'rniga Toshkent/Chilonzor qattiq kiritilgan
/// (production'da CityRepository orqali dropdown bilan almashtiriladi).
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key});

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _titleController = TextEditingController(text: 'Uy');
  final _addressController = TextEditingController();
  bool _isSaving = false;

  Future<void> _save() async {
    if (_addressController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    try {
      // Diqqat: cityId production muhitda /cities endpointidan tanlanadi.
      await ref.read(addressRepositoryProvider).createAddress(
            title: _titleController.text.trim(),
            cityId: 'tashkent-seed',
            addressLine: _addressController.text.trim(),
            isDefault: true,
          );
      ref.invalidate(addressesProvider);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yangi manzil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Manzil nomi (Uy, Ish)')),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Manzil (ko\'cha, uy raqami)'),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Saqlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
