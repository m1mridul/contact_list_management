import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/contact.dart';
import 'edit_contact_screen.dart';
import 'contact_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Contact> _favoriteContacts = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshFavoriteContacts();
  }

  Future<void> _refreshFavoriteContacts() async {
    setState(() => _isLoading = true);

    final allContacts = await DatabaseHelper.instance.getAllContacts();
    List<Contact> favorites = allContacts.where((c) => c.isFavorite).toList();

    // 👈 Name এবং Number দুটো দিয়ে সার্চ ফিল্টারিং
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase().trim();
      favorites = favorites.where((c) {
        final nameMatch = c.name.toLowerCase().contains(query);
        final phoneMatch = c.phone.replaceAll(RegExp(r'\s+'), '').contains(query);
        return nameMatch || phoneMatch;
      }).toList();
    }

    setState(() {
      _favoriteContacts = favorites;
      _isLoading = false;
    });
  }

  void _toggleFavorite(Contact contact) async {
    await DatabaseHelper.instance.toggleFavorite(contact);
    _refreshFavoriteContacts();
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
    _refreshFavoriteContacts();
  }

  // 👈 এক্সিস্টিং কন্টাক্ট লিস্ট থেকে সিলেক্ট করে ফেভারিট করার Dialog
  void _showAddFavoriteDialog() async {
    final allContacts = await DatabaseHelper.instance.getAllContacts();
    final nonFavorites = allContacts.where((c) => !c.isFavorite).toList();

    if (!mounted) return;

    if (nonFavorites.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All contacts are already in favorites!')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add to Favorites'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: nonFavorites.length,
              itemBuilder: (context, index) {
                final contact = nonFavorites[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      _getInitials(contact.name),
                      style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(contact.name),
                  subtitle: Text(contact.phone),
                  trailing: const Icon(Icons.star_border, color: Colors.grey),
                  onTap: () async {
                    Navigator.pop(context);
                    await DatabaseHelper.instance.toggleFavorite(contact);
                    _refreshFavoriteContacts();
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  // 👈 Bottom Sheet Options (+ বাটনে ট্যাপ করলে দেখাবে)
  void _showFabOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.contacts, color: Colors.indigo),
              title: const Text('Select from Contacts'),
              subtitle: const Text('Add existing contact to favorites'),
              onTap: () {
                Navigator.pop(context);
                _showAddFavoriteDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_add, color: Colors.indigo),
              title: const Text('Create New Contact'),
              subtitle: const Text('Add a new contact and favorite it'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditContactScreen()),
                );
                _refreshFavoriteContacts();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search by name or phone...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (_) => _refreshFavoriteContacts(),
              )
            : const Text(
                'Favorites',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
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
          PopupMenuButton<String>(
            onSelected: (value) {},
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'settings',
                child: Text('Settings'),
              ),
            ],
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favoriteContacts.isEmpty
              ? const Center(
                  child: Text(
                    'No favorite contacts found!',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _favoriteContacts.length,
                  itemBuilder: (context, index) {
                    final contact = _favoriteContacts[index];

                    return ListTile(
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
                      subtitle: Text(
                        contact.phone,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onPressed: () => _toggleFavorite(contact),
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ContactDetailScreen(contact: contact),
                          ),
                        );
                        _refreshFavoriteContacts();
                      },
                    );
                  },
                ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        onPressed: _showFabOptions,
        child: const Icon(Icons.add),
      ),
    );
  }
}