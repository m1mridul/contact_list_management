import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/contact.dart';
import 'edit_contact_screen.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  late Contact _currentContact;

  @override
  void initState() {
    super.initState();
    _currentContact = widget.contact;
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return '?';
    List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
  }

  // Delete Confirmation Dialog Box
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.red.shade100,
              child: const Icon(Icons.delete_outline, color: Colors.red, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Delete Contact',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to delete\n${_currentContact.name}?',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Colors.black87)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () async {
                      await DatabaseHelper.instance.deleteContact(_currentContact.id!);
                      if (mounted) {
                        Navigator.pop(ctx); // Dialog বন্ধ
                        Navigator.pop(context, true); // Details Screen বন্ধ
                      }
                    },
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Contact Details'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // Edit Icon
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditContactScreen(contact: _currentContact),
                ),
              );
              if (result == true) {
                final updatedList = await DatabaseHelper.instance.getAllContacts();
                final updated = updatedList.firstWhere(
                  (c) => c.id == _currentContact.id,
                  orElse: () => _currentContact,
                );
                setState(() {
                  _currentContact = updated;
                });
              }
            },
          ),
          // Delete Icon
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _showDeleteDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Profile Initials Avatar
            CircleAvatar(
              radius: 45,
              backgroundColor: Colors.indigo,
              child: Text(
                _getInitials(_currentContact.name),
                style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _currentContact.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Details Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.phone, color: Colors.indigo),
                      title: Text(_currentContact.phone),
                      subtitle: const Text('Mobile'),
                    ),
                    if (_currentContact.email.isNotEmpty) ...[
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.email, color: Colors.indigo),
                        title: Text(_currentContact.email),
                        subtitle: const Text('Email'),
                      ),
                    ],
                    if (_currentContact.address.isNotEmpty) ...[
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.location_on, color: Colors.indigo),
                        title: Text(_currentContact.address),
                        subtitle: const Text('Address'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}