import 'package:flutter/material.dart';
import '../services/registration_service.dart';
import 'home_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(), _age = TextEditingController(),
      _lokal = TextEditingController(), _district = TextEditingController(),
      _purok = TextEditingController(), _destinado = TextEditingController(),
      _nagakay = TextEditingController(), _email = TextEditingController(),
      _password = TextEditingController();
  String accountType = 'Member', kapisanan = 'Buklod', language = 'Filipino';
  bool busy = false;

  @override
  void dispose() {
    for (final c in [_name,_age,_lokal,_district,_purok,_destinado,_nagakay,_email,_password]) {
      c.dispose();
    }
    super.dispose();
  }

  String? requiredText(String? v) => (v == null || v.trim().isEmpty) ? 'Required / Kailangan ito' : null;

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final result = await RegistrationService.register(
        email: _email.text.trim(),
        password: _password.text,
        fullName: _name.text.trim(),
        age: int.parse(_age.text),
        lokal: _lokal.text.trim(),
        accountType: accountType,
        district: accountType == 'Member' ? _district.text.trim() : null,
        purokGroup: accountType == 'Member' ? _purok.text.trim() : null,
        kapisanan: accountType == 'Member' ? kapisanan : null,
        destinado: accountType == 'Member' ? _destinado.text.trim() : null,
        nagakay: accountType == 'Non-Member' ? _nagakay.text.trim() : null,
        language: language,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => HomeScreen(
        fullName: _name.text.trim(),
        accountType: accountType,
        approvalStatus: result['approval_status'] ?? (accountType == 'Member' ? 'pending' : 'not_applicable'),
        referenceCode: result['reference_code'],
      )), (_) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration error: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMember = accountType == 'Member';
    return Scaffold(
      appBar: AppBar(title: const Text('Registration / Pagpaparehistro')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(18), children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Member', label: Text('Member'), icon: Icon(Icons.verified_user)),
              ButtonSegment(value: 'Non-Member', label: Text('Non-Member'), icon: Icon(Icons.people_alt)),
            ],
            selected: {accountType},
            onSelectionChanged: (v) => setState(() => accountType = v.first),
          ),
          const SizedBox(height: 18),
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full Name / Buong Pangalan'), validator: requiredText),
          const SizedBox(height: 12),
          TextFormField(controller: _age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age / Edad'), validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 1 || n > 120 ? 'Enter a valid age' : null;
          }),
          const SizedBox(height: 12),
          TextFormField(controller: _lokal, decoration: const InputDecoration(labelText: 'Lokal'), validator: requiredText),
          if (isMember) ...[
            const SizedBox(height: 12),
            TextFormField(controller: _district, decoration: const InputDecoration(labelText: 'Distrito'), validator: requiredText),
            const SizedBox(height: 12),
            TextFormField(controller: _purok, decoration: const InputDecoration(labelText: 'Purok-Grupo'), validator: requiredText),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(value: kapisanan, decoration: const InputDecoration(labelText: 'Kapisanan'), items: ['Buklod','Kadiwa','Binhi'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(), onChanged:(v)=>setState(()=>kapisanan=v!)),
            const SizedBox(height: 12),
            TextFormField(controller: _destinado, decoration: const InputDecoration(labelText: 'Pangalan ng Destinado'), validator: requiredText),
          ] else ...[
            const SizedBox(height: 12),
            TextFormField(controller: _nagakay, decoration: const InputDecoration(labelText: 'Nag-akay'), validator: requiredText),
          ],
          const SizedBox(height: 12),
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email'), validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null),
          const SizedBox(height: 12),
          TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password (at least 8 characters)'), validator: (v) => (v ?? '').length < 8 ? 'Use at least 8 characters' : null),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: language, decoration: const InputDecoration(labelText: 'Language / Wika'), items: ['Filipino','English'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(), onChanged:(v)=>setState(()=>language=v!)),
          const SizedBox(height: 16),
          if (isMember) const Card(child: Padding(padding: EdgeInsets.all(12), child: Text('Member applications require manual approval by an authorized Lokal administrator. Your INC reference code and member-only access will be activated only after approval.'))),
          const SizedBox(height: 8),
          FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'Please wait...' : 'Create Account / Gumawa ng Account')),
        ]),
      ),
    );
  }
}
