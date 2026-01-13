import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:contact_app/models/contact.dart';
import 'package:contact_app/database/database_helper.dart';
import 'package:contact_app/screens/contact_form_screen.dart';
import 'package:contact_app/utils/constants.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Launch WhatsApp dengan nomor khusus atau default dari phone
  Future<void> _launchWhatsApp() async {
    try {
      // Gunakan nomor WhatsApp jika ada, jika tidak gunakan nomor telepon
      String phoneNumber = widget.contact.whatsapp ?? widget.contact.phone;

      // Hapus karakter non-digit dari nomor telepon
      final phone = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

      // Format nomor: jika dimulai dengan 0, ganti dengan 62
      String formattedPhone = phone;
      if (phone.startsWith('0')) {
        formattedPhone = '62${phone.substring(1)}';
      } else if (!phone.startsWith('62')) {
        formattedPhone = '62$phone';
      }

      // Pastikan tidak ada karakter tambahan
      formattedPhone = formattedPhone.replaceAll(RegExp(r'[^0-9]'), '');

      // Pastikan nomor valid
      if (formattedPhone.isEmpty || formattedPhone.length < 10) {
        throw Exception('Nomor WhatsApp tidak valid');
      }

      final whatsappUrl = 'https://wa.me/$formattedPhone';

      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(
          Uri.parse(whatsappUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        // Jika tidak bisa, coba dengan format lain
        final whatsappUrl2 = 'whatsapp://send?phone=$formattedPhone';
        if (await canLaunchUrl(Uri.parse(whatsappUrl2))) {
          await launchUrl(
            Uri.parse(whatsappUrl2),
            mode: LaunchMode.externalApplication,
          );
        } else {
          if (!mounted) return;
          _showErrorSnackbar('WhatsApp tidak terinstall di device ini');
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackbar('Error WhatsApp: ${e.toString()}');
    }
  }

  // Launch Phone
  Future<void> _launchPhone() async {
    try {
      final phoneUrl = 'tel:${widget.contact.phone}';

      if (await canLaunchUrl(Uri.parse(phoneUrl))) {
        await launchUrl(Uri.parse(phoneUrl));
      } else {
        if (!mounted) return;
        _showErrorSnackbar('Tidak dapat membuka aplikasi telepon');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackbar('Error: ${e.toString()}');
    }
  }

  // Launch Email dengan template
  Future<void> _launchEmail() async {
    try {
      final subject = Uri.encodeComponent('Halo ${widget.contact.name}');
      final body = Uri.encodeComponent('Halo ${widget.contact.name},\n\n');
      final emailUrl =
          'mailto:${widget.contact.email}?subject=$subject&body=$body';

      if (await canLaunchUrl(Uri.parse(emailUrl))) {
        await launchUrl(Uri.parse(emailUrl));
      } else {
        if (!mounted) return;
        _showErrorSnackbar('Tidak dapat membuka aplikasi email');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackbar('Error: ${e.toString()}');
    }
  }

  // Copy to clipboard
  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('$label ${AppConstants.copySuccess}'),
          ],
        ),
        backgroundColor: AppConstants.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Delete contact
  Future<void> _deleteContact() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_rounded,
                color: AppConstants.dangerColor, size: 28),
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
                text: widget.contact.name,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: '?\n\nTindakan ini tidak dapat dibatalkan.'),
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

    if (confirm == true && widget.contact.id != null) {
      await _dbHelper.deleteContact(widget.contact.id!);
      if (!mounted) return;

      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                    '${widget.contact.name} ${AppConstants.contactDeleted.toLowerCase()}'),
              ),
            ],
          ),
          backgroundColor: AppConstants.dangerColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    final avatarColor = colors[widget.contact.name.hashCode % colors.length];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar dengan gradient
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            backgroundColor: avatarColor,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.contact.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      avatarColor,
                      avatarColor.withValues(alpha: 0.7),
                    ],
                  ),
                ),
                child: Center(
                  child: Hero(
                    tag: 'avatar_${widget.contact.id}',
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.white,
                        child: Text(
                          widget.contact.name[0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.bold,
                            color: avatarColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.edit_rounded),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ContactFormScreen(contact: widget.contact),
                    ),
                  );
                  if (result == true) {
                    Navigator.pop(context, true);
                  }
                },
                tooltip: 'Edit',
              ),
              IconButton(
                icon: Icon(Icons.delete_rounded),
                onPressed: _deleteContact,
                tooltip: 'Hapus',
              ),
            ],
          ),

          // Body content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action buttons
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aksi Cepat',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildActionButton(
                                icon: Icons.phone_rounded,
                                label: 'Telepon',
                                color: Colors.green,
                                onPressed: _launchPhone,
                              ),
                              _buildActionButton(
                                icon: Icons.chat_rounded,
                                label: 'WhatsApp',
                                color: Colors.green.shade700,
                                onPressed: _launchWhatsApp,
                              ),
                              _buildActionButton(
                                icon: Icons.email_rounded,
                                label: 'Email',
                                color: Colors.orange,
                                onPressed: _launchEmail,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Contact details section
                  Text(
                    'Informasi Kontak',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: 12),

                  // Contact details cards
                  _buildDetailCard(
                    icon: Icons.phone_rounded,
                    title: 'Nomor Telepon',
                    value: widget.contact.phone,
                    color: Colors.green,
                    onTap: () =>
                        _copyToClipboard(widget.contact.phone, 'Nomor telepon'),
                    showCopy: true,
                  ),
                  SizedBox(height: 12),

                  // WhatsApp card jika ada nomor WhatsApp khusus
                  if (widget.contact.whatsapp != null &&
                      widget.contact.whatsapp!.isNotEmpty &&
                      widget.contact.whatsapp != widget.contact.phone)
                    Column(
                      children: [
                        _buildDetailCard(
                          icon: Icons.chat_rounded,
                          title: 'Nomor WhatsApp',
                          value: widget.contact.whatsapp!,
                          color: Colors.green.shade700,
                          onTap: () => _copyToClipboard(
                              widget.contact.whatsapp!, 'Nomor WhatsApp'),
                          showCopy: true,
                        ),
                        SizedBox(height: 12),
                      ],
                    ),

                  _buildDetailCard(
                    icon: Icons.email_rounded,
                    title: 'Email',
                    value: widget.contact.email,
                    color: Colors.orange,
                    onTap: () =>
                        _copyToClipboard(widget.contact.email, 'Email'),
                    showCopy: true,
                  ),

                  if (widget.contact.address != null &&
                      widget.contact.address!.isNotEmpty) ...[
                    SizedBox(height: 12),
                    _buildDetailCard(
                      icon: Icons.location_on_rounded,
                      title: 'Alamat',
                      value: widget.contact.address!,
                      color: Colors.red,
                      onTap: () =>
                          _copyToClipboard(widget.contact.address!, 'Alamat'),
                      showCopy: true,
                    ),
                  ],

                  if (widget.contact.notes != null &&
                      widget.contact.notes!.isNotEmpty) ...[
                    SizedBox(height: 12),
                    _buildDetailCard(
                      icon: Icons.note_rounded,
                      title: 'Catatan',
                      value: widget.contact.notes!,
                      color: Colors.purple,
                      onTap: () =>
                          _copyToClipboard(widget.contact.notes!, 'Catatan'),
                      showCopy: true,
                    ),
                  ],

                  SizedBox(height: 24),

                  // Delete button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _deleteContact,
                      icon: Icon(Icons.delete_rounded),
                      label: Text(AppConstants.deleteContact),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppConstants.dangerColor,
                        side: BorderSide(color: AppConstants.dangerColor),
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Material(
          elevation: 4,
          shape: CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: CircleBorder(),
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
    bool showCopy = true,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              if (showCopy && onTap != null)
                Icon(
                  Icons.content_copy_rounded,
                  size: 18,
                  color: Colors.grey.shade400,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
