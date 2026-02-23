import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/player.dart';
import '../models/school_level.dart';

class RewardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<Player>(
      builder: (context, player, child) {
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: Colors.deepPurple.shade900,
            body: SafeArea(
              child: Column(
                children: [
                  // En-tête
                  _buildHeader(context, player),
                  
                  // Solde de pièces
                  _buildCoinBalance(player),
                  
                  // Barre d'onglets
                  _buildTabBar(),
                  
                  // Contenu des onglets
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildAchievementsTab(player),
                        _buildShopTab(player, context),
                        _buildClassesTab(player),
                      ],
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

  // En-tête avec bouton retour
  Widget _buildHeader(BuildContext context, Player player) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Récompenses',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '${player.coins} pièces',
              style: GoogleFonts.poppins(
                color: Colors.deepPurple.shade900,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Solde de pièces
  Widget _buildCoinBalance(Player player) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade600, Colors.amber.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ton solde',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 4),
              Text(
                '${player.coins} pièces',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Icon(
            Icons.monetization_on,
            color: Colors.white,
            size: 40,
          ),
        ],
      ),
    );
  }

  // Barre d'onglets
  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
      ),
      child: TabBar(
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events, size: 18),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Succès',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag, size: 18),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Boutique',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.class_, size: 18),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Classes',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
        labelColor: Colors.amber,
        unselectedLabelColor: Colors.white54,
        indicatorColor: Colors.amber,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }

  // Onglet Achievements
  Widget _buildAchievementsTab(Player player) {
    // Récupérer tous les achievements de toutes les classes
    List<Map<String, dynamic>> allAchievements = [];
    
    // Achievements globaux
    for (var achievement in player.globalAchievements) {
      allAchievements.add({
        'name': achievement,
        'class': 'Global',
        'icon': Icons.public,
        'obtained': true,
      });
    }
    
    // Achievements par classe
    for (var entry in player.classProgress.entries) {
      String className = entry.key;
      ClassProgress progress = entry.value;
      
      for (var achievement in progress.achievements) {
        allAchievements.add({
          'name': achievement,
          'class': className,
          'icon': Icons.military_tech,
          'obtained': true,
        });
      }
    }

    if (allAchievements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events, color: Colors.amber.withOpacity(0.3), size: 60),
            SizedBox(height: 16),
            Text(
              'Aucun achievement pour le moment',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Continue à jouer pour en débloquer !',
              style: GoogleFonts.poppins(
                color: Colors.white54,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: allAchievements.length,
      itemBuilder: (context, index) {
        var achievement = allAchievements[index];
        return Container(
          margin: EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.amber.shade700, Colors.amber.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.amber, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  achievement['icon'] as IconData,
                  color: Colors.amber.shade900,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achievement['name'] as String,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (achievement['class'] != 'Global')
                      Text(
                        achievement['class'] as String,
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.check,
                  color: Colors.green,
                  size: 16,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Onglet Boutique
  Widget _buildShopTab(Player player, BuildContext context) {
    List<Map<String, dynamic>> shopItems = [
      {
        'name': 'Indice',
        'description': 'Aide pour un problème',
        'price': 50,
        'icon': Icons.lightbulb,
        'color': Colors.orange,
      },
      {
        'name': 'Double points',
        'description': 'Points x2 (5 problèmes)',
        'price': 100,
        'icon': Icons.stars,
        'color': Colors.amber,
      },
      {
        'name': 'Temps bonus',
        'description': '+30 sec (3 problèmes)',
        'price': 75,
        'icon': Icons.timer,
        'color': Colors.blue,
      },
      {
        'name': 'Super indice',
        'description': 'Indice très détaillé',
        'price': 80,
        'icon': Icons.emoji_objects,
        'color': Colors.red,
      },
      {
        'name': 'Multiplicateur',
        'description': 'Points x2 (10 problèmes)',
        'price': 150,
        'icon': Icons.bolt,
        'color': Colors.green,
      },
      {
        'name': 'Protection',
        'description': 'Préserve ton streak',
        'price': 120,
        'icon': Icons.shield,
        'color': Colors.teal,
      },
    ];

    return GridView.builder(
      padding: EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: shopItems.length,
      itemBuilder: (context, index) {
        var item = shopItems[index];
        bool canAfford = player.coins >= (item['price'] as int);
        
        return GestureDetector(
          onTap: canAfford ? () => _buyItem(context, player, item) : null,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (item['color'] as Color).withOpacity(0.2),
                  (item['color'] as Color).withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: canAfford ? item['color'] as Color : Colors.grey.shade700,
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: canAfford ? item['color'] as Color : Colors.grey,
                      size: 28,
                    ),
                    SizedBox(height: 4),
                    Text(
                      item['name'] as String,
                      style: GoogleFonts.poppins(
                        color: canAfford ? Colors.white : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        item['description'] as String,
                        style: GoogleFonts.poppins(
                          color: canAfford ? Colors.white70 : Colors.grey.shade600,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ),
                    SizedBox(height: 4),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: canAfford ? item['color'] as Color : Colors.grey.shade700,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.monetization_on, color: Colors.white, size: 10),
                          SizedBox(width: 2),
                          Text(
                            '${item['price']}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!canAfford)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          'Pas assez',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Nouvel onglet : Progression par classe
// Dans l'onglet Classes, remplacez la partie du build par :

Widget _buildClassesTab(Player player) {
  List<SchoolLevel> allLevels = SchoolLevel.values;
  
  return ListView.builder(
    padding: EdgeInsets.all(16),
    itemCount: allLevels.length,
    itemBuilder: (context, index) {
      SchoolLevel level = allLevels[index];
      ClassProgress progress = player.getClassProgress(level);
      
      return Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getCycleColor(level.cycle).withOpacity(0.2),
              _getCycleColor(level.cycle).withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: progress.isStarted 
                ? _getCycleColor(level.cycle) 
                : Colors.white.withOpacity(0.2),
            width: progress.isStarted ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _getCycleColor(level.cycle).withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getLevelIcon(level),
                color: _getCycleColor(level.cycle),
                size: 25,
              ),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        level.displayName,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getCycleColor(level.cycle).withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          level.cycle,
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            color: _getCycleColor(level.cycle),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  
                  // CORRECTION ICI : Utilisation d'un opérateur ternaire
                  progress.isStarted
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.stars, color: Colors.amber, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Niveau ${progress.level}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.amber,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.check_circle, color: Colors.green, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  '${progress.correctAnswers}/${progress.problemsSolved}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: progress.nextLevelProgressPercentage / 100,
                              backgroundColor: Colors.white24,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                              minHeight: 4,
                            ),
                          ],
                        )
                      : Text(
                          'Non commencé',
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

  // Acheter un item
  void _buyItem(BuildContext context, Player player, Map<String, dynamic> item) {
    if (player.spendCoins(item['price'] as int)) {
      // Ajouter l'effet de l'item (à implémenter selon vos besoins)
      player.saveToPrefs();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text('${item['name']} acheté !')),
            ],
          ),
          backgroundColor: item['color'] as Color,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Méthodes utilitaires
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
}