import 'dart:convert';

import 'package:contacts_app/ui/contacts_screen.dart';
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
