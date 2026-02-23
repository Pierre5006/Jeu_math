import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import '../models/player.dart';
import '../models/problem.dart';
import '../models/school_level.dart';
import '../services/ai_problem_generator.dart';
import '../widgets/problem_card.dart';
import '../widgets/reset_dialog.dart';
import 'reward_screen.dart';

class GameScreen extends StatefulWidget {
  final SchoolLevel schoolLevel;

  const GameScreen({Key? key, required this.schoolLevel}) : super(key: key);

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late ProblemGenerator _problemGenerator;
  Problem? _currentProblem;
  final TextEditingController _answerController = TextEditingController();
  String _feedback = '';
  bool _showHint = false;
  bool _isLoading = true;
  bool _showCelebration = false;
  
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnimation;

  // Progression de la classe actuelle
  ClassProgress? _classProgress;

  // Statistiques de session
  int _sessionCorrectAnswers = 0;
  int _sessionTotalQuestions = 0;
  Stopwatch _sessionTimer = Stopwatch();

  @override
  void initState() {
    super.initState();
    _problemGenerator = ProblemGenerator(widget.schoolLevel);
    _problemGenerator.preGenerateProblems(15);
    
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    
    _celebrationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    
    _celebrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
    
    _animationController.forward();
    _sessionTimer.start();
    
    // Attendre que le widget soit construit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }

  void _initializeGame() {
    final player = Provider.of<Player>(context, listen: false);
    _classProgress = player.getClassProgress(widget.schoolLevel);
    _problemGenerator.setPlayerForClass(player, widget.schoolLevel);
    _generateNewProblem();
  }

  @override
  void dispose() {
    _answerController.dispose();
    _animationController.dispose();
    _celebrationController.dispose();
    _sessionTimer.stop();
    
    // Sauvegarder en quittant
    
    //player.saveToPrefs();
    
    super.dispose();
  }

  void _generateNewProblem() {
    setState(() {
      _isLoading = true;
    });
    
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted && _classProgress != null) {
        setState(() {
          _currentProblem = _problemGenerator.generateProblem(_classProgress!.level);
          _answerController.clear();
          _feedback = '';
          _showHint = false;
          _isLoading = false;
        });
      }
    });
  }
void _checkAnswer(Player player) {
  // Vérifications de sécurité
  if (_currentProblem == null) {
    debugPrint('❌ Erreur: _currentProblem est null');
    _generateNewProblem();
    return;
  }
  
  if (_classProgress == null) {
    debugPrint('❌ Erreur: _classProgress est null');
    _classProgress = player.getClassProgress(widget.schoolLevel);
    _generateNewProblem();
    return;
  }
  
  if (_answerController.text.isEmpty) {
    setState(() {
      _feedback = 'Veuillez entrer une réponse';
    });
    HapticFeedback.lightImpact();
    return;
  }

  try {
    double userAnswer = double.tryParse(_answerController.text.replaceAll(',', '.')) ?? 0;
    var correctAnswer = _currentProblem!.answer;
    double tolerance = 0.1;

    _sessionTotalQuestions++;

    if ((userAnswer - correctAnswer).abs() <= tolerance) {
      // Bonne réponse
      _handleCorrectAnswer(player);
    } else {
      // Mauvaise réponse
      _handleWrongAnswer(player);
    }
  } catch (e) {
    debugPrint('❌ Erreur dans _checkAnswer: $e');
    setState(() {
      _feedback = '❌ Une erreur est survenue';
    });
  }
}

void _handleCorrectAnswer(Player player) {
  try {
    _classProgress!.addScore(_currentProblem!.points);
    _sessionCorrectAnswers++;
    
    setState(() {
      _feedback = '✅ Bravo ! +${_currentProblem!.points} points';
      _showCelebration = true;
    });

    _celebrationController.forward().then((_) {
      Future.delayed(Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _showCelebration = false;
          });
        }
      });
    });

    _animationController.reset();
    _animationController.forward();

    // Récompenses de streak
    _checkStreakRewards(player);
    
    // Vérifier les achievements de niveau
    _checkLevelAchievements(player);

    // Sauvegarder
    player.saveToPrefs();

    // Générer le nouveau problème après un délai
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        _safeGenerateNewProblem();
      }
    });
    
  } catch (e) {
    debugPrint('❌ Erreur dans _handleCorrectAnswer: $e');
    _safeGenerateNewProblem();
  }
}

void _handleWrongAnswer(Player player) {
  try {
    _classProgress!.wrongAnswer();
    
    setState(() {
      _feedback = '❌ Ce n\'est pas la bonne réponse. Essaie encore !';
    });

    _animationController.reset();
    HapticFeedback.heavyImpact();
    
    // Sauvegarder
    player.saveToPrefs();
    
  } catch (e) {
    debugPrint('❌ Erreur dans _handleWrongAnswer: $e');
    setState(() {
      _feedback = '❌ Une erreur est survenue';
    });
  }
}

void _safeGenerateNewProblem() {
  if (!mounted || _classProgress == null) return;
  
  setState(() {
    _isLoading = true;
    _currentProblem = null;
    _feedback = '';
    _showHint = false;
  });
  
  Future.delayed(Duration(milliseconds: 300), () {
    if (mounted && _classProgress != null) {
      try {
        setState(() {
          _currentProblem = _problemGenerator.generateProblem(_classProgress!.level);
          _answerController.clear();
          _isLoading = false;
        });
      } catch (e) {
        debugPrint('❌ Erreur génération problème: $e');
        setState(() {
          _isLoading = false;
          _feedback = '❌ Erreur de chargement';
        });
        
        // Réessayer après un délai
        Future.delayed(Duration(seconds: 1), () {
          if (mounted) {
            _safeGenerateNewProblem();
          }
        });
      }
    }
  });
}

void _checkStreakRewards(Player player) {
  if (_classProgress!.streak == 5) {
    _showRewardDialog(
      '🔥 Streak de 5 !', 
      'Tu as répondu correctement 5 fois de suite !\n+50 pièces', 
      player
    );
    player.addCoins(50);
  } else if (_classProgress!.streak == 10) {
    _showRewardDialog(
      '⭐ Streak de 10 !', 
      'Incroyable ! 10 réponses correctes consécutives !\n+100 pièces', 
      player
    );
    player.addCoins(100);
  } else if (_classProgress!.streak == 25) {
    _showRewardDialog(
      '🏆 Streak légendaire !', 
      '25 réponses correctes d\'affilée !\n+250 pièces', 
      player
    );
    player.addCoins(250);
  }
}

void _checkLevelAchievements(Player player) {
  if (_classProgress!.level == 5 && !_classProgress!.achievements.contains("Niveau 5")) {
    _classProgress!.addAchievement("Niveau 5");
    _showAchievementDialog("Niveau 5 atteint en ${widget.schoolLevel.displayName} !", player);
    player.addCoins(50);
  } else if (_classProgress!.level == 10 && !_classProgress!.achievements.contains("Niveau 10")) {
    _classProgress!.addAchievement("Niveau 10");
    _showAchievementDialog("Niveau 10 atteint en ${widget.schoolLevel.displayName} !", player);
    player.addCoins(100);
  } else if (_classProgress!.level == 25 && !_classProgress!.achievements.contains("Niveau 25")) {
    _classProgress!.addAchievement("Niveau 25");
    _showAchievementDialog("Niveau 25 atteint en ${widget.schoolLevel.displayName} !", player);
    player.addCoins(250);
  } else if (_classProgress!.level == 50 && !_classProgress!.achievements.contains("Niveau 50")) {
    _classProgress!.addAchievement("Niveau 50");
    _showAchievementDialog("Niveau 50 atteint en ${widget.schoolLevel.displayName} !", player);
    player.addCoins(500);
  }
}

  void _showRewardDialog(String title, String message, Player player) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.amber, width: 2),
        ),
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              HapticFeedback.heavyImpact();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Super !',
                style: GoogleFonts.poppins(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAchievementDialog(String achievement, Player player) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.amber,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.deepPurple, width: 2),
        ),
        title: Column(
          children: [
            Icon(Icons.military_tech, color: Colors.deepPurple, size: 50),
            SizedBox(height: 10),
            Text(
              '🏆 Achievement !',
              style: GoogleFonts.poppins(
                color: Colors.deepPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          achievement,
          style: GoogleFonts.poppins(
            color: Colors.deepPurple.shade900,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Génial !',
              style: GoogleFonts.poppins(
                color: Colors.deepPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleHint() {
    setState(() {
      _showHint = !_showHint;
    });
    
    if (_showHint) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.amber),
              SizedBox(width: 10),
              Expanded(child: Text('Indice affiché !')),
            ],
          ),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.orange.shade900,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      HapticFeedback.selectionClick();
    }
  }

  void _showResetConfirmation(Player player) {
    showDialog(
      context: context,
      builder: (context) => ResetDialog(
        schoolLevel: widget.schoolLevel,
        onConfirm: () {
          Navigator.pop(context);
          _resetClass(player);
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  void _resetClass(Player player) {
    setState(() {
      _isLoading = true;
    });
    
    player.resetClass(widget.schoolLevel);
    _classProgress = player.getClassProgress(widget.schoolLevel);
    _problemGenerator.setPlayerForClass(player, widget.schoolLevel);
    player.saveToPrefs();
    
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        _generateNewProblem();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Progression réinitialisée !'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _showSessionSummary(Player player) {
    Duration elapsed = _sessionTimer.elapsed;
    double accuracy = _sessionTotalQuestions > 0 
        ? (_sessionCorrectAnswers / _sessionTotalQuestions) * 100 
        : 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple.shade800,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.amber, width: 2),
        ),
        title: Text(
          'Résumé de la session',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSummaryRow(Icons.timer, 'Temps', '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}'),
            SizedBox(height: 10),
            _buildSummaryRow(Icons.quiz, 'Questions', '$_sessionTotalQuestions'),
            SizedBox(height: 10),
            _buildSummaryRow(Icons.check_circle, 'Réussites', '$_sessionCorrectAnswers'),
            SizedBox(height: 10),
            _buildSummaryRow(Icons.analytics, 'Précision', '${accuracy.toStringAsFixed(1)}%'),
            SizedBox(height: 10),
            _buildSummaryRow(Icons.stars, 'Points gagnés', '${_sessionCorrectAnswers * 20}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Continuer',
              style: GoogleFonts.poppins(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.amber, size: 20),
            SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  void _showPauseMenu(Player player) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade900,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: Colors.amber, width: 2),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: 10),
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Menu',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildMenuItem(
                      Icons.analytics,
                      'Résumé de session',
                      () {
                        Navigator.pop(context);
                        _showSessionSummary(player);
                      },
                    ),
                    _buildMenuItem(
                      Icons.emoji_events,
                      'Achievements',
                      () {
                        Navigator.pop(context);
                        _showAchievementsList(player);
                      },
                    ),
                    _buildMenuItem(
                      Icons.refresh,
                      'Recommencer la classe',
                      () {
                        Navigator.pop(context);
                        _showResetConfirmation(player);
                      },
                      color: Colors.orange,
                    ),
                    _buildMenuItem(
                      Icons.help,
                      'Aide',
                      () {
                        Navigator.pop(context);
                        _showHelpDialog();
                      },
                    ),
                    _buildMenuItem(
                      Icons.exit_to_app,
                      'Quitter',
                      () => Navigator.pop(context),
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {Color color = Colors.amber}) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: color,
            fontSize: 16,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  void _showAchievementsList(Player player) {
    if (_classProgress == null) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple.shade800,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.amber, width: 2),
        ),
        title: Text(
          '🏆 Achievements ${widget.schoolLevel.displayName}',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: _classProgress!.achievements.isEmpty
              ? Center(
                  child: Text(
                    'Aucun achievement pour cette classe',
                    style: GoogleFonts.poppins(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _classProgress!.achievements.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.military_tech, color: Colors.amber),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _classProgress!.achievements[index],
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Fermer',
              style: GoogleFonts.poppins(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.deepPurple.shade800,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.amber, width: 2),
        ),
        title: Text(
          '❓ Comment jouer ?',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelpPoint('1. Lis attentivement la question'),
              _buildHelpPoint('2. Tape ta réponse dans le champ'),
              _buildHelpPoint('3. Valide avec le bouton vert'),
              _buildHelpPoint('4. Gagne des points et des pièces'),
              _buildHelpPoint('5. Utilise les indices si besoin'),
              _buildHelpPoint('6. Monte en niveau pour débloquer des récompenses'),
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '💡 Astuce : Plus tu fais de réponses correctes à la suite, plus ton streak est élevé !',
                  style: GoogleFonts.poppins(
                    color: Colors.amber,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Compris !',
              style: GoogleFonts.poppins(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.fiber_manual_record, color: Colors.amber, size: 8),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Player>(
      builder: (context, player, child) {
        // Mettre à jour la référence si nécessaire
        if (_classProgress == null) {
          _classProgress = player.getClassProgress(widget.schoolLevel);
        }
        
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.deepPurple.shade900,
                  Colors.deepPurple.shade700,
                  Colors.purple.shade800,
                ],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      _buildHeader(player),
                      if (_classProgress != null) _buildProgressBar(_classProgress!),
                      if (_classProgress != null) _buildPlayerStats(player, _classProgress!),
                      
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              if (_isLoading)
                                _buildLoadingIndicator()
                              else if (_currentProblem != null)
                                ProblemCard(
                                  problem: _currentProblem!,
                                  animation: _scaleAnimation,
                                  onHintPressed: _toggleHint,
                                )
                              else
                                _buildErrorIndicator(),
                              
                              SizedBox(height: 30),
                              
                              _buildAnswerField(),
                              
                              SizedBox(height: 20),
                              
                              _buildActionButtons(player),
                              
                              SizedBox(height: 20),
                              
                              if (_feedback.isNotEmpty)
                                _buildFeedback(),
                              
                              if (_showHint && !_isLoading && _currentProblem != null)
                                _buildHint(),
                              
                              SizedBox(height: 20),
                              
                              if (_classProgress != null)
                                _buildQuickStats(_classProgress!),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  if (_showCelebration)
                    _buildCelebration(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(Player player) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              player.saveToPrefs();
              Navigator.pop(context);
            },
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
          SizedBox(width: 4),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.schoolLevel.displayName,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (_classProgress != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _classProgress!.rank,
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        color: Colors.amber,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.orange, size: 22),
            onPressed: () => _showResetConfirmation(player),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.emoji_events, color: Colors.amber, size: 22),
                onPressed: () {
                  player.saveToPrefs();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RewardScreen()),
                  );
                },
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
              if (player.globalAchievements.isNotEmpty)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.menu, color: Colors.white, size: 22),
            onPressed: () => _showPauseMenu(player),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(ClassProgress progress) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.stars, color: Colors.amber, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Niveau ${progress.level}/50',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Text(
                '${progress.nextLevelProgressPercentage}%',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.nextLevelProgressPercentage / 100,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerStats(Player player, ClassProgress progress) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.stars, 'Score', progress.score.toString(), Colors.amber),
          _buildStatItem(Icons.whatshot, 'Streak', '${progress.streak}', Colors.orange),
          GestureDetector(
            onTap: () {
              player.saveToPrefs();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RewardScreen()),
              );
            },
            child: _buildStatItem(Icons.monetization_on, 'Pièces', '${player.coins}', Colors.green),
          ),
          _buildStatItem(Icons.check_circle, 'Précision', '${progress.accuracy.toStringAsFixed(0)}%', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 16),
        SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 7,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      height: 180,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
            SizedBox(height: 16),
            Text(
              'Génération du problème...',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorIndicator() {
    return Container(
      height: 180,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 40),
            SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                _generateNewProblem();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.deepPurple,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                textStyle: GoogleFonts.poppins(fontSize: 12),
              ),
              child: Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _answerController,
        keyboardType: TextInputType.number,
        style: GoogleFonts.poppins(fontSize: 16, color: Colors.deepPurple),
        decoration: InputDecoration(
          hintText: 'Ta réponse...',
          hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400, fontSize: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          suffixIcon: IconButton(
            icon: Icon(Icons.clear, color: Colors.grey, size: 18),
            onPressed: () => _answerController.clear(),
            padding: EdgeInsets.zero,
          ),
          prefixIcon: Icon(Icons.edit, color: Colors.amber, size: 18),
        ),
      ),
    );
  }

  Widget _buildActionButtons(Player player) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: (_isLoading || _currentProblem == null || _classProgress == null) 
                ? null 
                : () => _checkAnswer(player),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: Colors.grey.shade400,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 16),
                SizedBox(width: 6),
                Text(
                  'Valider',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: (_isLoading || _currentProblem == null || _classProgress == null) 
                ? null 
                : _toggleHint,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: Colors.grey.shade400,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lightbulb, size: 16),
                SizedBox(width: 6),
                Text(
                  'Indice',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedback() {
    Color feedbackColor = _feedback.contains('✅') ? Colors.green : Colors.red;
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: feedbackColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: feedbackColor, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            _feedback.contains('✅') ? Icons.check_circle : Icons.error,
            color: feedbackColor,
            size: 18,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              _feedback,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildHint() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.amber, size: 18),
              SizedBox(width: 8),
              Text(
                'Indice',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(Icons.close, color: Colors.amber, size: 16),
                onPressed: () {
                  setState(() {
                    _showHint = false;
                  });
                },
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            _currentProblem!.hint,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildQuickStats(ClassProgress progress) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildQuickStat('Problèmes', '${progress.problemsSolved}', Icons.quiz),
          _buildQuickStat('Réussites', '${progress.correctAnswers}', Icons.check_circle),
          _buildQuickStat('Taux', '${progress.accuracy.toStringAsFixed(0)}%', Icons.analytics),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.amber, size: 14),
        SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 7,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  Widget _buildCelebration() {
    return Positioned.fill(
      child: AnimatedBuilder( 
        animation: _celebrationAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: _celebrationAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.amber.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Center(
                child: Transform.scale(
                  scale: 1 + _celebrationAnimation.value * 0.5,
                  child: Icon(
                    Icons.emoji_events,
                    color: Colors.amber,
                    size: 80,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}