import 'package:faith_compass/models/response.dart';
import 'package:faith_compass/services/database_service.dart';

class AdviceHistoryService {
  // Singleton instance
  static final AdviceHistoryService _instance =
      AdviceHistoryService._internal();

  // Factory constructor to return the singleton instance
  factory AdviceHistoryService() => _instance;

  // Private constructor
  AdviceHistoryService._internal() : _databaseService = DatabaseService();

  // Constructor for testing with mock database service
  AdviceHistoryService.test(this._databaseService);

  // Database service dependency
  final DatabaseService _databaseService;

  /// Saves a new advice item
  Future<void> saveAdvice(Response item) async {
    await _databaseService.insertAdviceHistoryItem(item);
  }

  /// Retrieves all history items
  Future<List<Response>> getHistoryItems() async {
    return await _databaseService.getAdviceHistoryItems();
  }

  /// Retrieves a single item by ID
  Future<Response?> getItemById(String id) async {
    return await _databaseService.getAdviceHistoryItem(id);
  }

  /// Deletes a single item by ID
  Future<void> deleteItemById(String id) async {
    await _databaseService.deleteAdviceHistoryItem(id);
  }

  /// Deletes all items
  Future<void> deleteAllItems() async {
    await _databaseService.deleteAllAdviceHistoryItems();
  }
}
