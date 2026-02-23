import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/school_level.dart';

class LevelCard extends StatelessWidget {
  final SchoolLevel level;
  final VoidCallback onTap;
  final bool hasProgress;
  final int? progressLevel;
  final bool isSelected;

  const LevelCard({
    Key? key,
    required this.level,
    required this.onTap,
    this.hasProgress = false,
    this.progressLevel,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color cardColor = _getCycleColor(level.cycle);
    
    Widget cardContent = Container(
      margin: EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: _buildCardDecoration(cardColor),
          child: Stack(
            children: [
              // Effet de brillance
              Positioned(
                top: -20,
                right: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        cardColor.withOpacity(0.2),
                        cardColor.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Contenu principal
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _buildLevelIcon(cardColor),
                    SizedBox(width: 16),
                    Expanded(child: _buildLevelInfo()),
                    _buildTrailingIcon(cardColor),
                  ],
                ),
              ),
              
              if (isSelected) _buildSelectedBadge(cardColor),
              
              // Badge de progression (NOUVEAU)
              if (hasProgress && progressLevel != null && progressLevel! > 0)
                _buildProgressBadge(),
            ],
          ),
        ),
      ),
    );

    // Si la classe a de la progression, on ajoute le badge
    if (hasProgress && progressLevel != null && progressLevel! > 0) {
      return Stack(
        children: [
          cardContent,
          Positioned(
            top: 10,
            right: 10,
            child: _buildProgressBadge(),
          ),
        ],
      );
    }

    return cardContent;
  }

  // Badge de progression
  Widget _buildProgressBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade400, Colors.green.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.5),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stars, color: Colors.white, size: 14),
          SizedBox(width: 4),
          Text(
            'Niv. $progressLevel',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _buildCardDecoration(Color cardColor) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          cardColor.withOpacity(isSelected ? 0.3 : 0.2),
          cardColor.withOpacity(isSelected ? 0.2 : 0.1),
        ],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isSelected ? cardColor : cardColor.withOpacity(0.3),
        width: isSelected ? 3 : 2,
      ),
      boxShadow: [
        if (isSelected)
          BoxShadow(
            color: cardColor.withOpacity(0.5),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 8,
          offset: Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildLevelIcon(Color cardColor) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cardColor, cardColor.withOpacity(0.7)],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        _getLevelIcon(level),
        color: Colors.white,
        size: 30,
      ),
    );
  }

  Widget _buildLevelInfo() {
    List<String> topics = SchoolLevelManager.getTopicsForLevel(level);
    String preview = topics.take(3).join(' • ');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          level.displayName,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            level.cycle,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.menu_book, size: 12, color: Colors.white70),
            SizedBox(width: 4),
            Expanded(
              child: Text(
                preview,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrailingIcon(Color cardColor) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isSelected ? cardColor : Colors.white.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        isSelected ? Icons.check : Icons.arrow_forward_ios,
        color: isSelected ? Colors.white : cardColor,
        size: isSelected ? 24 : 16,
      ),
    );
  }

  Widget _buildSelectedBadge(Color cardColor) {
    return Positioned(
      top: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(10),
          ),
        ),
        child: Text(
          'Sélectionné',
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  IconData _getLevelIcon(SchoolLevel level) {
    switch (level) {
      case SchoolLevel.sixieme:
        return Icons.looks_one;
      case SchoolLevel.cinquieme:
        return Icons.looks_two;
      case SchoolLevel.quatrieme:
        return Icons.looks_3;
      case SchoolLevel.troisieme:
        return Icons.looks_4;
      case SchoolLevel.seconde:
        return Icons.looks_5;
      case SchoolLevel.premiere:
        return Icons.looks_6;
      case SchoolLevel.terminale:
        return Icons.workspace_premium;
    }
  }

  Color _getCycleColor(String cycle) {
    switch (cycle) {
      case "École":
        return Colors.green;
      case "Collège":
        return Colors.orange;
      case "Lycée":
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}