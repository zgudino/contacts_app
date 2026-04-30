import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const _apiUrl = String.fromEnvironment('API_URL');

class Contact {
  final int id;
  final String firstName;
  final String lastName;
  int? age;
  String? address;

  Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.age,
    this.address,
  });

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: json['id'],
    firstName: json['firstName'],
    lastName: json['lastName'],
    age: json['age'],
    address: json['address'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'age': age,
    'address': address,
  };
}

class ApiService {
  ApiService._();

  static const _headers = {'Content-Type': 'application/json'};

  static Future<List<Contact>> fetchContacts() async {
    final url = Uri.parse('$_apiUrl/contacts');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode != 200) throw Exception('Failed to load contacts');
    return (jsonDecode(response.body) as List)
        .map((p) => Contact.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  static Future<Contact> createContact(
    String firstName,
    String lastName, {
    int? age,
    String? address,
  }) async {
    final url = Uri.parse('$_apiUrl/contacts');
    final contact = Contact(
      id: 0,
      firstName: firstName,
      lastName: lastName,
      age: age,
      address: address,
    );
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(contact.toJson()),
    );

    if (response.statusCode != 201) throw Exception('Failed to create contact');
    return Contact.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ContactsApp',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: ContactsScreen(),
    );
  }
}

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  late Future<List<Contact>> _contactsFuture;

  @override
  void initState() {
    super.initState();
    _contactsFuture = ApiService.fetchContacts();
  }

  void _refresh() {
    setState(() {
      _contactsFuture = ApiService.fetchContacts();
    });
  }

  void _openCreateForm() async {
    final created = await showModalBottomSheet<Contact>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const CreateContactSheet(),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Created: "${created.firstName} ${created.lastName}" (id ${created.id})',
          ),
        ),
      );
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contacts'),
        actions: [IconButton(onPressed: _refresh, icon: Icon(Icons.refresh))],
      ),
      body: FutureBuilder<List<Contact>>(
        future: _contactsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}'),
                  TextButton(onPressed: _refresh, child: const Text('Retry')),
                ],
              ),
            );
          }

          final contacts = snapshot.data!;
          return ListView.separated(
            itemCount: contacts.length,
            itemBuilder: (_, index) {
              final contact = contacts[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${contact.id}')),
                title: Text(
                  '${contact.firstName} ${contact.lastName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text('${contact.address}\n${contact.age}'),
                isThreeLine: true,
              );
            },
            separatorBuilder: (_, _) => const Divider(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add),
        label: const Text('New Post'),
      ),
    );
  }
}

class CreateContactSheet extends StatefulWidget {
  const CreateContactSheet({super.key});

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
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                if (int.tryParse(value.trim()) == null) {
                  return 'Ingresa un número válido';
                }
                return null;
              },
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
