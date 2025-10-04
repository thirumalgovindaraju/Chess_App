import 'package:flutter/material.dart';
import '../models/chess_board.dart';
import '../widgets/chess_board_widget.dart';
import '../widgets/game_info_panel.dart';
import '../widgets/player_info_widget.dart';
import '../models/position.dart';
import '../widgets/chess_timer.dart';

class HumanGameScreen extends StatefulWidget {
  const HumanGameScreen({super.key});

  @override
  State<HumanGameScreen> createState() => _HumanGameScreenState();
}

class _HumanGameScreenState extends State<HumanGameScreen> {
  late ChessBoard chessBoard;
  List<ChessPiece> whiteCapturedPieces = [];
  List<ChessPiece> blackCapturedPieces = [];

  // Timer variables
  Duration whiteTime = const Duration(minutes: 10);
  Duration blackTime = const Duration(minutes: 10);
  bool isWhiteTimerActive = true;

  // Player stats
  int whitePlayerRating = 1200;
  int blackPlayerRating = 1180;
  int playerCoins = 4866;

  @override
  void initState() {
    super.initState();
    chessBoard = ChessBoard.initial();
    _initializeCapturedPiecesListener();
    _updateTimerState();
  }

  void _updateTimerState() {
    setState(() {
      isWhiteTimerActive = chessBoard.currentPlayer == PieceColor.white && !chessBoard.isGameOver;
    });
  }

  void _initializeCapturedPiecesListener() {
    chessBoard.addCaptureListener((ChessPiece capturedPiece) {
      setState(() {
        if (capturedPiece.color == PieceColor.white) {
          whiteCapturedPieces.add(capturedPiece);
        } else {
          blackCapturedPieces.add(capturedPiece);
        }
      });
    });
  }

  void _onMove(Position from, Position to) {
    if (chessBoard.isGameOver) {
      return;
    }

    setState(() {
      bool moveSuccess = chessBoard.makeMove(from, to);
      if (moveSuccess) {
        _updateTimerState();
      }
    });
  }

  void _onTimeUp() {
    setState(() {
      chessBoard.isGameOver = true;
      chessBoard.winner = isWhiteTimerActive ? PieceColor.black : PieceColor.white;
    });

    _showTimeUpDialog();
  }

  void _showTimeUpDialog() {
    String winnerName = chessBoard.winner == PieceColor.white ? "White" : "Black";
    String loserName = chessBoard.winner == PieceColor.white ? "Black" : "White";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Time\'s Up!'),
          content: Text(
              '$loserName\'s time has expired.\n'
                  '$winnerName wins by timeout!'
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _onNewGame();
              },
              child: const Text('New Game'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to main menu
              },
              child: const Text('Main Menu'),
            ),
          ],
        );
      },
    );
  }

  void _onNewGame() {
    setState(() {
      chessBoard.reset();
      whiteCapturedPieces.clear();
      blackCapturedPieces.clear();

      // Reset timers
      whiteTime = const Duration(minutes: 10);
      blackTime = const Duration(minutes: 10);
      _updateTimerState();
    });
  }

  void _onResign() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String currentPlayerName = chessBoard.currentPlayer == PieceColor.white ? "White" : "Black";
        String oppositePlayerName = chessBoard.currentPlayer == PieceColor.white ? "Black" : "White";

        return AlertDialog(
          title: const Text('Resign Game'),
          content: Text('$currentPlayerName, are you sure you want to resign?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  chessBoard.isGameOver = true;
                  chessBoard.winner = chessBoard.currentPlayer == PieceColor.white
                      ? PieceColor.black
                      : PieceColor.white;
                });
              },
              child: const Text('Resign'),
            ),
          ],
        );
      },
    );
  }

  void _onUndo() {
    if (chessBoard.moveHistory.isNotEmpty) {
      setState(() {
        chessBoard.undoLastMove();
        _updateCapturedPieces();
        _updateTimerState();
      });
    }
  }

  void _updateCapturedPieces() {
    whiteCapturedPieces.clear();
    blackCapturedPieces.clear();

    for (ChessPiece piece in chessBoard.capturedPieces) {
      if (piece.color == PieceColor.white) {
        whiteCapturedPieces.add(piece);
      } else {
        blackCapturedPieces.add(piece);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade50,
      appBar: AppBar(
        title: const Text('Human vs Human'),
        backgroundColor: Colors.brown.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onNewGame,
            tooltip: 'New Game',
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              _showHelpDialog();
            },
            tooltip: 'Help',
          ),
        ],
      ),
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              bool isWideScreen = constraints.maxWidth > 800;

              if (isWideScreen) {
                return Row(
                  children: [
                    // Left side - Game board and timers
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // Top player (Black)
                            PlayerInfoWidget(
                              playerName: 'Black Player',
                              rating: blackPlayerRating,
                              color: PieceColor.black,
                              isCurrentTurn: chessBoard.currentPlayer == PieceColor.black,
                            ),
                            const SizedBox(height: 8),
                            ChessTimer(
                              initialTime: blackTime,
                              isActive: !isWhiteTimerActive && !chessBoard.isGameOver,
                              playerName: 'Black Player',
                              isPlayerTurn: chessBoard.currentPlayer == PieceColor.black,
                              onTimeExpired: _onTimeUp,
                            ),
                            const SizedBox(height: 16),

                            // Chess board
                            Expanded(
                              child: Center(
                                child: ChessBoardWidget(
                                  chessBoard: chessBoard,
                                  onMove: _onMove,
                                  isPlayerWhite: true, // Always show from white's perspective
                                  squareSize: 60,
                                  showCoordinates: true,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),
                            ChessTimer(
                              initialTime: whiteTime,
                              isActive: isWhiteTimerActive && !chessBoard.isGameOver,
                              playerName: 'White Player',
                              isPlayerTurn: chessBoard.currentPlayer == PieceColor.white,
                              onTimeExpired: _onTimeUp,
                            ),
                            const SizedBox(height: 8),
                            // Bottom player (White)
                            PlayerInfoWidget(
                              playerName: 'White Player',
                              rating: whitePlayerRating,
                              color: PieceColor.white,
                              isCurrentTurn: chessBoard.currentPlayer == PieceColor.white,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Right side - Game info
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildCapturedPieces(),
                            const SizedBox(height: 16),
                            Expanded(
                              child: GameInfoPanel(
                                chessBoard: chessBoard,
                                onResign: _onResign,
                                onUndo: _onUndo,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                // Mobile layout
                return Column(
                  children: [
                    // Top player info and timer (Black)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          PlayerInfoWidget(
                            playerName: 'Black Player',
                            rating: blackPlayerRating,
                            color: PieceColor.black,
                            isCurrentTurn: chessBoard.currentPlayer == PieceColor.black,
                          ),
                          const SizedBox(height: 8),
                          ChessTimer(
                            initialTime: blackTime,
                            isActive: !isWhiteTimerActive && !chessBoard.isGameOver,
                            playerName: 'Black Player',
                            isPlayerTurn: chessBoard.currentPlayer == PieceColor.black,
                            onTimeExpired: _onTimeUp,
                          ),
                        ],
                      ),
                    ),

                    // Chess board
                    Expanded(
                      child: Center(
                        child: ChessBoardWidget(
                          chessBoard: chessBoard,
                          onMove: _onMove,
                          isPlayerWhite: true, // Always show from white's perspective in human vs human
                          squareSize: 45,
                        ),
                      ),
                    ),

                    // Bottom player info and timer (White)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ChessTimer(
                            initialTime: whiteTime,
                            isActive: isWhiteTimerActive && !chessBoard.isGameOver,
                            playerName: 'White Player',
                            isPlayerTurn: chessBoard.currentPlayer == PieceColor.white,
                            onTimeExpired: _onTimeUp,
                          ),
                          const SizedBox(height: 8),
                          PlayerInfoWidget(
                            playerName: 'White Player',
                            rating: whitePlayerRating,
                            color: PieceColor.white,
                            isCurrentTurn: chessBoard.currentPlayer == PieceColor.white,
                          ),
                        ],
                      ),
                    ),

                    // Game info panel
                    Container(
                      height: 100,
                      padding: const EdgeInsets.all(16),
                      child: _buildCapturedPieces(),
                    ),
                  ],
                );
              }
            },
          ),

          // Game over overlay
          if (chessBoard.isGameOver)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Card(
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getGameResultIcon(),
                          size: 48,
                          color: _getGameResultColor(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _getGameResultText(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              onPressed: _onNewGame,
                              child: const Text('New Game'),
                            ),
                            const SizedBox(width: 16),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Main Menu'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _getGameResultIcon() {
    if (chessBoard.winner == null) {
      return Icons.handshake; // Draw
    }
    return Icons.emoji_events; // Win
  }

  Color _getGameResultColor() {
    if (chessBoard.winner == null) {
      return Colors.grey; // Draw
    }
    return Colors.amber; // Win
  }

  String _getGameResultText() {
    if (chessBoard.winner == null) {
      return 'Draw!';
    } else if (chessBoard.winner == PieceColor.white) {
      return 'White Wins!';
    } else {
      return 'Black Wins!';
    }
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Human vs Human Mode'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'How to Play:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text('• White moves first'),
                Text('• Players take turns moving pieces'),
                Text('• Tap a piece to select it'),
                Text('• Tap a highlighted square to move'),
                Text('• Each player has 10 minutes on the clock'),
                SizedBox(height: 16),
                Text(
                  'Game Controls:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text('• Use the Resign button to forfeit'),
                Text('• Use the Undo button to take back moves'),
                Text('• Use the New Game button to restart'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got it!'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCapturedPieces() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Captured Pieces',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'White: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Expanded(
                child: whiteCapturedPieces.isEmpty
                    ? Text('None', style: TextStyle(color: Colors.grey.shade600))
                    : Wrap(
                  spacing: 4,
                  children: whiteCapturedPieces.map((piece) =>
                      _buildCapturedPieceIcon(piece)).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text(
                'Black: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Expanded(
                child: blackCapturedPieces.isEmpty
                    ? Text('None', style: TextStyle(color: Colors.grey.shade600))
                    : Wrap(
                  spacing: 4,
                  children: blackCapturedPieces.map((piece) =>
                      _buildCapturedPieceIcon(piece)).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapturedPieceIcon(ChessPiece piece) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: piece.color == PieceColor.white ? Colors.white : Colors.grey.shade800,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Center(
        child: Text(
          _getPieceSymbol(piece),
          style: TextStyle(
            fontSize: 16,
            color: piece.color == PieceColor.white ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }

  String _getPieceSymbol(ChessPiece piece) {
    switch (piece.type) {
      case PieceType.king:
        return '♔';
      case PieceType.queen:
        return '♕';
      case PieceType.rook:
        return '♖';
      case PieceType.bishop:
        return '♗';
      case PieceType.knight:
        return '♘';
      case PieceType.pawn:
        return '♙';
    }
  }
}