import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling_app/models/request.dart';
import 'package:request_handling_app/providers/auth_provider.dart';
import 'package:request_handling_app/providers/request_provider.dart';
import 'package:request_handling_app/widgets/responsive_wrapper.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  ConsumerState<CreateRequestScreen> createState() =>
      _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<RequestItem> _items = [];
  final List<TextEditingController> _nameControllers = [];
  final List<TextEditingController> _descriptionControllers = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Add a default item
    _addItem();
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _nameControllers) {
      controller.dispose();
    }
    for (var controller in _descriptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add(RequestItem(
        name: '',
        description: '',
        quantity: 1,
      ));
      _nameControllers.add(TextEditingController());
      _descriptionControllers.add(TextEditingController());
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
        _nameControllers[index].dispose();
        _nameControllers.removeAt(index);
        _descriptionControllers[index].dispose();
        _descriptionControllers.removeAt(index);
      });
    }
  }

  void _updateItem(int index, String name, String description, int quantity) {
    setState(() {
      _items[index] = RequestItem(
        name: name,
        description: description,
        quantity: quantity,
      );
    });
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate that all items have names
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].name.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter a name for item ${i + 1}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final userAsync = ref.read(authProvider);
      final user = userAsync.when(
        data: (user) => user,
        loading: () => throw Exception('User not loaded'),
        error: (error, stack) => throw Exception('User error: $error'),
      );

      if (user == null) throw Exception('User not found');

      final createData = CreateRequestData(
        userId: user.id,
        userName: user.name,
        items: _items,
      );

      await ref.read(createRequestProvider(createData).future);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Request created successfully!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create request: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Request'),
        actions: [
          if (_isSubmitting)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: ResponsiveWrapper(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Add Items to Request',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add the items you need for your request',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    return _buildItemCard(index);
                  },
                ),
              ),

              // Action Buttons
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Item'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitRequest,
                      child: const Text('Submit Request'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(int index) {
    final item = _items[index];
    final nameController = _nameControllers[index];
    final descriptionController = _descriptionControllers[index];

    // Update controller text if it doesn't match the item (after build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (nameController.text != item.name) {
        nameController.text = item.name;
      }
      if (descriptionController.text != item.description) {
        descriptionController.text = item.description;
      }
    });

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item ${index + 1}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (_items.length > 1)
                  IconButton(
                    onPressed: () => _removeItem(index),
                    icon: const Icon(Icons.delete_outline),
                    color: Theme.of(context).colorScheme.error,
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Item Name
            TextFormField(
              controller: nameController,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.start,
              decoration: const InputDecoration(
                labelText: 'Item Name *',
                hintText: 'e.g., Laptop, Monitor, etc.',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  _updateItem(index, value, item.description, item.quantity),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Item Description
            TextFormField(
              controller: descriptionController,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.start,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'e.g., MacBook Pro 16-inch, 27-inch 4K Display',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              onChanged: (value) =>
                  _updateItem(index, item.name, value, item.quantity),
            ),
            const SizedBox(height: 16),

            // Quantity
            Row(
              children: [
                Text(
                  'Quantity: ',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    if (item.quantity > 1) {
                      _updateItem(index, item.name, item.description,
                          item.quantity - 1);
                    }
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${item.quantity}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    _updateItem(
                        index, item.name, item.description, item.quantity + 1);
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
