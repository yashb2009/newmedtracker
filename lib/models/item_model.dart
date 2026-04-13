import 'dart:io';
import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';

part 'item_model.g.dart';

@collection
class Item {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  String uniqueId;

  @Index()
  late String imagePath;
  late String description;
  @Index()
  late DateTime dateCreated;
  @Index()
  late DateTime lastModified;
  late String category;
  late String style;
  late String valuation;
  late String indication; // New field for indication

  @ignore
  File get image => File(imagePath);

  Item({
    required this.imagePath,
    required this.description,
    required this.category,
    required this.style,
    required this.valuation,
    this.indication = '', // Default empty string
  }) : uniqueId = const Uuid().v4() {
    dateCreated = DateTime.now();
    lastModified = DateTime.now();
  }

  factory Item.fromFile({
    required File image,
    required String description,
    required String category,
    required String style,
    required String valuation,
    String indication = '', // Default empty string
  }) {
    return Item(
      imagePath: image.path,
      description: description,
      category: category,
      style: style,
      valuation: valuation,
      indication: indication,
    );
  }

  Item._fromDb({
    required this.uniqueId,
    required this.imagePath,
    required this.description,
    required this.dateCreated,
    required this.lastModified,
    required this.category,
    required this.style,
    required this.valuation,
    required this.indication,
  });

  Item copyWith({
    String? category,
    String? style,
    String? valuation,
    String? description,
    String? indication,
  }) {
    final item = Item._fromDb(
      uniqueId: uniqueId,
      imagePath: imagePath,
      description: description ?? this.description,
      dateCreated: dateCreated,
      lastModified: DateTime.now(),
      category: category ?? this.category,
      style: style ?? this.style,
      valuation: valuation ?? this.valuation,
      indication: indication ?? this.indication,
    );
    item.id = id;
    return item;
  }
}
