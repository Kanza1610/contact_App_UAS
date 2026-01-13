import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:contact_app/models/contact.dart';
import 'package:contact_app/database/database_helper.dart';
import 'package:contact_app/screens/contact_detail_screen.dart';
import 'package:contact_app/screens/contact_form_screen.dart';
import 'package:contact_app/utils/constants.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  bool _isLoading = true;
  bool _isGridView = false;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Load semua kontak dari database
  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 300));

    final contacts = await _dbHelper.getAllContacts();

    setState(() {
      _contacts = contacts;
      _filteredContacts = contacts;
      _isLoading = false;
    });
  }

  // Search kontak
  void _searchContacts(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredContacts = _contacts;
      });
    } else {
      setState(() {
        _filteredContacts = _contacts
            .where((contact) =>
                contact.name.toLowerCase().contains(query.toLowerCase()) ||
                contact.phone.contains(query) ||
                contact.email.toLowerCase().contains(query.toLowerCase()) ||
                (contact.whatsapp != null &&
                    contact.whatsapp!
                        .toLowerCase()
                        .contains(query.toLowerCase())))
            .toList();
      });
    }
  }

  // WhatsApp langsung dari list
  Future<void> _launchWhatsAppDirect(Contact contact) async {
    try {
      String phoneNumber = contact.whatsapp ?? contact.phone;
      final phone = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

      String formattedPhone = phone;
      if (phone.startsWith('0')) {
        formattedPhone = '62${phone.substring(1)}';
      } else if (!phone.startsWith('62')) {
        formattedPhone = '62$phone';
      }

      formattedPhone = formattedPhone.replaceAll(RegExp(r'[^0-9]'), '');

      if (formattedPhone.isEmpty || formattedPhone.length < 10) {
        throw Exception('Nomor WhatsApp tidak valid');
      }

      final whatsappUrl = 'https://wa.me/$formattedPhone';

      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(
          Uri.parse(whatsappUrl),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Gagal membuka WhatsApp: ${e.toString()}')),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  // Delete kontak dengan konfirmasi
  Future<void> _deleteContact(Contact contact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: AppConstants.dangerColor),
            SizedBox(width: 12),
            Text(AppConstants.confirmDelete),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: TextStyle(color: AppConstants.textPrimary, fontSize: 16),
            children: [
              TextSpan(text: 'Apakah Anda yakin ingin menghapus kontak '),
              TextSpan(
                text: contact.name,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: '?'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppConstants.cancel,
                style: TextStyle(color: AppConstants.greyColor)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.dangerColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(AppConstants.delete),
          ),
        ],
      ),
    );

    if (confirm == true && contact.id != null) {
      await _dbHelper.deleteContact(contact.id!);
      _loadContacts();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                    '${contact.name} ${AppConstants.contactDeleted.toLowerCase()}'),
              ),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.contactList,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: Icon(
                _isGridView ? Icons.list_rounded : Icons.grid_view_rounded,
                key: ValueKey(_isGridView),
              ),
            ),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
              _animationController.forward(from: 0);
            },
            tooltip: _isGridView ? 'List View' : 'Grid View',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar dengan gradient background
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue.shade700, Colors.blue.shade50],
              ),
            ),
            child: Column(
              children: [
                // Search TextField
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: AppConstants.searchHint,
                      hintStyle: TextStyle(color: AppConstants.textLight),
                      prefixIcon:
                          Icon(Icons.search, color: AppConstants.primaryColor),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _searchContacts('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    onChanged: _searchContacts,
                  ),
                ),
                SizedBox(height: 12),

                // Info hasil pencarian
                if (_searchController.text.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Ditemukan ${_filteredContacts.length} kontak',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Contact list/grid
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Memuat kontak...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : _filteredContacts.isEmpty
                    ? _buildEmptyState()
                    : AnimatedSwitcher(
                        duration: Duration(milliseconds: 300),
                        child:
                            _isGridView ? _buildGridView() : _buildListView(),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ContactFormScreen(),
            ),
          );
          if (result == true) {
            _loadContacts();
          }
        },
        backgroundColor: Colors.blue.shade700,
        icon: Icon(Icons.person_add_rounded, color: Colors.white),
        label: Text(
          'Tambah',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Empty state widget
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _searchController.text.isEmpty
                ? Icons.contact_page_outlined
                : Icons.search_off,
            size: 100,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 20),
          Text(
            _searchController.text.isEmpty
                ? AppConstants.noContactsYet
                : AppConstants.noContactsFound,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppConstants.textLight,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _searchController.text.isEmpty
                ? AppConstants.addFirstContactHint
                : AppConstants.tryDifferentKeyword,
            style: TextStyle(
              fontSize: 14,
              color: AppConstants.textLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ListView builder
  Widget _buildListView() {
    return ListView.builder(
      key: ValueKey('listview'),
      itemCount: _filteredContacts.length,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemBuilder: (context, index) {
        final contact = _filteredContacts[index];
        return _buildListItem(contact);
      },
    );
  }

  Widget _buildListItem(Contact contact) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    final color = colors[contact.name.hashCode % colors.length];

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ContactDetailScreen(contact: contact),
            ),
          ).then((_) => _loadContacts());
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar
              Hero(
                tag: 'avatar_${contact.id}',
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: color,
                  child: Text(
                    contact.name[0].toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16),

              // Contact info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 14, color: Colors.grey),
                        SizedBox(width: 6),
                        Text(
                          contact.phone,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    // Tampilkan WhatsApp jika ada dan berbeda dari phone
                    if (contact.whatsapp != null &&
                        contact.whatsapp!.isNotEmpty &&
                        contact.whatsapp != contact.phone)
                      Row(
                        children: [
                          Icon(Icons.chat, size: 14, color: Colors.green),
                          SizedBox(width: 6),
                          Text(
                            'WA: ${contact.whatsapp!}',
                            style: TextStyle(color: Colors.green.shade700),
                          ),
                        ],
                      ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.email, size: 14, color: Colors.grey),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            contact.email,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // WhatsApp button cepat
              if (contact.whatsapp != null || contact.phone.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.chat, size: 20, color: Colors.green),
                  onPressed: () => _launchWhatsAppDirect(contact),
                  tooltip: 'WhatsApp',
                ),

              // Popup menu
              PopupMenuButton(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded,
                            size: 20, color: AppConstants.primaryColor),
                        SizedBox(width: 12),
                        Text(AppConstants.editContact),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_rounded,
                            size: 20, color: AppConstants.dangerColor),
                        SizedBox(width: 12),
                        Text(AppConstants.delete,
                            style: TextStyle(color: AppConstants.dangerColor)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'edit') {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ContactFormScreen(contact: contact),
                      ),
                    );
                    if (result == true) {
                      _loadContacts();
                    }
                  } else if (value == 'delete') {
                    _deleteContact(contact);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // GridView builder
  Widget _buildGridView() {
    return GridView.builder(
      key: ValueKey('gridview'),
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _filteredContacts.length,
      itemBuilder: (context, index) {
        final contact = _filteredContacts[index];
        return _buildGridItem(contact);
      },
    );
  }

  Widget _buildGridItem(Contact contact) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    final color = colors[contact.name.hashCode % colors.length];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ContactDetailScreen(contact: contact),
            ),
          ).then((_) => _loadContacts());
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'avatar_${contact.id}',
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: color,
                  child: Text(
                    contact.name[0].toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                contact.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 6),
              Text(
                contact.phone,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              // Tampilkan ikon WhatsApp jika ada
              if (contact.whatsapp != null && contact.whatsapp!.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat, size: 12, color: Colors.green),
                    SizedBox(width: 4),
                    Text(
                      'WA',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(Icons.chat, size: 18),
                    color: Colors.green,
                    onPressed: () => _launchWhatsAppDirect(contact),
                    tooltip: 'WhatsApp',
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, size: 18),
                    color: Colors.blue,
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ContactFormScreen(contact: contact),
                        ),
                      );
                      if (result == true) {
                        _loadContacts();
                      }
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, size: 18),
                    color: Colors.red,
                    onPressed: () => _deleteContact(contact),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
