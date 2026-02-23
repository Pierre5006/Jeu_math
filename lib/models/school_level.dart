enum SchoolLevel {
  sixieme("6ème", 1, "École"),
  cinquieme("5ème", 2, "Collège"),
  quatrieme("4ème", 3, "Collège"),
  troisieme("3ème", 4, "Collège"),
  seconde("2nde", 5, "Lycée"),
  premiere("1ère", 6, "Lycée"),
  terminale("Tle", 7, "Lycée");

  final String displayName;
  final int levelIndex;
  final String cycle;

  const SchoolLevel(this.displayName, this.levelIndex, this.cycle);

  static SchoolLevel fromIndex(int index) {
    return values.firstWhere(
      (level) => level.levelIndex == index,
      orElse: () => sixieme,
    );
  }

  static List<SchoolLevel> getByCycle(String cycle) {
    return values.where((level) => level.cycle == cycle).toList();
  }
}

class SchoolLevelManager {
  static String getCycleDescription(String cycle) {
    switch (cycle) {
      case "École":
        return "Apprentissages fondamentaux";
      case "Collège":
        return "Approfondissement des bases";
      case "Lycée":
        return "Préparation au baccalauréat";
      default:
        return "";
    }
  }

  static List<String> getTopicsForLevel(SchoolLevel level) {
    switch (level) {
      case SchoolLevel.sixieme:
        return [
          "Nombres entiers et décimaux",
          "Addition et soustraction",
          "Multiplication",
          "Division euclidienne",
          "Fractions simples",
          "Périmètres et aires",
          "Symétrie"
        ];
      case SchoolLevel.cinquieme:
        return [
          "Nombres relatifs",
          "Fractions et pourcentages",
          "Proportionnalité",
          "Angles et triangles",
          "Parallélogrammes",
          "Calcul littéral simple"
        ];
      case SchoolLevel.quatrieme:
        return [
          "Puissances",
          "Équations",
          "Théorème de Pythagore",
          "Calcul littéral",
          "Racines carrées",
          "Statistiques"
        ];
      case SchoolLevel.troisieme:
        return [
          "Fonctions",
          "Théorème de Thalès",
          "Trigonométrie",
          "Probabilités",
          "Identités remarquables",
          "Arithmétique"
        ];
      case SchoolLevel.seconde:
        return [
          "Fonctions de référence",
          "Vecteurs",
          "Équations et inéquations",
          "Statistiques descriptives",
          "Probabilités",
          "Algorithmique"
        ];
      case SchoolLevel.premiere:
        return [
          "Dérivation",
          "Suites numériques",
          "Trigonométrie",
          "Produit scalaire",
          "Fonctions exponentielles",
          "Variables aléatoires"
        ];
      case SchoolLevel.terminale:
        return [
          "Limites et continuité",
          "Fonctions logarithmes",
          "Intégration",
          "Géométrie dans l'espace",
          "Probabilités conditionnelles",
          "Loi normale"
        ];
    }
  }
}