import 'dart:math';
import '../models/problem.dart';
import '../models/school_level.dart';
import '../models/player.dart';

class ProblemGenerator {
  final Random _random = Random();
  final SchoolLevel _schoolLevel;
  
  final Map<String, List<Problem>> _problemCache = {};
  final Set<String> _recentProblemIds = {};
  static const int _maxRecentIds = 50;
  
  Player? _player;
  SchoolLevel? _currentClass;

  ProblemGenerator(this._schoolLevel, {Player? player}) {
    _player = player;
  }

  void setPlayerForClass(Player player, SchoolLevel schoolLevel) {
    _player = player;
    _currentClass = schoolLevel;
  }

  bool _isProblemRepeated(Problem problem) {
    if (_player != null && _currentClass != null) {
      final Player player = _player!;
      final SchoolLevel currentClass = _currentClass!;
      ClassProgress progress = player.getClassProgress(currentClass);
      if (progress.hasSeenProblem(problem.id)) {
        return true;
      }
    }
    
    if (_recentProblemIds.contains(problem.id)) {
      return true;
    }
    
    return false;
  }

  void _addToRecentIds(String id) {
    _recentProblemIds.add(id);
    if (_recentProblemIds.length > _maxRecentIds) {
      final first = _recentProblemIds.first;
      _recentProblemIds.remove(first);
    }
  }

  int _calculateDifficulty(int playerLevel) {
    // Difficulté basée sur le niveau du joueur dans sa classe (1-50)
    if (playerLevel <= 10) return 1;
    if (playerLevel <= 20) return 2;
    if (playerLevel <= 30) return 3;
    if (playerLevel <= 40) return 4;
    return 5;
  }

  int _getMaxDifficultyForClass() {
    switch (_schoolLevel) {
      case SchoolLevel.sixieme:
      case SchoolLevel.cinquieme:
      case SchoolLevel.quatrieme:
      case SchoolLevel.troisieme:
      case SchoolLevel.seconde:
      case SchoolLevel.premiere:
      case SchoolLevel.terminale:
        return 5; // Toutes les classes ont 5 niveaux de difficulté
    }
  }

Problem generateProblem(int playerLevel) {
  int adjustedDifficulty = _calculateDifficulty(playerLevel);
  
  Problem? problem; // 'problem' est nullable avec le ?
  int attempts = 0;
  const maxAttempts = 30;
  
  do {
    problem = _generateProblemForCurrentLevel(adjustedDifficulty);
    attempts++;
    if (attempts >= maxAttempts) {
      break;
    }
  } while (problem != null && _isProblemRepeated(problem));
  
  // Sécurité : si problem est null, générer un problème de secours
  if (problem == null) {
    problem = _generateFallbackProblem();
  }
  
  // Maintenant problem n'est plus null grâce au if
  
  if (_player != null && _currentClass != null) {
    final Player player = _player!;
    final SchoolLevel currentClass = _currentClass!;
    ClassProgress progress = player.getClassProgress(currentClass);
    progress.addProblemToHistory(problem.id); // Plus d'erreur
  }
  
  _addToRecentIds(problem.id); // Plus d'erreur
  
  return problem; // Plus d'erreur
}

  Problem _generateFallbackProblem() {
    return Problem(
      id: 'fallback_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: "2 + 2 = ?",
      answer: 4, // CHANGÉ : 4.0 -> 4 (int)
      difficulty: 1,
      hint: "Addition simple",
      category: "Calcul",
      points: 5,
    );
  }

  // Méthode centrale qui dirige vers le bon générateur selon la CLASSE
// Méthode centrale qui dirige vers le bon générateur selon la CLASSE
Problem _generateProblemForCurrentLevel(int difficulty) {
  // Limiter la difficulté selon la classe
  int maxDifficulty = _getMaxDifficultyForClass();
  int adjustedDifficulty = difficulty > maxDifficulty ? maxDifficulty : difficulty;
  
  switch (_schoolLevel) {
    case SchoolLevel.sixieme:
      return _generateSixiemeProblem(adjustedDifficulty);
    case SchoolLevel.cinquieme:
      return _generateCinquiemeProblem(adjustedDifficulty);
    case SchoolLevel.quatrieme:
      return _generateQuatriemeProblem(adjustedDifficulty);
    case SchoolLevel.troisieme:
      return _generateTroisiemeProblem(adjustedDifficulty);
    case SchoolLevel.seconde:
      return _generateSecondeProblem(adjustedDifficulty);
    case SchoolLevel.premiere:
      return _generatePremiereProblem(adjustedDifficulty);
    case SchoolLevel.terminale:
      return _generateTerminaleProblem(adjustedDifficulty);
    default: // CORRIGÉ : default est maintenant accepté car tous les cas sont couverts
      return _generateSixiemeProblem(adjustedDifficulty);
  }
}

  // Méthode pour mettre en cache un problème
  void _cacheProblem(Problem problem) {
    String cacheKey = 'difficulty_${problem.difficulty}';
    if (!_problemCache.containsKey(cacheKey)) {
      _problemCache[cacheKey] = [];
    }
    if (_problemCache[cacheKey]!.length < 50) {
      _problemCache[cacheKey]!.add(problem);
    }
  }

  void preGenerateProblems(int count) {
    for (int i = 0; i < count; i++) {
      for (int diff = 1; diff <= 5; diff++) {
        var problem = _generateProblemForCurrentLevel(diff);
        _cacheProblem(problem);
      }
    }
  }

  // ==================== 🏫 CLASSE DE 6ÈME ====================
  // Programme : Nombres entiers, fractions simples, géométrie de base, symétrie, mesures, proportionnalité simple
  Problem _generateSixiemeProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. ADDITIONS (niveaux 1-3)
      () {
        int a = _random.nextInt(200) + 50;
        int b = _random.nextInt(200) + 50;
        return {
          'question': "Calcule : $a + $b",
          'answer': a + b, // CHANGÉ : toDouble() enlevé
          'hint': "Additionne $a et $b",
          'category': "Addition",
          'points': 10,
        };
      },
      
      // 2. SOUSTRACTIONS (niveaux 1-3)
      () {
        int a = _random.nextInt(300) + 100;
        int b = _random.nextInt(100) + 20;
        return {
          'question': "Calcule : $a - $b",
          'answer': a - b, // CHANGÉ : toDouble() enlevé
          'hint': "Enlève $b de $a",
          'category': "Soustraction",
          'points': 10,
        };
      },
      
      // 3. MULTIPLICATIONS (niveaux 2-4)
      () {
        int a = _random.nextInt(12) + 3;
        int b = _random.nextInt(10) + 2;
        return {
          'question': "Calcule : $a × $b",
          'answer': a * b, // CHANGÉ : toDouble() enlevé
          'hint': "$a fois $b",
          'category': "Multiplication",
          'points': 15,
        };
      },
      
      // 4. DIVISIONS SIMPLES (niveaux 3-5)
      () {
        int b = _random.nextInt(5) + 2;
        int a = b * (_random.nextInt(8) + 2);
        return {
          'question': "Calcule : $a ÷ $b",
          'answer': a ~/ b, // CHANGÉ : division entière
          'hint': "Combien de fois $b dans $a ?",
          'category': "Division",
          'points': 15,
        };
      },
      
      // 5. FRACTIONS SIMPLES (niveaux 3-5)
      () {
        int num = _random.nextInt(5) + 1;
        int den = _random.nextInt(5) + 2;
        // Pour les fractions, on garde la réponse sous forme de String
        return {
          'question': "Écris en fraction simplifiée : $num/$den",
          'answer': "$num/$den", // CHANGÉ : String au lieu de double
          'hint': "Garde la fraction telle quelle",
          'category': "Fractions",
          'points': 15,
        };
      },
      
      // 6. PÉRIMÈTRE CARRÉ (niveaux 2-4)
      () {
        int cote = _random.nextInt(6) + 3;
        return {
          'question': "Périmètre d'un carré de côté $cote cm ?",
          'answer': 4 * cote, // CHANGÉ : toDouble() enlevé
          'hint': "Périmètre = côté × 4",
          'category': "Géométrie",
          'points': 15,
        };
      },
      
      // 7. PÉRIMÈTRE RECTANGLE (niveaux 3-5)
      () {
        int L = _random.nextInt(6) + 4;
        int l = _random.nextInt(4) + 2;
        return {
          'question': "Périmètre d'un rectangle $L cm × $l cm ?",
          'answer': 2 * (L + l), // CHANGÉ : toDouble() enlevé
          'hint': "Périmètre = 2 × (L + l)",
          'category': "Géométrie",
          'points': 15,
        };
      },
      
      // 8. AIRE CARRÉ (niveaux 4-5)
      () {
        int cote = _random.nextInt(5) + 2;
        return {
          'question': "Aire d'un carré de côté $cote cm ?",
          'answer': cote * cote, // CHANGÉ : toDouble() enlevé
          'hint': "Aire = côté × côté",
          'category': "Géométrie",
          'points': 20,
        };
      },
      
      // 9. AIRE RECTANGLE (niveaux 4-5)
      () {
        int L = _random.nextInt(5) + 3;
        int l = _random.nextInt(4) + 2;
        return {
          'question': "Aire d'un rectangle $L cm × $l cm ?",
          'answer': L * l, // CHANGÉ : toDouble() enlevé
          'hint': "Aire = L × l",
          'category': "Géométrie",
          'points': 20,
        };
      },
      
      // 10. SYMÉTRIE AXIALE (niveaux 2-3)
      () {
        int dist = _random.nextInt(5) + 2;
        return {
          'question': "Un point est à $dist cm de l'axe. Distance de son symétrique ?",
          'answer': dist, // CHANGÉ : toDouble() enlevé
          'hint': "La symétrie conserve les distances",
          'category': "Symétrie",
          'points': 10,
        };
      },
      
      // 11. CONVERSIONS (niveaux 2-4)
      () {
        int m = _random.nextInt(3) + 1;
        return {
          'question': "$m m = ... cm ?",
          'answer': m * 100, // CHANGÉ : toDouble() enlevé
          'hint': "1 m = 100 cm",
          'category': "Mesures",
          'points': 10,
        };
      },
      
      // 12. PROPORTIONNALITÉ SIMPLE (niveaux 4-5)
      () {
        int prix = _random.nextInt(3) + 2;
        int kg = _random.nextInt(3) + 2;
        return {
          'question': "$kg kg coûtent ${prix * kg}€. Prix au kg ?",
          'answer': prix, // CHANGÉ : toDouble() enlevé
          'hint': "Divise le prix total par le poids",
          'category': "Proportionnalité",
          'points': 20,
        };
      },
      
      // 13. PROBLÈMES SIMPLES (niveaux 3-5)
      () {
        int a = _random.nextInt(15) + 5;
        int b = _random.nextInt(8) + 2;
        return {
          'question': "Luc a $a billes. Il en donne $b. Combien lui reste-t-il ?",
          'answer': a - b, // CHANGÉ : toDouble() enlevé
          'hint': "Soustraction",
          'category': "Problèmes",
          'points': 15,
        };
      },
      
      // 14. PRIX TOTAL (niveaux 3-5)
      () {
        int prix = _random.nextInt(3) + 2;
        int nb = _random.nextInt(3) + 2;
        return {
          'question': "$nb bonbons à $prix€ pièce. Prix total ?",
          'answer': prix * nb, // CHANGÉ : toDouble() enlevé
          'hint': "Multiplie le prix par le nombre",
          'category': "Problèmes",
          'points': 15,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    return Problem(
    id: '6e_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
    question: template['question'] as String,
    answer: template['answer'], // Cette ligne est correcte si Problem accepte dynamic
    difficulty: difficulty,
    hint: template['hint'] as String,
    category: template['category'] as String,
    points: (template['points'] as int) + (difficulty * 2),
  );
  }

  // ==================== 🏫 CLASSE DE 5ÈME ====================
  // Programme : Nombres relatifs, fractions, pourcentages, proportionnalité, angles
  Problem _generateCinquiemeProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. NOMBRES RELATIFS (niveaux 2-4)
      () {
        int a = _random.nextInt(5) + 1;
        int b = _random.nextInt(5) + 1;
        int c = _random.nextInt(5) + 1;
        return {
          'question': "Calcule : (-$a) + (-$b) + $c",
          'answer': -a - b + c, // CHANGÉ : toDouble() enlevé
          'hint': "Additionne d'abord les nombres négatifs",
          'category': "Nombres relatifs",
          'points': 15,
        };
      },
      
      // 2. FRACTIONS (niveaux 3-5)
      () {
        int num = _random.nextInt(6) + 2;
        int den = _random.nextInt(6) + 3;
        // Simplifier la fraction si possible
        int gcd = _gcd(num, den);
        if (gcd > 1) {
          num = num ~/ gcd;
          den = den ~/ gcd;
        }
        return {
          'question': "Écris la fraction simplifiée $num/$den",
          'answer': "$num/$den", // CHANGÉ : String au lieu de double
          'hint': "Fraction déjà simplifiée",
          'category': "Fractions",
          'points': 20,
        };
      },
      
      // 3. POURCENTAGES (niveaux 3-5)
      () {
        int p = (_random.nextInt(4) + 1) * 10;
        int n = (_random.nextInt(5) + 2) * 10;
        return {
          'question': "$p% de $n ?",
          'answer': (n * p ~/ 100), // CHANGÉ : division entière
          'hint': "Multiplie par $p/100",
          'category': "Pourcentages",
          'points': 20,
        };
      },
      
      // 4. PROPORTIONNALITÉ (niveaux 3-5)
      () {
        int a = _random.nextInt(3) + 2;
        int b = _random.nextInt(3) + 2;
        int c = _random.nextInt(2) + 1;
        return {
          'question': "$a kg coûtent ${a * b}€. $c kg coûtent ?",
          'answer': b * c, // CHANGÉ : toDouble() enlevé
          'hint': "Prix unitaire = $b €",
          'category': "Proportionnalité",
          'points': 20,
        };
      },
      
      // 5. ANGLES COMPLÉMENTAIRES (niveaux 3-4)
      () {
        int angle = _random.nextInt(40) + 20;
        return {
          'question': "Un angle mesure $angle°. Son complément ?",
          'answer': 90 - angle, // CHANGÉ : toDouble() enlevé
          'hint': "Angles complémentaires = 90°",
          'category': "Angles",
          'points': 15,
        };
      },
      
      // 6. ANGLES SUPPLÉMENTAIRES (niveaux 4-5)
      () {
        int angle = _random.nextInt(60) + 40;
        return {
          'question': "Un angle mesure $angle°. Son supplément ?",
          'answer': 180 - angle, // CHANGÉ : toDouble() enlevé
          'hint': "Angles supplémentaires = 180°",
          'category': "Angles",
          'points': 15,
        };
      },
      
      // 7. CALCUL LITTÉRAL SIMPLE (niveaux 4-5)
      () {
        int a = _random.nextInt(3) + 1;
        int x = _random.nextInt(4) + 2;
        return {
          'question': "Calcule ${a}x + 2 pour x = $x",
          'answer': a * x + 2, // CHANGÉ : toDouble() enlevé
          'hint': "Remplace x par $x",
          'category': "Calcul littéral",
          'points': 15,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    
    return Problem(
      id: '5e_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: template['question'] as String,
      answer: template['answer'], // CHANGÉ : plus de cast en double
      difficulty: difficulty,
      hint: template['hint'] as String,
      category: template['category'] as String,
      points: (template['points'] as int) + (difficulty * 2),
    );
  }

  // ==================== 🏫 CLASSE DE 4ÈME ====================
  // Programme : Puissances, équations 1er degré, Pythagore, calcul littéral, inéquations
  Problem _generateQuatriemeProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. PUISSANCES (niveaux 2-4)
      () {
        int b = _random.nextInt(5) + 2;
        int e = _random.nextInt(2) + 2;
        return {
          'question': "$b^$e = ?",
          'answer': pow(b, e).toInt(), // CHANGÉ : toInt() au lieu de toDouble()
          'hint': "$b × $b ${e > 2 ? '× $b' : ''}",
          'category': "Puissances",
          'points': 20,
        };
      },
      
      // 2. ÉQUATIONS SIMPLES (niveaux 3-5)
      () {
        int a = _random.nextInt(3) + 2;
        int b = _random.nextInt(4) + 1;
        int c = a * (_random.nextInt(4) + 2) + b;
        return {
          'question': "Résous : ${a}x + $b = $c",
          'answer': ((c - b) / a).toInt(), // CHANGÉ : toInt()
          'hint': "Isole x en enlevant $b puis en divisant par $a",
          'category': "Équations",
          'points': 25,
        };
      },
      
      // 3. THÉORÈME DE PYTHAGORE (niveaux 4-5)
      () {
        int a = _random.nextInt(4) + 3;
        int b = _random.nextInt(4) + 3;
        double c = sqrt(a*a + b*b);
        return {
          'question': "Triangle rectangle : côtés $a et $b. Hypoténuse ?",
          'answer': c, // On garde double car c'est une racine
          'hint': "$a² + $b² = c²",
          'category': "Pythagore",
          'points': 30,
        };
      },
      
      // 4. CALCUL LITTÉRAL (niveaux 4-5)
      () {
        int a = _random.nextInt(3) + 1;
        int b = _random.nextInt(3) + 1;
        int x = _random.nextInt(3) + 2;
        return {
          'question': "Calcule ${a}x(${b}x) pour x = $x",
          'answer': a * x * b * x, // CHANGÉ : toDouble() enlevé
          'hint': "Multiplie d'abord les coefficients",
          'category': "Calcul littéral",
          'points': 25,
        };
      },
      
      // 5. RACINES CARRÉES (niveaux 3-4)
      () {
        int carre = _random.nextInt(5) + 2;
        return {
          'question': "√${carre * carre} = ?",
          'answer': carre, // CHANGÉ : toDouble() enlevé
          'hint': "Quel nombre au carré donne ${carre * carre} ?",
          'category': "Racines",
          'points': 15,
        };
      },
      
      // 6. INÉQUATIONS SIMPLES (niveaux 5)
      () {
        int a = _random.nextInt(2) + 2;
        int b = _random.nextInt(3) + 2;
        int c = a * (_random.nextInt(3) + 3) + b;
        return {
          'question': "Résous : ${a}x - $b > $c",
          'answer': ((c + b) / a + 0.1).ceil(), // CHANGÉ : ceilToDouble() -> ceil()
          'hint': "Isole x (attention au sens)",
          'category': "Inéquations",
          'points': 25,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    
    return Problem(
      id: '4e_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: template['question'] as String,
      answer: template['answer'], // CHANGÉ : plus de cast en double
      difficulty: difficulty,
      hint: template['hint'] as String,
      category: template['category'] as String,
      points: (template['points'] as int) + (difficulty * 2),
    );
  }

  // ==================== 🏫 CLASSE DE 3ÈME ====================
  // Programme : Trigonométrie, Thalès, fonctions linéaires, identités remarquables, statistiques
  Problem _generateTroisiemeProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. TRIGONOMÉTRIE (niveaux 3-5)
      () {
        List<Map<String, dynamic>> vals = [
          {'angle': 30, 'sin': 0.5, 'cos': 0.866, 'tan': 0.577},
          {'angle': 45, 'sin': 0.707, 'cos': 0.707, 'tan': 1.0},
          {'angle': 60, 'sin': 0.866, 'cos': 0.5, 'tan': 1.732},
        ];
        var choix = vals[_random.nextInt(vals.length)];
        int type = _random.nextInt(3);
        if (type == 0) {
          return {
            'question': "sin(${choix['angle']}°) = ?",
            'answer': choix['sin'], // On garde double
            'hint': "Valeur remarquable",
            'category': "Trigonométrie",
            'points': 20,
          };
        } else if (type == 1) {
          return {
            'question': "cos(${choix['angle']}°) = ?",
            'answer': choix['cos'], // On garde double
            'hint': "Valeur remarquable",
            'category': "Trigonométrie",
            'points': 20,
          };
        } else {
          return {
            'question': "tan(${choix['angle']}°) = ?",
            'answer': choix['tan'], // On garde double
            'hint': "Valeur remarquable",
            'category': "Trigonométrie",
            'points': 20,
          };
        }
      },
      
      // 2. THÉORÈME DE THALÈS (niveaux 4-5)
      () {
        int a = _random.nextInt(3) + 2;
        int b = _random.nextInt(3) + 2;
        int c = _random.nextInt(3) + 3;
        return {
          'question': "AB/AC = $a/$b, AC = $c. Calcule AB",
          'answer': (a * c) / b, // On garde double
          'hint': "AB = (AB/AC) × AC",
          'category': "Thalès",
          'points': 30,
        };
      },
      
      // 3. FONCTIONS LINÉAIRES (niveaux 3-4)
      () {
        int a = _random.nextInt(3) + 1;
        int x = _random.nextInt(4) + 1;
        return {
          'question': "f(x) = ${a}x, calcule f($x)",
          'answer': a * x, // CHANGÉ : toDouble() enlevé
          'hint': "Remplace x par $x",
          'category': "Fonctions",
          'points': 15,
        };
      },
      
      // 4. FONCTIONS AFFINES (niveaux 4-5)
      () {
        int a = _random.nextInt(3) + 1;
        int b = _random.nextInt(3) + 1;
        int x = _random.nextInt(4) + 1;
        return {
          'question': "f(x) = ${a}x + $b, calcule f($x)",
          'answer': a * x + b, // CHANGÉ : toDouble() enlevé
          'hint': "Remplace x par $x",
          'category': "Fonctions",
          'points': 20,
        };
      },
      
      // 5. IDENTITÉS REMARQUABLES (niveaux 4-5)
      () {
        int a = _random.nextInt(3) + 1;
        int x = _random.nextInt(3) + 1;
        return {
          'question': "(x + $a)² pour x = $x",
          'answer': (x + a) * (x + a), // CHANGÉ : pow(x + a, 2).toDouble()
          'hint': "(a + b)² = a² + 2ab + b²",
          'category': "Identités",
          'points': 25,
        };
      },
      
      // 6. STATISTIQUES (MÉDIANE) (niveaux 4-5)
      () {
        List<int> vals = List.generate(5, (_) => _random.nextInt(8) + 2);
        vals.sort();
        return {
          'question': "Médiane de ${vals.join(', ')}",
          'answer': vals[2], // CHANGÉ : toDouble() enlevé
          'hint': "Valeur du milieu après tri",
          'category': "Statistiques",
          'points': 20,
        };
      },
      
      // 7. PROBABILITÉS (niveaux 4-5)
      () {
        int total = _random.nextInt(5) + 5;
        int fav = _random.nextInt(total - 1) + 1;
        return {
          'question': "Urne: $total boules, $fav rouges. Probabilité rouge ?",
          'answer': fav / total, // On garde double
          'hint': "favorables / total",
          'category': "Probabilités",
          'points': 20,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    
    return Problem(
      id: '3e_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: template['question'] as String,
      answer: template['answer'],
      difficulty: difficulty,
      hint: template['hint'] as String,
      category: template['category'] as String,
      points: (template['points'] as int) + (difficulty * 2),
    );
  }

  // ==================== 🏫 CLASSE DE SECONDE ====================
  // Programme : Vecteurs, fonctions carré, statistiques, géométrie analytique
  Problem _generateSecondeProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. VECTEURS (distance) (niveaux 3-5)
      () {
        int x1 = _random.nextInt(3) + 1;
        int y1 = _random.nextInt(3) + 1;
        int x2 = x1 + _random.nextInt(3) + 2;
        int y2 = y1 + _random.nextInt(3) + 2;
        return {
          'question': "Distance A($x1,$y1) B($x2,$y2)",
          'answer': sqrt(pow(x2 - x1, 2) + pow(y2 - y1, 2)), // On garde double
          'hint': "√((x2-x1)² + (y2-y1)²)",
          'category': "Vecteurs",
          'points': 25,
        };
      },
      
      // 2. FONCTIONS CARRÉ (niveaux 3-5)
      () {
        int a = _random.nextInt(2) + 1;
        int x = _random.nextInt(3) + 1;
        return {
          'question': "f(x) = ${a}x², calcule f($x)",
          'answer': a * x * x, // CHANGÉ : toDouble() enlevé
          'hint': "Remplace x par $x",
          'category': "Fonctions",
          'points': 20,
        };
      },
      
      // 3. STATISTIQUES (MOYENNE) (niveaux 2-4)
      () {
        int a = _random.nextInt(8) + 2;
        int b = _random.nextInt(8) + 2;
        int c = _random.nextInt(8) + 2;
        return {
          'question': "Moyenne de $a, $b, $c",
          'answer': (a + b + c) / 3, // On garde double
          'hint': "Additionne et divise par 3",
          'category': "Statistiques",
          'points': 15,
        };
      },
      
      // 4. ÉQUATIONS x² (niveaux 4-5)
      () {
        int a = _random.nextInt(2) + 1;
        int b = _random.nextInt(3) + 2;
        return {
          'question': "Résous ${a}x² = ${a * b * b}",
          'answer': b, // CHANGÉ : toDouble() enlevé
          'hint': "Isole x² puis prends la racine",
          'category': "Équations",
          'points': 25,
        };
      },
      
      // 5. GÉOMÉTRIE ANALYTIQUE (niveaux 4-5)
      () {
        int x = _random.nextInt(4) + 1;
        int y = _random.nextInt(4) + 1;
        return {
          'question': "Distance du milieu de (0,0) et ($x,$y) à l'origine",
          'answer': sqrt(pow(x/2, 2) + pow(y/2, 2)), // On garde double
          'hint': "Milieu = ((x1+x2)/2, (y1+y2)/2)",
          'category': "Géométrie",
          'points': 20,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    
    return Problem(
      id: '2nde_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: template['question'] as String,
      answer: template['answer'],
      difficulty: difficulty,
      hint: template['hint'] as String,
      category: template['category'] as String,
      points: (template['points'] as int) + (difficulty * 2),
    );
  }

  // ==================== 🏫 CLASSE DE PREMIÈRE ====================
  // Programme : Dérivation, suites arithmétiques, suites géométriques, exponentielles
  Problem _generatePremiereProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. DÉRIVATION (niveaux 4-5)
      () {
        int a = _random.nextInt(2) + 1;
        int b = _random.nextInt(2) + 1;
        int x = _random.nextInt(2) + 1;
        return {
          'question': "Dérivée de f(x)=${a}x³+${b}x en x=$x",
          'answer': 3 * a * x * x + b, // CHANGÉ : toDouble() enlevé
          'hint': "f'(x) = 3ax² + b",
          'category': "Dérivation",
          'points': 30,
        };
      },
      
      // 2. SUITES ARITHMÉTIQUES (niveaux 3-5)
      () {
        int r = _random.nextInt(3) + 1;
        int u1 = _random.nextInt(4) + 1;
        int n = _random.nextInt(3) + 4;
        return {
          'question': "Suite arith. r=$r, u1=$u1. u$n = ?",
          'answer': u1 + (n - 1) * r, // CHANGÉ : toDouble() enlevé
          'hint': "un = u1 + (n-1)r",
          'category': "Suites",
          'points': 25,
        };
      },
      
      // 3. SUITES GÉOMÉTRIQUES (niveaux 4-5)
      () {
        int q = _random.nextInt(2) + 2;
        int u1 = _random.nextInt(3) + 1;
        int n = _random.nextInt(2) + 3;
        return {
          'question': "Suite géom. q=$q, u1=$u1. u$n = ?",
          'answer': u1 * pow(q, n - 1).toInt(), // CHANGÉ : toInt()
          'hint': "un = u1 × q^(n-1)",
          'category': "Suites",
          'points': 30,
        };
      },
      
      // 4. FONCTIONS EXPONENTIELLES (niveaux 5)
      () {
        int a = _random.nextInt(2) + 1;
        int x = _random.nextInt(2) + 1;
        return {
          'question': "f(x) = ${a}e^x, f($x) ≈ ? (arrondi à 0.1)",
          'answer': double.parse((a * exp(x)).toStringAsFixed(1)), // On garde double
          'hint': "e^$x ≈ ${exp(x).toStringAsFixed(2)}",
          'category': "Exponentielles",
          'points': 25,
        };
      },
      
      // 5. PRODUIT SCALAIRE (niveaux 5)
      () {
        int x1 = _random.nextInt(2) + 1;
        int y1 = _random.nextInt(2) + 1;
        int x2 = _random.nextInt(2) + 3;
        int y2 = _random.nextInt(2) + 3;
        return {
          'question': "Produit scalaire u($x1,$y1) · v($x2,$y2)",
          'answer': x1 * x2 + y1 * y2, // CHANGÉ : toDouble() enlevé
          'hint': "u·v = xx' + yy'",
          'category': "Produit scalaire",
          'points': 25,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    
    return Problem(
      id: '1ere_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: template['question'] as String,
      answer: template['answer'],
      difficulty: difficulty,
      hint: template['hint'] as String,
      category: template['category'] as String,
      points: (template['points'] as int) + (difficulty * 2),
    );
  }

  // ==================== 🏫 CLASSE DE TERMINALE ====================
  // Programme : Limites, logarithmes, intégrales, nombres complexes
  Problem _generateTerminaleProblem(int difficulty) {
    List<Map<String, dynamic> Function()> templates = [
      
      // 1. LIMITES (niveaux 4-5)
      () {
        int a = _random.nextInt(2) + 1;
        return {
          'question': "lim (x² - ${a*a})/(x - $a) quand x → $a",
          'answer': 2 * a, // CHANGÉ : toDouble() enlevé
          'hint': "Factorise (x² - a²) = (x-a)(x+a)",
          'category': "Limites",
          'points': 30,
        };
      },
      
      // 2. LOGARITHMES (niveaux 4-5)
      () {
        int a = _random.nextInt(3) + 1;
        return {
          'question': "ln(e^$a) = ?",
          'answer': a, // CHANGÉ : toDouble() enlevé
          'hint': "ln(e^x) = x",
          'category': "Logarithmes",
          'points': 25,
        };
      },
      
      // 3. INTÉGRALES SIMPLES (niveaux 5)
      () {
        int a = _random.nextInt(2) + 1;
        return {
          'question': "∫(0 à 1) ${a}x dx",
          'answer': a / 2, // On garde double
          'hint': "Primitive de ${a}x est ${a}x²/2",
          'category': "Intégration",
          'points': 35,
        };
      },
      
      // 4. NOMBRES COMPLEXES (niveaux 4-5)
      () {
        return {
          'question': "i² = ?",
          'answer': -1, // CHANGÉ : int
          'hint': "i est le nombre imaginaire",
          'category': "Complexes",
          'points': 15,
        };
      },
      
      // 5. PROBABILITÉS CONDITIONNELLES (niveaux 5)
      () {
        return {
          'question': "P(A) = 0.3, P(B) = 0.4, P(A∩B) = 0.12. P(A|B) = ?",
          'answer': 0.3, // On garde double
          'hint': "P(A|B) = P(A∩B)/P(B)",
          'category': "Probabilités",
          'points': 30,
        };
      },
      
      // 6. LOI NORMALE (niveaux 5)
      () {
        return {
          'question': "Loi normale centrée réduite: P(Z < 0) = ?",
          'answer': 0.5, // On garde double
          'hint': "La courbe est symétrique",
          'category': "Loi normale",
          'points': 25,
        };
      },
    ];

    var templateFunction = templates[_random.nextInt(templates.length)];
    var template = templateFunction();
    
    return Problem(
      id: 'tle_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      question: template['question'] as String,
      answer: template['answer'],
      difficulty: difficulty,
      hint: template['hint'] as String,
      category: template['category'] as String,
      points: (template['points'] as int) + (difficulty * 2),
    );
  }

  SchoolLevel get currentSchoolLevel => _schoolLevel;
  
  // Ajouter cette méthode utilitaire à la fin du fichier
  int _gcd(int a, int b) {
    while (b != 0) {
      int temp = b;
      b = a % b;
      a = temp;
    }
    return a;
  }
}