import 'school_level.dart';

class ClassProgress {
  final SchoolLevel level;
  int _currentLevel = 1;
  int _xp = 0;
  final List<String> _solvedProblems = [];
  int _stars = 0;
  
  ClassProgress(this.level);

  // Getters
  int get currentLevel => _currentLevel;
  int get xp => _xp;
  List<String> get solvedProblems => List.unmodifiable(_solvedProblems);
  int get stars => _stars;

  int get xpForNextLevel => _currentLevel * 100;
  
  int get xpProgress {
    if (xpForNextLevel == 0) return 0;
    return ((_xp / xpForNextLevel) * 100).round();
  }

  // Méthodes
  void addXP(int amount) {
    _xp += amount;
    while (_xp >= xpForNextLevel) {
      levelUp();
    }
  }

  void levelUp() {
    _xp -= xpForNextLevel;
    _currentLevel++;
    _stars++;
  }

  void addProblemToHistory(String problemId) {
    if (!_solvedProblems.contains(problemId)) {
      _solvedProblems.add(problemId);
      // Garder seulement les 100 derniers problèmes
      if (_solvedProblems.length > 100) {
        _solvedProblems.removeAt(0);
      }
    }
  }

  bool hasSeenProblem(String problemId) {
    return _solvedProblems.contains(problemId);
  }

  // Pour la sérialisation
  Map<String, dynamic> toJson() {
    return {
      'currentLevel': _currentLevel,
      'xp': _xp,
      'solvedProblems': _solvedProblems,
      'stars': _stars,
    };
  }

  factory ClassProgress.fromJson(Map<String, dynamic> json, SchoolLevel level) {
    final progress = ClassProgress(level);
    progress._currentLevel = json['currentLevel'] ?? 1;
    progress._xp = json['xp'] ?? 0;
    progress._solvedProblems.addAll(List<String>.from(json['solvedProblems'] ?? []));
    progress._stars = json['stars'] ?? 0;
    return progress;
  }
}