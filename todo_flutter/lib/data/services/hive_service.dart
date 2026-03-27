import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/category.dart';

class HiveService {
  static const String taskBoxName = 'tasks';
  static const String categoryBoxName = 'categories';
  static const String settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(CategoryAdapter());

    // Open boxes
    await Hive.openBox<Task>(taskBoxName);
    await Hive.openBox<Category>(categoryBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box<Task> get taskBox => Hive.box<Task>(taskBoxName);
  static Box<Category> get categoryBox => Hive.box<Category>(categoryBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);

  static Future<void> close() async {
    await Hive.close();
  }
}
