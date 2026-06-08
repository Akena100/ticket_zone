import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ticket_zone/model/ticket_type.dart';

class TicketTypeDialog extends StatefulWidget {
  final TicketType? ticketType;
  final Function(TicketType) onSave;
  final String eventId; // Add eventId for Firestore path

  const TicketTypeDialog({
    super.key,
    this.ticketType,
    required this.onSave,
    required this.eventId,
  });

  @override
  State<TicketTypeDialog> createState() => _TicketTypeDialogState();
}

class _TicketTypeDialogState extends State<TicketTypeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _currencyController = TextEditingController(text: 'USD');
  DateTime _salesStartDate = DateTime.now();
  DateTime _salesEndDate = DateTime.now().add(const Duration(days: 30));
  bool _isRefundable = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.ticketType != null) {
      _nameController.text = widget.ticketType!.name;
      _descriptionController.text = widget.ticketType!.description;
      _priceController.text = widget.ticketType!.price.toString();
      _quantityController.text =
          widget.ticketType!.quantityAvailable.toString();
      _currencyController.text = widget.ticketType!.currency;
      _salesStartDate = widget.ticketType!.salesStartDate;
      _salesEndDate = widget.ticketType!.salesEndDate;
      _isRefundable = widget.ticketType!.isRefundable;
    }
  }

  Future<void> _saveTicketType() async {
    if (!_formKey.currentState!.validate()) {
      // Show a snackbar if validation fails
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields correctly'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      // Compose TicketType object
      TicketType ticketType = TicketType(
        id: widget.ticketType?.id ?? '',
        eventId: widget.eventId,
        name: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        currency: _currencyController.text,
        quantityAvailable: int.parse(_quantityController.text),
        quantitySold: widget.ticketType?.quantitySold ?? 0,
        salesStartDate: _salesStartDate,
        salesEndDate: _salesEndDate,
        isRefundable: _isRefundable,
      );
      // Firestore logic
      final eventId = ticketType.eventId;
      if (eventId.isEmpty) {
        throw Exception('Event ID missing.');
      }
      final ticketTypesRef = FirebaseFirestore.instance
          .collection('events')
          .doc(eventId)
          .collection(
            'ticketTypes',
          ); // <-- fix: use 'ticketTypes' not 'ticketTypes'
      if (ticketType.id.isEmpty) {
        // New ticket type
        final docRef = await ticketTypesRef.add(ticketType.toJson());
        ticketType = ticketType.copyWith(id: docRef.id);
        await docRef.update({'id': docRef.id});
      } else {
        // Update existing
        await ticketTypesRef.doc(ticketType.id).set(ticketType.toJson());
      }
      widget.onSave(ticketType);
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to save ticket type: \\n${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              minWidth: 400,
            ),
            child: Column(
              children: [
                AppBar(
                  title: Text(
                    widget.ticketType == null
                        ? 'Add Ticket Type'
                        : 'Edit Ticket Type',
                  ),
                  backgroundColor: Colors.deepPurple,
                  leading: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    TextButton(
                      onPressed: _saveTicketType,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('SAVE'),
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Basic Information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Ticket Type Name',
                              border: OutlineInputBorder(),
                              helperText:
                                  'e.g., VIP, General Admission, Early Bird',
                            ),
                            validator:
                                (value) =>
                                    value?.isEmpty ?? true
                                        ? 'Please enter name'
                                        : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descriptionController,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              border: OutlineInputBorder(),
                              helperText:
                                  'Describe what this ticket type includes',
                            ),
                            maxLines: 3,
                            validator:
                                (value) =>
                                    value?.isEmpty ?? true
                                        ? 'Please enter description'
                                        : null,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Pricing',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _priceController,
                                  decoration: const InputDecoration(
                                    labelText: 'Price',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.monetization_on),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please enter price';
                                    }
                                    final price = double.tryParse(value!);
                                    if (price == null || price < 0) {
                                      return 'Please enter a valid price';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _currencyController,
                                  decoration: const InputDecoration(
                                    labelText: 'Currency',
                                    border: OutlineInputBorder(),
                                    helperText: 'e.g., UGX',
                                  ),
                                  validator:
                                      (value) =>
                                          value?.isEmpty ?? true
                                              ? 'Enter currency'
                                              : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Quantity',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _quantityController,
                            decoration: const InputDecoration(
                              labelText: 'Quantity Available',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.confirmation_number),
                              helperText: 'Total number of tickets available',
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter quantity';
                              }
                              final quantity = int.tryParse(value!);
                              if (quantity == null || quantity < 1) {
                                return 'Please enter a valid quantity';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Sales Period',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  title: const Text('Sales Start Date'),
                                  subtitle: Text(
                                    _salesStartDate.toString().split(' ')[0],
                                  ),
                                  trailing: const Icon(Icons.calendar_today),
                                  onTap: () => _selectDate(true),
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  title: const Text('Sales End Date'),
                                  subtitle: Text(
                                    _salesEndDate.toString().split(' ')[0],
                                  ),
                                  trailing: const Icon(Icons.calendar_today),
                                  onTap: () => _selectDate(false),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Options',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            title: const Text('Refundable'),
                            subtitle: const Text(
                              'Allow ticket refunds before the event',
                            ),
                            value: _isRefundable,
                            onChanged:
                                (value) =>
                                    setState(() => _isRefundable = value),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.2),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          if (_errorMessage != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.red.shade100,
                padding: const EdgeInsets.all(8),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _salesStartDate : _salesEndDate,
      firstDate: isStartDate ? DateTime.now() : _salesStartDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _salesStartDate = picked;
          if (_salesEndDate.isBefore(_salesStartDate)) {
            _salesEndDate = _salesStartDate.add(const Duration(days: 1));
          }
        } else {
          _salesEndDate = picked;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _currencyController.dispose();
    super.dispose();
  }
}
