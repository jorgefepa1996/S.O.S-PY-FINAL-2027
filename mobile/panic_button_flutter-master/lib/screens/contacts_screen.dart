import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:convert';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../services/storage_service.dart';
import '../widgets/glass_toast.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _storage = StorageService();
  List<Map<String, dynamic>> _contacts = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  void _loadContacts() {
    final contactsJson = _storage.contacts;
    if (contactsJson != null) {
      try {
        setState(() {
          _contacts = List<Map<String, dynamic>>.from(jsonDecode(contactsJson));
        });
      } catch (e) {
        print('Error decoding contacts: $e');
      }
    }
  }

  Future<void> _saveContacts() async {
    final contactsStr = jsonEncode(_contacts);
    await _storage.saveContacts(contactsStr);

    // Sync to Firestore
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'contacts': _contacts});
      }
    } catch (e) {
      print("Error syncing contacts to Firestore: $e");
    }
  }

  Future<void> _importContact() async {
    if (await Permission.contacts.request().isGranted) {
      final contactId = await FlutterContacts.native.showPicker();
      if (contactId != null) {
        final contact = await FlutterContacts.get(
          contactId,
          properties: ContactProperties.allProperties,
        );
        if (contact != null) {
          setState(() {
            _contacts.add({
              'name': contact.displayName,
              'phone': contact.phones.isNotEmpty
                  ? contact.phones.first.number
                  : '',
              'role': 'Contacto Exterior',
            });
          });
          _saveContacts();
        }
      }
    } else {
      GlassToast.show(
        context,
        'Permiso de contactos denegado',
        color: AppTheme.red600,
        icon: Icons.contact_page_outlined,
      );
    }
  }

  void _addManualContact() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final roleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: AppTheme.slate900.withOpacity(0.8),
          title: const Text(
            'NUEVO CONTACTO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogInput('Nombre', nameController),
              _buildDialogInput('Teléfono', phoneController),
              _buildDialogInput('Relación (p. ej. Madre)', roleController),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _contacts.add({
                    'name': nameController.text,
                    'phone': phoneController.text,
                    'role': roleController.text,
                  });
                });
                _saveContacts();
                Navigator.pop(context);
              },
              child: const Text('GUARDAR'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testSms(Map<String, dynamic> contact) async {
    final String? phone = contact['phone']?.toString();
    if (phone == null || phone.trim().isEmpty) {
      GlassToast.show(context, 'Número no válido', color: AppTheme.red600);
      return;
    }

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phone.trim(),
      queryParameters: {'body': 'PRUEBA S.O.S.PY: este es un mensaje de prueba. No es una emergencia.'},
    );
    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
        if (mounted) {
          GlassToast.show(
            context,
            'Se abrió tu aplicación de mensajes. Revisa y confirma el envío manualmente.',
            color: AppTheme.cyan400,
            icon: Icons.sms_outlined,
          );
        }
      } else if (mounted) {
        GlassToast.show(context, 'No se pudo abrir la aplicación de mensajes.', color: AppTheme.red600);
      }
    } catch (e) {
      if (mounted) {
        GlassToast.show(context, 'No se pudo abrir mensajes: $e', color: AppTheme.red600);
      }
    }
  }

  Widget _buildDialogInput(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CONTACTOS DE EMERGENCIA'),
        centerTitle: true,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: CommandCenterBackground(
        child: SafeArea(
          child: Column(
            children: [
              GestureDetector(
                onTap: _importContact,
                child: _buildImportSection(),
              ),
              Expanded(
                child: _contacts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _contacts.length,
                        itemBuilder: (context, index) {
                          return _buildContactCard(_contacts[index], index);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.blue600,
        onPressed: _addManualContact,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            color: Colors.white.withOpacity(0.1),
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay contactos guardados',
            style: TextStyle(color: Colors.white.withOpacity(0.3)),
          ),
        ],
      ),
    );
  }

  Widget _buildImportSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.blue600.withOpacity(0.2),
            AppTheme.cyan400.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.blue400.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.download_rounded, color: AppTheme.cyan400, size: 30),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Importar Contactos',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Sincroniza desde tu agenda telefónica',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: Colors.white.withOpacity(0.3),
            size: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(Map<String, dynamic> contact, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.blue600.withOpacity(0.2),
          child: Text(
            contact['name']?.isNotEmpty == true ? contact['name'][0] : '?',
            style: const TextStyle(color: AppTheme.cyan400),
          ),
        ),
        title: Text(
          contact['name'] ?? 'Sin nombre',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${contact['role'] ?? 'Contacto'} • ${contact['phone'] ?? ''}',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.sms_outlined,
                color: AppTheme.blue400.withOpacity(0.7),
                size: 20,
              ),
              onPressed: () => _testSms(contact),
              tooltip: 'Abrir mensaje de prueba (envío manual)',
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: AppTheme.red600.withOpacity(0.5),
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _contacts.removeAt(index);
                });
                _saveContacts();
              },
            ),
          ],
        ),
      ),
    );
  }
}
