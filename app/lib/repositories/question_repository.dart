import '../models/question.dart';
import '../services/database_service.dart';

class QuestionRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Save a question to the database
  Future<void> saveQuestion(Question question) async {
    await _databaseService.insertQuestion(question);
  }

  /// Get all questions from the database
  Future<List<Question>> getAllQuestions() async {
    return await _databaseService.getQuestions();
  }

  // /// Update a question in the database
  // Future<void> updateQuestion(Question question) async {
  //   await _databaseService.updateQuestion(question);
  // }

  /// Delete a question from the database
  Future<void> deleteQuestion(String id) async {
    await _databaseService.deleteQuestion(id);
  }

  // /// Save a response to the database
  // Future<void> saveResponse(Response response) async {
  //   await _databaseService.insertResponse(response);
  // }

  // /// Get all responses from the database
  // Future<List<Response>> getAllResponses() async {
  //   return await _databaseService.getResponses();
  // }

  // /// Update a response in the database
  // Future<void> updateResponse(Response response) async {
  //   await _databaseService.updateResponse(response);
  // }

  // /// Delete a response from the database
  // Future<void> deleteResponse(String id) async {
  //   await _databaseService.deleteResponse(id);
  // }
}
