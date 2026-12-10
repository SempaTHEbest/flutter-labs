import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputAction action;
  final VoidCallback? onSubmitted;
  final String? helper;

  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Пароль',
    this.validator,
    this.action = TextInputAction.done,
    this.onSubmitted,
    this.helper,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    validator: widget.validator,
    textInputAction: widget.action,
    autofillHints: const [AutofillHints.password],
    onFieldSubmitted: (_) => widget.onSubmitted?.call(),
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.helper,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Показати пароль' : 'Сховати пароль',
        icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
  );
}
