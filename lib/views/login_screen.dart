import 'package:flutter/material.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workshop Registration')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            //const InfoCard(),
            const SizedBox(height: 20),
            const LabeledField(label: 'Email', hint: 'name@example.com'),
            const LabeledField(label: 'Password', hint: '03XX XXXXXXX'),
    
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Registration submitted')),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Register'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final isObscured;
  const LabeledField({super.key, required this.label, required this.hint,this.isObscured=false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            decoration: InputDecoration(
              hintText: hint,
              border: const OutlineInputBorder(),
              
            ),
          ),
        ],
      ),
    );
  }
}
