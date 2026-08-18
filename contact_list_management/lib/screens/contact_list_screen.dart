import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/contact.dart';
import 'edit_contact_screen.dart';
import 'contact_details_screen.dart';
import 'favourite_screen.dart';
import 'settings_screen.dart'; // 👈 UPDATED: Settings Screen Import করা হয়েছে

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  List<Contact> _contacts = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshContacts();
  }

  Future<void> _refreshContacts() async {
    setState(() => _isLoading = true);
    final data = _searchController.text.isEmpty
        ? await DatabaseHelper.instance.getAllContacts()
        : await DatabaseHelper.instance.searchContacts(_searchController.text);
    setState(() {
      _contacts = data;
      _isLoading = false;
    });
  }

  void _toggleFavorite(Contact contact) async {
    await DatabaseHelper.instance.toggleFavorite(contact);
    _refreshContacts();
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

  void _stopSearching() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    _refreshContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.indigo,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.groups,
                    color: Colors.white,
                    size: 48,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "My Contacts",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Manage your friends easily",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // Item 1: My Contacts
            ListTile(
              leading: const Icon(Icons.person_pin, color: Colors.indigo),
              title: const Text(
                'My Contacts',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              selected: true,
              selectedTileColor: Colors.indigo.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onTap: () => Navigator.pop(context),
            ),

            // Item 2: Favorites
            ListTile(
              leading: const Icon(Icons.star_outline_rounded),
              title: const Text('Favorites'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ).then((_) => _refreshContacts());
              },
            ),

            // Item 3: Add Contact
            ListTile(
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: const Text('Add Contact'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditContactScreen()),
                );
                _refreshContacts();
              },
            ),

            const Divider(),

            // Item 4: About App
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About App'),
              onTap: () {
                Navigator.pop(context);
                showAboutDialog(
                  context: context,
                  applicationName: 'My Contacts',
                  applicationVersion: '1.0.0',
                  applicationLegalese: 'Manage your contacts easily.',
                );
              },
            ),

            // Item 5: Settings
            // 👈 UPDATED: Settings Screen-এ নেভিগেশন যুক্ত করা হয়েছে
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),

            // Item 6: Logout
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search contacts...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (_) => _refreshContacts(),
              )
            : const Text('My Contacts', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _stopSearching,
            )
          else
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Search',
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.star),
            tooltip: 'Favorites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ).then((_) => _refreshContacts());
            },
          ),
          // 👈 UPDATED: PopupMenu-তে Settings ক্লিক করলে SettingsScreen-এ নিয়ে যাবে
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'settings') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
            ],
          ),
        ],
      ),

      // 👈 UPDATED: Empty State Graphic and Text Design Updated
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Illustration Circle with Icon
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.import_contacts_rounded,
                            size: 85,
                            color: Colors.indigo.shade200,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'No contacts yet',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Add your first contact by tapping\nthe + button below.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: _contacts.length,
                  itemBuilder: (context, index) {
                    final contact = _contacts[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      elevation: 1,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: Text(
                            _getInitials(contact.name),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ),
                        title: Text(
                          contact.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (contact.email.isNotEmpty)
                              Text(
                                contact.email,
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              ),
                            Text(
                              contact.phone,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            /* IconButton(
                              icon: Icon(
                                contact.isFavorite ? Icons.star : Icons.star_border,
                                color: contact.isFavorite ? Colors.amber : Colors.grey,
                              ),
                              onPressed: () => _toggleFavorite(contact),
                            ), */
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ContactDetailScreen(contact: contact),
                            ),
                          );
                          _refreshContacts();
                        },
                      ),
                    );
                  },
                ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditContactScreen()),
          );
          _refreshContacts();
        },
      ),
    );
  }
}