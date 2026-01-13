import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/contact_model.dart';
import '../services/auth_service.dart';
import '../services/localization_service.dart';
import 'package:provider/provider.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({Key? key}) : super(key: key);

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  late FirebaseFirestore _firestore;
  late String _userId;
  late AuthService _authService;

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;
    _authService = Provider.of<AuthService>(context, listen: false);
    _userId = _authService.currentUser?.uid ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizationService.translate('emergency_contacts')),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('users')
            .doc(_userId)
            .collection('contacts')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final contacts = snapshot.data?.docs ?? [];

          if (contacts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.contacts_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    LocalizationService.translate('no_contacts'),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = ContactModel.fromMap(
                contacts[index].data() as Map<String, dynamic>,
              );
              return _buildContactCard(contact);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddContactDialog(),
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Карточка контакта
  Widget _buildContactCard(ContactModel contact) {
    final typeIcon = _getContactTypeIcon(contact.type);
    final typeLabel = _getContactTypeLabel(contact.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(typeIcon, color: const Color(0xFF4CAF50)),
        title: Text(contact.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '$typeLabel: ${contact.value}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Text('Редактировать'),
              onTap: () => _showEditContactDialog(contact),
            ),
            PopupMenuItem(
              child: const Text('Удалить'),
              onTap: () => _deleteContact(contact.id),
            ),
          ],
        ),
      ),
    );
  }

  /// Получить иконку типа контакта
  IconData _getContactTypeIcon(ContactType type) {
    switch (type) {
      case ContactType.email:
        return Icons.email;
      case ContactType.phone:
        return Icons.phone;
      case ContactType.telegram:
        return Icons.send;
    }
  }

  /// Получить название типа контакта
  String _getContactTypeLabel(ContactType type) {
    switch (type) {
      case ContactType.email:
        return 'Email';
      case ContactType.phone:
        return 'Телефон';
      case ContactType.telegram:
        return 'Telegram';
    }
  }

  /// Показать диалог добавления контакта
  void _showAddContactDialog() {
    showDialog(
      context: context,
      builder: (context) => _ContactDialog(
        userId: _userId,
        onSave: (contact) {
          _addContact(contact);
          Navigator.pop(context);
        },
      ),
    );
  }

  /// Показать диалог редактирования контакта
  void _showEditContactDialog(ContactModel contact) {
    showDialog(
      context: context,
      builder: (context) => _ContactDialog(
        userId: _userId,
        initialContact: contact,
        onSave: (updatedContact) {
          _updateContact(updatedContact);
          Navigator.pop(context);
        },
      ),
    );
  }

  /// Добавить контакт
  Future<void> _addContact(ContactModel contact) async {
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('contacts')
          .doc(contact.id)
          .set(contact.toMap());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(LocalizationService.translate('contact_added')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  /// Обновить контакт
  Future<void> _updateContact(ContactModel contact) async {
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('contacts')
          .doc(contact.id)
          .update(contact.toMap());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(LocalizationService.translate('contact_updated')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  /// Удалить контакт
  Future<void> _deleteContact(String contactId) async {
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('contacts')
          .doc(contactId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(LocalizationService.translate('contact_deleted')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }
}

/// Диалог для добавления/редактирования контакта
class _ContactDialog extends StatefulWidget {
  final String userId;
  final ContactModel? initialContact;
  final Function(ContactModel) onSave;

  const _ContactDialog({
    required this.userId,
    this.initialContact,
    required this.onSave,
  });

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  late TextEditingController _nameController;
  late TextEditingController _valueController;
  late ContactType _selectedType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialContact?.name ?? '',
    );
    _valueController = TextEditingController(
      text: widget.initialContact?.value ?? '',
    );
    _selectedType = widget.initialContact?.type ?? ContactType.email;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initialContact == null
            ? LocalizationService.translate('add_contact')
            : LocalizationService.translate('edit_contact'),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: LocalizationService.translate('contact_name'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ContactType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: LocalizationService.translate('contact_type'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: ContactType.email,
                  child: Text('Email'),
                ),
                DropdownMenuItem(
                  value: ContactType.phone,
                  child: Text('Телефон'),
                ),
                DropdownMenuItem(
                  value: ContactType.telegram,
                  child: Text('Telegram'),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedType = value ?? ContactType.email);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _valueController,
              decoration: InputDecoration(
                labelText: _getValueLabel(_selectedType),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: _getKeyboardType(_selectedType),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(LocalizationService.translate('cancel')),
        ),
        ElevatedButton(
          onPressed: () {
            final contact = ContactModel(
              id: widget.initialContact?.id ?? const Uuid().v4(),
              userId: widget.userId,
              name: _nameController.text,
              value: _valueController.text,
              type: _selectedType,
              isActive: true,
              createdAt: widget.initialContact?.createdAt ?? DateTime.now(),
            );
            widget.onSave(contact);
          },
          child: Text(LocalizationService.translate('save')),
        ),
      ],
    );
  }

  String _getValueLabel(ContactType type) {
    switch (type) {
      case ContactType.email:
        return 'Email адрес';
      case ContactType.phone:
        return 'Номер телефона';
      case ContactType.telegram:
        return 'Telegram ID';
    }
  }

  TextInputType _getKeyboardType(ContactType type) {
    switch (type) {
      case ContactType.email:
        return TextInputType.emailAddress;
      case ContactType.phone:
        return TextInputType.phone;
      case ContactType.telegram:
        return TextInputType.text;
    }
  }
}
