import '../../domain/models/game_state_model.dart';
import '../../domain/models/einstein_riddle_engine.dart';
import '../services/game_storage_service.dart';

class GameRepository {
  final GameStorageService storageService;
  final EinsteinRiddleEngine engine;

  GameRepository({
    required this.storageService,
    required this.engine,
  });

  GameStateModel loadOrGenerateGame() {
    final cached = storageService.getGameState();
    if (cached != null) {
      return cached;
    }
    return startNewGame();
  }

  GameStateModel startNewGame({int housesCount = 5, int categoriesCount = 6}) {
    final puzzle = engine.generatePuzzle(housesCount: housesCount, categoriesCount: categoriesCount);
    final houses = puzzle['options']['House'] as List<String>;

    Map<String, Map<String, String>> userSolution = {};
    for (var house in houses) {
      userSolution[house] = {};
    }

    final newState = GameStateModel(
      categories: List<String>.from(puzzle['categories']),
      options: Map<String, List<String>>.from(puzzle['options']),
      clues: List<String>.from(puzzle['clues']),
      userSolution: userSolution,
      actualSolution: Map<String, Map<String, String>>.from(puzzle['solution']),
      gameType: 'practice',
    );

    storageService.saveGameState(newState);
    return newState;
  }

  GameStateModel startNewLevel(int level) {
    final diff = _getDifficultyForLevel(level);
    final housesCount = diff.$1;
    final categoriesCount = diff.$2;
    final seed = level * 1000 + 123;
    final puzzle = engine.generatePuzzle(
      housesCount: housesCount,
      categoriesCount: categoriesCount,
      seed: seed,
    );
    final houses = puzzle['options']['House'] as List<String>;

    Map<String, Map<String, String>> userSolution = {};
    for (var house in houses) {
      userSolution[house] = {};
    }

    final newState = GameStateModel(
      categories: List<String>.from(puzzle['categories']),
      options: Map<String, List<String>>.from(puzzle['options']),
      clues: List<String>.from(puzzle['clues']),
      userSolution: userSolution,
      actualSolution: Map<String, Map<String, String>>.from(puzzle['solution']),
      gameType: 'level',
      levelNumber: level,
    );

    storageService.saveGameState(newState);
    return newState;
  }

  GameStateModel startDailyChallenge(String date) {
    final parts = date.split('-');
    final year = int.tryParse(parts[0]) ?? 2026;
    final month = int.tryParse(parts[1]) ?? 1;
    final day = int.tryParse(parts[2]) ?? 1;
    final seed = year * 10000 + month * 100 + day;

    final puzzle = engine.generatePuzzle(
      housesCount: 5,
      categoriesCount: 6,
      seed: seed,
    );
    final houses = puzzle['options']['House'] as List<String>;

    Map<String, Map<String, String>> userSolution = {};
    for (var house in houses) {
      userSolution[house] = {};
    }

    final newState = GameStateModel(
      categories: List<String>.from(puzzle['categories']),
      options: Map<String, List<String>>.from(puzzle['options']),
      clues: List<String>.from(puzzle['clues']),
      userSolution: userSolution,
      actualSolution: Map<String, Map<String, String>>.from(puzzle['solution']),
      gameType: 'daily',
      dailyDate: date,
    );

    storageService.saveGameState(newState);
    return newState;
  }

  (int, int) _getDifficultyForLevel(int level) {
    if (level % 5 == 0) {
      if (level <= 5) return (4, 4);
      if (level <= 10) return (4, 5);
      if (level <= 15) return (5, 4);
      if (level <= 20) return (5, 5);
      if (level <= 30) return (5, 5);
      return (5, 6);
    }

    final cycle = level % 5;
    if (level <= 20) {
      if (level <= 5) {
        return (3, (cycle <= 2) ? 3 : 4);
      } else if (level <= 10) {
        return (3, 4);
      } else if (level <= 15) {
        return (4, 3);
      } else {
        return (4, 4);
      }
    } else if (level <= 40) {
      if (level <= 25) {
        return (4, (cycle <= 2) ? 4 : 5);
      } else if (level <= 30) {
        return (4, 5);
      } else if (level <= 35) {
        return (5, 4);
      } else {
        return (5, 5);
      }
    } else if (level <= 60) {
      if (level <= 45) {
        return (4, 5);
      } else if (level <= 50) {
        return (5, 4);
      } else if (level <= 55) {
        return (5, 5);
      } else {
        return (5, 5);
      }
    } else if (level <= 80) {
      if (level <= 70) {
        return (5, 5);
      } else {
        return (5, (cycle <= 2) ? 5 : 6);
      }
    } else {
      if (level <= 90) {
        return (5, (cycle <= 2) ? 5 : 6);
      } else {
        return (5, 6);
      }
    }
  }

  Future<void> saveGame(GameStateModel state) async {
    await storageService.saveGameState(state);
  }

  bool verifyVictory(GameStateModel state) {
    return engine.checkVictory(state.userSolution, state.actualSolution);
  }
}
