import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/problem.dart';

class ProblemCard extends StatelessWidget {
  final Problem problem;
  final Animation<double> animation;
  final VoidCallback? onHintPressed;

  const ProblemCard({
    Key? key,
    required this.problem,
    required this.animation,
    this.onHintPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.scale(
          scale: animation.value,
          child: Container(
            width: double.infinity,
            decoration: _buildCardDecoration(),
            child: Stack(
              children: [
                // Gradient overlay pour effet de profondeur
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.2),
                          Colors.white.withOpacity(0.05),
                        ],
                      ),
                    ),
                  ),
                ),

                // Contenu principal
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      // Badge de catégorie avec animation
                      _buildCategoryBadge(),
                      
                      const SizedBox(height: 20),
                      
                      // Question principale
                      _buildQuestionText(),
                      
                      const SizedBox(height: 15),
                      
                      // Indicateur de difficulté
                      _buildDifficultyIndicator(),
                      
                      const SizedBox(height: 20),
                      
                      // Points et bouton d'indice
                      _buildPointsAndHintRow(),
                    ],
                  ),
                ),

                // Effet de brillance (optionnel)
                _buildShineEffect(),
              ],
            ),
          ),
        );
      },
    );
  }

  // Décoration de la carte
  BoxDecoration _buildCardDecoration() {
    // Couleur de fond basée sur la difficulté
    Color cardColor = _getDifficultyColor();
    
    return BoxDecoration(
      color: cardColor.withOpacity(0.15),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: Colors.white.withOpacity(0.3),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: cardColor.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 10),
          spreadRadius: 2,
        ),
        // Ombre intérieure pour effet de profondeur
        BoxShadow(
          color: Colors.white.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(-5, -5),
          spreadRadius: 1,
        ),
      ],
    );
  }

  // Badge de catégorie animé
  Widget _buildCategoryBadge() {
    // Icone selon la catégorie
    IconData categoryIcon = _getCategoryIcon();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.shade400,
            Colors.deepPurple.shade700,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            categoryIcon,
            color: Colors.amber,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            problem.category,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 600.ms)
      .slideY(begin: -0.5, end: 0, curve: Curves.elasticOut);
  }

  // Texte de la question avec effet de typage
  Widget _buildQuestionText() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        problem.question,
        style: GoogleFonts.poppins(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Indicateur de difficulté visuel
  Widget _buildDifficultyIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Barres de difficulté
        ...List.generate(5, (index) {
          return Container(
            width: 30,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              gradient: index < problem.difficulty 
                  ? LinearGradient(
                      colors: [
                        Colors.amber.shade300,
                        Colors.amber.shade600,
                      ],
                    )
                  : null,
              color: index < problem.difficulty 
                  ? null 
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: index < problem.difficulty 
                    ? Colors.amber.shade700 
                    : Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
          ).animate()
            .scale(delay: (index * 100).ms, duration: 300.ms);
        }),
        
        const SizedBox(width: 15),
        
        // Texte de difficulté
        Text(
          _getDifficultyText(),
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Ligne des points et bouton d'indice
  Widget _buildPointsAndHintRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Badge de points avec animation de pulsation
        _buildPointsBadge(),
        
        // Bouton d'indice (si fourni)
        if (onHintPressed != null) _buildHintButton(),
      ],
    );
  }

  // Badge de points animé - VERSION CORRIGÉE
  Widget _buildPointsBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.2),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.amber,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.stars,
            color: Colors.amber,
            size: 20,
          ),
          const SizedBox(width: 5),
          Text(
            '+${problem.points} points',
            style: GoogleFonts.poppins(
              color: Colors.amber,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ).animate()
      .shimmer(duration: 2000.ms, color: Colors.white.withOpacity(0.3))
      .then() // Délai entre les animations
      .scale( // Animation de pulsation - syntaxe corrigée
        duration: 1000.ms,
        curve: Curves.easeInOut,
        alignment: Alignment.center,
      )
      .then()
      .scale( // Retour à la taille normale
        duration: 1000.ms,
        curve: Curves.easeInOut,
        alignment: Alignment.center,
      );
  }

  // Bouton d'indice avec animation - VERSION CORRIGÉE
  Widget _buildHintButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onHintPressed,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.shade400,
                Colors.orange.shade600,
              ],
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 5),
              Text(
                'Indice',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate()
      .shake(duration: 500.ms, hz: 5.0) // Animation de secouement
      .then(delay: 3000.ms)
      .scale( // Animation de pulsation - syntaxe corrigée
        duration: 500.ms,
        curve: Curves.easeInOut,
        alignment: Alignment.center,
      )
      .then()
      .scale( // Retour à la taille normale
        duration: 500.ms,
        curve: Curves.easeInOut,
        alignment: Alignment.center,
      );
  }

  // Effet de brillance animé
  Widget _buildShineEffect() {
    return Positioned(
      top: -50,
      right: -50,
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white.withOpacity(0.3),
              Colors.white.withOpacity(0),
            ],
          ),
        ),
      ).animate()
        .rotate(duration: 8000.ms)
        .fadeIn(duration: 1000.ms),
    );
  }

  // Méthodes utilitaires privées
  Color _getDifficultyColor() {
    switch (problem.difficulty) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.blue;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.red;
      default:
        return Colors.purple;
    }
  }

  IconData _getCategoryIcon() {
    switch (problem.category.toLowerCase()) {
      case 'addition':
        return Icons.add_circle_outline;
      case 'soustraction':
        return Icons.remove_circle_outline;
      case 'multiplication':
        return Icons.close;
      case 'division':
        return Icons.call_split;
      case 'fractions':
        return Icons.pie_chart_outline;
      case 'pourcentages':
        return Icons.percent;
      case 'racines carrées':
        return Icons.square_foot;
      default:
        return Icons.calculate;
    }
  }

  String _getDifficultyText() {
    switch (problem.difficulty) {
      case 1:
        return 'Facile';
      case 2:
        return 'Moyen';
      case 3:
        return 'Difficile';
      case 4:
        return 'Expert';
      default:
        return 'Défi';
    }
  }
}

// Extension pour ajouter des fonctionnalités supplémentaires
extension ProblemCardExtension on ProblemCard {
  // Widget pour afficher un aperçu rapide
  Widget buildQuickPreview() {
    return Container(
      height: 100,
      decoration: _buildCardDecoration().copyWith(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          // Icône de catégorie
          Container(
            width: 80,
            decoration: BoxDecoration(
              color: _getDifficultyColor().withOpacity(0.3),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(15),
              ),
            ),
            child: Icon(
              _getCategoryIcon(),
              color: Colors.white,
              size: 40,
            ),
          ),
          
          // Informations condensées
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    problem.category,
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    problem.question,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.stars, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '+${problem.points}',
                        style: GoogleFonts.poppins(
                          color: Colors.amber,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour afficher une carte de chargement (skeleton)
  static Widget buildLoadingCard() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 200,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) => Container(
              width: 30,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
            )),
          ),
        ],
      ),
    ).animate()
      .shimmer(duration: 1500.ms, color: Colors.white.withOpacity(0.3));
  }
  
  // Méthodes privées pour l'extension
  BoxDecoration _buildCardDecoration() {
    Color cardColor = _getDifficultyColor();
    return BoxDecoration(
      color: cardColor.withOpacity(0.15),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: Colors.white.withOpacity(0.3),
        width: 1.5,
      ),
    );
  }
  
  Color _getDifficultyColor() {
    switch (problem.difficulty) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.blue;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.red;
      default:
        return Colors.purple;
    }
  }
  
  IconData _getCategoryIcon() {
    switch (problem.category.toLowerCase()) {
      case 'addition':
        return Icons.add_circle_outline;
      case 'soustraction':
        return Icons.remove_circle_outline;
      case 'multiplication':
        return Icons.close;
      case 'division':
        return Icons.call_split;
      case 'fractions':
        return Icons.pie_chart_outline;
      case 'pourcentages':
        return Icons.percent;
      case 'racines carrées':
        return Icons.square_foot;
      default:
        return Icons.calculate;
    }
  }
}