import 'package:contacts_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

String? validateAge(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  if (int.tryParse(value.trim()) == null) {
    return 'Ingresa un número válido';
  }
  return null;
}

class CreateContactSheet extends StatefulWidget {
  const CreateContactSheet({
    super.key,
    this.ageValidator,
    this.initialAge,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  final FormFieldValidator<String>? ageValidator;

  /// Seeds the age field, primarily so previews can render invalid-state
  /// text without needing user interaction.
  final String? initialAge;

  final AutovalidateMode autovalidateMode;

  @override
  State<CreateContactSheet> createState() => _CreateContactSheetState();
}

class _CreateContactSheetState extends State<CreateContactSheet> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _addressController = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialAge != null) _ageController.text = widget.initialAge!;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final ageText = _ageController.text.trim();
      final post = await ApiService.createContact(
        _firstNameController.text.trim(),
        _lastNameController.text.trim(),
        age: ageText.isEmpty ? null : int.parse(ageText),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
      );
      if (mounted) Navigator.pop(context, post);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 24, 16, 24 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Text('Create Post', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Apellido',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Edad (opcional)',
                border: OutlineInputBorder(),
              ),
              validator: widget.ageValidator,
              autovalidateMode: widget.autovalidateMode,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Dirección (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: Text(_loading ? 'Submitting...' : 'Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Empty')
Widget createContactSheetBlankPreview() => CreateContactSheet();

@Preview(name: 'Invalid Age')
Widget createContactSheetInvalidPreview() => CreateContactSheet(
  ageValidator: validateAge,
  initialAge: 'abc',
  autovalidateMode: AutovalidateMode.always,
);
