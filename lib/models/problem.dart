class Problem {
  final String id;
  final String question;
  final dynamic answer; // ← IMPÉRATIF : dynamic ou num, pas double
  final int difficulty;
  final String hint;
  final String category;
  final int points;

  Problem({
    required this.id,
    required this.question,
    required this.answer,  // ← ICI, le type doit correspondre
    required this.difficulty,
    required this.hint,
    required this.category,
    required this.points, 
  });

  // Pour les problèmes personnalisés
  factory Problem.custom({
    required String question,
    required dynamic answer, // CHANGÉ
    int difficulty = 1,
    String hint = '',
    String category = 'Général',
    int points = 10,
  }) {
    return Problem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      question: question,
      answer: answer,
      difficulty: difficulty,
      hint: hint,
      category: category,
      points: points,
    );
  }

  // Pour la conversion en Map (si nécessaire pour la sauvegarde avec SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer, // Peut être int, double ou String
      'difficulty': difficulty,
      'hint': hint,
      'category': category,
      'points': points,
    };
  }

  // Pour la conversion depuis Map (si nécessaire pour le chargement)
  factory Problem.fromJson(Map<String, dynamic> json) {
    return Problem(
      id: json['id'],
      question: json['question'],
      answer: json['answer'], // Peut être int, double ou String
      difficulty: json['difficulty'],
      hint: json['hint'],
      category: json['category'],
      points: json['points'],
    );
  }

  // Méthode utilitaire pour vérifier si une réponse est correcte
  bool isCorrect(dynamic userAnswer) {
    // Si les deux sont des nombres
    if (answer is num && userAnswer is num) {
      if (answer is double || userAnswer is double) {
        // Comparaison avec une petite marge d'erreur pour les doubles
        return (answer.toDouble() - userAnswer.toDouble()).abs() < 0.001;
      } else {
        // Comparaison exacte pour les entiers
        return answer == userAnswer;
      }
    }
    
    // Si les deux sont des chaînes (pour les fractions par exemple)
    if (answer is String && userAnswer is String) {
      return answer.toString().trim() == userAnswer.toString().trim();
    }
    
    // Comparaison en dernier recours
    return answer.toString() == userAnswer.toString();
  }

  // Méthode pour obtenir l'affichage de la réponse
  String get displayAnswer {
    if (answer is double) {
      // Arrondir les doubles pour l'affichage
      return answer.toStringAsFixed(2);
    }
    return answer.toString();
  }

  @override
  String toString() {
    return 'Problem(id: $id, question: $question, answer: $answer, difficulty: $difficulty)';
  }
}