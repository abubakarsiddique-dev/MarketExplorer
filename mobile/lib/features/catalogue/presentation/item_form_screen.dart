import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/responsive/responsive_sizer.dart';
import '../domain/catalogue_item.dart';
import 'catalogue_controller.dart';

/// Shared form screen for adding a new [CatalogueItem] or editing an existing one.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.item});

  final CatalogueItem? item;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late ItemType _type;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageUrlController;

  bool _isSaving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _type = item?.type ?? ItemType.product;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item != null ? item.price.toStringAsFixed(0) : '',
    );
    _descriptionController =
        TextEditingController(text: item?.description ?? '');
    _imageUrlController = TextEditingController(text: item?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit item' : 'Add item'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          children: [
            SegmentedButton<ItemType>(
              segments: const [
                ButtonSegment(
                  value: ItemType.product,
                  label: Text('Product'),
                  icon: Icon(Icons.inventory_2_outlined),
                ),
                ButtonSegment(
                  value: ItemType.service,
                  label: Text('Service'),
                  icon: Icon(Icons.handyman_outlined),
                ),
              ],
              selected: {_type},
              onSelectionChanged: _isSaving
                  ? null
                  : (selection) => setState(() => _type = selection.first),
            ),
            SizedBox(height: 16.h),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            SizedBox(height: 16.h),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price (Rs) *',
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Price is required';
                }
                final parsed = double.tryParse(value.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a number greater than 0';
                }
                return null;
              },
            ),
            SizedBox(height: 16.h),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 16.h),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'Image URL',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: 24.h),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? SizedBox(
                      height: 20.adaptSize,
                      width: 20.adaptSize,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Save changes' : 'Add item'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final description = _descriptionController.text.trim();
    final imageUrlText = _imageUrlController.text.trim();
    final imageUrl = imageUrlText.isEmpty ? null : imageUrlText;

    final notifier = ref.read(catalogueControllerProvider.notifier);

    try {
      if (_isEditing) {
        final updated = widget.item!.copyWith(
          name: name,
          price: price,
          description: description,
          imageUrl: imageUrl,
          type: _type,
        );
        await notifier.edit(updated);
      } else {
        final businessId = ref.read(currentBusinessIdProvider);
        if (businessId == null) {
          throw Exception('This account is not linked to a business');
        }
        final created = CatalogueItem(
          businessId: businessId,
          name: name,
          price: price,
          description: description,
          imageUrl: imageUrl,
          type: _type,
        );
        await notifier.add(created);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Item updated' : 'Item added'),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save item: $error')),
      );
      setState(() => _isSaving = false);
    }
  }
}
