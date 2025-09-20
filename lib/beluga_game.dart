import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:belugatrial/theme.dart';
import 'package:belugatrial/game_models.dart';
import 'package:belugatrial/beluga_widget.dart';
import 'package:belugatrial/terrain_widget.dart';
import 'package:belugatrial/game_controls.dart';
import 'package:belugatrial/powerup_widget.dart';
import 'package:belugatrial/obstacle_widget.dart';
import 'package:belugatrial/pause_widget.dart';
import 'package:belugatrial/pause_button.dart';
import 'dart:async';
import 'dart:math';

class BelugaGame extends StatefulWidget {
  const BelugaGame({super.key});

  @override
  State<BelugaGame> createState() => _BelugaGameState();
}

class _BelugaGameState extends State<BelugaGame> with TickerProviderStateMixin {
  late AnimationController _gameController;
  late AnimationController _echolocationController;
  late Animation<double> _echolocationAnimation;
  
  GameState gameState = GameState();
  List<TerrainPoint> terrain = [];
  List<PowerUp> powerUps = [];
  List<AvoidableObstacle> obstacles = [];
  List<PathPoint> pathPoints = [];
  Timer? gameTimer;
  Timer? powerUpSpawnTimer;
  Timer? obstacleSpawnTimer;
  final FocusNode _focusNode = FocusNode();
  int _powerUpIdCounter = 0;
  int _obstacleIdCounter = 0;
  bool _isSerpentineMode = false;
  
  @override
  void initState() {
    super.initState();
    _initializeGame();
    _setupAnimations();
    _generateTerrain();
    _startGameLoop();
  }

  void _initializeGame() {
    gameState = GameState(
      belugaY: 0.5, // Position verticale du beluga (0.0 = haut, 1.0 = bas)
      belugaVelocity: 0.0, // Vélocité initiale
      speed: 1.0,
      score: 0,
      isEchoActive: false,
      gameOver: false,
      isPaused: false,
      activePowerUps: [],
      scoreMultiplier: 1,
    );
    powerUps.clear();
    obstacles.clear();
    pathPoints.clear();
    _powerUpIdCounter = 0;
    _obstacleIdCounter = 0;
    _isSerpentineMode = false;
  }

  void _setupAnimations() {
    _gameController = AnimationController(
      duration: const Duration(milliseconds: 16),
      vsync: this,
    );
    
    _echolocationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _echolocationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _echolocationController,
      curve: Curves.easeOut,
    ));
    
    _echolocationAnimation.addListener(() {
      setState(() {});
    });
    
    _echolocationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          gameState = gameState.copyWith(isEchoActive: false);
        });
      }
    });
  }

  void _generateTerrain() {
    terrain.clear();
    final random = Random();
    
    // Génère un terrain procédural avec des obstacles
    for (int i = 0; i < 100; i++) {
      double x = i * 50.0; // Espacement des points du terrain
      
      // Génère un terrain avec passage garanti
      final terrainPoint = _generateTerrainPoint(x, random);
      terrain.add(terrainPoint);
    }
  }

  void _startGameLoop() {
    // Optimisation pour le web : 60 FPS au lieu de ~62 FPS
    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!gameState.gameOver && !gameState.isPaused) {
        _updateGame();
        _updateBelugaPhysics();
        _checkCollisions();
        _updatePowerUps();
        _updateObstacles();
        _checkSerpentineMode();
      }
    });
    
    // Génère des power-ups toutes les 3-5 secondes
    _startPowerUpSpawner();
    
    // Génère des obstacles évitables
    _startObstacleSpawner();
  }

  void _updateGame() {
    setState(() {
      // Applique le multiplicateur de score
      final scoreIncrement = gameState.scoreMultiplier;
      gameState = gameState.copyWith(
        score: gameState.score + scoreIncrement,
        speed: gameState.speed + 0.001, // Accélération graduelle
      );
    });
    
    // Déplace le terrain vers la gauche
    for (var point in terrain) {
      point.x -= gameState.speed * 2;
    }
    
    // Déplace les power-ups vers la gauche
    for (int i = 0; i < powerUps.length; i++) {
      powerUps[i] = powerUps[i].copyWith(x: powerUps[i].x - gameState.speed * 2);
    }
    
    // Déplace les obstacles vers la gauche
    for (int i = 0; i < obstacles.length; i++) {
      obstacles[i] = obstacles[i].copyWith(x: obstacles[i].x - gameState.speed * 2);
    }
    
    // Déplace les points de chemin vers la gauche
    for (int i = 0; i < pathPoints.length; i++) {
      pathPoints[i] = PathPoint(
        x: pathPoints[i].x - gameState.speed * 2,
        y: pathPoints[i].y,
        width: pathPoints[i].width,
      );
    }
    
    // Génère nouveau terrain quand nécessaire
    if (terrain.isNotEmpty && terrain.last.x < MediaQuery.of(context).size.width + 100) {
      _generateMoreTerrain();
    }
    
    // Supprime les points de terrain hors écran
    terrain.removeWhere((point) => point.x < -100);
    
    // Supprime les power-ups hors écran
    powerUps.removeWhere((powerUp) => powerUp.x < -100);
    
    // Supprime les obstacles hors écran
    obstacles.removeWhere((obstacle) => obstacle.x < -100);
    
    // Supprime les points de chemin hors écran
    pathPoints.removeWhere((point) => point.x < -100);
  }

  /// Met à jour la physique du beluga (vélocité et position)
  void _updateBelugaPhysics() {
    const double friction = 0.85; // Friction plus forte pour moins de glissement
    const double maxVelocity = 0.12; // Vélocité maximale réduite
    const double acceleration = 0.012; // Accélération augmentée pour plus de réactivité
    
    setState(() {
      // Applique la friction à la vélocité
      double newVelocity = gameState.belugaVelocity * friction;
      
      // Limite la vélocité maximale
      newVelocity = newVelocity.clamp(-maxVelocity, maxVelocity);
      
      // Met à jour la position basée sur la vélocité
      double newY = gameState.belugaY + newVelocity;
      
      // Limite la position dans les bornes de l'écran
      newY = newY.clamp(0.0, 1.0);
      
      // Si on atteint une limite, arrête la vélocité
      if (newY <= 0.0 || newY >= 1.0) {
        newVelocity = 0.0;
      }
      
      gameState = gameState.copyWith(
        belugaY: newY,
        belugaVelocity: newVelocity,
      );
    });
  }

  void _generateMoreTerrain() {
    final random = Random();
    double lastX = terrain.isNotEmpty ? terrain.last.x : 0;
    
    for (int i = 0; i < 10; i++) {
      lastX += 50.0;
      
      TerrainPoint terrainPoint;
      if (_isSerpentineMode) {
        // Génère un terrain serpentant
        final baseY = 0.3 + 0.4 * sin(lastX * 0.005); // Chemin sinusoïdal
        terrainPoint = _generateSerpentineTerrainPoint(lastX, random, baseY);
      } else {
        // Génère un terrain normal
        terrainPoint = _generateTerrainPoint(lastX, random);
      }
      terrain.add(terrainPoint);
    }
  }

  /// Génère un point de terrain avec un passage garanti pour le beluga
  TerrainPoint _generateTerrainPoint(double x, Random random) {
    // Taille minimale du passage (en pourcentage de la hauteur d'écran)
    const double minPassageHeight = 0.25; // 25% de la hauteur d'écran minimum
    const double belugaSize = 0.05; // 5% pour la taille du beluga + marge
    
    // Hauteur totale disponible
    const double totalHeight = 1.0;
    
    // Calcule la hauteur maximale possible pour les obstacles
    final double maxObstacleHeight = (totalHeight - minPassageHeight) / 2;
    
    // Génère des hauteurs pour les obstacles (haut et bas)
    double topHeight = 0.1 + random.nextDouble() * (maxObstacleHeight - 0.1);
    double bottomHeight = 0.1 + random.nextDouble() * (maxObstacleHeight - 0.1);
    
    // Vérifie que le passage est suffisant
    final double passageHeight = totalHeight - topHeight - bottomHeight;
    
    // Si le passage est trop petit, ajuste les obstacles
    if (passageHeight < minPassageHeight) {
      final double excess = minPassageHeight - passageHeight;
      
      // Réduit proportionnellement les deux obstacles
      final double topReduction = (topHeight / (topHeight + bottomHeight)) * excess;
      final double bottomReduction = (bottomHeight / (topHeight + bottomHeight)) * excess;
      
      topHeight = (topHeight - topReduction).clamp(0.05, maxObstacleHeight);
      bottomHeight = (bottomHeight - bottomReduction).clamp(0.05, maxObstacleHeight);
    }
    
    // Crée occasionnellement des passages plus étroits mais toujours franchissables
    if (random.nextDouble() < 0.2) { // 20% de chance au lieu de 30%
      final double narrowPassage = minPassageHeight + (random.nextDouble() * 0.1);
      final double availableForObstacles = totalHeight - narrowPassage;
      
      // Redistribue l'espace entre les obstacles
      final double obstacleHeight = availableForObstacles / 2;
      topHeight = 0.1 + random.nextDouble() * (obstacleHeight - 0.1);
      bottomHeight = 0.1 + random.nextDouble() * (obstacleHeight - 0.1);
    }
    
    return TerrainPoint(
      x: x,
      topHeight: topHeight,
      bottomHeight: bottomHeight,
    );
  }

  /// Génère un point de terrain serpentant
  TerrainPoint _generateSerpentineTerrainPoint(double x, Random random, double baseY) {
    // Taille minimale du passage
    const double minPassageHeight = 0.3; // 30% pour le mode serpentant
    
    // Calcule la position du passage basée sur baseY
    final double passageCenter = baseY;
    final double passageTop = passageCenter - minPassageHeight / 2;
    final double passageBottom = passageCenter + minPassageHeight / 2;
    
    // Génère les obstacles autour du passage
    double topHeight = passageTop.clamp(0.0, 1.0);
    double bottomHeight = (1.0 - passageBottom).clamp(0.0, 1.0);
    
    // Ajoute de la variation pour que ce ne soit pas parfaitement droit
    final double variation = 0.05 * sin(x * 0.01); // Variation sinusoïdale
    topHeight = (topHeight + variation).clamp(0.05, 0.8);
    bottomHeight = (bottomHeight - variation).clamp(0.05, 0.8);
    
    return TerrainPoint(
      x: x,
      topHeight: topHeight,
      bottomHeight: bottomHeight,
    );
  }

  /// Démarre le générateur de power-ups
  void _startPowerUpSpawner() {
    powerUpSpawnTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (!gameState.gameOver) {
        _spawnPowerUp();
      }
    });
  }

  /// Génère un power-up aléatoire
  void _spawnPowerUp() {
    final random = Random();
    final screenSize = MediaQuery.of(context).size;
    
    // Position aléatoire dans le passage sûr
    final x = screenSize.width + 50;
    final y = 0.3 + random.nextDouble() * 0.4; // Entre 30% et 70% de la hauteur
    
    // Type de power-up aléatoire
    final powerUpTypes = PowerUpType.values;
    final type = powerUpTypes[random.nextInt(powerUpTypes.length)];
    
    final powerUp = PowerUp(
      id: 'powerup_${_powerUpIdCounter++}',
      type: type,
      x: x,
      y: y * screenSize.height,
      animationOffset: random.nextDouble() * 2 * pi,
    );
    
    setState(() {
      powerUps.add(powerUp);
    });
  }

  /// Met à jour les power-ups (mouvement, collisions, expiration)
  void _updatePowerUps() {
    // Vérifie les collisions avec les power-ups
    _checkPowerUpCollisions();
    
    // Met à jour les power-ups actifs
    _updateActivePowerUps();
  }

  /// Vérifie les collisions entre le beluga et les power-ups
  void _checkPowerUpCollisions() {
    final screenHeight = MediaQuery.of(context).size.height;
    final belugaScreenY = gameState.belugaY * screenHeight;
    const belugaSize = 25.0;
    const belugaX = 100.0;
    
    final collectedPowerUps = <PowerUp>[];
    
    for (var powerUp in powerUps) {
      final distance = sqrt(
        pow(powerUp.x - belugaX, 2) + 
        pow(powerUp.y - belugaScreenY, 2)
      );
      
      if (distance < (belugaSize + powerUp.size) / 2) {
        collectedPowerUps.add(powerUp);
        _collectPowerUp(powerUp);
      }
    }
    
    // Supprime les power-ups collectés
    setState(() {
      powerUps.removeWhere((powerUp) => collectedPowerUps.contains(powerUp));
    });
  }

  /// Active un power-up collecté
  void _collectPowerUp(PowerUp powerUp) {
    HapticFeedback.lightImpact();
    
    final activePowerUp = ActivePowerUp(
      type: powerUp.type,
      startTime: DateTime.now(),
      duration: _getPowerUpDuration(powerUp.type),
      intensity: _getPowerUpIntensity(powerUp.type),
    );
    
    setState(() {
      final newActivePowerUps = List<ActivePowerUp>.from(gameState.activePowerUps);
      newActivePowerUps.add(activePowerUp);
      
      gameState = gameState.copyWith(
        activePowerUps: newActivePowerUps,
        scoreMultiplier: _calculateScoreMultiplier(newActivePowerUps),
      );
    });
  }

  /// Met à jour les power-ups actifs et supprime ceux expirés
  void _updateActivePowerUps() {
    final now = DateTime.now();
    final expiredPowerUps = gameState.activePowerUps
        .where((powerUp) => powerUp.isExpired)
        .toList();
    
    if (expiredPowerUps.isNotEmpty) {
      setState(() {
        final newActivePowerUps = gameState.activePowerUps
            .where((powerUp) => !powerUp.isExpired)
            .toList();
        
        gameState = gameState.copyWith(
          activePowerUps: newActivePowerUps,
          scoreMultiplier: _calculateScoreMultiplier(newActivePowerUps),
        );
      });
    }
  }

  /// Retourne la durée d'un power-up selon son type
  Duration _getPowerUpDuration(PowerUpType type) {
    switch (type) {
      case PowerUpType.speedBoost:
        return const Duration(seconds: 5);
      case PowerUpType.shield:
        return const Duration(seconds: 8);
      case PowerUpType.enhancedEcho:
        return const Duration(seconds: 10);
      case PowerUpType.scoreMultiplier:
        return const Duration(seconds: 6);
      case PowerUpType.fishMagnet:
        return const Duration(seconds: 7);
    }
  }

  /// Retourne l'intensité d'un power-up selon son type
  double _getPowerUpIntensity(PowerUpType type) {
    switch (type) {
      case PowerUpType.speedBoost:
        return 2.0; // Double la vitesse de déplacement
      case PowerUpType.shield:
        return 1.0; // Protection complète
      case PowerUpType.enhancedEcho:
        return 1.5; // Écho plus puissant
      case PowerUpType.scoreMultiplier:
        return 2.0; // Double les points
      case PowerUpType.fishMagnet:
        return 1.0; // Attraction des power-ups
    }
  }

  /// Calcule le multiplicateur de score basé sur les power-ups actifs
  int _calculateScoreMultiplier(List<ActivePowerUp> activePowerUps) {
    int multiplier = 1;
    for (var powerUp in activePowerUps) {
      if (powerUp.type == PowerUpType.scoreMultiplier) {
        multiplier *= powerUp.intensity.toInt();
      }
    }
    return multiplier;
  }

  /// Démarre le générateur d'obstacles évitables
  void _startObstacleSpawner() {
    obstacleSpawnTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!gameState.gameOver) {
        _spawnObstacle();
      }
    });
  }

  /// Génère un obstacle évitable
  void _spawnObstacle() {
    final random = Random();
    final screenSize = MediaQuery.of(context).size;
    
    // Position aléatoire dans le passage sûr
    final x = screenSize.width + 50;
    final y = 0.2 + random.nextDouble() * 0.6; // Entre 20% et 80% de la hauteur
    
    // Type d'obstacle aléatoire
    final obstacleTypes = ObstacleType.values;
    final type = obstacleTypes[random.nextInt(obstacleTypes.length)];
    
    // Taille variable selon le type
    final size = _getObstacleSize(type);
    
    final obstacle = AvoidableObstacle(
      id: 'obstacle_${_obstacleIdCounter++}',
      type: type,
      x: x,
      y: y * screenSize.height,
      width: size.width,
      height: size.height,
      animationOffset: random.nextDouble() * 2 * pi,
    );
    
    setState(() {
      obstacles.add(obstacle);
    });
  }

  /// Retourne la taille d'un obstacle selon son type
  Size _getObstacleSize(ObstacleType type) {
    switch (type) {
      case ObstacleType.rock:
        return const Size(30, 30);
      case ObstacleType.coral:
        return const Size(25, 40);
      case ObstacleType.jellyfish:
        return const Size(35, 35);
      case ObstacleType.seaweed:
        return const Size(20, 50);
      case ObstacleType.treasure:
        return const Size(25, 20);
    }
  }

  /// Met à jour les obstacles (mouvement, collisions)
  void _updateObstacles() {
    _checkObstacleCollisions();
  }

  /// Vérifie les collisions entre le beluga et les obstacles évitables
  void _checkObstacleCollisions() {
    final screenHeight = MediaQuery.of(context).size.height;
    final belugaScreenY = gameState.belugaY * screenHeight;
    const belugaSize = 25.0;
    const belugaX = 100.0;
    
    final collidedObstacles = <AvoidableObstacle>[];
    
    for (var obstacle in obstacles) {
      // Vérifie la collision avec l'obstacle
      final distance = sqrt(
        pow(obstacle.x - belugaX, 2) + 
        pow(obstacle.y - belugaScreenY, 2)
      );
      
      if (distance < (belugaSize + obstacle.width) / 2) {
        collidedObstacles.add(obstacle);
        
        // Gère la collision selon le type d'obstacle
        _handleObstacleCollision(obstacle);
      }
    }
    
    // Supprime les obstacles avec lesquels on a collisionné
    setState(() {
      obstacles.removeWhere((obstacle) => collidedObstacles.contains(obstacle));
    });
  }

  /// Gère la collision avec un obstacle
  void _handleObstacleCollision(AvoidableObstacle obstacle) {
    switch (obstacle.type) {
      case ObstacleType.rock:
      case ObstacleType.coral:
      case ObstacleType.jellyfish:
      case ObstacleType.seaweed:
        // Ces obstacles causent une collision mortelle
        _gameOver();
        break;
      case ObstacleType.treasure:
        // Le trésor donne des points bonus
        HapticFeedback.lightImpact();
        setState(() {
          gameState = gameState.copyWith(
            score: gameState.score + 100 * gameState.scoreMultiplier,
          );
        });
        break;
    }
  }

  /// Vérifie si on doit passer en mode serpentant
  void _checkSerpentineMode() {
    // Active le mode serpentant tous les 10 secondes pour plus de visibilité
    final shouldActivate = (gameState.score ~/ 10) % 100 == 0 && 
                          (gameState.score ~/ 10) > 0 && 
                          !_isSerpentineMode;
    
    if (shouldActivate) {
      _activateSerpentineMode();
    }
  }

  /// Active le mode serpentant
  void _activateSerpentineMode() {
    setState(() {
      _isSerpentineMode = true;
    });
    
    _generateSerpentinePath();
    
    // Désactive le mode serpentant après 5 secondes
    Timer(const Duration(seconds: 5), () {
      setState(() {
        _isSerpentineMode = false;
        pathPoints.clear();
      });
    });
  }

  /// Génère un chemin serpentant
  void _generateSerpentinePath() {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    
    pathPoints.clear();
    
    // Génère des points de chemin serpentant avec une courbe sinusoïdale
    for (int i = 0; i < 15; i++) {
      final x = screenSize.width + (i * 60.0);
      // Crée une courbe sinusoïdale pour le chemin
      final baseY = 0.5 + 0.3 * sin(x * 0.008); // Courbe sinusoïdale
      final y = baseY * screenHeight;
      final width = 100.0; // Largeur fixe pour plus de clarté
      
      pathPoints.add(PathPoint(
        x: x,
        y: y,
        width: width,
      ));
    }
  }

  void _checkCollisions() {
    // Vérifie si le bouclier est actif
    final hasShield = gameState.activePowerUps.any((powerUp) => powerUp.type == PowerUpType.shield);
    if (hasShield) return; // Pas de collision si le bouclier est actif
    
    final screenHeight = MediaQuery.of(context).size.height;
    final belugaScreenY = gameState.belugaY * screenHeight;
    const belugaSize = 25.0;
    const belugaX = 100.0; // Position X fixe du beluga
    
    // Marge de sécurité pour éviter les collisions trop strictes
    const double safetyMargin = 5.0;
    
    for (var point in terrain) {
      if (point.x >= belugaX - belugaSize && point.x <= belugaX + belugaSize) {
        double topObstacleY = point.topHeight * screenHeight;
        double bottomObstacleY = screenHeight - (point.bottomHeight * screenHeight);
        
        // Vérifie la collision avec une marge de sécurité
        if (belugaScreenY - belugaSize/2 - safetyMargin <= topObstacleY || 
            belugaScreenY + belugaSize/2 + safetyMargin >= bottomObstacleY) {
          _gameOver();
          break;
        }
      }
    }
  }

  void _gameOver() {
    gameTimer?.cancel();
    HapticFeedback.heavyImpact();
    setState(() {
      gameState = gameState.copyWith(gameOver: true);
    });
  }

  void _restartGame() {
    gameTimer?.cancel();
    _initializeGame();
    _generateTerrain();
    _startGameLoop();
  }

  void _togglePause() {
    setState(() {
      gameState = gameState.copyWith(isPaused: !gameState.isPaused);
    });
  }

  void _resumeGame() {
    setState(() {
      gameState = gameState.copyWith(isPaused: false);
    });
  }

  void _moveBelugaUp() {
    if (!gameState.gameOver && !gameState.isPaused) {
      // Vérifie si le speed boost est actif
      final hasSpeedBoost = gameState.activePowerUps.any((powerUp) => powerUp.type == PowerUpType.speedBoost);
      final acceleration = hasSpeedBoost ? 0.018 : 0.015; // Accélération plus directe
      
      setState(() {
        // Applique une accélération vers le haut
        double newVelocity = gameState.belugaVelocity - acceleration;
        gameState = gameState.copyWith(belugaVelocity: newVelocity);
      });
    }
  }

  void _moveBelugaDown() {
    if (!gameState.gameOver && !gameState.isPaused) {
      // Vérifie si le speed boost est actif
      final hasSpeedBoost = gameState.activePowerUps.any((powerUp) => powerUp.type == PowerUpType.speedBoost);
      final acceleration = hasSpeedBoost ? 0.018 : 0.015; // Accélération plus directe
      
      setState(() {
        // Applique une accélération vers le bas
        double newVelocity = gameState.belugaVelocity + acceleration;
        gameState = gameState.copyWith(belugaVelocity: newVelocity);
      });
    }
  }

  void _triggerEcholocation() {
    if (!gameState.gameOver && !gameState.isEchoActive && !gameState.isPaused) {
      HapticFeedback.mediumImpact();
      setState(() {
        gameState = gameState.copyWith(isEchoActive: true);
      });
      
      // Vérifie si l'écholocalisation améliorée est active
      final hasEnhancedEcho = gameState.activePowerUps.any((powerUp) => powerUp.type == PowerUpType.enhancedEcho);
      final duration = hasEnhancedEcho ? const Duration(milliseconds: 1200) : const Duration(milliseconds: 800);
      
      _echolocationController.duration = duration;
      _echolocationController.forward(from: 0.0);
    }
  }

  void _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowUp:
          _moveBelugaUp();
          break;
        case LogicalKeyboardKey.arrowDown:
          _moveBelugaDown();
          break;
        case LogicalKeyboardKey.space:
          _triggerEcholocation();
          break;
        case LogicalKeyboardKey.keyP:
          if (!gameState.gameOver) {
            _togglePause();
          }
          break;
      }
    }
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    powerUpSpawnTimer?.cancel();
    obstacleSpawnTimer?.cancel();
    _gameController.dispose();
    _echolocationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DarkModeColors.oceanDeep,
      body: Focus(
        focusNode: _focusNode,
        onKeyEvent: (node, event) {
          _handleKeyPress(event);
          return KeyEventResult.handled;
        },
        autofocus: true,
        child: Stack(
          children: [
            // Fond océanique avec gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    DarkModeColors.oceanMid,
                    DarkModeColors.oceanDeep,
                  ],
                ),
              ),
            ),
            
            // Terrain (visible seulement avec l'écholocalisation)
            TerrainWidget(
              terrain: terrain,
              isEchoActive: gameState.isEchoActive,
              echolocationProgress: _echolocationAnimation.value,
              belugaY: gameState.belugaY,
            ),
            
            
            // Obstacles évitables
            ...obstacles.map((obstacle) => ObstacleWidget(
              obstacle: obstacle,
              isEchoActive: gameState.isEchoActive,
            )),
            
            // Beluga
            BelugaWidget(
              y: gameState.belugaY,
              velocity: gameState.belugaVelocity,
              isEchoActive: gameState.isEchoActive,
            ),
            
            // Power-ups
            ...powerUps.map((powerUp) => PowerUpWidget(
              powerUp: powerUp,
            )),
            
            // Affichage des power-ups actifs
            ActivePowerUpDisplay(
              activePowerUps: gameState.activePowerUps,
            ),
            
            // Interface utilisateur épurée
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: DarkModeColors.oceanMid.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: DarkModeColors.echoBlue.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${gameState.score ~/ 10}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: DarkModeColors.belugaWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (gameState.scoreMultiplier > 1) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'x${gameState.scoreMultiplier}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                    if (_isSerpentineMode) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '🐍',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            // Bouton de pause
            if (!gameState.gameOver)
              PauseButton(
                onPressed: _togglePause,
                isPaused: gameState.isPaused,
              ),
            
            // Instructions
            if (!gameState.gameOver)
              Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: DarkModeColors.oceanMid.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🐋 Beluga Echolocation',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: DarkModeColors.belugaWhite,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '⬆️⬇️ Flèches: Déplacer le beluga\n🔊 Espace: Écholocalisation',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DarkModeColors.belugaWhite.withValues(alpha: 0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            
            // Game Over Screen
            if (gameState.gameOver)
              Container(
                color: DarkModeColors.oceanDeep.withValues(alpha: 0.9),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: DarkModeColors.oceanMid,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: DarkModeColors.echoBlue,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '🐋💥',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Collision!',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: DarkModeColors.belugaWhite,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Score final: ${gameState.score ~/ 10}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: DarkModeColors.echoBlue,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _restartGame,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DarkModeColors.echoBlue,
                            foregroundColor: DarkModeColors.oceanDeep,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                          child: Text(
                            'Rejouer',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: DarkModeColors.oceanDeep,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            
            // Contrôles tactiles
            if (!gameState.isPaused)
              GameControls(
                onMoveUp: _moveBelugaUp,
                onMoveDown: _moveBelugaDown,
                onEcholocation: _triggerEcholocation,
                gameOver: gameState.gameOver,
              ),
            
            // Menu de pause
            if (gameState.isPaused)
              PauseWidget(
                onResume: _resumeGame,
                onRestart: _restartGame,
                onQuit: () {
                  // Retour au menu principal (pour l'instant, on redémarre)
                  _restartGame();
                },
              ),
          ],
        ),
      ),
    );
  }
}