import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'level_select_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late Animation<double> _floatAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat(reverse: true);
    
    _floatAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade900,
              Colors.purple.shade800,
              Colors.deepPurple.shade700,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Particules décoratives
              ..._buildParticles(),
              
              // Contenu principal
              Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Logo animé
                            _buildAnimatedLogo(),
                            
                            SizedBox(height: 30),
                            
                            // Titre avec effet de texte
                            _buildTitle(),
                            
                            SizedBox(height: 20),
                            
                            // Sous-titre
                            _buildSubtitle(),
                            
                            SizedBox(height: 50),
                            
                            // Statistiques
                            _buildStats(),
                            
                            SizedBox(height: 50),
                            
                            // Bouton principal
                            _buildStartButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  // Footer
                  _buildFooter(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
List<Widget> _buildParticles() {
  return List.generate(20, (index) {
    // Variation basée sur l'index pour créer des particules différentes
    final variation = index * 13.0;
    
    return Positioned(
      left: (index * 37 + (variation % 20).toInt()) % MediaQuery.of(context).size.width,
      top: (index * 23 + (variation % 15).toInt()) % MediaQuery.of(context).size.height,
      child: Container(
        width: 4 + (variation % 3),
        height: 4 + (variation % 3),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2 + (variation / 500)),
          shape: BoxShape.circle,
        ),
      ).animate(
        onPlay: (controller) => controller.repeat(),
      ).fadeIn(
        duration: Duration(milliseconds: 500 + (variation % 500).toInt()),
        delay: (index * 100).ms,
      ).then().shimmer(
        duration: Duration(milliseconds: 1500 + (variation % 500).toInt()),
        color: Colors.amber.withOpacity(0.3),
      ),
    );
  });
}

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Colors.amber.shade300,
                  Colors.amber.shade700,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 60,
                  color: Colors.white,
                ).animate().shimmer(duration: 2000.ms),
                
                // Anneau rotatif
                Container(
                  width: 140,
                  height: 140,
                  child: CircularProgressIndicator(
                    value: 0.75,
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.3)),
                    backgroundColor: Colors.transparent,
                  ),
                ).animate().rotate(duration: 8000.ms),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          'MATH',
          style: GoogleFonts.poppins(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.amber,
                blurRadius: 20,
              ),
            ],
          ),
        ).animate().fadeIn(duration: 1000.ms).slideY(begin: -0.5),
        
        Text(
          'ADVENTURE',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w300,
            color: Colors.amber.shade200,
            letterSpacing: 4,
          ),
        ).animate().fadeIn(delay: 300.ms, duration: 1000.ms).slideY(begin: -0.3),
      ],
    );
  }

  Widget _buildSubtitle() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: Text(
        'Apprends les mathématiques en t\'amusant !\nDe la 6ème à la Terminale',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 16,
          color: Colors.white70,
          height: 1.5,
        ),
      ),
    ).animate().fadeIn(delay: 600.ms, duration: 1000.ms);
  }

  Widget _buildStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatCard(
          icon: Icons.emoji_events,
          value: '7',
          label: 'Niveaux',
          color: Colors.amber,
          delay: 900.ms,
        ),
        _buildStatCard(
          icon: Icons.quiz,
          value: '300+',
          label: 'Problèmes',
          color: Colors.green,
          delay: 1100.ms,
        ),
        _buildStatCard(
          icon: Icons.school,
          value: '6→Tle',
          label: 'Classes',
          color: Colors.blue,
          delay: 1300.ms,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Duration delay,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 5),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay).scale();
  }

  Widget _buildStartButton() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 220,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.shade400, Colors.amber.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  _pulseController.stop();
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => 
                          LevelSelectScreen(),
                      transitionsBuilder: 
                          (context, animation, secondaryAnimation, child) {
                        var begin = Offset(1.0, 0.0);
                        var end = Offset.zero;
                        var curve = Curves.ease;
                        var tween = Tween(begin: begin, end: end)
                            .chain(CurveTween(curve: curve));
                        return SlideTransition(
                          position: animation.drive(tween),
                          child: child,
                        );
                      },
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(30),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'COMMENCER',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).animate().fadeIn(delay: 1500.ms);
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite, color: Colors.amber.shade200, size: 14),
          SizedBox(width: 5),
          Text(
            'Réalisé par Pierre',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.white54,
            ),
          ),
          SizedBox(width: 5),
          Icon(Icons.favorite, color: Colors.amber.shade200, size: 14),
        ],
      ),
    );
  }
}