import 'package:flutter/material.dart';
import 'package:chess_app/models/chess_board.dart';
import 'package:chess_app/models/position.dart';

class ChessBoardWidget extends StatefulWidget {
  final ChessBoard chessBoard;
  final Function(Position from, Position to)? onMove;
  final bool isPlayerWhite;
  final double squareSize;
  final bool showCoordinates;

  const ChessBoardWidget({
    Key? key,
    required this.chessBoard,
    this.onMove,
    this.isPlayerWhite = true,
    this.squareSize = 50,
    this.showCoordinates = false,
  }) : super(key: key);

  @override
  State<ChessBoardWidget> createState() => _ChessBoardWidgetState();
}

class _ChessBoardWidgetState extends State<ChessBoardWidget> {
  Position? selectedSquare;
  List<Position> validMoves = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFA0522D),
                Color(0xFF8B4513),
                Color(0xFF654321),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFF654321),
                  width: 4,
                ),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  mainAxisSpacing: 0,
                  crossAxisSpacing: 0,
                ),
                itemCount: 64,
                itemBuilder: (context, index) {
                  final row = index ~/ 8;
                  final col = index % 8;
                  final position = Position(row, col);
                  final piece = widget.chessBoard.getPieceAt(position);

                  return _buildSquare(position, piece);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSquare(Position position, ChessPiece? piece) {
    final isLight = (position.row + position.col) % 2 == 0;
    final isSelected = selectedSquare == position;
    final isValidMove = validMoves.contains(position);

    return GestureDetector(
      onTap: () => _onSquareTapped(position),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getSquareColors(isLight, isSelected, isValidMove),
            stops: const [0.0, 0.3, 1.0],
          ),
          border: Border.all(
            color: isSelected ? const Color(0xFFFFD700) : Colors.transparent,
            width: 3,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: const Color(0xFFFFD700).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            if (isValidMove && !isSelected)
              BoxShadow(
                color: Colors.green.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Stack(
          children: [
            if (isValidMove && piece == null)
              Center(
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.7),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.green.shade700,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            if (piece != null)
              Center(
                child: _build3DPiece(piece, isValidMove),
              ),
            if (widget.showCoordinates) ...[
              if (position.row == 7)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      String.fromCharCode(97 + position.col),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isLight
                            ? Colors.brown.shade800
                            : Colors.brown.shade200,
                      ),
                    ),
                  ),
                ),
              if (position.col == 0)
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      '${8 - position.row}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isLight
                            ? Colors.brown.shade800
                            : Colors.brown.shade200,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  List<Color> _getSquareColors(bool isLight, bool isSelected, bool isValidMove) {
    if (isSelected) {
      return [
        const Color(0xFFFFD700).withOpacity(0.9),
        const Color(0xFFFFA500).withOpacity(0.8),
        const Color(0xFFFF8C00).withOpacity(0.7),
      ];
    }

    if (isValidMove) {
      return isLight
          ? [
        const Color(0xFFF0D9B5),
        const Color(0xFFE8E6B7),
        const Color(0xFFD4DC96),
      ]
          : [
        const Color(0xFFB58863),
        const Color(0xFF8BA013),
        const Color(0xFF659621),
      ];
    }

    return isLight
        ? const [
      Color(0xFFF5E6D3),
      Color(0xFFF0D9B5),
      Color(0xFFE8D5B7),
    ]
        : const [
      Color(0xFFD2B48C),
      Color(0xFFB58863),
      Color(0xFF8B4513),
    ];
  }

  Widget _build3DPiece(ChessPiece piece, bool isValidTarget) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: piece.isWhite
              ? const [
            Colors.white,
            Color(0xFFF8F8FF),
            Color(0xFFE5E5E5),
            Color(0xFFBDBDBD),
          ]
              : const [
            Color(0xFF4A4A4A),
            Color(0xFF2F2F2F),
            Color(0xFF1C1C1C),
            Colors.black,
          ],
          stops: const [0.0, 0.2, 0.6, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 12,
            offset: const Offset(3, 6),
          ),
          if (isValidTarget)
            BoxShadow(
              color: Colors.red.withOpacity(0.7),
              blurRadius: 16,
              offset: const Offset(0, 0),
            ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.4, -0.4),
            colors: [
              Colors.white.withOpacity(0.3),
              Colors.transparent,
            ],
            stops: const [0.0, 0.6],
          ),
        ),
        child: Center(
          child: Text(
            _getPieceSymbol(piece),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: piece.isWhite
                  ? const Color(0xFF2F2F2F)
                  : Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 3,
                  offset: const Offset(1, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getPieceSymbol(ChessPiece piece) {
    return piece.symbol;
  }

  void _onSquareTapped(Position position) {
    setState(() {
      if (selectedSquare == null) {
        final piece = widget.chessBoard.getPieceAt(position);
        if (piece != null && piece.isWhite == widget.chessBoard.isWhiteTurn) {
          selectedSquare = position;
          validMoves = _getValidMoves(position);
          print('Selected ${piece.name} at ${_positionToAlgebraic(position)}');
          print('Valid moves: ${validMoves.map((p) => _positionToAlgebraic(p)).toList()}');
        }
      } else {
        if (validMoves.contains(position)) {
          print('Moving from ${_positionToAlgebraic(selectedSquare!)} to ${_positionToAlgebraic(position)}');
          widget.onMove?.call(selectedSquare!, position);
        }
        selectedSquare = null;
        validMoves.clear();
      }
    });
  }

  String _positionToAlgebraic(Position pos) {
    String file = String.fromCharCode('a'.codeUnitAt(0) + pos.col);
    String rank = (8 - pos.row).toString();
    return file + rank;
  }

  List<Position> _getValidMoves(Position position) {
    final piece = widget.chessBoard.getPieceAt(position);
    if (piece == null) return [];

    List<Position> moves = [];

    switch (piece.type) {
      case PieceType.rook:
        moves.addAll(_getRookMoves(position));
        break;
      case PieceType.knight:
        moves.addAll(_getKnightMoves(position));
        break;
      case PieceType.bishop:
        moves.addAll(_getBishopMoves(position));
        break;
      case PieceType.queen:
        moves.addAll(_getQueenMoves(position));
        break;
      case PieceType.king:
        moves.addAll(_getKingMoves(position));
        break;
      case PieceType.pawn:
        moves.addAll(_getPawnMoves(position, piece.isWhite));
        break;
    }

    return moves;
  }

  List<Position> _getRookMoves(Position from) {
    List<Position> moves = [];

    // Vertical and horizontal
    List<List<int>> directions = [[0, 1], [0, -1], [1, 0], [-1, 0]];

    for (var dir in directions) {
      for (int i = 1; i < 8; i++) {
        int newRow = from.row + dir[0] * i;
        int newCol = from.col + dir[1] * i;

        if (newRow < 0 || newRow >= 8 || newCol < 0 || newCol >= 8) break;

        Position pos = Position(newRow, newCol);
        ChessPiece? pieceAtPos = widget.chessBoard.getPieceAt(pos);

        if (pieceAtPos == null) {
          moves.add(pos);
        } else {
          if (pieceAtPos.isWhite != widget.chessBoard.isWhiteTurn) {
            moves.add(pos); // Can capture
          }
          break; // Blocked
        }
      }
    }

    return moves;
  }

  List<Position> _getKnightMoves(Position from) {
    List<Position> moves = [];
    List<List<int>> knightMoves = [
      [-2, -1], [-2, 1], [-1, -2], [-1, 2],
      [1, -2], [1, 2], [2, -1], [2, 1]
    ];

    for (var move in knightMoves) {
      int newRow = from.row + move[0];
      int newCol = from.col + move[1];

      if (newRow >= 0 && newRow < 8 && newCol >= 0 && newCol < 8) {
        Position pos = Position(newRow, newCol);
        ChessPiece? pieceAtPos = widget.chessBoard.getPieceAt(pos);

        if (pieceAtPos == null || pieceAtPos.isWhite != widget.chessBoard.isWhiteTurn) {
          moves.add(pos);
        }
      }
    }

    return moves;
  }

  List<Position> _getBishopMoves(Position from) {
    List<Position> moves = [];
    List<List<int>> directions = [[-1, -1], [-1, 1], [1, -1], [1, 1]];

    for (var dir in directions) {
      for (int i = 1; i < 8; i++) {
        int newRow = from.row + dir[0] * i;
        int newCol = from.col + dir[1] * i;

        if (newRow < 0 || newRow >= 8 || newCol < 0 || newCol >= 8) break;

        Position pos = Position(newRow, newCol);
        ChessPiece? pieceAtPos = widget.chessBoard.getPieceAt(pos);

        if (pieceAtPos == null) {
          moves.add(pos);
        } else {
          if (pieceAtPos.isWhite != widget.chessBoard.isWhiteTurn) {
            moves.add(pos);
          }
          break;
        }
      }
    }

    return moves;
  }

  List<Position> _getQueenMoves(Position from) {
    return [..._getRookMoves(from), ..._getBishopMoves(from)];
  }

  List<Position> _getKingMoves(Position from) {
    List<Position> moves = [];

    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;

        int newRow = from.row + dr;
        int newCol = from.col + dc;

        if (newRow >= 0 && newRow < 8 && newCol >= 0 && newCol < 8) {
          Position pos = Position(newRow, newCol);
          ChessPiece? pieceAtPos = widget.chessBoard.getPieceAt(pos);

          if (pieceAtPos == null || pieceAtPos.isWhite != widget.chessBoard.isWhiteTurn) {
            moves.add(pos);
          }
        }
      }
    }

    return moves;
  }

  List<Position> _getPawnMoves(Position from, bool isWhite) {
    List<Position> moves = [];
    int direction = isWhite ? -1 : 1;

    // Forward move
    Position forward = Position(from.row + direction, from.col);
    if (forward.isValid && widget.chessBoard.getPieceAt(forward) == null) {
      moves.add(forward);

      // Double move from starting position
      if ((isWhite && from.row == 6) || (!isWhite && from.row == 1)) {
        Position doubleForward = Position(from.row + direction * 2, from.col);
        if (widget.chessBoard.getPieceAt(doubleForward) == null) {
          moves.add(doubleForward);
        }
      }
    }

    // Captures
    for (int dc in [-1, 1]) {
      Position capture = Position(from.row + direction, from.col + dc);
      if (capture.isValid) {
        ChessPiece? pieceAtPos = widget.chessBoard.getPieceAt(capture);
        if (pieceAtPos != null && pieceAtPos.isWhite != isWhite) {
          moves.add(capture);
        }
      }
    }

    return moves;
  }
}