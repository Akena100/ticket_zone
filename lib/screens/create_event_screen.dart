import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/model/ticket_type.dart';
import 'package:ticket_zone/widgets/ticket_type_dialog.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:uuid/uuid.dart';

class CreateEventScreen extends StatefulWidget {
  final Event? event; // <-- Add this

  const CreateEventScreen({super.key, this.event});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _ticketTypes = <TicketType>[];
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _eventImageUrl;
  XFile? _pickedImage;
  String? _selectedCategory;
  final List<String> _categories = [
    'Music',
    'Sports',
    'Theatre',
    'Festival',
    'Conference',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      final event = widget.event!;
      _titleController.text = event.title;
      _descriptionController.text = event.description;
      _locationController.text = event.location;
      _eventImageUrl = event.posterImageUrl;
      _selectedDate = event.startDateTime;
      _selectedTime = TimeOfDay.fromDateTime(event.startDateTime);
      _selectedCategory = event.category.isNotEmpty ? event.category : null;
      // Load ticket types from Firestore for this event
      _loadTicketTypes(event.id);
    }
  }

  Future<void> _loadTicketTypes(String eventId) async {
    try {
      final snapshot =
          await FirebaseFirestore.instance
              .collection('events')
              .doc(eventId)
              .collection('ticketTypes')
              .get();
      final types =
          snapshot.docs.map((doc) {
            final data = doc.data();
            return TicketType(
              id: doc.id,
              eventId: eventId,
              name: data['name'] ?? '',
              description: data['description'] ?? '',
              price:
                  (data['price'] is int)
                      ? (data['price'] as int).toDouble()
                      : (data['price'] is double)
                      ? data['price']
                      : double.tryParse(data['price'].toString()) ?? 0.0,
              currency: data['currency'] ?? '',
              quantityAvailable: data['quantityAvailable'] ?? 0,
              quantitySold: data['quantitySold'] ?? 0,
              salesStartDate:
                  (data['salesStartDate'] is Timestamp)
                      ? (data['salesStartDate'] as Timestamp).toDate()
                      : DateTime.tryParse(data['salesStartDate'].toString()) ??
                          DateTime.now(),
              salesEndDate:
                  (data['salesEndDate'] is Timestamp)
                      ? (data['salesEndDate'] as Timestamp).toDate()
                      : DateTime.tryParse(data['salesEndDate'].toString()) ??
                          DateTime.now(),
              isRefundable: data['isRefundable'] ?? false,
            );
          }).toList();
      setState(() {
        _ticketTypes.clear();
        _ticketTypes.addAll(types);
      });
    } catch (e) {
      // Optionally show error
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.event != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'Create Event'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GestureDetector(
              onTap: _pickEventImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    _pickedImage != null
                        ? (kIsWeb
                            ? Image.network(
                              _pickedImage!.path,
                              fit: BoxFit.cover,
                            )
                            : Image.file(
                              File(_pickedImage!.path),
                              fit: BoxFit.cover,
                            ))
                        : (_eventImageUrl != null && _eventImageUrl!.isNotEmpty
                            ? Image.network(_eventImageUrl!, fit: BoxFit.cover)
                            : const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 50),
                                  Text('Add Event Image'),
                                ],
                              ),
                            )),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Event Title',
                border: OutlineInputBorder(),
              ),
              validator:
                  (value) =>
                      value?.isEmpty ?? true
                          ? 'Please enter event title'
                          : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Event Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator:
                  (value) =>
                      value?.isEmpty ?? true
                          ? 'Please enter event description'
                          : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                border: OutlineInputBorder(),
              ),
              validator:
                  (value) =>
                      value?.isEmpty ?? true
                          ? 'Please enter event location'
                          : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(
                _selectedDate == null
                    ? 'Select Date'
                    : 'Date: ${_selectedDate!.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context),
            ),
            ListTile(
              title: Text(
                _selectedTime == null
                    ? 'Select Time'
                    : 'Time: ${_selectedTime!.format(context)}',
              ),
              trailing: const Icon(Icons.access_time),
              onTap: () => _selectTime(context),
            ),
            const SizedBox(height: 16),
            const Text(
              'Category',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items:
                  _categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
              onChanged: (val) {
                setState(() {
                  _selectedCategory = val;
                });
              },
              validator:
                  (val) =>
                      val == null || val.isEmpty
                          ? 'Please select a category'
                          : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Ticket Types',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._buildTicketTypesList(),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _addTicketType,
              icon: const Icon(Icons.add),
              label: const Text('Add Ticket Type'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _createOrUpdateEvent,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(isEditing ? 'Save Changes' : 'Create Event'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTicketTypesList() {
    return _ticketTypes.map((type) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('\$${type.price.toStringAsFixed(2)}'),
                    Text('Quantity: ${type.quantityAvailable}'),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editTicketType(type),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _removeTicketType(type),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Future<void> _pickEventImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _pickedImage = image;
          // Don't set _eventImageUrl here; only after upload
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to pick image')));
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _addTicketType() {
    // For a new event, we'll store the ticket types in memory until the event is created
    final tempEventId = widget.event?.id ?? const Uuid().v4();
    showDialog(
      context: context,
      builder:
          (context) => TicketTypeDialog(
            eventId: tempEventId,
            onSave: (type) {
              setState(() {
                _ticketTypes.add(type);
              });
            },
          ),
    );
  }

  void _editTicketType(TicketType type) {
    showDialog(
      context: context,
      builder:
          (context) => TicketTypeDialog(
            eventId: widget.event?.id ?? '',
            ticketType: type,
            onSave: (newType) async {
              // Update Firestore
              if (widget.event != null && newType.id.isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection('events')
                    .doc(widget.event!.id)
                    .collection('ticketTypes')
                    .doc(newType.id)
                    .set(newType.toJson());
              }
              setState(() {
                final index = _ticketTypes.indexWhere(
                  (t) => t.id == newType.id,
                );
                if (index != -1) {
                  _ticketTypes[index] = newType;
                }
              });
            },
          ),
    );
  }

  void _removeTicketType(TicketType type) {
    setState(() {
      _ticketTypes.remove(type);
    });
  }

  Future<void> _createOrUpdateEvent() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time')),
      );
      return;
    }
    if (_ticketTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one ticket type')),
      );
      return;
    }

    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const CupertinoAlertDialog(
            title: Text('Saving Event...'),
            content: Padding(
              padding: EdgeInsets.only(top: 16.0),
              child: Center(child: CupertinoActivityIndicator()),
            ),
          ),
    );

    try {
      String? uploadedImageUrl = _eventImageUrl;
      if (_pickedImage != null) {
        final storageRef = firebase_storage.FirebaseStorage.instance
            .ref()
            .child('event_images')
            .child(
              '${DateTime.now().millisecondsSinceEpoch}_${_pickedImage!.name}',
            );
        final uploadTask = storageRef.putData(
          await _pickedImage!.readAsBytes(),
        );
        await uploadTask;
        uploadedImageUrl = await storageRef.getDownloadURL();
      }
      final user = Provider.of<AuthService>(context, listen: false).currentUser;
      final now = DateTime.now();

      final event = Event(
        id: widget.event?.id ?? '', // Use existing ID if editing
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory ?? '',
        organizerId: user?.uid ?? '',
        venue: '', // Set venue if you have it in your form
        location: _locationController.text.trim(),
        startDateTime: DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        ),
        endDateTime: DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        ),
        posterImageUrl: uploadedImageUrl ?? '',
        isPublished: true,
        createdAt: widget.event?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.event != null) {
        // Update existing event
        await FirebaseFirestore.instance
            .collection('events')
            .doc(widget.event!.id)
            .update(event.toJson());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event updated successfully')),
        );
      } else {
        // Create new event with a generated UUID
        final eventId = const Uuid().v4();
        final eventWithId = Event(
          id: eventId,
          title: event.title,
          description: event.description,
          category: event.category,
          organizerId: event.organizerId,
          venue: event.venue,
          location: event.location,
          startDateTime: event.startDateTime,
          endDateTime: event.endDateTime,
          posterImageUrl: uploadedImageUrl ?? '',
          isPublished: event.isPublished,
          createdAt: event.createdAt,
          updatedAt: event.updatedAt,
        );
        final docRef = FirebaseFirestore.instance
            .collection('events')
            .doc(eventId);
        await docRef.set(eventWithId.toJson());
        // Save ticket types as a subcollection under the event
        for (final ticket in _ticketTypes) {
          final ticketTypesRef = docRef.collection('ticketTypes');
          final ticketDoc = await ticketTypesRef.add(
            ticket.copyWith(eventId: eventId).toJson(),
          );
          await ticketDoc.update({'id': ticketDoc.id});
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event created successfully')),
        );
      }
      Navigator.pop(context); // Close the progress dialog
      Navigator.pop(context); // Go back
    } catch (e) {
      Navigator.pop(context); // Close the progress dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to ${widget.event != null ? 'update' : 'create'} event',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }
}
