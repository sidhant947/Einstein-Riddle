import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:einsteinriddle/data/repositories/game_repository.dart';
import 'package:einsteinriddle/data/services/game_storage_service.dart';
import 'package:einsteinriddle/domain/models/einstein_riddle_engine.dart';
import 'package:einsteinriddle/domain/models/game_state_model.dart';

part 'game_provider.g.dart';

@riverpod
GameStorageService gameStorageService(GameStorageServiceRef ref) {
  throw UnimplementedError('Initialize gameStorageService in main');
}

@riverpod
EinsteinRiddleEngine einsteinRiddleEngine(EinsteinRiddleEngineRef ref) {
  return EinsteinRiddleEngine();
}

@riverpod
GameRepository gameRepository(GameRepositoryRef ref) {
  final storage = ref.watch(gameStorageServiceProvider);
  final engine = ref.watch(einsteinRiddleEngineProvider);
  return GameRepository(storageService: storage, engine: engine);
}

@riverpod
class GameNotifier extends _$GameNotifier {
  @override
  GameStateModel build() {
    final repo = ref.watch(gameRepositoryProvider);
    return repo.loadOrGenerateGame();
  }

  void startNewGame() {
    state = state.copyWith(isLoading: true);
    final repo = ref.read(gameRepositoryProvider);
    state = repo.startNewGame();
  }

  void startNewLevel(int levelNumber) {
    state = state.copyWith(isLoading: true);
    final repo = ref.read(gameRepositoryProvider);
    state = repo.startNewLevel(levelNumber);
  }

  void startDailyChallenge(String date) {
    state = state.copyWith(isLoading: true);
    final repo = ref.read(gameRepositoryProvider);
    state = repo.startDailyChallenge(date);
  }

  void startPracticeGame({int housesCount = 5, int categoriesCount = 6}) {
    state = state.copyWith(isLoading: true);
    final repo = ref.read(gameRepositoryProvider);
    state = repo.startNewGame(housesCount: housesCount, categoriesCount: categoriesCount);
  }

  void updateAssignment(String house, String category, String value) {
    if (state.isVictory) return;

    final newUserSolution = Map<String, Map<String, String>>.from(
      state.userSolution.map((k, v) => MapEntry(k, Map<String, String>.from(v)))
    );
    if (value != '-') {
      for (var otherHouse in newUserSolution.keys) {
        if (otherHouse != house && newUserSolution[otherHouse]?[category] == value) {
          newUserSolution[otherHouse]![category] = '-';
        }
      }
    }
    newUserSolution[house]![category] = value;

    final repo = ref.read(gameRepositoryProvider);
    var updatedState = state.copyWith(userSolution: newUserSolution);

    state = updatedState;
    repo.saveGame(state);

    final settings = ref.read(settingsNotifierProvider);
    if (settings.autoCheckSolution) {
      checkSolution();
    }
  }

  bool checkSolution() {
    final repo = ref.read(gameRepositoryProvider);
    if (repo.verifyVictory(state)) {
      var updatedState = state.copyWith(isVictory: true);
      if (updatedState.gameType == 'level' && updatedState.levelNumber != null) {
        repo.storageService.markLevelCompleted(updatedState.levelNumber!);
        final currentL = repo.storageService.getCurrentLevel();
        if (updatedState.levelNumber == currentL) {
          repo.storageService.setCurrentLevel(currentL + 1);
        }
      } else if (updatedState.gameType == 'daily' && updatedState.dailyDate != null) {
        repo.storageService.markDailyCompleted(updatedState.dailyDate!);
      }
      state = updatedState;
      repo.saveGame(state);
      return true;
    }
    return false;
  }
}

class SettingsState {
  final bool moveCrossedCluesToBottom;
  final bool autoCheckSolution;

  const SettingsState({
    this.moveCrossedCluesToBottom = true,
    this.autoCheckSolution = false,
  });

  SettingsState copyWith({
    bool? moveCrossedCluesToBottom,
    bool? autoCheckSolution,
  }) {
    return SettingsState(
      moveCrossedCluesToBottom: moveCrossedCluesToBottom ?? this.moveCrossedCluesToBottom,
      autoCheckSolution: autoCheckSolution ?? this.autoCheckSolution,
    );
  }
}

@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  @override
  SettingsState build() {
    final storage = ref.watch(gameStorageServiceProvider);
    return SettingsState(
      moveCrossedCluesToBottom: storage.getMoveCrossedCluesToBottom(),
      autoCheckSolution: storage.getAutoCheckSolution(),
    );
  }

  Future<void> setMoveCrossedCluesToBottom(bool value) async {
    final storage = ref.read(gameStorageServiceProvider);
    await storage.setMoveCrossedCluesToBottom(value);
    state = state.copyWith(moveCrossedCluesToBottom: value);
  }

  Future<void> setAutoCheckSolution(bool value) async {
    final storage = ref.read(gameStorageServiceProvider);
    await storage.setAutoCheckSolution(value);
    state = state.copyWith(autoCheckSolution: value);
  }
}

@riverpod
Map<String, dynamic> userProgress(UserProgressRef ref) {
  final repo = ref.watch(gameRepositoryProvider);
  ref.watch(gameNotifierProvider);
  return {
    'currentLevel': repo.storageService.getCurrentLevel(),
    'completedLevels': repo.storageService.getCompletedLevels(),
    'completedDailies': repo.storageService.getCompletedDailies(),
  };
}
