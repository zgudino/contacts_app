import 'package:contacts_app/main.dart';
import 'package:contacts_app/ui/create_contact_sheet.dart';
import 'package:flutter/material.dart';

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
      builder: (_) => CreateContactSheet(ageValidator: validateAge),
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
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 48),
                    Text('${snapshot.error}'),
                    TextButton(onPressed: _refresh, child: const Text('Retry')),
                  ],
                ),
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
