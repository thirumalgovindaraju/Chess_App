// models/position.dart

/*class Position {
  final int col; // 0-7 representing files a-h
  final int row; // 0-7 representing ranks 1-8

  const Position(this.col, this.row);

  // Check if position is within board bounds
  bool get isValid => col >= 0 && col < 8 && row >= 0 && row < 8;

  // Convert to algebraic notation (e.g., Position(0,0) -> "a1")
  String toAlgebraic() {
    if (!isValid) return "invalid";
    String file = String.fromCharCode('a'.codeUnitAt(0) + col);
    String rank = (row + 1).toString();
    return file + rank;
  }

  // Create from algebraic notation (e.g., "a1" -> Position(0,0))
  static Position? fromAlgebraic(String algebraic) {
    if (algebraic.length != 2) return null;

    int col = algebraic.codeUnitAt(0) - 'a'.codeUnitAt(0);
    int row = int.tryParse(algebraic[1]) ?? 0;
    row -= 1; // Convert from 1-based to 0-based

    Position pos = Position(col, row);
    return pos.isValid ? pos : null;
  }

  // Get distance to another position
  int distanceTo(Position other) {
    return (col - other.col).abs() + (row - other.row).abs();
  }

  // Get diagonal distance (max of file/rank distance)
  int diagonalDistanceTo(Position other) {
    int fileDistance = (col - other.col).abs();
    int rankDistance = (row - other.row).abs();
    return fileDistance > rankDistance ? fileDistance : rankDistance;
  }

  // Check if this position is on the same file as another
  bool sameFile(Position other) => col == other.col;

  // Check if this position is on the same rank as another
  bool sameRank(Position other) => row == other.row;

  // Check if this position is on the same diagonal as another
  bool sameDiagonal(Position other) {
    int fileDistance = (col - other.col).abs();
    int rankDistance = (row - other.row).abs();
    return fileDistance == rankDistance;
  }

  // Get all positions between this and another position (exclusive)
  List<Position> getPositionsBetween(Position other) {
    List<Position> positions = [];

    int colDirection = other.col == col ? 0 : (other.col > col ? 1 : -1);
    int rowDirection = other.row == row ? 0 : (other.row > row ? 1 : -1);

    int currentCol = col + colDirection;
    int currentRow = row + rowDirection;

    while (currentCol != other.col || currentRow != other.row) {
      Position pos = Position(currentCol, currentRow);
      if (pos.isValid) {
        positions.add(pos);
      }
      currentCol += colDirection;
      currentRow += rowDirection;
    }

    return positions;
  }

  // Get all adjacent positions (8 directions)
  List<Position> getAdjacentPositions() {
    List<Position> adjacent = [];
    for (int deltaCol = -1; deltaCol <= 1; deltaCol++) {
      for (int deltaRow = -1; deltaRow <= 1; deltaRow++) {
        if (deltaCol == 0 && deltaRow == 0) continue;
        Position pos = Position(col + deltaCol, row + deltaRow);
        if (pos.isValid) {
          adjacent.add(pos);
        }
      }
    }
    return adjacent;
  }

  // Get positions in a specific direction
  List<Position> getPositionsInDirection(int colDirection, int rowDirection, {int maxDistance = 7}) {
    List<Position> positions = [];
    for (int i = 1; i <= maxDistance; i++) {
      Position pos = Position(col + colDirection * i, row + rowDirection * i);
      if (!pos.isValid) break;
      positions.add(pos);
    }
    return positions;
  }

  // Knight move positions
  List<Position> getKnightMovePositions() {
    List<List<int>> knightMoves = [
      [-2, -1], [-2, 1], [-1, -2], [-1, 2],
      [1, -2], [1, 2], [2, -1], [2, 1]
    ];

    List<Position> positions = [];
    for (List<int> move in knightMoves) {
      Position pos = Position(col + move[0], row + move[1]);
      if (pos.isValid) {
        positions.add(pos);
      }
    }
    return positions;
  }

  // Check if position is on edge of board
  bool get isOnEdge => col == 0 || col == 7 || row == 0 || row == 7;

  // Check if position is a corner
  bool get isCorner => (col == 0 || col == 7) && (row == 0 || row == 7);

  // Get color of square (true for light, false for dark)
  bool get isLightSquare => (col + row) % 2 == 0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.col == col && other.row == row;
  }

  @override
  int get hashCode => col.hashCode ^ row.hashCode;

  @override
  String toString() => 'Position(${toAlgebraic()})';

  // Create a copy with modified coordinates
  Position copyWith({int? col, int? row}) {
    return Position(col ?? this.col, row ?? this.row);
  }

  // Move by delta
  Position move(int deltaCol, int deltaRow) {
    return Position(col + deltaCol, row + deltaRow);
  }
} */
class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.row == row && other.col == col;
  }

  @override
  int get hashCode => row.hashCode ^ col.hashCode;

  @override
  String toString() => 'Position($row, $col)';

  // Convert to chess notation (e.g., a1, h8)
  String toAlgebraic() {
    String file = String.fromCharCode('a'.codeUnitAt(0) + col);
    String rank = (8 - row).toString();
    return file + rank;
  }

  // Create from chess notation
  factory Position.fromAlgebraic(String notation) {
    if (notation.length != 2) {
      throw ArgumentError('Invalid algebraic notation: $notation');
    }

    int col = notation.codeUnitAt(0) - 'a'.codeUnitAt(0);
    int row = 8 - int.parse(notation[1]);

    if (col < 0 || col > 7 || row < 0 || row > 7) {
      throw ArgumentError('Invalid algebraic notation: $notation');
    }

    return Position(row, col);
  }

  // Check if position is valid on a chess board
  bool get isValid => row >= 0 && row < 8 && col >= 0 && col < 8;

  // Get distance to another position
  double distanceTo(Position other) {
    int rowDiff = (row - other.row).abs();
    int colDiff = (col - other.col).abs();
    return (rowDiff * rowDiff + colDiff * colDiff).toDouble();
  }

  // Get Manhattan distance to another position
  int manhattanDistanceTo(Position other) {
    return (row - other.row).abs() + (col - other.col).abs();
  }

  // Create a copy with optional modifications
  Position copyWith({int? row, int? col}) {
    return Position(row ?? this.row, col ?? this.col);
  }
}