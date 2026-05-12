import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _childName = TextEditingController();
  final _childAge = TextEditingController();
  String? _childClass;
  final _referrer = TextEditingController();
  bool _busy = false;

  static const _classes = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty ||
        _password.text.length < 6 ||
        _name.text.trim().isEmpty ||
        _childName.text.trim().isEmpty) {
      toast(context, 'Please fill all required fields (password 6+ chars)');
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().register({
        'email': _email.text.trim(),
        'password': _password.text,
        'name': _name.text.trim(),
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        'child_name': _childName.text.trim(),
        if (_childAge.text.trim().isNotEmpty)
          'child_age': int.tryParse(_childAge.text.trim()),
        if (_childClass != null) 'child_class': _childClass,
        if (_referrer.text.trim().isNotEmpty)
          'referrer_code': _referrer.text.trim(),
      });
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    } catch (e) {
      if (!mounted) return;
      toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FunCard(
              color: AppColors.secondary.withValues(alpha: 0.18),
              child: const Row(
                children: [
                  Icon(Icons.celebration_rounded,
                      color: AppColors.orange, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Welcome to the Pragati Path family! 🎉',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Parent details',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Your name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password (6+ chars) *',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Your child',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: _childName,
              decoration: const InputDecoration(
                labelText: "Child's name *",
                prefixIcon: Icon(Icons.child_care_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _childAge,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Age',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _childClass,
                    decoration: const InputDecoration(
                      labelText: 'Class',
                      prefixIcon: Icon(Icons.menu_book_rounded),
                    ),
                    items: _classes
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text('Class $c')))
                        .toList(),
                    onChanged: (v) => setState(() => _childClass = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _referrer,
              decoration: const InputDecoration(
                labelText: 'Referral code (optional)',
                prefixIcon: Icon(Icons.card_giftcard_rounded),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}
