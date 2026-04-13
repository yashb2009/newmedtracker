import 'package:flutter/material.dart';
import '../models/item_model.dart';

class ElementDetailsScreen extends StatefulWidget {
  final Item item;

  const ElementDetailsScreen({
    super.key,
    required this.item,
  });

  @override
  State<ElementDetailsScreen> createState() => _ElementDetailsScreenState();
}

class _ElementDetailsScreenState extends State<ElementDetailsScreen> {
  late TextEditingController descriptionController;
  late TextEditingController categoryController;
  late TextEditingController styleController;
  late TextEditingController valuationController;
  late TextEditingController indicationController;

  @override
  void initState() {
    super.initState();
    descriptionController =
        TextEditingController(text: widget.item.description);
    categoryController = TextEditingController(text: widget.item.category);
    styleController = TextEditingController(text: widget.item.style);
    valuationController = TextEditingController(text: widget.item.valuation);
    indicationController = TextEditingController(text: widget.item.indication);
    
    // Add listeners to rebuild when text changes
    categoryController.addListener(() => setState(() {}));
    styleController.addListener(() => setState(() {}));
    valuationController.addListener(() => setState(() {}));
    indicationController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    descriptionController.dispose();
    categoryController.dispose();
    styleController.dispose();
    valuationController.dispose();
    indicationController.dispose();
    super.dispose();
  }

  void _openFullScreenImage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.file(
                    widget.item.image,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 16,
                child: Material(
                  color: Colors.transparent,
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfirmChangesDialog() {
    // Check if any changes were made
    bool hasChanges = categoryController.text != widget.item.category ||
        valuationController.text != widget.item.valuation ||
        styleController.text != widget.item.style ||
        indicationController.text != widget.item.indication;

    if (!hasChanges) {
      // No changes, just go back
      Navigator.pop(context);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Confirm Changes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'You have made the following changes:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              if (categoryController.text != widget.item.category) ...[
                _buildChangeRow(
                  'Medication Name',
                  widget.item.category,
                  categoryController.text,
                ),
                const SizedBox(height: 12),
              ],
              if (valuationController.text != widget.item.valuation) ...[
                _buildChangeRow(
                  'Dosage',
                  widget.item.valuation,
                  valuationController.text,
                ),
                const SizedBox(height: 12),
              ],
              if (styleController.text != widget.item.style) ...[
                _buildChangeRow(
                  'Frequency',
                  widget.item.style,
                  styleController.text,
                ),
                const SizedBox(height: 12),
              ],
              if (indicationController.text != widget.item.indication) ...[
                _buildChangeRow(
                  'Indication',
                  widget.item.indication,
                  indicationController.text,
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 16),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _saveChanges();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Confirm',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChangeRow(String fieldName, String oldValue, String newValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          fieldName,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  oldValue.isEmpty ? '(empty)' : oldValue,
                  style: TextStyle(
                    fontSize: 13,
                    color: oldValue.isEmpty ? Colors.grey : Colors.black87,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Text(
                  newValue.isEmpty ? '(empty)' : newValue,
                  style: TextStyle(
                    fontSize: 13,
                    color: newValue.isEmpty ? Colors.grey : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _saveChanges() {
    // Update description to match the format: Name\nDosage\nFrequency\nIndication
    String updatedDescription = '${categoryController.text}\n${valuationController.text}\n${styleController.text}';
    if (indicationController.text.isNotEmpty) {
      updatedDescription += '\n${indicationController.text}';
    }
    
    final updatedItem = widget.item.copyWith(
      description: updatedDescription,
      category: categoryController.text,
      style: styleController.text,
      valuation: valuationController.text,
      indication: indicationController.text,
    );
    Navigator.pop(context, updatedItem);
  }

  @override
  Widget build(BuildContext context) {
    // Check if any changes were made
    bool hasChanges = categoryController.text != widget.item.category ||
        valuationController.text != widget.item.valuation ||
        styleController.text != widget.item.style ||
        indicationController.text != widget.item.indication;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication Information'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: () {
                if (widget.item.image.existsSync()) {
                  _openFullScreenImage(context);
                }
              },
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: widget.item.image.existsSync()
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: Image.file(
                              widget.item.image,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 200,
                                  color: Colors.grey[300],
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                      Text('Image not available', style: TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.fullscreen, color: Colors.white, size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tap to view full screen',
                                    style: TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                            Text('Image file not found', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Medication Information:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: categoryController,
                    decoration: InputDecoration(
                      labelText: categoryController.text.isEmpty ? null : 'Medication Name',
                      hintText: 'Enter the Name',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.medication),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: valuationController,
                    decoration: InputDecoration(
                      labelText: valuationController.text.isEmpty ? null : 'Dosage',
                      hintText: 'Enter the Dosage',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.local_pharmacy),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: styleController,
                    decoration: InputDecoration(
                      labelText: styleController.text.isEmpty ? null : 'Frequency',
                      hintText: 'Enter the Frequency',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.schedule),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: indicationController,
                    decoration: InputDecoration(
                      labelText: indicationController.text.isEmpty ? null : 'Indication',
                      hintText: 'Enter the Indication',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.info_outline),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: hasChanges
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _showConfirmChangesDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  textStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save, size: 42),
                    SizedBox(width: 8),
                    Text('Save Changes'),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
