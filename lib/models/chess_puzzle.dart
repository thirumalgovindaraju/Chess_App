// lib/models/chess_puzzle.dart

import 'chess_board.dart';
import 'position.dart';

class ChessMove {
  final Position from;
  final Position to;
  final String notation;

  ChessMove({
    required this.from,
    required this.to,
    required this.notation,
  });

  @override
  String toString() => notation;
}

enum PuzzleDifficulty { easy, medium, hard, expert }

class ChessPuzzle {
  final String id;
  final String name;
  final String description;
  final String fenPosition;
  final List<String> solution;
  final PuzzleDifficulty difficulty;
  final int movesToMate;
  final List<String> hints;
  final String theme;
  final PieceColor playerColor;

  ChessPuzzle({
    required this.id,
    required this.name,
    required this.description,
    required this.fenPosition,
    required this.solution,
    required this.difficulty,
    required this.playerColor,
    this.movesToMate = 0,
    List<String>? hints,
    this.theme = '',
  }) : hints = hints ?? [];

  // Create a chess board from the puzzle's FEN position
  ChessBoard createBoard() {
    return ChessBoard.fromFen(fenPosition);
  }

  // Check if a move is the correct solution move
  bool isCorrectMove(ChessMove move, int moveIndex) {
    if (moveIndex >= solution.length) return false;
    return solution[moveIndex] == move.notation;
  }

  // Get difficulty rating as stars (1-5)
  int get stars {
    switch (difficulty) {
      case PuzzleDifficulty.easy:
        return 1;
      case PuzzleDifficulty.medium:
        return 2;
      case PuzzleDifficulty.hard:
        return 3;
      case PuzzleDifficulty.expert:
        return 4;
    }
  }

  // Get difficulty display name
  String get difficultyName {
    switch (difficulty) {
      case PuzzleDifficulty.easy:
        return 'Easy';
      case PuzzleDifficulty.medium:
        return 'Medium';
      case PuzzleDifficulty.hard:
        return 'Hard';
      case PuzzleDifficulty.expert:
        return 'Expert';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'fenPosition': fenPosition,
      'solution': solution,
      'difficulty': difficulty.toString(),
      'playerColor': playerColor.toString(),
      'movesToMate': movesToMate,
      'hints': hints,
      'theme': theme,
    };
  }

  factory ChessPuzzle.fromJson(Map<String, dynamic> json) {
    return ChessPuzzle(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      fenPosition: json['fenPosition'],
      solution: List<String>.from(json['solution']),
      difficulty: PuzzleDifficulty.values.firstWhere(
            (e) => e.toString() == json['difficulty'],
      ),
      playerColor: PieceColor.values.firstWhere(
            (e) => e.toString() == json['playerColor'],
      ),
      movesToMate: json['movesToMate'] ?? 0,
      hints: json['hints'] != null ? List<String>.from(json['hints']) : [],
      theme: json['theme'] ?? '',
    );
  }
}

// Extension to add FEN parsing to ChessBoard
extension ChessBoardFen on ChessBoard {
  static ChessBoard fromFen(String fen) {
    final parts = fen.split(' ');
    final position = parts[0];
    final turn = parts.length > 1 ? parts[1] : 'w';

    final squares = List.generate(8, (_) => List<ChessPiece?>.filled(8, null));

    int row = 0;
    int col = 0;

    for (final char in position.split('')) {
      if (char == '/') {
        row++;
        col = 0;
      } else if (int.tryParse(char) != null) {
        col += int.parse(char);
      } else {
        squares[row][col] = ChessPiece.fromFen(char);
        col++;
      }
    }

    return ChessBoard(
      squares: squares,
      isWhiteTurn: turn == 'w',
    );
  }
}