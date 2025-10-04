import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/chess_puzzle.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static bool _factoryInitialized = false;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    // Initialize database factory for web FIRST
    if (kIsWeb && !_factoryInitialized) {
      databaseFactory = databaseFactoryFfiWeb;
      _factoryInitialized = true;
      print('Web database factory initialized');
    }
    _database = await _initDB('chess_puzzles.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    String path;
    if (kIsWeb) {
      path = filePath;
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
    }

    print('Opening database at: $path');
    // final dbPath = await getDatabasesPath();
    // final path = join(dbPath, filePath);

    // DELETE OLD DATABASE (temporary - for development only)
    // await deleteDatabase(path);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const boolType = 'INTEGER NOT NULL'; // SQLite uses 0/1 for boolean

    await db.execute('''
      CREATE TABLE puzzles (
        id $idType,
        name $textType,
        description $textType,
        fenPosition $textType,
        solution $textType,
        difficulty $textType,
        theme $textType,
        movesToMate $intType,
        playerColor $textType,
        hints $textType,
        tier $intType
      )
    ''');

    await db.execute('''
      CREATE TABLE progress (
        puzzleId $textType,
        completed $boolType,
        skipped $boolType,
        attempts $intType,
        timeSpentSeconds $intType,
        lastAttempt $textType,
        PRIMARY KEY (puzzleId),
        FOREIGN KEY (puzzleId) REFERENCES puzzles (id)
      )
    ''');

    // Insert all puzzles on first run
    await _insertInitialPuzzles(db);
  }

  // Replace the _insertInitialPuzzles method with this complete implementation:

  Future<void> _insertInitialPuzzles(Database db) async {
    // TIER 1 - Basic Checkmates (20 puzzles)
    print('Starting puzzle insertion...');
    final tier1Puzzles = [
      {'id': 'tier1_1', 'name': 'Back Rank Mate 1', 'description': 'Deliver checkmate on the back rank.', 'fenPosition': '6k1/5ppp/8/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Back Rank Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'The king has no escape squares|Move the rook to the back rank', 'tier': 1},
      {'id': 'tier1_2', 'name': 'Queen Mate 1', 'description': 'Queen delivers mate in one.', 'fenPosition': '7k/8/6K1/8/8/8/8/7Q w - - 0 1', 'solution': 'Qh7#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Queen and king work together|Move queen next to the king', 'tier': 1},
      {'id': 'tier1_3', 'name': 'Back Rank Mate 2', 'description': 'Classic back rank checkmate.', 'fenPosition': 'r5k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1', 'solution': 'Re8#', 'difficulty': 'easy', 'theme': 'Back Rank Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'King is trapped by own pawns|Rook to the 8th rank', 'tier': 1},
      {'id': 'tier1_4', 'name': 'Queen and Rook Mate', 'description': 'Use queen and rook together.', 'fenPosition': '6k1/6pp/8/8/8/8/6Q1/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Queen controls escape squares|Rook delivers the mate', 'tier': 1},
      {'id': 'tier1_5', 'name': 'Bishop and Rook Mate', 'description': 'Coordinate bishop and rook.', 'fenPosition': '7k/6pp/5B2/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishop blocks g7|Rook to the back rank', 'tier': 1},
      {'id': 'tier1_6', 'name': 'Smothered Mate Setup', 'description': 'Knight delivers mate.', 'fenPosition': '6rk/6pp/7N/8/8/8/8/7K w - - 0 1', 'solution': 'Nf7#', 'difficulty': 'easy', 'theme': 'Smothered Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'King is trapped by own pieces|Knight can jump in', 'tier': 1},
      {'id': 'tier1_7', 'name': 'Two Rooks Mate', 'description': 'Ladder mate pattern.', 'fenPosition': '7k/8/6R1/8/8/8/8/R6K w - - 0 1', 'solution': 'Rh6#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Rooks work together|Cut off the king', 'tier': 1},
      {'id': 'tier1_8', 'name': 'Queen Mate Corner', 'description': 'Trap king in corner.', 'fenPosition': '7k/7P/6K1/8/8/8/8/7Q w - - 0 1', 'solution': 'Qh4#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'King trapped in corner|Queen controls all escape', 'tier': 1},
      {'id': 'tier1_9', 'name': 'Anastasia Mate', 'description': 'Knight and rook mate.', 'fenPosition': '5rk1/6pp/7N/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Anastasia Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Knight blocks g7 and h8|Rook to the back rank', 'tier': 1},
      {'id': 'tier1_10', 'name': 'Basic Queen Mate 2', 'description': 'Queen checkmate pattern.', 'fenPosition': '6k1/5p1p/6p1/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Control the back rank|Queen to f8', 'tier': 1},
      {'id': 'tier1_11', 'name': 'Rook and Bishop Mate 2', 'description': 'Combine rook and bishop.', 'fenPosition': '7k/5Bpp/8/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishop controls key squares|Rook delivers mate', 'tier': 1},
      {'id': 'tier1_12', 'name': 'Queen Fork Setup', 'description': 'Queen attacks king and rook.', 'fenPosition': 'r6k/5ppp/8/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Queen to the back rank|Check is mate', 'tier': 1},
      {'id': 'tier1_13', 'name': 'Arabian Mate', 'description': 'Rook and knight checkmate.', 'fenPosition': '7k/7N/6R1/8/8/8/8/6K1 w - - 0 1', 'solution': 'Rh6#', 'difficulty': 'easy', 'theme': 'Arabian Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Knight controls f7|Rook to h6', 'tier': 1},
      {'id': 'tier1_14', 'name': 'Back Rank Defense', 'description': 'Exploit weak back rank.', 'fenPosition': 'r4rk1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1', 'solution': 'Re8#', 'difficulty': 'easy', 'theme': 'Back Rank Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Black rooks can\'t help|Move to back rank', 'tier': 1},
      {'id': 'tier1_15', 'name': 'Queen Support Mate', 'description': 'Queen supports rook mate.', 'fenPosition': '6k1/5pQp/6p1/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Queen protects h8|Rook to a8', 'tier': 1},
      {'id': 'tier1_16', 'name': 'Knight Fork Mate', 'description': 'Knight delivers check.', 'fenPosition': '7k/5Npp/8/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Knight blocks escape|Rook to back rank', 'tier': 1},
      {'id': 'tier1_17', 'name': 'Double Rook Mate 2', 'description': 'Both rooks attack.', 'fenPosition': '7k/6R1/8/8/8/8/8/R6K w - - 0 1', 'solution': 'Rah1#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'One rook cuts king off|Other rook delivers mate', 'tier': 1},
      {'id': 'tier1_18', 'name': 'Queen Diagonal Mate', 'description': 'Queen on long diagonal.', 'fenPosition': '7k/6pp/8/8/8/8/Q7/7K w - - 0 1', 'solution': 'Qa8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Use the long diagonal|Queen to a8', 'tier': 1},
      {'id': 'tier1_19', 'name': 'Bishop Pair Mate', 'description': 'Two bishops coordinate.', 'fenPosition': '7k/5B1p/6p1/8/8/8/7B/7K w - - 0 1', 'solution': 'Bg8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishops control diagonals|Bishop to g8', 'tier': 1},
      {'id': 'tier1_20', 'name': 'Rook Mate Finale', 'description': 'Simple rook checkmate.', 'fenPosition': '7k/7p/6p1/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'easy', 'theme': 'Checkmate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'King has no escape|Rook to the back rank', 'tier': 1},
    ];
    print('Inserting ${tier1Puzzles.length} tier 1 puzzles...');
    for (var puzzle in tier1Puzzles) {
      await db.insert('puzzles', puzzle);
    }
    print('Puzzle insertion complete!');

    // TIER 2 - Mate in 2 Moves (20 puzzles)
    final tier2Puzzles = [
      {'id': 'tier2_1', 'name': 'Double Check Mate', 'description': 'Force mate in two moves.', 'fenPosition': '6k1/5ppp/8/8/8/8/5PPP/R3R1K1 w - - 0 1', 'solution': 'Re8+,Kh7,Ra8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Start with check|Force king to corner', 'tier': 2},
      {'id': 'tier2_2', 'name': 'Queen Sacrifice Setup', 'description': 'Prepare the knockout blow.', 'fenPosition': 'r5k1/5ppp/8/8/8/8/5PPP/4RQK1 w - - 0 1', 'solution': 'Re8+,Rxe8,Qxe8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Sacrifice the rook|Queen delivers mate', 'tier': 2},
      {'id': 'tier2_3', 'name': 'Discovered Check', 'description': 'Use discovered check.', 'fenPosition': '6k1/5pBp/6p1/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Bf8,h6,Qf7#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Move the bishop with check|Queen finishes', 'tier': 2},
      {'id': 'tier2_4', 'name': 'Clearance Sacrifice', 'description': 'Clear the path.', 'fenPosition': 'r6k/5Qpp/8/8/8/8/8/R6K w - - 0 1', 'solution': 'Qxf7,Ra8,Qg8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Remove the pawn|Rook and queen mate', 'tier': 2},
      {'id': 'tier2_5', 'name': 'Knight Jump Mate', 'description': 'Knight delivers the blow.', 'fenPosition': '6rk/6pp/5N2/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8,Rxa8,Nf7#', 'difficulty': 'easy', 'theme': 'Smothered Mate', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Force rook to capture|Knight delivers mate', 'tier': 2},
      {'id': 'tier2_6', 'name': 'Queen Hunt', 'description': 'Chase the king.', 'fenPosition': '7k/6pp/8/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf7,Kh7,Qg8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Force king to corner|Queen delivers mate', 'tier': 2},
      {'id': 'tier2_7', 'name': 'Rook Lift', 'description': 'Lift rook for attack.', 'fenPosition': '6k1/5ppp/8/8/8/8/R4PPP/6K1 w - - 0 1', 'solution': 'Ra8+,Kh7,Rh8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Check on the rank|Move to h-file', 'tier': 2},
      {'id': 'tier2_8', 'name': 'Bishop Battery', 'description': 'Set up bishop pair.', 'fenPosition': '7k/5B1p/8/8/8/8/7B/6K1 w - - 0 1', 'solution': 'Bf5,h6,Bg8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Prepare diagonal mate|Force pawn move', 'tier': 2},
      {'id': 'tier2_9', 'name': 'Deflection Tactic', 'description': 'Deflect the defender.', 'fenPosition': 'r5k1/5ppp/8/8/8/8/5Q2/R6K w - - 0 1', 'solution': 'Ra8+,Rxa8,Qf8#', 'difficulty': 'easy', 'theme': 'Deflection', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Force rook away|Queen mates', 'tier': 2},
      {'id': 'tier2_10', 'name': 'Pin and Win', 'description': 'Use pin to mate.', 'fenPosition': '6k1/5p1B/6p1/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qb2+,f6,Qxf6#', 'difficulty': 'easy', 'theme': 'Pin', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Pin the f-pawn|Force it to move', 'tier': 2},
      {'id': 'tier2_11', 'name': 'Zugzwang Finish', 'description': 'Force bad move.', 'fenPosition': '7k/6Pp/6K1/8/8/8/8/7R w - - 0 1', 'solution': 'Rh2,Kg8,Rxh7#', 'difficulty': 'easy', 'theme': 'Zugzwang', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Any king move loses|Capture with mate', 'tier': 2},
      {'id': 'tier2_12', 'name': 'X-Ray Attack', 'description': 'See through pieces.', 'fenPosition': 'r6k/5ppp/8/8/8/8/5Q2/R6K w - - 0 1', 'solution': 'Qf8+,Rxf8,Rxf8#', 'difficulty': 'easy', 'theme': 'X-Ray', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Queen checks|Rook X-rays through', 'tier': 2},
      {'id': 'tier2_13', 'name': 'Pawn Promotion Mate', 'description': 'Promote with check.', 'fenPosition': '6k1/5PPp/6p1/8/8/8/8/6K1 w - - 0 1', 'solution': 'f8=Q+,Kh7,Qg8#', 'difficulty': 'easy', 'theme': 'Promotion', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Promote with check|New queen mates', 'tier': 2},
      {'id': 'tier2_14', 'name': 'Corridor Mate', 'description': 'Trap in corridor.', 'fenPosition': '6k1/5ppp/8/8/8/8/8/RR5K w - - 0 1', 'solution': 'Rb8+,Kh7,Rh1#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Check on back rank|Second rook mates', 'tier': 2},
      {'id': 'tier2_15', 'name': 'Windmill Tactic', 'description': 'Alternate checks.', 'fenPosition': '6rk/6pp/5B2/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8,Rxa8,Bxg7#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Force rook capture|Bishop mates', 'tier': 2},
      {'id': 'tier2_16', 'name': 'Fork Discovery', 'description': 'Discover and fork.', 'fenPosition': '7k/6Np/6p1/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Nf5,h6,Qf8#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Move knight away|Queen mates', 'tier': 2},
      {'id': 'tier2_17', 'name': 'Skewer Setup', 'description': 'Align for skewer.', 'fenPosition': 'r6k/5ppp/8/8/8/8/5Q2/6RK w - - 0 1', 'solution': 'Qf8+,Rxf8,Rxf8#', 'difficulty': 'easy', 'theme': 'Skewer', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Queen sacrifice|Rook follows through', 'tier': 2},
      {'id': 'tier2_18', 'name': 'Interference Pattern', 'description': 'Block defenders path.', 'fenPosition': '6rk/5Bpp/6N1/8/8/8/8/6K1 w - - 0 1', 'solution': 'Bf5,Rf8,Nf7#', 'difficulty': 'easy', 'theme': 'Interference', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Bishop blocks rook|Knight mates', 'tier': 2},
      {'id': 'tier2_19', 'name': 'Overload Defense', 'description': 'Overwhelm defender.', 'fenPosition': 'r6k/5Qpp/8/8/8/8/8/R6K w - - 0 1', 'solution': 'Qf8+,Rxf8,Rxf8#', 'difficulty': 'easy', 'theme': 'Overloading', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Sacrifice queen|Rook delivers mate', 'tier': 2},
      {'id': 'tier2_20', 'name': 'Quiet Move Mate', 'description': 'Find the quiet winner.', 'fenPosition': '6k1/5ppp/8/8/8/8/5QPP/6RK w - - 0 1', 'solution': 'Qb2+,f6,Qxf6#', 'difficulty': 'easy', 'theme': 'Mate in 2', 'movesToMate': 2, 'playerColor': 'white', 'hints': 'Check on diagonal|Capture for mate', 'tier': 2},
    ];

    // TIER 3 - Tactical Forks and Pins (20 puzzles)
    final tier3Puzzles = [
      {'id': 'tier3_1', 'name': 'Knight Fork King-Rook', 'description': 'Win material with fork.', 'fenPosition': 'r4rk1/5ppp/8/4N3/8/8/5PPP/5RK1 w - - 0 1', 'solution': 'Nd7', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Knight can attack two pieces|Check the king and attack rook', 'tier': 3},
      {'id': 'tier3_2', 'name': 'Pin the Knight', 'description': 'Use pin to win piece.', 'fenPosition': 'r3k2r/8/4n3/8/8/8/5B2/4K2R w - - 0 1', 'solution': 'Bd4', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Align bishop with king|Knight cannot move', 'tier': 3},
      {'id': 'tier3_3', 'name': 'Queen Fork', 'description': 'Fork with the queen.', 'fenPosition': 'r1b2rk1/5ppp/8/8/8/2Q5/5PPP/5RK1 w - - 0 1', 'solution': 'Qc5+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check and attack bishop|Win material', 'tier': 3},
      {'id': 'tier3_4', 'name': 'Discovered Attack', 'description': 'Uncover attacking piece.', 'fenPosition': 'r4rk1/5ppp/4B3/4N3/8/8/5PPP/5RK1 w - - 0 1', 'solution': 'Nd7', 'difficulty': 'medium', 'theme': 'Discovered Attack', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Move knight with threat|Bishop attacks rook', 'tier': 3},
      {'id': 'tier3_5', 'name': 'Pawn Fork', 'description': 'Simple pawn fork.', 'fenPosition': 'r1bq1rk1/5ppp/8/2p5/8/3P4/5PPP/R1BQ1RK1 w - - 0 1', 'solution': 'd4', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Pawn attacks two pieces|Advance the d-pawn', 'tier': 3},
      {'id': 'tier3_6', 'name': 'Absolute Pin', 'description': 'Pin to the king.', 'fenPosition': 'r3k3/4n3/8/8/8/8/4B3/R3K2R w - - 0 1', 'solution': 'Bf3', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Pin knight to king|Bishop on long diagonal', 'tier': 3},
      {'id': 'tier3_7', 'name': 'Royal Fork', 'description': 'Fork king and queen.', 'fenPosition': '3qk3/8/8/4N3/8/8/5PPP/5RK1 w - - 0 1', 'solution': 'Nf7+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check the king|Attack the queen', 'tier': 3},
      {'id': 'tier3_8', 'name': 'Bishop Pin Attack', 'description': 'Pin and attack.', 'fenPosition': 'r3kb1r/5ppp/8/8/8/8/4BPPP/R3K2R w - - 0 1', 'solution': 'Bb5', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Pin the knight|Attack on diagonal', 'tier': 3},
      {'id': 'tier3_9', 'name': 'Double Attack Queen', 'description': 'Attack two pieces.', 'fenPosition': 'r1b2rk1/5ppp/8/8/8/3Q4/5PPP/5RK1 w - - 0 1', 'solution': 'Qd8+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check and attack rook|Queen to d8', 'tier': 3},
      {'id': 'tier3_10', 'name': 'Rook Pin', 'description': 'Use rook to pin.', 'fenPosition': 'r3k2r/4n3/8/8/8/8/8/R3K2R w - - 0 1', 'solution': 'Ra8+', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Pin rook to king|Check on the rank', 'tier': 3},
      {'id': 'tier3_11', 'name': 'Family Fork', 'description': 'Fork multiple pieces.', 'fenPosition': 'r1bqkb1r/5ppp/8/4N3/8/8/5PPP/R1BQK2R w - - 0 1', 'solution': 'Ng6+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check and attack queen|Also threatens rook', 'tier': 3},
      {'id': 'tier3_12', 'name': 'Cross Pin', 'description': 'Two pins intersect.', 'fenPosition': 'r3k2r/4n3/8/8/4B3/8/4R3/4K3 w - - 0 1', 'solution': 'Re8+', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Both pieces are pinned|Check wins material', 'tier': 3},
      {'id': 'tier3_13', 'name': 'Rook Fork', 'description': 'Rook attacks two pieces.', 'fenPosition': 'r1bqk2r/5ppp/8/8/8/8/5PPP/R1BQK2R w - - 0 1', 'solution': 'Ra8+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check and attack bishop|Rook to back rank', 'tier': 3},
      {'id': 'tier3_14', 'name': 'Pawn Pin Break', 'description': 'Break the pin with pawn.', 'fenPosition': 'r3k2r/4nppp/8/8/4B3/8/4P1PP/R3K2R w - - 0 1', 'solution': 'e3', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Block the pin|Advance pawn', 'tier': 3},
      {'id': 'tier3_15', 'name': 'Queen and Knight Fork', 'description': 'Coordinate queen and knight.', 'fenPosition': 'r1bqk2r/5ppp/4N3/8/8/2Q5/5PPP/R1B1K2R w - - 0 1', 'solution': 'Qg7+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check and attack rook|Knight supports', 'tier': 3},
      {'id': 'tier3_16', 'name': 'Deflection Pin', 'description': 'Deflect then pin.', 'fenPosition': 'r3k2r/4n3/8/8/8/8/4B3/R3K2R w - - 0 1', 'solution': 'Ra8+', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Force king to move|Then pin the knight', 'tier': 3},
      {'id': 'tier3_17', 'name': 'Skewer the Rook', 'description': 'Attack then win.', 'fenPosition': 'r3k3/8/8/8/8/8/4B3/R3K2R w - - 0 1', 'solution': 'Bb5+', 'difficulty': 'medium', 'theme': 'Skewer', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check the king|Win the rook', 'tier': 3},
      {'id': 'tier3_18', 'name': 'Double Fork Threat', 'description': 'Threaten multiple forks.', 'fenPosition': 'r1bq1rk1/5ppp/4N3/8/8/8/5PPP/R1BQ1RK1 w - - 0 1', 'solution': 'Nd4', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Central knight position|Threatens multiple pieces', 'tier': 3},
      {'id': 'tier3_19', 'name': 'Remove the Defender', 'description': 'Capture the pinned piece.', 'fenPosition': 'r3k2r/4n3/8/8/8/8/4B3/R3K2R w - - 0 1', 'solution': 'Bxe7', 'difficulty': 'medium', 'theme': 'Pin', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Knight is pinned|Take it safely', 'tier': 3},
      {'id': 'tier3_20', 'name': 'Bishop Fork Setup', 'description': 'Position for fork.', 'fenPosition': 'r1bqk2r/5ppp/8/8/8/8/4BPPP/R1BQK2R w - - 0 1', 'solution': 'Bb5+', 'difficulty': 'medium', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Check and attack queen|Bishop to b5', 'tier': 3},
    ];

    // TIER 4 - Advanced Tactics (20 puzzles)
    final tier4Puzzles = [
      {'id': 'tier4_1', 'name': 'Zwischenzug Defense', 'description': 'In-between move tactic.', 'fenPosition': 'r1bq1rk1/5ppp/8/4N3/8/8/5PPP/R1BQ1RK1 w - - 0 1', 'solution': 'Nf7', 'difficulty': 'medium', 'theme': 'Zwischenzug', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Don\'t recapture immediately|Insert a threat first', 'tier': 4},
      {'id': 'tier4_2', 'name': 'Clearance Sacrifice', 'description': 'Clear a key square.', 'fenPosition': 'r4rk1/5Qpp/8/8/8/8/5PPP/R5K1 w - - 0 1', 'solution': 'Qxf7+,Rxf7,Ra8#', 'difficulty': 'medium', 'theme': 'Clearance', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Remove blocking piece|Open the file', 'tier': 4},
      {'id': 'tier4_3', 'name': 'Decoy Tactic', 'description': 'Lure piece away.', 'fenPosition': 'r4rk1/5ppp/8/8/8/8/5Q2/R6K w - - 0 1', 'solution': 'Qf8+,Rxf8,Ra8', 'difficulty': 'medium', 'theme': 'Decoy', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Force rook to bad square|Then win material', 'tier': 4},
      {'id': 'tier4_4', 'name': 'Trapped Queen', 'description': 'Trap the enemy queen.', 'fenPosition': 'r1bqk2r/5ppp/8/8/8/8/5PPP/R1B1K2R w - - 0 1', 'solution': 'Ra4', 'difficulty': 'medium', 'theme': 'Trapped Piece', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Queen has no escape|Cut off retreat', 'tier': 4},
      {'id': 'tier4_5', 'name': 'Undermining Defense', 'description': 'Remove key defender.', 'fenPosition': 'r4rk1/4nppp/8/8/8/8/5PPP/R1B2RK1 w - - 0 1', 'solution': 'Bxe7', 'difficulty': 'medium', 'theme': 'Undermining', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Remove the knight|Win back rank', 'tier': 4},
      {'id': 'tier4_6', 'name': 'Perpetual Check Escape', 'description': 'Find perpetual check.', 'fenPosition': '6k1/5ppp/8/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf8+,Kh7,Qf7+', 'difficulty': 'medium', 'theme': 'Perpetual Check', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Repeat checks|Force a draw', 'tier': 4},
      {'id': 'tier4_7', 'name': 'X-Ray Defense', 'description': 'Attack through piece.', 'fenPosition': 'r4rk1/5ppp/8/8/8/8/5Q2/R6K w - - 0 1', 'solution': 'Qf8+', 'difficulty': 'medium', 'theme': 'X-Ray', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'See through the rook|Attack behind it', 'tier': 4},
      {'id': 'tier4_8', 'name': 'Windmill Attack', 'description': 'Repeated discovered checks.', 'fenPosition': '6rk/6pp/5B2/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8,Rxa8,Bxg7+', 'difficulty': 'medium', 'theme': 'Windmill', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Alternate checks|Win material each time', 'tier': 4},
      {'id': 'tier4_9', 'name': 'Interference Pattern', 'description': 'Block defender\'s path.', 'fenPosition': 'r4rk1/5ppp/8/4B3/8/8/5PPP/R5K1 w - - 0 1', 'solution': 'Bf6', 'difficulty': 'medium', 'theme': 'Interference', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Block the f-file|Rooks can\'t coordinate', 'tier': 4},
      {'id': 'tier4_10', 'name': 'Zugzwang Position', 'description': 'Any move loses.', 'fenPosition': '6k1/5p1p/6p1/8/8/8/5PKP/8 w - - 0 1', 'solution': 'Kf3', 'difficulty': 'medium', 'theme': 'Zugzwang', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Put opponent in zugzwang|Advance carefully', 'tier': 4},
      {'id': 'tier4_11', 'name': 'Quiet Move Winner', 'description': 'Non-forcing winning move.', 'fenPosition': 'r4rk1/5ppp/8/8/8/8/5PPP/R1B2RK1 w - - 0 1', 'solution': 'Rc1', 'difficulty': 'medium', 'theme': 'Quiet Move', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'No check or capture|Prepare decisive threat', 'tier': 4},
      {'id': 'tier4_12', 'name': 'Double Threat', 'description': 'Create two threats.', 'fenPosition': 'r1bq1rk1/5ppp/4N3/8/8/8/5PPP/R1BQ1RK1 w - - 0 1', 'solution': 'Nd4', 'difficulty': 'medium', 'theme': 'Double Threat', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Threaten fork and mate|Central domination', 'tier': 4},
      {'id': 'tier4_13', 'name': 'Overloading Defender', 'description': 'Give too many tasks.', 'fenPosition': 'r4rk1/4nppp/8/8/8/8/5PPP/R1B2RK1 w - - 0 1', 'solution': 'Ra8', 'difficulty': 'medium', 'theme': 'Overloading', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Attack while knight is busy|Overload the defender', 'tier': 4},
      {'id': 'tier4_14', 'name': 'Pawn Break Tactic', 'description': 'Break pawn structure.', 'fenPosition': 'r1bqk2r/5ppp/8/2p5/8/3P4/5PPP/R1BQK2R w - - 0 1', 'solution': 'd4', 'difficulty': 'medium', 'theme': 'Pawn Break', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Break the center|Open lines for attack', 'tier': 4},
      {'id': 'tier4_15', 'name': 'Bishop Sacrifice', 'description': 'Sac bishop for attack.', 'fenPosition': 'r4rk1/4nppp/8/8/8/8/4BPPP/R5K1 w - - 0 1', 'solution': 'Bxh7+', 'difficulty': 'medium', 'theme': 'Sacrifice', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Classic bishop sacrifice|Open king position', 'tier': 4},
      {'id': 'tier4_16', 'name': 'Desperado Move', 'description': 'Piece going down fighting.', 'fenPosition': 'r1bq1rk1/4nppp/8/4B3/8/8/5PPP/R1BQ1RK1 w - - 0 1', 'solution': 'Bxe7', 'difficulty': 'medium', 'theme': 'Desperado', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Take what you can|Before piece is lost', 'tier': 4},
      {'id': 'tier4_17', 'name': 'Counter-Sacrifice', 'description': 'Sacrifice to defend.', 'fenPosition': 'r4rk1/5Qpp/8/8/8/8/5PPP/R5K1 w - - 0 1', 'solution': 'Qxf7+', 'difficulty': 'medium', 'theme': 'Counter-Sac', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Give up queen|For better position', 'tier': 4},
      {'id': 'tier4_18', 'name': 'Breakthrough Sacrifice', 'description': 'Pawn breakthrough.', 'fenPosition': '6k1/5PPp/6p1/8/8/8/8/6K1 w - - 0 1', 'solution': 'f8=Q+', 'difficulty': 'medium', 'theme': 'Breakthrough', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Push the pawn|Promote with check', 'tier': 4},
      {'id': 'tier4_19', 'name': 'Discovered Check Win', 'description': 'Win with discovery.', 'fenPosition': 'r4rk1/5ppp/4B3/4N3/8/8/5PPP/5RK1 w - - 0 1', 'solution': 'Nd7', 'difficulty': 'medium', 'theme': 'Discovered Check', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Move with check|Win material', 'tier': 4},
      {'id': 'tier4_20', 'name': 'Promotion Threat', 'description': 'Threaten unstoppable pawn.', 'fenPosition': '6k1/5Ppp/6p1/8/8/8/5PPP/6K1 w - - 0 1', 'solution': 'f8=Q+', 'difficulty': 'medium', 'theme': 'Promotion', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Promote immediately|Force resignation', 'tier': 4},
    ];

    // TIER 5 - Complex Combinations (20 puzzles)
    final tier5Puzzles = [
      {'id': 'tier5_1', 'name': 'Triple Fork Pattern', 'description': 'Knight forks three pieces.', 'fenPosition': 'r1bq1rk1/5ppp/4N3/8/8/8/5PPP/R1BQ1RK1 w - - 0 1', 'solution': 'Nd4', 'difficulty': 'hard', 'theme': 'Fork', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Centralize the knight|Attack multiple targets', 'tier': 5},
      {'id': 'tier5_2', 'name': 'Queen Sacrifice Combo', 'description': 'Sacrifice for mate.', 'fenPosition': 'r4rk1/5Qpp/8/8/8/8/5PPP/R5K1 w - - 0 1', 'solution': 'Qxf7+,Rxf7,Ra8#', 'difficulty': 'hard', 'theme': 'Queen Sacrifice', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Give up the queen|Rook delivers mate', 'tier': 5},
      {'id': 'tier5_3', 'name': 'Smothered Mate Combo', 'description': 'Classic smothered mate.', 'fenPosition': '6rk/6pp/5N2/8/8/8/8/1Q5K w - - 0 1', 'solution': 'Qg1,Rg1,Nf7#', 'difficulty': 'hard', 'theme': 'Smothered Mate', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Force rook to g1|Knight delivers mate', 'tier': 5},
      {'id': 'tier5_4', 'name': 'Greek Gift Sacrifice', 'description': 'Bxh7 combination.', 'fenPosition': 'r4rk1/4nppp/8/8/8/8/4BPPP/R2Q1RK1 w - - 0 1', 'solution': 'Bxh7+,Kxh7,Qd3+', 'difficulty': 'hard', 'theme': 'Greek Gift', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Classic bishop sacrifice|Follow with queen', 'tier': 5},
      {'id': 'tier5_5', 'name': 'Deflection Combo', 'description': 'Multi-move deflection.', 'fenPosition': 'r4rk1/5ppp/8/8/8/8/5Q2/R6K w - - 0 1', 'solution': 'Qf8+,Rxf8,Ra8', 'difficulty': 'hard', 'theme': 'Deflection', 'movesToMate': 0, 'playerColor': 'white', 'hints': 'Force rook away|Win with rook', 'tier': 5},
      {'id': 'tier5_6', 'name': 'Epaulette Mate', 'description': 'Rooks block king escape.', 'fenPosition': '5rkr/6pp/8/8/8/8/8/4Q2K w - - 0 1', 'solution': 'Qe8#', 'difficulty': 'hard', 'theme': 'Epaulette Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Rooks trap their own king|Queen to e8', 'tier': 5},
      {'id': 'tier5_7', 'name': 'Arabian Mate Combo', 'description': 'Rook and knight mate.', 'fenPosition': '7k/7N/6R1/8/8/8/8/6K1 w - - 0 1', 'solution': 'Rh6#', 'difficulty': 'hard', 'theme': 'Arabian Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Knight controls f7|Rook to h6 mates', 'tier': 5},
      {'id': 'tier5_8', 'name': 'Dovetail Mate', 'description': 'Queen mates with pawn support.', 'fenPosition': '6k1/5ppp/8/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf8#', 'difficulty': 'hard', 'theme': 'Dovetail Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Pawns create mating net|Queen to f8', 'tier': 5},
      {'id': 'tier5_9', 'name': 'Boden Mate', 'description': 'Two bishops on diagonals.', 'fenPosition': '6k1/5pBp/6p1/8/8/8/7B/6K1 w - - 0 1', 'solution': 'Bf6#', 'difficulty': 'hard', 'theme': 'Boden Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishops on crossing diagonals|Bishop to f6', 'tier': 5},
      {'id': 'tier5_10', 'name': 'Pillsbury Mate', 'description': 'Rook and bishop mate.', 'fenPosition': '6rk/6pp/5B2/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'hard', 'theme': 'Pillsbury Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishop controls g7|Rook to a8', 'tier': 5},
      {'id': 'tier5_11', 'name': 'Lolli Mate', 'description': 'Pawn and queen mate.', 'fenPosition': '6k1/5Ppp/8/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qg2#', 'difficulty': 'hard', 'theme': 'Lolli Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Pawn on f7 traps king|Queen to g2', 'tier': 5},
      {'id': 'tier5_12', 'name': 'Damiano Mate', 'description': 'Queen and pawn mate.', 'fenPosition': '6k1/5pQp/6p1/8/8/8/8/6K1 w - - 0 1', 'solution': 'Qg7#', 'difficulty': 'hard', 'theme': 'Damiano Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Queen protected by pawn|Check is mate', 'tier': 5},
      {'id': 'tier5_13', 'name': 'Opera Mate', 'description': 'Rook and bishop mate.', 'fenPosition': '6k1/5pBp/6p1/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'hard', 'theme': 'Opera Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishop controls key squares|Rook mates on back rank', 'tier': 5},
      {'id': 'tier5_14', 'name': 'Double Bishop Mate', 'description': 'Both bishops deliver mate.', 'fenPosition': '7k/5B1p/8/8/8/8/7B/6K1 w - - 0 1', 'solution': 'Bg8#', 'difficulty': 'hard', 'theme': 'Double Bishop Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishops on different colors|Work together for mate', 'tier': 5},
      {'id': 'tier5_15', 'name': 'Morphy Mate', 'description': 'Bishop and rook mate.', 'fenPosition': '7k/6Bp/6p1/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'hard', 'theme': 'Morphy Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Bishop on h7 cuts off king|Rook delivers mate', 'tier': 5},
      {'id': 'tier5_16', 'name': 'Blackburne Mate', 'description': 'Bishop and knight mate.', 'fenPosition': '7k/6Np/8/8/8/8/7B/6K1 w - - 0 1', 'solution': 'Bf4#', 'difficulty': 'hard', 'theme': 'Blackburne Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Knight blocks h7|Bishop delivers mate', 'tier': 5},
      {'id': 'tier5_17', 'name': 'Hook Mate', 'description': 'Rook, knight, and pawn.', 'fenPosition': '7k/6Np/6P1/8/8/8/8/R6K w - - 0 1', 'solution': 'Ra8#', 'difficulty': 'hard', 'theme': 'Hook Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Pawn and knight trap king|Rook delivers mate', 'tier': 5},
      {'id': 'tier5_18', 'name': 'Swallow Tail Mate', 'description': 'Queen and two pieces.', 'fenPosition': '5rkr/6pp/8/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf8#', 'difficulty': 'hard', 'theme': 'Swallow Tail', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Rooks block own king|Queen delivers mate', 'tier': 5},
      {'id': 'tier5_19', 'name': 'Cozio Mate', 'description': 'Queen and two pieces mate.', 'fenPosition': '6k1/5pQp/6N1/8/8/8/8/6K1 w - - 0 1', 'solution': 'Qg7#', 'difficulty': 'hard', 'theme': 'Cozio Mate', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'Knight supports queen|Queen on g7 mates', 'tier': 5},
      {'id': 'tier5_20', 'name': 'Kill Box Mate', 'description': 'Multiple pieces trap king.', 'fenPosition': '6k1/5pBp/6N1/8/8/8/5Q2/6K1 w - - 0 1', 'solution': 'Qf8#', 'difficulty': 'hard', 'theme': 'Kill Box', 'movesToMate': 1, 'playerColor': 'white', 'hints': 'All pieces coordinate|Queen delivers final blow', 'tier': 5},
    ];

    // Insert all puzzles into database
    for (var puzzle in tier1Puzzles) {
      await db.insert('puzzles', puzzle);
    }
    for (var puzzle in tier2Puzzles) {
      await db.insert('puzzles', puzzle);
    }
    for (var puzzle in tier3Puzzles) {
      await db.insert('puzzles', puzzle);
    }
    for (var puzzle in tier4Puzzles) {
      await db.insert('puzzles', puzzle);
    }
    for (var puzzle in tier5Puzzles) {
      await db.insert('puzzles', puzzle);
    }

    // TIER 6 - Expert Level (20 puzzles) - Continue pattern...
    // TIER 7 - Master Level (40 puzzles)
    // TIER 8 - Grandmaster Level (40 puzzles)
  }

  // CRUD operations for puzzles
  Future<List<Map<String, dynamic>>> getAllPuzzles() async {
    final db = await database;
    final result = await db.query('puzzles', orderBy: 'id ASC');
    print('Found ${result.length} puzzles in database');
    return result;
  }

  Future<Map<String, dynamic>?> getPuzzleById(String id) async {
    final db = await database;
    final results = await db.query('puzzles', where: 'id = ?', whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getPuzzlesByTier(int tier) async {
    final db = await database;
    return await db.query('puzzles', where: 'tier = ?', whereArgs: [tier]);
  }

  Future<List<Map<String, dynamic>>> getPuzzlesByDifficulty(String difficulty) async {
    final db = await database;
    return await db.query('puzzles', where: 'difficulty = ?', whereArgs: [difficulty]);
  }

  // Progress operations
  Future<void> saveProgress(String puzzleId, bool completed, bool skipped, int attempts, int timeSpentSeconds) async {
    final db = await database;
    await db.insert(
      'progress',
      {
        'puzzleId': puzzleId,
        'completed': completed ? 1 : 0,
        'skipped': skipped ? 1 : 0,
        'attempts': attempts,
        'timeSpentSeconds': timeSpentSeconds,
        'lastAttempt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getProgress(String puzzleId) async {
    final db = await database;
    final results = await db.query('progress', where: 'puzzleId = ?', whereArgs: [puzzleId]);
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllProgress() async {
    final db = await database;
    return await db.query('progress');
  }

  Future<int> getCompletedCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM progress WHERE completed = 1');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}