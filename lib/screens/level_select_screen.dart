import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/school_level.dart';
import '../models/player.dart';
import '../widgets/level_card.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  @override
  _LevelSelectScreenState createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    _glowController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Player>(
      builder: (context, player, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F0C2E),
                  Color(0xFF1A1747),
                  Color(0xFF2A2668),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildModernAppBar(),
                  _buildSubHeader(player),
                  
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: ListView(
                        children: [
                          _buildCycleHeader("École", Icons.eco, Colors.green),
                          ...SchoolLevel.getByCycle("École").map((level) => 
                            LevelCard(
                              level: level,
                              onTap: () => _navigateToGame(context, level, player),
                              hasProgress: player.getClassProgress(level).isStarted,
                              progressLevel: player.getClassProgress(level).isStarted 
                                  ? player.getClassProgress(level).level 
                                  : 0,
                            )
                          ),
                          
                          _buildCycleHeader("Collège", Icons.menu_book, Colors.orange),
                          ...SchoolLevel.getByCycle("Collège").map((level) => 
                            LevelCard(
                              level: level,
                              onTap: () => _navigateToGame(context, level, player),
                              hasProgress: player.getClassProgress(level).isStarted,
                              progressLevel: player.getClassProgress(level).isStarted 
                                  ? player.getClassProgress(level).level 
                                  : 0,
                            )
                          ),
                          
                          _buildCycleHeader("Lycée", Icons.school, Colors.red),
                          ...SchoolLevel.getByCycle("Lycée").map((level) => 
                            LevelCard(
                              level: level,
                              onTap: () => _navigateToGame(context, level, player),
                              hasProgress: player.getClassProgress(level).isStarted,
                              progressLevel: player.getClassProgress(level).isStarted 
                                  ? player.getClassProgress(level).level 
                                  : 0,
                            )
                          ),
                          
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernAppBar() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6366F1).withOpacity(0.9),
                Color(0xFF8B5CF6).withOpacity(0.9),
                Color(0xFFEC4899).withOpacity(0.9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF6366F1).withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 2,
                offset: Offset(0, 5),
              ),
              BoxShadow(
                color: Color(0xFFEC4899).withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(_glowAnimation.value * 0.5),
                      blurRadius: 15 * _glowAnimation.value,
                      spreadRadius: 2 * _glowAnimation.value,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.white.withOpacity(0.2),
                  shape: CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 45,
                      height: 45,
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              
              SizedBox(width: 15),
              
              Expanded(
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: [
                        Colors.white,
                        Colors.amber.shade200,
                        Colors.white,
                        Colors.amber.shade200,
                      ],
                      stops: [
                        0.0,
                        _glowAnimation.value * 0.5,
                        _glowAnimation.value,
                        _glowAnimation.value * 1.5,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ).createShader(bounds);
                  },
                  child: Text(
                    'Math Adventure',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.shade400,
                      Colors.orange.shade600,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.shade400.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.stars, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'v1.0',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ).animate().shimmer(duration: 2000.ms).then().scale(
                duration: 500.ms,
                curve: Curves.elasticOut,
              ),
            ],
          ),
        );
      },
    ).animate().slideY(begin: -1, duration: 500.ms, curve: Curves.elasticOut);
  }

  Widget _buildSubHeader(Player player) {
    // Calculer le nombre de classes commencées
    int startedClasses = 0;
    for (var level in SchoolLevel.values) {
      if (player.getClassProgress(level).isStarted) {
        startedClasses++;
      }
    }
    
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Choisis ta classe',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.amber.withOpacity(0.5),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
          SizedBox(height: 5),
          Text(
            '${player.coins} pièces disponibles',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          if (startedClasses > 0)
            Container(
              margin: EdgeInsets.only(top: 10),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: Text(
                '$startedClasses classe(s) en cours',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.green,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCycleHeader(String cycle, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(width: 10),
          Text(
            cycle,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Spacer(),
          Text(
            SchoolLevelManager.getCycleDescription(cycle),
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white60,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToGame(BuildContext context, SchoolLevel level, Player player) {
    // Sauvegarder avant de changer d'écran
    player.saveToPrefs();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(schoolLevel: level),
      ),
    );
  }
}