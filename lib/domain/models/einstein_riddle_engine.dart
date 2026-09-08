import 'dart:math';
import 'package:hive/hive.dart';

part 'einstein_riddle_engine.g.dart';

@HiveType(typeId: 0)
class EinsteinRiddleEngine {
  final Random _random = Random();

  static const List<Map<String, dynamic>> _themes = [
    {
      'name': 'Classic',
      'categories': {
        'Nationality': ['Brit', 'Swede', 'Dane', 'Norwegian', 'German'],
        'Color': ['Red', 'Green', 'Blue', 'Yellow', 'White'],
        'Drink': ['Tea', 'Coffee', 'Milk', 'Juice', 'Water'],
        'Pet': ['Dog', 'Bird', 'Cat', 'Horse', 'Fish'],
        'Hobby': ['Painting', 'Violin', 'Chess', 'Gardening', 'Reading'],
      }
    },
    {
      'name': 'Detective Manor',
      'categories': {
        'Suspect': ['Colonel', 'Professor', 'Duchess', 'Butler', 'Detective'],
        'Color': ['Crimson', 'Emerald', 'Sapphire', 'Amber', 'Violet'],
        'Weapon': ['Dagger', 'Revolver', 'Rope', 'Wrench', 'Candlestick'],
        'Motive': ['Jealousy', 'Greed', 'Revenge', 'Blackmail', 'Secret'],
        'Evidence': ['Fingerprint', 'Letter', 'Footprint', 'Watch', 'Key'],
      }
    },
    {
      'name': 'Fantasy Realm',
      'categories': {
        'Hero': ['Wizard', 'Paladin', 'Ranger', 'Rogue', 'Druid'],
        'Race': ['Elf', 'Dwarf', 'Human', 'Orc', 'Gnome'],
        'Familiar': ['Owl', 'Wolf', 'Dragon', 'Raven', 'Fox'],
        'Artifact': ['Staff', 'Crystal', 'Ring', 'Amulet', 'Tome'],
        'Element': ['Fire', 'Frost', 'Lightning', 'Shadow', 'Nature'],
      }
    },
    {
      'name': 'Cosmic Expedition',
      'categories': {
        'Astronaut': ['Orion', 'Nova', 'Atlas', 'Vega', 'Phoenix'],
        'Planet': ['Mars', 'Jupiter', 'Saturn', 'Neptune', 'Kepler'],
        'Role': ['Pilot', 'Engineer', 'Scientist', 'Medic', 'Commander'],
        'Device': ['Scanner', 'Beacon', 'Laser', 'Terminal', 'Drone'],
        'Mission': ['Survey', 'Rescue', 'Mining', 'Defense', 'Research'],
      }
    },
    {
      'name': 'Harbor Town',
      'categories': {
        'Resident': ['Alice', 'Benjamin', 'Clara', 'Daniel', 'Emma'],
        'Profession': ['Baker', 'Sailor', 'Florist', 'Blacksmith', 'Artist'],
        'Vehicle': ['Bicycle', 'Boat', 'Scooter', 'Cart', 'Motorcycle'],
        'Dish': ['Apple Pie', 'Stew', 'Roast', 'Seafood', 'Pancakes'],
        'Flower': ['Rose', 'Tulip', 'Sunflower', 'Orchid', 'Lily'],
      }
    },
  ];

  Map<String, dynamic> generatePuzzle({
    int housesCount = 5,
    int categoriesCount = 6,
    int? seed,
  }) {
    final rand = seed != null ? Random(seed) : _random;
    final themeIndex = rand.nextInt(_themes.length);
    final theme = _themes[themeIndex];
    final themeCats = theme['categories'] as Map<String, List<String>>;

    final availableCatKeys = themeCats.keys.toList();
    final selectedCatKeys = availableCatKeys.sublist(0, min(categoriesCount - 1, availableCatKeys.length));

    final options = <String, List<String>>{
      'House': List.generate(housesCount, (i) => (i + 1).toString()),
    };

    for (var cat in selectedCatKeys) {
      final pool = themeCats[cat]!;
      options[cat] = List<String>.from(pool.sublist(0, min(housesCount, pool.length)))..shuffle(rand);
    }

    final categories = ['House', ...selectedCatKeys];

    List<Map<String, String>> solution;
    List<Clue> clues;

    int attempts = 0;
    do {
      attempts++;
      solution = _generateRandomSolution(housesCount, selectedCatKeys, options, rand);
      clues = _generateSolvableClues(solution, housesCount, selectedCatKeys, options, rand);
    } while (clues.isEmpty && attempts < 50);

    final mappedSolution = <String, Map<String, String>>{};
    for (var i = 0; i < housesCount; i++) {
      mappedSolution[(i + 1).toString()] = {
        for (var cat in selectedCatKeys) cat: solution[i][cat]!,
      };
    }

    return {
      'categories': categories,
      'options': options,
      'clues': clues.map((c) => c.text).toList(),
      'solution': mappedSolution,
    };
  }

  List<Map<String, String>> _generateRandomSolution(
    int housesCount,
    List<String> categories,
    Map<String, List<String>> options,
    Random rand,
  ) {
    final shuffledPerCat = <String, List<String>>{};
    for (var cat in categories) {
      shuffledPerCat[cat] = List<String>.from(options[cat]!)..shuffle(rand);
    }

    return List.generate(housesCount, (i) => {
      for (var cat in categories) cat: shuffledPerCat[cat]![i],
    });
  }

  List<Clue> _generateSolvableClues(
    List<Map<String, String>> solution,
    int housesCount,
    List<String> categories,
    Map<String, List<String>> options,
    Random rand,
  ) {
    final anchorClues = <Clue>[];
    final relationalClues = <Clue>[];
    final complexClues = <Clue>[];

    for (var cat in categories) {
      for (var h = 0; h < housesCount; h++) {
        final val = solution[h][cat]!;
        anchorClues.add(Clue(
          _formatClue(housesCount, cat, val, 'House', (h + 1).toString(), ClueType.fixedHouse, rand),
          [cat, val, 'House', (h + 1).toString()],
          ClueType.fixedHouse,
        ));

        if (h == 0 || h == housesCount - 1) {
          anchorClues.add(Clue(
            _formatClue(housesCount, cat, val, '', '', ClueType.atEnd, rand),
            [cat, val],
            ClueType.atEnd,
          ));
        }

        if (housesCount >= 4) {
          final wrongH = (h + 1) % housesCount;
          relationalClues.add(Clue(
            _formatClue(housesCount, cat, val, 'House', (wrongH + 1).toString(), ClueType.notFixedHouse, rand),
            [cat, val, 'House', (wrongH + 1).toString()],
            ClueType.notFixedHouse,
          ));
        }
      }
    }

    for (var i = 0; i < categories.length; i++) {
      for (var j = i + 1; j < categories.length; j++) {
        final catA = categories[i];
        final catB = categories[j];
        for (var h = 0; h < housesCount; h++) {
          final valA = solution[h][catA]!;
          final valB = solution[h][catB]!;
          relationalClues.add(Clue(
            _formatClue(housesCount, catA, valA, catB, valB, ClueType.sameHouse, rand),
            [catA, valA, catB, valB],
            ClueType.sameHouse,
          ));

          final otherH = (h + 1) % housesCount;
          final wrongValB = solution[otherH][catB]!;
          complexClues.add(Clue(
            _formatClue(housesCount, catA, valA, catB, wrongValB, ClueType.notSameHouse, rand),
            [catA, valA, catB, wrongValB],
            ClueType.notSameHouse,
          ));
        }
      }
    }

    for (var i = 0; i < categories.length; i++) {
      for (var j = 0; j < categories.length; j++) {
        final catA = categories[i];
        final catB = categories[j];

        for (var h = 0; h < housesCount - 1; h++) {
          final valA = solution[h][catA]!;
          final valB = solution[h + 1][catB]!;
          relationalClues.add(Clue(
            _formatClue(housesCount, catA, valA, catB, valB, ClueType.leftOf, rand),
            [catA, valA, catB, valB],
            ClueType.leftOf,
          ));
        }

        for (var h = 0; h < housesCount - 1; h++) {
          final valA = solution[h][catA]!;
          final valB = solution[h + 1][catB]!;
          relationalClues.add(Clue(
            _formatClue(housesCount, catA, valA, catB, valB, ClueType.nextTo, rand),
            [catA, valA, catB, valB],
            ClueType.nextTo,
          ));
          relationalClues.add(Clue(
            _formatClue(housesCount, catB, valB, catA, valA, ClueType.nextTo, rand),
            [catB, valB, catA, valA],
            ClueType.nextTo,
          ));
        }

        for (var hA = 0; hA < housesCount - 2; hA++) {
          for (var hB = hA + 2; hB < housesCount; hB++) {
            final valA = solution[hA][catA]!;
            final valB = solution[hB][catB]!;
            complexClues.add(Clue(
              _formatClue(housesCount, catA, valA, catB, valB, ClueType.somewhereLeftOf, rand),
              [catA, valA, catB, valB],
              ClueType.somewhereLeftOf,
            ));
          }
        }
      }
    }

    if (housesCount >= 4 && categories.length >= 2) {
      for (var h = 1; h < housesCount - 1; h++) {
        final catA = categories[0];
        final catB = categories[min(1, categories.length - 1)];
        final catC = categories[min(2, categories.length - 1)];
        final valA = solution[h][catA]!;
        final valB = solution[h - 1][catB]!;
        final valC = solution[h + 1][catC]!;

        complexClues.add(Clue(
          _formatClue(housesCount, catA, valA, catB, valB, ClueType.between, rand, catC: catC, valC: valC),
          [catA, valA, catB, valB, catC, valC],
          ClueType.between,
        ));
      }
    }

    anchorClues.shuffle(rand);
    relationalClues.shuffle(rand);
    complexClues.shuffle(rand);

    final isEasy = housesCount <= 3 || (housesCount == 4 && categories.length <= 3);
    final isMedium = housesCount == 4 || (housesCount == 5 && categories.length <= 4);

    final candidateClues = <Clue>[];
    if (anchorClues.isNotEmpty) {
      candidateClues.add(anchorClues.removeLast());
      if (isEasy && anchorClues.isNotEmpty) {
        candidateClues.add(anchorClues.removeLast());
      }
    }

    if (isEasy) {
      candidateClues.addAll(relationalClues);
      candidateClues.addAll(anchorClues);
      candidateClues.addAll(complexClues);
    } else if (isMedium) {
      candidateClues.addAll(relationalClues);
      candidateClues.addAll(complexClues);
      candidateClues.addAll(anchorClues);
    } else {
      candidateClues.addAll(complexClues);
      candidateClues.addAll(relationalClues);
      candidateClues.addAll(anchorClues);
    }

    final solver = EinsteinSolver(housesCount, categories, options);
    final selectedClues = <Clue>[];

    final minInitialClues = (categories.length - 1) + (housesCount - 2);
    int idx = 0;
    while (idx < minInitialClues && idx < candidateClues.length) {
      selectedClues.add(candidateClues[idx++]);
    }

    while (idx < candidateClues.length) {
      if (solver.hasUniqueSolution(selectedClues)) {
        break;
      }
      selectedClues.add(candidateClues[idx++]);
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

  String _entity(String cat, String val, {bool start = false}) {
    String phrase;
    switch (cat) {
      case 'Resident':
      case 'Astronaut':
      case 'Planet':
        phrase = val;
        break;
      case 'Color':
        phrase = 'the $val house';
        break;
      case 'Drink':
        phrase = 'the $val drinker';
        break;
      case 'Pet':
        phrase = 'the $val owner';
        break;
      case 'Hobby':
        phrase = 'the $val enthusiast';
        break;
      case 'Motive':
        phrase = 'the $val motive';
        break;
      case 'Evidence':
        phrase = 'the $val evidence';
        break;
      case 'Familiar':
        phrase = 'the $val familiar';
        break;
      case 'Element':
        phrase = 'the $val element';
        break;
      case 'Mission':
        phrase = 'the $val mission';
        break;
      case 'Dish':
        phrase = 'the $val dish';
        break;
      case 'House':
        return 'House $val';
      default:
        phrase = 'the $val';
    }
    if (start && phrase.startsWith('the ')) {
      return 'The ${phrase.substring(4)}';
    }
    return phrase;
  }

  String _formatClue(
    int housesCount,
    String catA,
    String valA,
    String catB,
    String valB,
    ClueType type,
    Random rand, {
    String? catC,
    String? valC,
  }) {
    switch (type) {
      case ClueType.sameHouse:
        if (catB == 'Color') {
          return "${_entity(catA, valA, start: true)} is in ${_entity(catB, valB)}.";
        }
        if (catA == 'Color') {
          return "${_entity(catB, valB, start: true)} is in ${_entity(catA, valA)}.";
        }
        return "${_entity(catA, valA, start: true)} is in the same house as ${_entity(catB, valB)}.";

      case ClueType.notSameHouse:
        if (catB == 'Color') {
          return "${_entity(catA, valA, start: true)} is not in ${_entity(catB, valB)}.";
        }
        if (catA == 'Color') {
          return "${_entity(catB, valB, start: true)} is not in ${_entity(catA, valA)}.";
        }
        return "${_entity(catA, valA, start: true)} is not in the same house as ${_entity(catB, valB)}.";

      case ClueType.fixedHouse:
        final middleHouse = (housesCount % 2 != 0) ? ((housesCount + 1) ~/ 2).toString() : null;
        String position;
        if (valB == '1') {
          position = "the first house";
        } else if (valB == housesCount.toString()) {
          position = "the last house";
        } else if (middleHouse != null && valB == middleHouse) {
          position = "the middle house";
        } else {
          position = "House $valB";
        }
        if (catA == 'Color') {
          return "${_entity(catA, valA, start: true)} is $position.";
        }
        return "${_entity(catA, valA, start: true)} is in $position.";

      case ClueType.notFixedHouse:
        final middleHouse = (housesCount % 2 != 0) ? ((housesCount + 1) ~/ 2).toString() : null;
        String position;
        if (valB == '1') {
          position = "the first house";
        } else if (valB == housesCount.toString()) {
          position = "the last house";
        } else if (middleHouse != null && valB == middleHouse) {
          position = "the middle house";
        } else {
          position = "House $valB";
        }
        if (catA == 'Color') {
          return "${_entity(catA, valA, start: true)} is not $position.";
        }
        return "${_entity(catA, valA, start: true)} is not in $position.";

      case ClueType.atEnd:
        if (catA == 'Color') {
          return "${_entity(catA, valA, start: true)} is an end house (House 1 or House $housesCount).";
        }
        return "${_entity(catA, valA, start: true)} is in an end house (House 1 or House $housesCount).";

      case ClueType.leftOf:
        return "${_entity(catA, valA, start: true)} is directly to the left of ${_entity(catB, valB)}.";

      case ClueType.somewhereLeftOf:
        return "${_entity(catA, valA, start: true)} is somewhere to the left of ${_entity(catB, valB)}.";

      case ClueType.nextTo:
        return "${_entity(catA, valA, start: true)} is directly next to ${_entity(catB, valB)}.";

      case ClueType.between:
        return "${_entity(catA, valA, start: true)} is between ${_entity(catB, valB)} and ${_entity(catC!, valC!)}.";
    }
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
  fixedHouse,
  @HiveField(4)
  notSameHouse,
  @HiveField(5)
  somewhereLeftOf,
  @HiveField(6)
  between,
  @HiveField(7)
  atEnd,
  @HiveField(8)
  notFixedHouse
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
  final Map<String, List<String>> options;

  static final Map<int, List<List<int>>> _permsCache = {
    3: _generatePerms(3),
    4: _generatePerms(4),
    5: _generatePerms(5),
  };

  static List<List<int>> _generatePerms(int n) {
    final result = <List<int>>[];
    void permute(List<int> arr, int k) {
      if (k == n) {
        result.add(List<int>.from(arr));
        return;
      }
      for (int i = k; i < n; i++) {
        final t = arr[k];
        arr[k] = arr[i];
        arr[i] = t;
        permute(arr, k + 1);
        final t2 = arr[k];
        arr[k] = arr[i];
        arr[i] = t2;
      }
    }
    permute(List.generate(n, (i) => i), 0);
    return result;
  }

  EinsteinSolver(this.housesCount, this.categories, this.options);

  bool hasUniqueSolution(List<Clue> clues) {
    final nonHouseCats = categories.where((c) => c != 'House').toList();
    final numCats = nonHouseCats.length;
    final catIdx = <String, int>{};
    for (var i = 0; i < numCats; i++) {
      catIdx[nonHouseCats[i]] = i;
    }

    final unary = List.generate(numCats, (_) => <_Constraint>[]);
    final binary = List.generate(numCats, (_) => List.generate(numCats, (_) => <_Constraint>[]));
    final ternary = List.generate(numCats, (_) => <_Constraint>[]);

    for (var c in clues) {
      if (c.type == ClueType.fixedHouse || c.type == ClueType.notFixedHouse) {
        final cA = catIdx[c.data[0]] ?? -1;
        final vA = options[c.data[0]]?.indexOf(c.data[1]) ?? -1;
        final hB = int.parse(c.data[3]) - 1;
        if (cA != -1 && vA != -1) {
          unary[cA].add(_Constraint(cA, vA, -1, -1, c.type, hB: hB));
        }
      } else if (c.type == ClueType.atEnd) {
        final cA = catIdx[c.data[0]] ?? -1;
        final vA = options[c.data[0]]?.indexOf(c.data[1]) ?? -1;
        if (cA != -1 && vA != -1) {
          unary[cA].add(_Constraint(cA, vA, -1, -1, c.type));
        }
      } else if (c.type == ClueType.between) {
        final cA = catIdx[c.data[0]] ?? -1;
        final vA = options[c.data[0]]?.indexOf(c.data[1]) ?? -1;
        final cB = catIdx[c.data[2]] ?? -1;
        final vB = options[c.data[2]]?.indexOf(c.data[3]) ?? -1;
        final cC = catIdx[c.data[4]] ?? -1;
        final vC = options[c.data[4]]?.indexOf(c.data[5]) ?? -1;

        if (cA != -1 && vA != -1 && cB != -1 && vB != -1 && cC != -1 && vC != -1) {
          final maxC = max(cA, max(cB, cC));
          ternary[maxC].add(_Constraint(cA, vA, cB, vB, c.type, catC: cC, valC: vC));
        }
      } else {
        final cA = catIdx[c.data[0]] ?? -1;
        final vA = options[c.data[0]]?.indexOf(c.data[1]) ?? -1;
        final cB = catIdx[c.data[2]] ?? -1;
        final vB = options[c.data[2]]?.indexOf(c.data[3]) ?? -1;

        if (cA != -1 && vA != -1 && cB != -1 && vB != -1 && cA != cB) {
          final maxC = max(cA, cB);
          final minC = min(cA, cB);
          binary[maxC][minC].add(_Constraint(cA, vA, cB, vB, c.type));
        }
      }
    }

    final basePerms = _permsCache[housesCount] ?? _generatePerms(housesCount);
    final candidatePerms = List.generate(numCats, (cIdx) {
      final uList = unary[cIdx];
      if (uList.isEmpty) return basePerms;
      return basePerms.where((p) {
        for (var u in uList) {
          final pos = p[u.valA];
          if (u.type == ClueType.fixedHouse) {
            if (pos != u.hB) return false;
          } else if (u.type == ClueType.notFixedHouse) {
            if (pos == u.hB) return false;
          } else if (u.type == ClueType.atEnd) {
            if (pos != 0 && pos != housesCount - 1) return false;
          }
        }
        return true;
      }).toList();
    });

    for (var perms in candidatePerms) {
      if (perms.isEmpty) return false;
    }

    int solutions = 0;
    final chosen = List<List<int>?>.filled(numCats, null);

    void search(int cIdx) {
      if (solutions > 1) return;
      if (cIdx == numCats) {
        solutions++;
        return;
      }

      final perms = candidatePerms[cIdx];
      for (var perm in perms) {
        bool valid = true;
        for (int prev = 0; prev < cIdx; prev++) {
          final bList = binary[cIdx][prev];
          if (bList.isNotEmpty) {
            final prevPerm = chosen[prev]!;
            for (var b in bList) {
              final posA = (b.catA == cIdx) ? perm[b.valA] : prevPerm[b.valA];
              final posB = (b.catB == cIdx) ? perm[b.valB] : prevPerm[b.valB];

              if (b.type == ClueType.sameHouse) {
                if (posA != posB) {
                  valid = false;
                  break;
                }
              } else if (b.type == ClueType.notSameHouse) {
                if (posA == posB) {
                  valid = false;
                  break;
                }
              } else if (b.type == ClueType.leftOf) {
                if (posA + 1 != posB) {
                  valid = false;
                  break;
                }
              } else if (b.type == ClueType.somewhereLeftOf) {
                if (posA >= posB) {
                  valid = false;
                  break;
                }
              } else if (b.type == ClueType.nextTo) {
                if ((posA - posB).abs() != 1) {
                  valid = false;
                  break;
                }
              }
            }
            if (!valid) break;
          }
        }
        if (!valid) continue;

        final tList = ternary[cIdx];
        if (tList.isNotEmpty) {
          for (var t in tList) {
            final posA = (t.catA == cIdx) ? perm[t.valA] : chosen[t.catA]![t.valA];
            final posB = (t.catB == cIdx) ? perm[t.valB] : chosen[t.catB]![t.valB];
            final posC = (t.catC == cIdx) ? perm[t.valC] : chosen[t.catC]![t.valC];

            if (!((posB < posA && posA < posC) || (posC < posA && posA < posB))) {
              valid = false;
              break;
            }
          }
          if (!valid) continue;
        }

        chosen[cIdx] = perm;
        search(cIdx + 1);
        chosen[cIdx] = null;
      }
    }

    search(0);
    return solutions == 1;
  }
}

class _Constraint {
  final int catA, valA, catB, valB, catC, valC, hB;
  final ClueType type;
  _Constraint(
    this.catA,
    this.valA,
    this.catB,
    this.valB,
    this.type, {
    this.catC = -1,
    this.valC = -1,
    this.hB = -1,
  });
}
