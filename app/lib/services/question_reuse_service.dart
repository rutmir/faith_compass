import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recent_question.dart';

class QuestionReuseService {
  static final QuestionReuseService _instance =
      QuestionReuseService._internal();
  factory QuestionReuseService() => _instance;
  QuestionReuseService._internal();

  // Keys for shared preferences
  static const String _recentQuestionsKey = 'recent_questions';
  static const int _questionReuseLimit = 2;
  static List<RecentQuestion> _recentQuestions = [];

  /// Clear the recent submitted question
  Future<void> clearRecentQuestion() async {
    _recentQuestions = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentQuestionsKey);
  }

  /// Save a recent question
  Future<void> saveRecentQuestion(String question) async {
    final prefs = await SharedPreferences.getInstance();
    const doubleLimit = _questionReuseLimit * 2;

    // Get existing recent questions
    final recentQuestions = await _getRecentQuestions(doubleLimit);

    // Create new recent question
    final newQuestion = RecentQuestion(
      id: 'rq_${DateTime.now().millisecondsSinceEpoch}',
      content: question,
      createdAt: DateTime.now(),
    );

    // Add new question to the beginning
    recentQuestions.insert(0, newQuestion);

    // Keep only the last 10 questions
    if (recentQuestions.length > doubleLimit) {
      recentQuestions.removeRange(doubleLimit, recentQuestions.length);
    }

    _recentQuestions = recentQuestions;

    // Save to shared preferences
    final jsonList = recentQuestions.map((q) => q.toMap()).toList();
    await prefs.setString(_recentQuestionsKey, json.encode(jsonList));
  }

  /// Get recent questions
  List<RecentQuestion> get recentQuestions => _recentQuestions;

  /// Check if question is duplicate
  Future<bool> isDuplicateQuestion(String question) async {
    final normalizedCurrent = question.trim().toLowerCase();
    final recentQuestions = await _getRecentQuestions(_questionReuseLimit);

    for (final recent in recentQuestions) {
      final normalizedRecent = recent.content.trim().toLowerCase();
      if (normalizedCurrent == normalizedRecent) {
        return true;
      }
    }

    return false;
  }

  Future<List<RecentQuestion>> _getRecentQuestions(int limit) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_recentQuestionsKey);

    if (jsonString == null) {
      return [];
    }

    try {
      final jsonList = json.decode(jsonString) as List;
      final questions =
          jsonList.map((json) => RecentQuestion.fromMap(json)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Return limited list
      return questions.take(limit).toList();
    } catch (e) {
      // Return empty list if parsing fails
      return [];
    }
  }
}
