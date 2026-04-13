import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/item_model.dart';
import 'medications.dart';
import '../utils/medication_parser.dart';

class ImageCaptureScreen extends StatefulWidget {
  const ImageCaptureScreen({super.key});

  @override
  State<ImageCaptureScreen> createState() => _ImageCaptureScreenState();
}

class _ImageCaptureScreenState extends State<ImageCaptureScreen> {
  File? _selectedImage;
  final _picker = ImagePicker();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController(text: '');
  final _styleController = TextEditingController(text: '');
  final _valuationController = TextEditingController(text: '');
  final _indicationController = TextEditingController(text: ''); // New controller for indication
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Show image source dialog immediately when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showImageSourceDialog();
    });
  }

  Future<void> _showImageSourceDialog() async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Choose Image Source',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, size: 32, color: Colors.blue),
              title: const Text(
                'Photo Gallery',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Select from existing photos',
                style: TextStyle(fontSize: 16),
              ),
              onTap: () {
                Navigator.of(ctx).pop(ImageSource.gallery);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.camera_alt, size: 32, color: Colors.green),
              title: const Text(
                'Camera',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Take a new photo',
                style: TextStyle(fontSize: 16),
              ),
              onTap: () {
                Navigator.of(ctx).pop(ImageSource.camera);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(null); // Return null to indicate cancellation
            },
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );

    if (source != null) {
      await _pickImage(source);
    } else {
      // User cancelled, close the ImageCaptureScreen
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        setState(() {
          _selectedImage = imageFile;
        });
        await _extractTextFromImage(imageFile);
      } else {
        // User cancelled image selection, close the screen
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      if (recognizedText.text.isNotEmpty) {
        if (mounted) {
          setState(() {
            _descriptionController.text = recognizedText.text;
          });

          // Auto-parse the text like in NewElementScreen
          _autoParse(recognizedText.text);
        }
      }
    } catch (e) {
      //print('Error extracting text: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error extracting text: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _autoParse(String description) {
    String style = _styleController.text;
    String category = _categoryController.text;
    String valuation = _valuationController.text;
    String indication = _indicationController.text;

    // Split description into lines and check each line
    List<String> lines = description.split('\n');

    // Use the shared frequency extraction logic
    style = MedicationParser.extractFrequency(description);

    // Extract dosage pattern
    final RegExp dosagePattern = RegExp(
        r'(\d+(?:\.\d+)?)\s*(mg|mcg|g|ml)',
        caseSensitive: false);

    for (String line in lines) {
      final match = dosagePattern.firstMatch(line);
      if (match != null) {
        String number = match.group(1)!;
        String unit = match.group(2)!.toLowerCase();

        // Standardize unit formatting
        if (unit == 'ml') unit = 'mL';

        valuation = '$number $unit';
        break;
      }
    }

    // Find medication name and indication from the medications list
    bool found = false;
    int maxLength = 0;
    String longestMed = "";
    String longestIndication = "";
    
    for (String line in lines) {
      String lowercaseLine = line.toLowerCase();

      for (List<String> med in meds) {
        if (lowercaseLine.contains(med[0])) {
          if (med[0].length > maxLength) {
            maxLength = med[0].length;
            longestMed = med[0];
            longestIndication = med.length > 1 ? med[1] : ''; // Extract indication from med[1]
            found = true;
          }
        }
      }
    }
    
    if (found) {
      category = "${longestMed[0].toUpperCase()}${longestMed.substring(1)}";
      indication = longestIndication;
    }

    if (mounted) {
      setState(() {
        _categoryController.text = category;
        _styleController.text = style;
        _valuationController.text = valuation;
        _indicationController.text = indication;
      });
    }
  }

  void _showValidationAlert() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Required Fields',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Please select an image and ensure text was extracted.',
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'OK',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onPopInvoked(bool didPop) async {
    if (didPop) {
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Cancel Medication Capture',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to cancel? Your progress will be lost.',
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'No, Continue',
              style: TextStyle(fontSize: 18),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _showSaveConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Save Medication',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Would you like to save this medication?',
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 18),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Confirm',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      _saveItem();
    }
  }

  void _saveItem() {
    if (_selectedImage == null || _descriptionController.text.trim().isEmpty) {
      _showValidationAlert();
      return;
    }

    //String description = _descriptionController.text.trim();
    String style = _styleController.text;
    String category = _categoryController.text;
    String valuation = _valuationController.text;
    String indication = _indicationController.text;

    final newItem = Item.fromFile(
      image: _selectedImage!,
      description: '$category\n$valuation\n$style${indication.isNotEmpty ? '\n$indication' : ''}',
      category: category,
      style: style,
      valuation: valuation,
      indication: indication,
    );
    Navigator.pop(context, newItem);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) => _onPopInvoked(didPop),
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              'Image',
              style: TextStyle(fontSize: 28),
            ),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            surfaceTintColor: Colors.white,
          ),
        body: _isProcessing
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Processing image...'),
                  ],
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Image preview
                            if (_selectedImage != null) ...[
                              Container(
                                height: 300,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    _selectedImage!,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _showImageSourceDialog,
                                icon: const Icon(Icons.refresh, size: 24),
                                label: const Text(
                                  'Choose Different Image',
                                  style: TextStyle(fontSize: 18),
                                ),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // Parsed fields
                            const Text(
                              'Medication Information:',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _categoryController,
                              decoration: const InputDecoration(
                                labelText: 'Medication Name',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.medication),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _valuationController,
                              decoration: const InputDecoration(
                                labelText: 'Dosage',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.local_pharmacy),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _styleController,
                              decoration: const InputDecoration(
                                labelText: 'Frequency',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.schedule),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _indicationController,
                              decoration: const InputDecoration(
                                labelText: 'Indication',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.info_outline),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Full-width Save Medication button at bottom
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton(
                      onPressed: _showSaveConfirmationDialog,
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
                          Text('Save Medication'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textRecognizer.close();
    _descriptionController.dispose();
    _categoryController.dispose();
    _styleController.dispose();
    _valuationController.dispose();
    _indicationController.dispose();
    super.dispose();
  }
}
