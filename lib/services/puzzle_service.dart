import 'dart:developer' as developer;
import '../models/chess_puzzle.dart';
import '../models/chess_board.dart';
import '../models/position.dart';
import '../database/database_helper.dart';

class PuzzleService {
  static final _db = DatabaseHelper.instance;

  static Future<List<ChessPuzzle>> loadPuzzles() async {
    try {
      final puzzleMaps = await _db.getAllPuzzles();
      print('PuzzleService: Loaded ${puzzleMaps.length} puzzle maps');

      if (puzzleMaps.isEmpty) {
        print('WARNING: No puzzles in database!');
      } else {
        print('First puzzle: ${puzzleMaps.first}');
      }

      return puzzleMaps.map((map) => _puzzleFromMap(map)).toList();
    } catch (e) {
      print('ERROR in loadPuzzles: $e');
      developer.log('Error loading puzzles: $e');
      return [];
    }
  }
  static Future<List<ChessPuzzle>> getPuzzlesByDifficulty(PuzzleDifficulty difficulty) async {
    try {
      final puzzleMaps = await _db.getPuzzlesByDifficulty(difficulty.name);
      return puzzleMaps.map((map) => _puzzleFromMap(map)).toList();
    } catch (e) {
      developer.log('Error: $e');
      return [];
    }
  }

  static Future<List<ChessPuzzle>> getPuzzlesFromSet(String setName) async {
    return await loadPuzzles();
  }

  static Future<List<ChessPuzzle>> getPuzzlesByTier(int tier) async {
    try {
      final puzzleMaps = await _db.getPuzzlesByTier(tier);
      return puzzleMaps.map((map) => _puzzleFromMap(map)).toList();
    } catch (e) {
      developer.log('Error: $e');
      return [];
    }
  }

  static ChessPuzzle _puzzleFromMap(Map<String, dynamic> map) {
    return ChessPuzzle(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      fenPosition: map['fenPosition'],
      solution: (map['solution'] as String).split(','), // Store as comma-separated
      difficulty: _parseDifficulty(map['difficulty']),
      theme: map['theme'],
      movesToMate: map['movesToMate'],
      playerColor: map['playerColor'] == 'white' ? PieceColor.white : PieceColor.black,
      hints: (map['hints'] as String).split('|'), // Store with | separator
    );
  }

  static PuzzleDifficulty _parseDifficulty(String diff) {
    switch (diff) {
      case 'easy': return PuzzleDifficulty.easy;
      case 'medium': return PuzzleDifficulty.medium;
      case 'hard': return PuzzleDifficulty.hard;
      case 'expert': return PuzzleDifficulty.expert;
      default: return PuzzleDifficulty.easy;
    }
  }

  static Future<void> completePuzzle(String puzzleId, Duration timeSpent, List<String> moves) async {
    await _db.saveProgress(puzzleId, true, false, 1, timeSpent.inSeconds);
  }

  static Future<void> skipPuzzle(String puzzleId) async {
    await _db.saveProgress(puzzleId, false, true, 0, 0);
  }

  static Future<int> getCompletedCount() async {
    return await _db.getCompletedCount();
  }

  static String getHint(ChessPuzzle puzzle, int moveIndex) {
    if (moveIndex >= 0 && moveIndex < puzzle.hints.length) {
      return puzzle.hints[moveIndex];
    }
    return puzzle.hints.isNotEmpty ? puzzle.hints[0] : 'Find the best move.';
  }
}