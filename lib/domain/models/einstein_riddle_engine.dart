import 'dart:math';
import 'package:hive/hive.dart';

part 'einstein_riddle_engine.g.dart';

@HiveType(typeId: 0)
class EinsteinRiddleEngine {
  final Random _random = Random();

  static const List<String> _colors = ['Red', 'Green', 'Blue', 'Yellow', 'White'];
  static const List<String> _nationalities = ['Brit', 'Swede', 'Dane', 'Norwegian', 'German'];
  static const List<String> _drinks = ['Tea', 'Coffee', 'Milk', 'Beer', 'Water'];
  static const List<String> _pets = ['Dog', 'Bird', 'Cat', 'Horse', 'Fish'];
  static const List<String> _cigars = ['Pall Mall', 'Dunhill', 'Blue Master', 'Prince', 'Blends'];

  Map<String, dynamic> generatePuzzle({int housesCount = 5, int categoriesCount = 6, int? seed}) {
    final rand = seed != null ? Random(seed) : _random;
    List<Map<String, String>> solution;
    List<Clue> clues;

    final availableCategories = ['Color', 'Nationality', 'Drink', 'Pet', 'Cigar'];
    final categories = availableCategories.sublist(0, categoriesCount - 1);

    do {
      solution = _generateRandomSolution(housesCount, categories, rand);
      clues = _generateSolvableClues(solution, housesCount, categories, rand);
    } while (clues.isEmpty);

    final houses = List.generate(housesCount, (i) => (i + 1).toString());
    final options = {
      'House': houses,
      if (categories.contains('Color')) 'Color': List<String>.from(_colors.sublist(0, housesCount))..shuffle(rand),
      if (categories.contains('Nationality')) 'Nationality': List<String>.from(_nationalities.sublist(0, housesCount))..shuffle(rand),
      if (categories.contains('Drink')) 'Drink': List<String>.from(_drinks.sublist(0, housesCount))..shuffle(rand),
      if (categories.contains('Pet')) 'Pet': List<String>.from(_pets.sublist(0, housesCount))..shuffle(rand),
      if (categories.contains('Cigar')) 'Cigar': List<String>.from(_cigars.sublist(0, housesCount))..shuffle(rand),
    };

    final mappedSolution = <String, Map<String, String>>{};
    for (var i = 0; i < housesCount; i++) {
      mappedSolution[(i + 1).toString()] = {
        for (var cat in categories) cat: solution[i][cat]!,
      };
    }

    return {
      'categories': ['House', ...categories],
      'options': options,
      'clues': clues.map((c) => c.text).toList(),
      'solution': mappedSolution,
    };
  }

  List<Map<String, String>> _generateRandomSolution(int housesCount, List<String> categories, Random rand) {
    final colors = List<String>.from(_colors.sublist(0, housesCount))..shuffle(rand);
    final nationalities = List<String>.from(_nationalities.sublist(0, housesCount))..shuffle(rand);
    final drinks = List<String>.from(_drinks.sublist(0, housesCount))..shuffle(rand);
    final pets = List<String>.from(_pets.sublist(0, housesCount))..shuffle(rand);
    final cigars = List<String>.from(_cigars.sublist(0, housesCount))..shuffle(rand);

    return List.generate(housesCount, (i) => {
      if (categories.contains('Color')) 'Color': colors[i],
      if (categories.contains('Nationality')) 'Nationality': nationalities[i],
      if (categories.contains('Drink')) 'Drink': drinks[i],
      if (categories.contains('Pet')) 'Pet': pets[i],
      if (categories.contains('Cigar')) 'Cigar': cigars[i],
    });
  }

  List<Clue> _generateSolvableClues(List<Map<String, String>> solution, int housesCount, List<String> categories, Random rand) {
    final allClues = <Clue>[];

    for (var i = 0; i < categories.length; i++) {
      for (var j = i + 1; j < categories.length; j++) {
        final catA = categories[i];
        final catB = categories[j];
        for (var h = 0; h < housesCount; h++) {
          final valA = solution[h][catA]!;
          final valB = solution[h][catB]!;
          allClues.add(Clue(_formatClue(housesCount, catA, valA, catB, valB, ClueType.sameHouse), [catA, valA, catB, valB], ClueType.sameHouse));
        }
      }
    }

    for (var cat in categories) {
      for (var h = 0; h < housesCount; h++) {
        final val = solution[h][cat]!;
        allClues.add(Clue(_formatClue(housesCount, cat, val, 'House', (h + 1).toString(), ClueType.fixedHouse), [cat, val, 'House', (h + 1).toString()], ClueType.fixedHouse));
      }
    }

    for (var i = 0; i < categories.length; i++) {
      for (var j = 0; j < categories.length; j++) {
        final catA = categories[i];
        final catB = categories[j];
        
        for (var h = 0; h < housesCount - 1; h++) {
          final valA = solution[h][catA]!;
          final valB = solution[h+1][catB]!;
          allClues.add(Clue(_formatClue(housesCount, catA, valA, catB, valB, ClueType.leftOf), [catA, valA, catB, valB], ClueType.leftOf));
        }

        for (var h = 0; h < housesCount - 1; h++) {
          final valA = solution[h][catA]!;
          final valB = solution[h+1][catB]!;
          allClues.add(Clue(_formatClue(housesCount, catA, valA, catB, valB, ClueType.nextTo), [catA, valA, catB, valB], ClueType.nextTo));
          allClues.add(Clue(_formatClue(housesCount, catB, valB, catA, valA, ClueType.nextTo), [catB, valB, catA, valA], ClueType.nextTo));
        }
      }
    }

    allClues.shuffle(rand);

    final selectedClues = <Clue>[];
    final solver = EinsteinSolver(housesCount, categories);

    for (var clue in allClues) {
      selectedClues.add(clue);
      if (solver.hasUniqueSolution(selectedClues)) {
        break;
      }
    }

    if (!solver.hasUniqueSolution(selectedClues)) return [];

    final minimized = List<Clue>.from(selectedClues);
    for (var i = minimized.length - 1; i >= 0; i--) {
      final temp = List<Clue>.from(minimized)..removeAt(i);
      if (solver.hasUniqueSolution(temp)) {
        minimized.removeAt(i);
      }
    }

    return minimized;
  }

  String _formatClue(int housesCount, String catA, String valA, String catB, String valB, ClueType type) {
    switch (type) {
      case ClueType.sameHouse:
        final order = ['Nationality', 'Drink', 'Cigar', 'Pet', 'Color'];
        String c1 = catA, v1 = valA, c2 = catB, v2 = valB;
        if (order.indexOf(catA) > order.indexOf(catB)) {
          c1 = catB; v1 = valB; c2 = catA; v2 = valA;
        }

        if (c1 == 'Nationality') {
          if (c2 == 'Drink') return "The $v1 drinks $v2.";
          if (c2 == 'Cigar') return "The $v1 smokes $v2.";
          if (c2 == 'Pet') return "The $v1 keeps ${_petPlural(v2)}.";
          if (c2 == 'Color') return "The $v1 lives in the $v2 house.";
        }
        if (c1 == 'Drink') {
          if (c2 == 'Cigar') return "The $v1 drinker smokes $v2.";
          if (c2 == 'Pet') return "The $v1 drinker keeps ${_petPlural(v2)}.";
          if (c2 == 'Color') return "The $v1 drinker lives in the $v2 house.";
        }
        if (c1 == 'Cigar') {
          if (c2 == 'Pet') return "The $v1 smoker keeps ${_petPlural(v2)}.";
          if (c2 == 'Color') return "The $v1 smoker lives in the $v2 house.";
        }
        if (c1 == 'Pet') {
          if (c2 == 'Color') return "The owner of the ${_petPlural(v1)} lives in the $v2 house.";
        }
        return "The $v1 and the $v2 are in the same house.";

      case ClueType.fixedHouse:
        if (catA == 'Nationality') {
            if (valB == '1') return "The $valA lives in the first house.";
            final middleHouse = (housesCount % 2 != 0) ? ((housesCount + 1) ~/ 2).toString() : null;
            if (middleHouse != null && valB == middleHouse) return "The $valA lives in the middle house.";
            return "The $valA lives in house $valB.";
        }
        if (catA == 'Drink') return "The $valA drinker lives in house $valB.";
        if (catA == 'Cigar') return "The $valA smoker lives in house $valB.";
        if (catA == 'Pet') return "The owner of the ${_petPlural(valA)} lives in house $valB.";
        if (catA == 'Color') return "The resident of the $valA house lives in house $valB.";
        return "The occupant of house $valB is the $valA.";

      case ClueType.leftOf:
        String p1 = _propertyDesc(catA, valA);
        String p2 = _propertyDesc(catB, valB);
        return "The $p1 lives immediately to the left of the $p2.";

      case ClueType.nextTo:
        String p1 = _propertyDesc(catA, valA);
        String p2 = _propertyDesc(catB, valB);
        return "The $p1 lives next to the $p2.";
    }
  }

  String _petPlural(String pet) {
    if (pet == 'Dog') return 'dogs';
    if (pet == 'Bird') return 'birds';
    if (pet == 'Cat') return 'cats';
    if (pet == 'Horse') return 'horses';
    if (pet == 'Fish') return 'fish';
    return pet;
  }

  String _propertyDesc(String cat, String val) {
    if (cat == 'Color') return "resident of the $val house";
    if (cat == 'Nationality') return val;
    if (cat == 'Drink') return "$val drinker";
    if (cat == 'Cigar') return "$val smoker";
    if (cat == 'Pet') return "owner of the ${_petPlural(val)}";
    return val;
  }

  bool checkVictory(Map<String, Map<String, String>> userSolution, Map<String, Map<String, String>> actualSolution) {
    for (var house in actualSolution.keys) {
      if (!userSolution.containsKey(house)) return false;
      var userHouse = userSolution[house]!;
      var actualHouse = actualSolution[house]!;
      for (var category in actualHouse.keys) {
        if (userHouse[category] != actualHouse[category]) return false;
      }
    }
    return true;
  }
}

@HiveType(typeId: 1)
enum ClueType {
  @HiveField(0)
  sameHouse,
  @HiveField(1)
  leftOf,
  @HiveField(2)
  nextTo,
  @HiveField(3)
  fixedHouse
}

@HiveType(typeId: 2)
class Clue {
  @HiveField(0)
  final String text;
  @HiveField(1)
  final ClueType type;
  @HiveField(2)
  final List<String> data;
  
  Clue(this.text, this.data, this.type);
}

class EinsteinSolver {
  final int housesCount;
  final List<String> categories;
  
  EinsteinSolver(this.housesCount, this.categories);

  bool hasUniqueSolution(List<Clue> clues) {
    int solutions = 0;
    
    final grid = List.generate(housesCount, (_) => List.filled(categories.length, -1));
    
    final catIdx = <String, int>{};
    for (var i = 0; i < categories.length; i++) {
      catIdx[categories[i]] = i;
    }
    
    final constraints = clues.map((c) {
      if (c.type == ClueType.fixedHouse) {
        return _Constraint(
          catIdx[c.data[0]]!,
          _valIdx(c.data[0], c.data[1]),
          -1,
          -1,
          ClueType.fixedHouse,
          hB: int.parse(c.data[3]) - 1,
        );
      } else {
        return _Constraint(
          catIdx[c.data[0]]!,
          _valIdx(c.data[0], c.data[1]),
          catIdx[c.data[2]]!,
          _valIdx(c.data[2], c.data[3]),
          c.type,
        );
      }
    }).toList();

    void solve(int h, int c) {
      if (solutions > 1) return;
      if (h == housesCount) {
        solutions++;
        return;
      }

      int nextH = h, nextC = c + 1;
      if (nextC == categories.length) {
        nextH = h + 1;
        nextC = 0;
      }

      for (int v = 0; v < housesCount; v++) {
        bool alreadyUsed = false;
        for (int i = 0; i < h; i++) {
          if (grid[i][c] == v) {
            alreadyUsed = true;
            break;
          }
        }
        if (alreadyUsed) continue;

        grid[h][c] = v;
        if (_isPartiallyValid(grid, h, c, constraints)) {
          solve(nextH, nextC);
        }
        grid[h][c] = -1;
      }
    }

    solve(0, 0);
    return solutions == 1;
  }

  int _valIdx(String category, String value) {
    if (category == 'Color') return EinsteinRiddleEngine._colors.indexOf(value);
    if (category == 'Nationality') return EinsteinRiddleEngine._nationalities.indexOf(value);
    if (category == 'Drink') return EinsteinRiddleEngine._drinks.indexOf(value);
    if (category == 'Pet') return EinsteinRiddleEngine._pets.indexOf(value);
    if (category == 'Cigar') return EinsteinRiddleEngine._cigars.indexOf(value);
    return -1;
  }

  bool _isPartiallyValid(List<List<int>> grid, int lastH, int lastC, List<_Constraint> constraints) {
    for (var con in constraints) {
      if (con.type == ClueType.fixedHouse) {
        if (grid[con.hB][con.catA] != -1 && grid[con.hB][con.catA] != con.valA) return false;
        for (int i = 0; i < housesCount; i++) {
          if (grid[i][con.catA] == con.valA && i != con.hB) return false;
        }
      } else if (con.type == ClueType.sameHouse) {
        for (int i = 0; i < housesCount; i++) {
          final vA = grid[i][con.catA];
          final vB = grid[i][con.catB];
          if (vA != -1 && vB != -1) {
            if (vA == con.valA && vB != con.valB) return false;
            if (vA != con.valA && vB == con.valB) return false;
          }
        }
      } else if (con.type == ClueType.leftOf) {
        int posA = -1, posB = -1;
        for (int i = 0; i < housesCount; i++) {
          if (grid[i][con.catA] == con.valA) posA = i;
          if (grid[i][con.catB] == con.valB) posB = i;
        }
        if (posA != -1 && posB != -1 && posA != posB - 1) return false;
        if (posA == housesCount - 1) return false;
        if (posB == 0) return false;
        
        if (posA != -1 && posA < housesCount - 1) {
            final nextValB = grid[posA + 1][con.catB];
            if (nextValB != -1 && nextValB != con.valB) return false;
        }
        if (posB != -1 && posB > 0) {
            final prevValA = grid[posB - 1][con.catA];
            if (prevValA != -1 && prevValA != con.valA) return false;
        }
      } else if (con.type == ClueType.nextTo) {
        int posA = -1, posB = -1;
        for (int i = 0; i < housesCount; i++) {
          if (grid[i][con.catA] == con.valA) posA = i;
          if (grid[i][con.catB] == con.valB) posB = i;
        }
        if (posA != -1 && posB != -1 && (posA - posB).abs() != 1) return false;
        
        if (posA != -1) {
            bool leftPossible = posA > 0 && (grid[posA - 1][con.catB] == -1 || grid[posA - 1][con.catB] == con.valB);
            bool rightPossible = posA < housesCount - 1 && (grid[posA + 1][con.catB] == -1 || grid[posA + 1][con.catB] == con.valB);
            if (!leftPossible && !rightPossible) return false;
        }
        if (posB != -1) {
            bool leftPossible = posB > 0 && (grid[posB - 1][con.catA] == -1 || grid[posB - 1][con.catA] == con.valA);
            bool rightPossible = posB < housesCount - 1 && (grid[posB + 1][con.catA] == -1 || grid[posB + 1][con.catA] == con.valA);
            if (!leftPossible && !rightPossible) return false;
        }
      }
    }
    return true;
  }
}

class _Constraint {
  final int catA, valA, catB, valB, hB;
  final ClueType type;
  _Constraint(this.catA, this.valA, this.catB, this.valB, this.type, {this.hB = -1});
}
