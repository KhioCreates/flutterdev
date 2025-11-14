import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileSetupScreen extends StatefulWidget {
  // This screen now receives a callback function to signal completion.
  final VoidCallback onSetupComplete;

  const ProfileSetupScreen({super.key, required this.onSetupComplete});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  DateTime? _dob;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _emailCtrl.text = user.email ?? '';
    }
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _dobCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  String? _email(String? v) {
    final base = _required(v, 'Email');
    if (base != null) return base;
    final ok = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v!.trim());
    return ok ? null : 'Enter a valid email';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF6B6B6B),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dob = picked;
        _dobCtrl.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  // This method now calls the onSetupComplete callback instead of navigating.
  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Not signed in.')));
        setState(() => _submitting = false);
      }
      return;
    }

    try {
      await user.updateProfile(displayName: '${_firstCtrl.text.trim()} ${_lastCtrl.text.trim()}');
      // Instead of navigating, we call the callback to notify the AuthGate.
      widget.onSetupComplete();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'An error occurred.')));
      }
    } finally {
      // No need to set submitting to false if the widget is being replaced.
    }
  }

  // The skip button also calls the onSetupComplete callback.
  void _skip() {
    widget.onSetupComplete();
  }

  InputDecoration _decor({required String hint, IconData? prefix, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black54, fontSize: 16),
      prefixIcon: prefix != null ? Icon(prefix, color: Colors.black54) : null,
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Color(0xFF6B6B6B), width: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final headerColor = const Color(0xFF6B6B6B);

    return Scaffold(
      backgroundColor: const Color(0xFFced7e0),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [Icon(Icons.more_horiz, color: Colors.white, size: 24), Icon(Icons.close, color: Colors.white, size: 24)],
                  ),
                  const SizedBox(height: 30),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Let's\nFill\nYour\nProfile", style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, height: 1.1)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      TextFormField(controller: _firstCtrl, textInputAction: TextInputAction.next, validator: (v) => _required(v, 'First name'), decoration: _decor(hint: 'First Name', prefix: Icons.person_outline)),
                      const SizedBox(height: 20),
                      TextFormField(controller: _lastCtrl, textInputAction: TextInputAction.next, validator: (v) => _required(v, 'Last name'), decoration: _decor(hint: 'Last Name', prefix: Icons.person_outline)),
                      const SizedBox(height: 20),
                      TextFormField(controller: _dobCtrl, readOnly: true, validator: (v) => (v == null || v.isEmpty) ? 'Date of birth is required' : null, onTap: _pickDate, decoration: _decor(hint: 'Date of Birth', prefix: Icons.calendar_today_outlined, suffix: const Icon(Icons.calendar_today_outlined, color: Colors.black54))),
                      const SizedBox(height: 20),
                      TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.done, validator: _email, onFieldSubmitted: (_) => _continue(), decoration: _decor(hint: 'Email', prefix: Icons.email_outlined)),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(child: _PillButton(label: 'Skip', onPressed: _submitting ? null : _skip)),
                          const SizedBox(width: 20),
                          Expanded(child: _PillButton(label: 'Continue', onPressed: _submitting ? null : _continue, loading: _submitting)),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const _PillButton({required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6B6B6B), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)), padding: const EdgeInsets.symmetric(vertical: 16), elevation: 0),
        onPressed: onPressed,
        child: loading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
