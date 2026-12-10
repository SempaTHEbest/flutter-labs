import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/habit_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/password_field.dart';

class DeleteAccountScreen extends StatefulWidget {
  final AppUser user;
  const DeleteAccountScreen({super.key, required this.user});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  late final _counts = HabitRepository.instance.counts(widget.user.id);
  bool _understood = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await AuthRepository.instance.deleteAccount(_password.text);
      nav.popUntil((r) => r.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Обліковий запис і всі дані видалено')),
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Видалення акаунта')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 56,
            color: Brand.missed,
          ),
          const SizedBox(height: 12),
          Text(
            'Цю дію неможливо скасувати',
            style: t.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FutureBuilder(
                future: _counts,
                builder: (_, s) {
                  final c = s.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Буде видалено назавжди:'),
                      const SizedBox(height: 8),
                      _Line(
                        Icons.person_outline,
                        'обліковий запис ${widget.user.email}',
                      ),
                      _Line(Icons.list_alt, 'звичок: ${c?.habits ?? '…'}'),
                      _Line(
                        Icons.event_available,
                        'відміток в історії: ${c?.entries ?? '…'}',
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          PasswordField(controller: _password, label: 'Підтвердіть паролем'),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Brand.missed)),
            ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _understood,
            onChanged: (v) => setState(() => _understood = v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Я розумію, що дані не можна буде відновити'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Brand.missed),
            onPressed: _understood && !_busy ? _delete : null,
            icon: const Icon(Icons.delete_forever),
            label: const Text('Видалити акаунт'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Скасувати'),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Line(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Colors.black54),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
