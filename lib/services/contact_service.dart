import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact.dart';

class ContactService {
  static const String storageKey = "contacts";

  static Future<List<Contact>> getContacts() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> data =
        prefs.getStringList(storageKey) ?? [];

    return data
        .map(
          (e) => Contact.fromJson(
            jsonDecode(e),
          ),
        )
        .toList();
  }

  static Future<void> saveContacts(
      List<Contact> contacts) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> data = contacts
        .map(
          (e) => jsonEncode(
            e.toJson(),
          ),
        )
        .toList();

    await prefs.setStringList(storageKey, data);
  }

  static Future<void> addContact(
      Contact contact) async {
    final contacts = await getContacts();

    contacts.add(contact);

    await saveContacts(contacts);
  }

  static Future<void> deleteContact(
      int index) async {
    final contacts = await getContacts();

    contacts.removeAt(index);

    await saveContacts(contacts);
  }
}