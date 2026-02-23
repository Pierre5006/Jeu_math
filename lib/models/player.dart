import 'package:flutter/material.dart';
import 'school_level.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Player extends ChangeNotifier {
  // Progression globale (pièces, achievements généraux)
  int _coins;
  List<String> _globalAchievements;
  
  // Progression par classe (clé = nom de la classe)
  final Map<String, ClassProgress> _classProgress;

  // Getters
  int get coins => _coins;
  List<String> get globalAchievements => List.unmodifiable(_globalAchievements);
  Map<String, ClassProgress> get classProgress => _classProgress;

  Player({
    int coins = 0,
    List<String>? globalAchievements,
    Map<String, ClassProgress>? classProgress,
  })  : _coins = coins,
        _globalAchievements = globalAchievements ?? [],
        _classProgress = classProgress ?? {};

  // Obtenir la progression d'une classe spécifique
  ClassProgress getClassProgress(SchoolLevel schoolLevel) {
    String className = schoolLevel.displayName;
    if (!_classProgress.containsKey(className)) {
      _classProgress[className] = ClassProgress(schoolLevel: schoolLevel);
    }
    return _classProgress[className]!;
  }

  // Réinitialiser une classe spécifique
  void resetClass(SchoolLevel schoolLevel) {
    String className = schoolLevel.displayName;
    _classProgress[className] = ClassProgress(schoolLevel: schoolLevel);
    _coins = _coins >= 50 ? _coins - 50 : 0; // Pénalité de 50 pièces
    notifyListeners();
  }

  // Ajouter des pièces
  void addCoins(int amount) {
    _coins += amount;
    notifyListeners();
  }

  // Dépenser des pièces
  bool spendCoins(int amount) {
    if (_coins >= amount) {
      _coins -= amount;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Ajouter un achievement global
  void addGlobalAchievement(String achievement) {
    if (!_globalAchievements.contains(achievement)) {
      _globalAchievements.add(achievement);
      notifyListeners();
    }
  }

  // Sauvegarder dans SharedPreferences
  Future<void> saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> data = {
      'coins': _coins,
      'globalAchievements': _globalAchievements,
      'classProgress': _classProgress.map((key, value) => MapEntry(key, value.toJson())),
    };
    await prefs.setString('playerData', jsonEncode(data));
  }

  // Charger depuis SharedPreferences
  static Future<Player> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('playerData');
    if (data != null) {
      try {
        Map<String, dynamic> json = jsonDecode(data);
        Map<String, ClassProgress> classProgress = {};
        if (json['classProgress'] != null) {
          (json['classProgress'] as Map).forEach((key, value) {
            classProgress[key] = ClassProgress.fromJson(value);
          });
        }
        return Player(
          coins: json['coins'] ?? 0,
          globalAchievements: List<String>.from(json['globalAchievements'] ?? []),
          classProgress: classProgress,
        );
      } catch (e) {
        return Player();
      }
    }
    return Player();
  }
}

// Classe pour gérer la progression d'une classe spécifique
class ClassProgress {
  final SchoolLevel schoolLevel;
  int level;
  int score;
  int totalPoints;
  int correctAnswers;
  int problemsSolved;
  int streak;
  List<String> achievements;
  final List<String> _problemHistory;
  final Map<String, int> _problemAttempts;

  // Getters
  int get nextLevelProgressPercentage {
    int currentLevelScore = (level - 1) * 100;
    int nextLevelScore = level * 100;
    int progress = score - currentLevelScore;
    int totalNeeded = nextLevelScore - currentLevelScore;
    if (totalNeeded <= 0) return 100;
    double percentage = (progress / totalNeeded) * 100;
    return percentage.clamp(0, 100).toInt();
  }

  double get accuracy {
    if (problemsSolved == 0) return 0;
    return (correctAnswers / problemsSolved) * 100;
  }

  String get rank {
    if (level <= 3) return "Débutant";
    if (level <= 7) return "Apprenti";
    if (level <= 12) return "Confirmé";
    if (level <= 20) return "Expert";
    if (level <= 30) return "Maître";
    if (level <= 40) return "Champion";
    return "Légende";
  }

  List<String> get problemHistory => List.unmodifiable(_problemHistory);
  
  bool get isStarted => problemsSolved > 0;

  ClassProgress({
    required this.schoolLevel,
    this.level = 1,
    this.score = 0,
    this.totalPoints = 0,
    this.correctAnswers = 0,
    this.problemsSolved = 0,
    this.streak = 0,
    List<String>? achievements,
    List<String>? problemHistory,
    Map<String, int>? problemAttempts,
  })  : achievements = achievements ?? [],
        _problemHistory = problemHistory ?? [],
        _problemAttempts = problemAttempts ?? {};

  // Ajouter un problème à l'historique
  void addProblemToHistory(String problemId) {
    if (!_problemHistory.contains(problemId)) {
      _problemHistory.add(problemId);
      if (_problemHistory.length > 50) {
        _problemHistory.removeAt(0);
      }
    }
    _problemAttempts[problemId] = (_problemAttempts[problemId] ?? 0) + 1;
  }

  bool hasSeenProblem(String problemId) {
    return _problemHistory.contains(problemId);
  }

  int getAttemptsForProblem(String problemId) {
    return _problemAttempts[problemId] ?? 0;
  }

  // Ajouter des points (bonne réponse)
  void addScore(int points) {
    score += points;
    totalPoints += points;
    correctAnswers++;
    problemsSolved++;
    streak++;
    checkLevelUp();
  }

  // Mauvaise réponse
  void wrongAnswer() {
    streak = 0;
    problemsSolved++;
  }

  // Vérifier le passage de niveau
  void checkLevelUp() {
    int newLevel = (score / 100).floor() + 1;
    if (newLevel > level && level < 50) {
      level = newLevel.clamp(1, 50);
      achievements.add("Niveau $level atteint en ${schoolLevel.displayName} !");
    }
  }

  // Ajouter un achievement
  void addAchievement(String achievement) {
    if (!achievements.contains(achievement)) {
      achievements.add(achievement);
    }
  }

  // Convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'schoolLevel': schoolLevel.index,
      'level': level,
      'score': score,
      'totalPoints': totalPoints,
      'correctAnswers': correctAnswers,
      'problemsSolved': problemsSolved,
      'streak': streak,
      'achievements': achievements,
      'problemHistory': _problemHistory,
      'problemAttempts': _problemAttempts,
    };
  }

  // Créer depuis JSON
  factory ClassProgress.fromJson(Map<String, dynamic> json) {
    return ClassProgress(
      schoolLevel: SchoolLevel.values[json['schoolLevel']],
      level: json['level'] ?? 1,
      score: json['score'] ?? 0,
      totalPoints: json['totalPoints'] ?? 0,
      correctAnswers: json['correctAnswers'] ?? 0,
      problemsSolved: json['problemsSolved'] ?? 0,
      streak: json['streak'] ?? 0,
      achievements: List<String>.from(json['achievements'] ?? []),
      problemHistory: List<String>.from(json['problemHistory'] ?? []),
      problemAttempts: Map<String, int>.from(json['problemAttempts'] ?? {}),
    );
  }
}