# Système de Chemin Serpentant - Beluga Echolocation Game

## 🐍 Vue d'ensemble

Le système de chemin serpentant ajoute une nouvelle dimension au gameplay en créant des sections spéciales où le beluga doit suivre un chemin sinueux tout en évitant des obstacles variés.

## 🎯 Fonctionnalités Principales

### **Beluga Plus Petit**
- **Taille réduite** : De 80x40 à 50x25 pixels
- **Meilleure précision** : Plus facile de naviguer dans les passages étroits
- **Gameplay plus challengeant** : Nécessite plus de précision

### **Obstacles Évitables**
- **5 types d'obstacles** avec des comportements différents
- **Animations uniques** pour chaque type
- **Collisions variées** selon le type d'obstacle

### **Mode Serpentant**
- **Activation automatique** : Tous les 30 secondes de jeu
- **Durée limitée** : 10 secondes par activation
- **Chemin guidé** : Lignes de guidage visuelles

## 🪨 Types d'Obstacles

### 1. **Rock** 🪨
- **Taille** : 30x30 pixels
- **Couleur** : Gris
- **Effet** : Collision mortelle
- **Animation** : Forme irrégulière avec rotation

### 2. **Coral** 🪸
- **Taille** : 25x40 pixels
- **Couleur** : Rose
- **Effet** : Collision mortelle
- **Animation** : Branches qui bougent

### 3. **Jellyfish** 🪼
- **Taille** : 35x35 pixels
- **Couleur** : Violet
- **Effet** : Collision mortelle
- **Animation** : Tentacules ondulantes

### 4. **Seaweed** 🌿
- **Taille** : 20x50 pixels
- **Couleur** : Vert
- **Effet** : Collision mortelle
- **Animation** : Mouvement ondulant

### 5. **Treasure** 💎
- **Taille** : 25x20 pixels
- **Couleur** : Jaune
- **Effet** : Bonus de 100 points
- **Animation** : Coffre au trésor

## 🛤️ Système de Chemin Serpentant

### **Génération du Chemin**
- **Points de contrôle** : 20 points par chemin
- **Largeur variable** : 80-120 pixels
- **Position aléatoire** : Entre 30% et 70% de la hauteur
- **Courbes fluides** : Utilisation de courbes de Bézier

### **Affichage Visuel**
- **Bords du chemin** : Lignes bleues avec effet de pulsation
- **Remplissage** : Zone semi-transparente
- **Lignes de guidage** : Lignes verticales pour guider le beluga
- **Effet d'écho** : Visible seulement avec l'écholocalisation

### **Activation du Mode**
- **Déclencheur** : Score divisible par 300 (toutes les 30 secondes)
- **Durée** : 10 secondes
- **Indicateur** : "🐍 SERPENTINE MODE" en vert
- **Génération** : Chemin créé dynamiquement

## 🔧 Implémentation Technique

### **Modèles de Données**

```dart
class AvoidableObstacle {
  final String id;
  final double x, y;
  final double width, height;
  final ObstacleType type;
  final double animationOffset;
}

enum ObstacleType {
  rock, coral, jellyfish, seaweed, treasure
}

class PathPoint {
  final double x, y;
  final double width; // Largeur du passage
}
```

### **Logique de Jeu**

#### Génération des Obstacles
- **Fréquence** : Toutes les 2 secondes
- **Position** : Aléatoire dans le passage sûr
- **Type** : Aléatoire parmi tous les types
- **Animation** : Offset aléatoire pour la diversité

#### Détection de Collision
- **Méthode** : Distance circulaire entre beluga et obstacle
- **Taille du beluga** : 25 pixels de rayon
- **Gestion** : Différente selon le type d'obstacle

#### Mode Serpentant
- **Vérification** : Chaque frame de jeu
- **Condition** : Score divisible par 300
- **Génération** : 20 points de chemin
- **Nettoyage** : Suppression automatique après 10 secondes

### **Widgets Visuels**

#### ObstacleWidget
- **Animation** : Flottement vertical avec pulsation
- **Effet d'écho** : Lueur quand l'écholocalisation est active
- **Peinture personnalisée** : Chaque type a son icône unique

#### SerpentinePathWidget
- **Chemin fluide** : Courbes de Bézier pour la fluidité
- **Effet de pulsation** : Animation continue des bords
- **Lignes de guidage** : Aide visuelle pour le joueur

## 🎮 Expérience de Jeu

### **Gameplay Amélioré**
- **Précision** : Beluga plus petit = gameplay plus précis
- **Variété** : Obstacles différents avec des comportements uniques
- **Stratégie** : Mode serpentant ajoute de la variété
- **Récompenses** : Trésors donnent des points bonus

### **Défis**
- **Évitement** : Nécessite de l'écholocalisation pour voir les obstacles
- **Timing** : Mode serpentant limité dans le temps
- **Précision** : Beluga plus petit = plus difficile à contrôler
- **Multitâche** : Gérer obstacles + terrain + power-ups

### **Récompenses**
- **Trésors** : 100 points bonus (multipliés par le multiplicateur)
- **Mode serpentant** : Expérience de jeu unique
- **Variété visuelle** : Animations et effets différents

## 📊 Équilibrage

### **Fréquences**
- **Obstacles** : 2 secondes (équilibré)
- **Mode serpentant** : 30 secondes (occasionnel)
- **Power-ups** : 4 secondes (inchangé)

### **Difficulté**
- **Taille du beluga** : Réduite de 37.5% (plus difficile)
- **Obstacles mortels** : 4 types sur 5
- **Trésors** : 1 type sur 5 (récompense)

### **Durées**
- **Mode serpentant** : 10 secondes (équilibré)
- **Obstacles** : Visibles jusqu'à sortie d'écran
- **Animations** : 2 secondes par cycle

## 🚀 Améliorations Futures

### **Fonctionnalités à Ajouter**
1. **Obstacles mobiles** : Qui se déplacent horizontalement
2. **Patterns d'obstacles** : Formations prédéfinies
3. **Obstacles destructibles** : Avec des power-ups spéciaux
4. **Mode serpentant personnalisé** : Différents types de chemins
5. **Effets sonores** : Sons pour chaque type d'obstacle

### **Optimisations**
1. **Pool d'objets** : Réutiliser les instances d'obstacles
2. **Culling avancé** : Ne pas afficher hors écran
3. **Compression** : Optimiser les animations pour le web
4. **Prédiction** : Générer les obstacles à l'avance

## 🧪 Tests

### **Scénarios de Test**
1. **Collisions** : Vérifier tous les types d'obstacles
2. **Mode serpentant** : Activation et désactivation
3. **Trésors** : Collecte et points bonus
4. **Performance** : Avec de nombreux obstacles
5. **Animations** : Fluidité des mouvements

### **Métriques**
- **FPS** : Maintenir 60 FPS avec obstacles
- **Mémoire** : Pas de fuite avec création/suppression
- **Responsivité** : Collisions instantanées
- **Visibilité** : Obstacles visibles avec écho
