import 'package:flutter/material.dart';
//import 'package:intl/intl.dart';
//import 'dart:io';
import 'screens/new_element_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/image_capture_screen.dart';
import 'models/item_model.dart';
import 'screens/element_details_screen.dart';
import 'services/isar_service.dart';
import 'services/preferences_service.dart';
import 'widgets/media_selection_dialog.dart';

void main() {
  runApp(const MedTrackerApp());
}

class MedTrackerApp extends StatelessWidget {
  const MedTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "MedTracker",
      home: const AppStartup(),
      routes:{
        '/home': (context) => const HomeScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}

class AppStartup extends StatefulWidget {
  const AppStartup({super.key});

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  @override
  void initState(){
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await PreferencesService.getInstance();
    final isFirstLaunch = prefs.isFirstLaunch();
    
    if (mounted) {
      if (isFirstLaunch) {
        Navigator.of(context).pushReplacementNamed('/welcome');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Item> items = [];
  //DateTime _lastModifiedDate = DateTime.now();
  final IsarService _isarService = IsarService();
  bool _isTileView = false;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final loadedItems = await _isarService.getAllItems();
      setState(() {
        items.clear();
        items.addAll(loadedItems);
        /*if (loadedItems.isNotEmpty) {
          _lastModifiedDate = loadedItems
              .map((e) => e.lastModified)
              .reduce((a, b) => a.isAfter(b) ? a : b);
        }*/
      });
    } catch (e) {
      //print('Error loading items: $e');
      setState(() {
        items.clear();
      });
    }
  }

  Future<void> _addItem(Item newItem) async {
    await _isarService.saveItem(newItem);
    await _loadItems();
  }

  Future<void> _updateItem(Item updatedItem) async {
    await _isarService.updateItem(updatedItem);
    await _loadItems();
  }

  Future<void> _deleteItem(Item item) async {
    await _isarService.deleteItem(item);
    await _loadItems();
  }

  /*void _updateLastModified() {
    setState(() {
      _lastModifiedDate = DateTime.now();
    });
  }*/

  Future<void> _handleAddNewItem() async {
    final prefs = await PreferencesService.getInstance();
    final doNotAsk = prefs.getDoNotAsk();
    final mediaType = prefs.getMediaType();

    if (!mounted) return;

    String? selectedMediaType;

    if (doNotAsk) {
      selectedMediaType = mediaType;
    } else {
      selectedMediaType = await showDialog<String>(
        context: context,
        builder: (context) => const MediaSelectionDialog(),
      );
    }

    if (selectedMediaType == null || !mounted) {
      return;
    }

    Item? newItem;

    if (selectedMediaType == PreferencesService.mediaTypeVideo) {
      newItem = await showModalBottomSheet<Item>(
        context: context,
        isScrollControlled: true,
        builder: (context) => NewElementScreen(),
      );
    } else {
      newItem = await showModalBottomSheet<Item>(
        context: context,
        isScrollControlled: true,
        builder: (context) => const ImageCaptureScreen(),
      );
    }

    if (newItem != null) {
      await _addItem(newItem);
    }
  }

  Widget _buildTileView() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: () async {
            final updatedItem = await Navigator.push<Item>(
              context,
              MaterialPageRoute(
                builder: (context) => ElementDetailsScreen(item: item),
              ),
            );
            if (updatedItem != null) {
              await _updateItem(updatedItem);
            }
          },
          onLongPress: () async {
            final shouldDelete = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text(
                  'Delete Item',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                content: const Text(
                  'Are you sure you want to delete this item?',
                  style: TextStyle(fontSize: 24),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.red, fontSize: 20),
                    ),
                  ),
                ],
              ),
            );
            if (shouldDelete == true) {
              await _deleteItem(item);
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.image.existsSync()
                    ? Image.file(
                        item.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                      ),
              ),
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "MedTracker",
          style: TextStyle(fontSize: 48),
        ),
        leading: IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            Navigator.pushNamed(context, '/settings');
          },
          tooltip: 'Settings',
        ),
        actions: [
          IconButton(
            icon: Icon(_isTileView ? Icons.view_list : Icons.view_module),
            onPressed: () {
              setState(() {
                _isTileView = !_isTileView;
              });
            },
            tooltip: _isTileView ? 'List View' : 'Tile View',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[200],
            child: Center(
              child: Text(
                'Total Medications: ${items.length}',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 64),
                      child: Text(
                        'Please click on "Add Medication" to log your first medication.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  )
                : _isTileView
                    ? _buildTileView()
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Dismissible(
                            key: Key(item.id.toString()),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (direction) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text(
                                    'Delete Item',
                                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                  ),
                                  content: const Text(
                                    'Are you sure you want to delete this item?',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text(
                                        'Cancel',
                                        style: TextStyle(fontSize: 18),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red, fontSize: 18),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) async {
                              final item = items[index];
                              await _deleteItem(item);
                            },
                            child: ListTile(
                              leading: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: item.image.existsSync()
                                        ? Image.file(
                                            item.image,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                width: 50,
                                                height: 50,
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.broken_image, color: Colors.grey),
                                              );
                                            },
                                          )
                                        : Container(
                                            width: 50,
                                            height: 50,
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                          ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(4),
                                        bottomRight: Radius.circular(4),
                                      ),
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              title: Text(
                                item.description,
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14),
                              ),
                              onTap: () async {
                                final updatedItem = await Navigator.push<Item>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ElementDetailsScreen(item: item),
                                  ),
                                );
                                if (updatedItem != null) {
                                  await _updateItem(updatedItem);
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () async {
                await _handleAddNewItem();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                textStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 42),
                  SizedBox(width: 8),
                  Text('Add Medication'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
