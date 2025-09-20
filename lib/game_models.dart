class GameState {
  final double belugaY; // Position Y du beluga (0.0 à 1.0)
  final double belugaVelocity; // Vélocité verticale du beluga
  final double speed; // Vitesse du jeu
  final int score; // Score du joueur
  final bool isEchoActive; // L'écholocalisation est-elle active ?
  final bool gameOver; // Le jeu est-il terminé ?
  final bool isPaused; // Le jeu est-il en pause ?
  final List<ActivePowerUp> activePowerUps; // Power-ups actifs
  final int scoreMultiplier; // Multiplicateur de score actuel

  const GameState({
    this.belugaY = 0.5,
    this.belugaVelocity = 0.0,
    this.speed = 1.0,
    this.score = 0,
    this.isEchoActive = false,
    this.gameOver = false,
    this.isPaused = false,
    this.activePowerUps = const [],
    this.scoreMultiplier = 1,
  });

  GameState copyWith({
    double? belugaY,
    double? belugaVelocity,
    double? speed,
    int? score,
    bool? isEchoActive,
    bool? gameOver,
    bool? isPaused,
    List<ActivePowerUp>? activePowerUps,
    int? scoreMultiplier,
  }) {
    return GameState(
      belugaY: belugaY ?? this.belugaY,
      belugaVelocity: belugaVelocity ?? this.belugaVelocity,
      speed: speed ?? this.speed,
      score: score ?? this.score,
      isEchoActive: isEchoActive ?? this.isEchoActive,
      gameOver: gameOver ?? this.gameOver,
      isPaused: isPaused ?? this.isPaused,
      activePowerUps: activePowerUps ?? this.activePowerUps,
      scoreMultiplier: scoreMultiplier ?? this.scoreMultiplier,
    );
  }
}

class TerrainPoint {
  double x; // Position X du point de terrain
  final double topHeight; // Hauteur de l'obstacle du haut (0.0 à 1.0)
  final double bottomHeight; // Hauteur de l'obstacle du bas (0.0 à 1.0)

  TerrainPoint({
    required this.x,
    required this.topHeight,
    required this.bottomHeight,
  });
}

// Obstacle évitable dans le chemin
class AvoidableObstacle {
  final String id;
  final double x;
  final double y;
  final double width;
  final double height;
  final ObstacleType type;
  final double animationOffset;

  const AvoidableObstacle({
    required this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.type,
    this.animationOffset = 0.0,
  });

  AvoidableObstacle copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    ObstacleType? type,
    double? animationOffset,
  }) {
    return AvoidableObstacle(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      type: type ?? this.type,
      animationOffset: animationOffset ?? this.animationOffset,
    );
  }
}

// Types d'obstacles évitables
enum ObstacleType {
  rock,        // 🪨 Rocher
  coral,       // 🪸 Corail
  jellyfish,   // 🪼 Méduse
  seaweed,     // 🌿 Algue
  treasure,    // 💎 Trésor (bonus)
}

// Point de chemin serpentant
class PathPoint {
  final double x;
  final double y;
  final double width; // Largeur du passage à ce point

  const PathPoint({
    required this.x,
    required this.y,
    required this.width,
  });
}

class EchoWave {
  final double centerX;
  final double centerY;
  final double radius;
  final double opacity;

  const EchoWave({
    required this.centerX,
    required this.centerY,
    required this.radius,
    required this.opacity,
  });
}

// Types de power-ups disponibles
enum PowerUpType {
  speedBoost,    // ⚡ Augmente la vitesse de déplacement
  shield,        // 🛡️ Protection contre les collisions
  enhancedEcho,  // 🔊 Écholocalisation améliorée
  scoreMultiplier, // ⭐ Double les points
  fishMagnet,    // 🐟 Attire les power-ups
}

// Power-up collectible dans le jeu
class PowerUp {
  final String id;
  final PowerUpType type;
  final double x;
  final double y;
  final double size;
  final double animationOffset;

  const PowerUp({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    this.size = 30.0,
    this.animationOffset = 0.0,
  });

  PowerUp copyWith({
    String? id,
    PowerUpType? type,
    double? x,
    double? y,
    double? size,
    double? animationOffset,
  }) {
    return PowerUp(
      id: id ?? this.id,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      size: size ?? this.size,
      animationOffset: animationOffset ?? this.animationOffset,
    );
  }
}

// Power-up actif sur le beluga
class ActivePowerUp {
  final PowerUpType type;
  final DateTime startTime;
  final Duration duration;
  final double intensity; // Intensité de l'effet (1.0 = normal, 2.0 = double, etc.)

  const ActivePowerUp({
    required this.type,
    required this.startTime,
    required this.duration,
    this.intensity = 1.0,
  });

  bool get isExpired => DateTime.now().difference(startTime) > duration;
  
  double get remainingTime => (duration.inMilliseconds - DateTime.now().difference(startTime).inMilliseconds).toDouble();
  
  double get progress => (DateTime.now().difference(startTime).inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
}