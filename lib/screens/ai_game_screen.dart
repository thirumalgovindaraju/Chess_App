// lib/presentation/screens/ai_game_screen.dart
import 'package:flutter/material.dart';
import '../models/chess_board.dart';
import '../models/position.dart';
import '../services/chess_ai.dart';
import '../services/animation_service.dart';
import '../services/sound_service.dart';
import '../services/theme_service.dart';
import '../widgets/theme_selector.dart';

class AIGameScreen extends StatefulWidget {
  final AIDifficulty difficulty;

  const AIGameScreen({
    Key? key,
    this.difficulty = AIDifficulty.medium,
  }) : super(key: key);

  @override
  State<AIGameScreen> createState() => _AIGameScreenState();
}

class _AIGameScreenState extends State<AIGameScreen> {
  late ChessBoard currentBoard;
  late List<String> moveHistory;
  late AIDifficulty currentDifficulty;

  final ChessAI _ai = ChessAI();
  final AnimationService _animService = AnimationService();
  final SoundService _soundService = SoundService();
  late ThemeService _themeService;

  Position? selectedPosition;
  List<Position> validMoves = [];
  bool _isThinking = false;
  String? _gameStatus;

  Map<String, dynamic>? _lastAIEvaluation;
  bool _showEvaluation = false;

  // Animation tracking
  Position? _lastMoveFrom;
  Position? _lastMoveTo;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    currentBoard = ChessBoard.initial();
    moveHistory = [];
    currentDifficulty = widget.difficulty;
    _themeService = ThemeService();
    _updateGameStatus();
    _soundService.playBackgroundMusic();
  }

  @override
  void dispose() {
    _soundService.stopMusic();
    super.dispose();
  }

  Future<void> _makeAIMove() async {
    if (_isThinking || currentBoard.isGameOver || currentBoard.isWhiteTurn)
      return;

    setState(() {
      _isThinking = true;
      _gameStatus = '🤔 AI is thinking...';
    });

    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final aiMoveData = _ai.getBestMoveWithEvaluation(
          currentBoard, currentDifficulty);

      if (aiMoveData != null && mounted) {
        setState(() {
          _lastAIEvaluation = aiMoveData;
        });

        _makeMove(
          aiMoveData['from'] as Position,
          aiMoveData['to'] as Position,
        );
      }
    } catch (e) {
      debugPrint('AI move error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isThinking = false;
          _updateGameStatus();
        });
      }
    }
  }

  void _makeMove(Position from, Position to) {
    final capturedPiece = currentBoard.squares[to.row][to.col];

    setState(() {
      _lastMoveFrom = from;
      _lastMoveTo = to;
      _isAnimating = true;

      currentBoard.movePiece(from, to);
      final moveNotation = _positionToNotation(from) + _positionToNotation(to);
      moveHistory.add(moveNotation);
      selectedPosition = null;
      validMoves = [];
      _updateGameStatus();
    });

    // Play sound
    if (capturedPiece != null) {
      _soundService.playCapture();
    } else {
      _soundService.playMove();
    }

    // Check for check/checkmate
    if (_ai.isInCheck(currentBoard, currentBoard.isWhiteTurn)) {
      _soundService.playCheck();
    }

    // Animation delay
    Future.delayed(_animService.moveDuration, () {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    });

    if (!_checkGameOver() && !currentBoard.isWhiteTurn) {
      Future.delayed(const Duration(milliseconds: 300), _makeAIMove);
    }
  }

  bool _checkGameOver() {
    final moves = _ai.getAllLegalMoves(currentBoard, currentBoard.isWhiteTurn);

    if (moves.isEmpty) {
      setState(() {
        currentBoard.isGameOver = true;
        if (_ai.isInCheck(currentBoard, currentBoard.isWhiteTurn)) {
          _gameStatus = currentBoard.isWhiteTurn
              ? '♚ Checkmate! Black wins!'
              : '♔ Checkmate! White wins!';
          currentBoard.winner =
          currentBoard.isWhiteTurn ? PieceColor.black : PieceColor.white;
          _soundService.playCheckmate();
        } else {
          _gameStatus = '🤝 Stalemate! Draw!';
        }
      });

      _showGameOverDialog();
      return true;
    }

    return false;
  }

  void _showGameOverDialog() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) =>
            AlertDialog(
              title: Text(_gameStatus ?? 'Game Over'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    currentBoard.winner == PieceColor.white
                        ? Icons.emoji_events
                        : currentBoard.winner == PieceColor.black
                        ? Icons.computer
                        : Icons.handshake,
                    size: 64,
                    color: currentBoard.winner == PieceColor.white
                        ? Colors.amber
                        : currentBoard.winner == PieceColor.black
                        ? Colors.blue
                        : Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    currentBoard.winner == PieceColor.white
                        ? '🎉 Congratulations! You won!'
                        : currentBoard.winner == PieceColor.black
                        ? '💪 AI wins! Try again?'
                        : '🤝 Draw! Well played!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total moves: ${moveHistory.length}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('Exit'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _newGame();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('New Game'),
                ),
              ],
            ),
      );
    });
  }

  void _updateGameStatus() {
    if (currentBoard.isGameOver) return;

    final isInCheck = _ai.isInCheck(currentBoard, currentBoard.isWhiteTurn);

    if (isInCheck) {
      _gameStatus =
      '${currentBoard.isWhiteTurn ? "White" : "Black"} is in check!';
    } else {
      _gameStatus = '${currentBoard.isWhiteTurn ? "White" : "Black"} to move';
    }
  }

  void _handleSquareTap(Position position) {
    if (_isThinking || !currentBoard.isWhiteTurn || currentBoard.isGameOver ||
        _isAnimating) return;

    final piece = currentBoard.squares[position.row][position.col];

    if (selectedPosition == null) {
      if (piece != null && piece.isWhite == currentBoard.isWhiteTurn) {
        setState(() {
          selectedPosition = position;
          validMoves = _ai.getLegalMovesForPiece(currentBoard, position);
        });
      }
    } else {
      if (validMoves.contains(position)) {
        _makeMove(selectedPosition!, position);
      } else if (piece != null && piece.isWhite == currentBoard.isWhiteTurn) {
        setState(() {
          selectedPosition = position;
          validMoves = _ai.getLegalMovesForPiece(currentBoard, position);
        });
      } else {
        setState(() {
          selectedPosition = null;
          validMoves = [];
        });
      }
    }
  }

  String _positionToNotation(Position pos) {
    const files = 'abcdefgh';
    return '${files[pos.col]}${8 - pos.row}';
  }

  void _newGame() {
    setState(() {
      currentBoard = ChessBoard.initial();
      moveHistory.clear();
      selectedPosition = null;
      validMoves = [];
      _gameStatus = 'White to move';
      _lastAIEvaluation = null;
      _lastMoveFrom = null;
      _lastMoveTo = null;
    });
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Settings'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette),
                    title: const Text('Change Theme'),
                    onTap: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => const ThemeSelector(),
                      );
                    },
                  ),
                  ListTile(
                    leading: Icon(
                        _soundService.soundEnabled ? Icons.volume_up : Icons
                            .volume_off),
                    title: const Text('Sound Effects'),
                    trailing: Switch(
                      value: _soundService.soundEnabled,
                      onChanged: (value) {
                        setState(() {
                          _soundService.setSoundEnabled(value);
                        });
                      },
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                        _soundService.musicEnabled ? Icons.music_note : Icons
                            .music_off),
                    title: const Text('Background Music'),
                    trailing: Switch(
                      value: _soundService.musicEnabled,
                      onChanged: (value) {
                        setState(() {
                          _soundService.setMusicEnabled(value);
                          if (value) {
                            _soundService.playBackgroundMusic();
                          }
                        });
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.speed),
                    title: const Text('Animation Speed'),
                    subtitle: Text(_getAnimationSpeedName()),
                    trailing: PopupMenuButton<AnimationSpeed>(
                      initialValue: _animService.speed,
                      onSelected: (speed) {
                        setState(() {
                          _animService.setSpeed(speed);
                        });
                      },
                      itemBuilder: (context) =>
                      [
                        const PopupMenuItem(
                          value: AnimationSpeed.slow,
                          child: Text('Slow'),
                        ),
                        const PopupMenuItem(
                          value: AnimationSpeed.normal,
                          child: Text('Normal'),
                        ),
                        const PopupMenuItem(
                          value: AnimationSpeed.fast,
                          child: Text('Fast'),
                        ),
                        const PopupMenuItem(
                          value: AnimationSpeed.instant,
                          child: Text('Instant'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  String _getAnimationSpeedName() {
    switch (_animService.speed) {
      case AnimationSpeed.slow:
        return 'Slow';
      case AnimationSpeed.normal:
        return 'Normal';
      case AnimationSpeed.fast:
        return 'Fast';
      case AnimationSpeed.instant:
        return 'Instant';
    }
  }

  void _changeDifficulty() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Select Difficulty'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDifficultyOption(
                  'Easy',
                  'Random moves with capture preference',
                  Icons.sentiment_satisfied,
                  Colors.green,
                  AIDifficulty.easy,
                ),
                const SizedBox(height: 12),
                _buildDifficultyOption(
                  'Medium',
                  'Strategic play with depth 2-3 search',
                  Icons.psychology,
                  Colors.orange,
                  AIDifficulty.medium,
                ),
                const SizedBox(height: 12),
                _buildDifficultyOption(
                  'Hard',
                  'Strong AI with depth 4 minimax',
                  Icons.emoji_events,
                  Colors.red,
                  AIDifficulty.hard,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
    );
  }

  Widget _buildDifficultyOption(String title, String subtitle, IconData icon,
      Color color, AIDifficulty difficulty) {
    final isSelected = currentDifficulty == difficulty;

    return InkWell(
      onTap: () {
        setState(() => currentDifficulty = difficulty);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Difficulty set to $title'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : Colors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }

  void _undoLastMove() {
    if (moveHistory.isEmpty || moveHistory.length < 2) return;

    setState(() {
      moveHistory.removeLast();
      moveHistory.removeLast();
      currentBoard = ChessBoard.initial();
      _replayMoves();
      _updateGameStatus();
      _lastAIEvaluation = null;
      _lastMoveFrom = null;
      _lastMoveTo = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Moves undone'), duration: Duration(seconds: 1)),
    );
  }

  void _replayMoves() {
    for (final move in moveHistory) {
      final fromCol = move[0].codeUnitAt(0) - 'a'.codeUnitAt(0);
      final fromRow = 8 - int.parse(move[1]);
      final toCol = move[2].codeUnitAt(0) - 'a'.codeUnitAt(0);
      final toRow = 8 - int.parse(move[3]);

      currentBoard.movePiece(
          Position(fromRow, fromCol), Position(toRow, toCol));
    }
  }

  Widget _buildEvaluationPanel() {
    final eval = _lastAIEvaluation!['evaluation'];
    final topMoves = _lastAIEvaluation!['topMoves'] as List<
        Map<String, dynamic>>?;

    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.deepPurple.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, size: 20, color: Colors.deepPurple),
              const SizedBox(width: 8),
              Text(
                'AI Analysis',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade900,
                ),
              ),
              const Spacer(),
              Text(
                'Score: ${(eval['score'] as double).toStringAsFixed(1)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildEvalChip('Depth: ${eval['depth']}', Icons.layers),
              const SizedBox(width: 8),
              _buildEvalChip('Nodes: ${eval['nodes']}', Icons.hub),
            ],
          ),
          if (topMoves != null && topMoves.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Top Moves:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: topMoves.take(3).map((moveData) {
                return Chip(
                  label: Text(
                    '${moveData['notation']} (${(moveData['score'] as double)
                        .toStringAsFixed(0)})',
                    style: const TextStyle(fontSize: 11),
                  ),
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEvalChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.deepPurple.shade600),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.deepPurple.shade800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AI Game - ${_getDifficultyName()}'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (_lastAIEvaluation != null)
            IconButton(
              icon: Icon(
                  _showEvaluation ? Icons.analytics : Icons.analytics_outlined),
              onPressed: () =>
                  setState(() => _showEvaluation = !_showEvaluation),
              tooltip: 'Show AI Analysis',
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: moveHistory.length >= 2 && !_isThinking &&
                !currentBoard.isGameOver
                ? _undoLastMove
                : null,
            tooltip: 'Undo Move',
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: !_isThinking ? _changeDifficulty : null,
            tooltip: 'Change Difficulty',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: !_isThinking ? _newGame : null,
            tooltip: 'New Game',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildGameInfoBar(),
            if (_showEvaluation && _lastAIEvaluation != null)
              _buildEvaluationPanel(),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: _buildChessBoard(),
                ),
              ),
            ),
            _buildMoveHistory(),
          ],
        ),
      ),
    );
  }

  String _getDifficultyName() {
    switch (currentDifficulty) {
      case AIDifficulty.easy:
        return 'Easy';
      case AIDifficulty.medium:
        return 'Medium';
      case AIDifficulty.hard:
        return 'Hard';
    }
  }

  Widget _buildGameInfoBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: currentBoard.isWhiteTurn ? Colors.white : Colors.black,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey[800]!, width: 2),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _gameStatus ?? 'White to move',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (_isThinking)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Text(
              'Move ${(moveHistory.length / 2).ceil() + 1}',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildChessBoard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;

        return ListenableBuilder(
          listenable: _themeService,
          builder: (context, _) {
            final theme = _themeService.currentTheme;

            return SizedBox(
              width: size,
              height: size,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                ),
                itemCount: 64,
                itemBuilder: (context, index) {
                  final row = index ~/ 8;
                  final col = index % 8;
                  final position = Position(row, col);
                  final piece = currentBoard.squares[row][col];

                  final isLight = (row + col) % 2 == 0;
                  final isSelected = selectedPosition == position;
                  final isValidMove = validMoves.contains(position);
                  final isLastMoveFrom = _lastMoveFrom == position;
                  final isLastMoveTo = _lastMoveTo == position;

                  // Check if king is in check on this square
                  final isKingInCheck = piece != null &&
                      piece.typeString == 'k' &&
                      _ai.isInCheck(currentBoard, piece.isWhite);

                  Color squareColor;
                  if (isKingInCheck) {
                    squareColor = theme.checkHighlight;
                  } else if (isSelected) {
                    squareColor = theme.selectedSquare;
                  } else if (isLastMoveFrom || isLastMoveTo) {
                    squareColor = theme.lastMoveHighlight;
                  } else if (isValidMove) {
                    squareColor = theme.validMoveSquare;
                  } else {
                    squareColor =
                    isLight ? theme.lightSquare : theme.darkSquare;
                  }

                  return GestureDetector(
                    onTap: () => _handleSquareTap(position),
                    child: AnimatedContainer(
                      duration: _animService.highlightDuration,
                      decoration: BoxDecoration(
                        color: squareColor,
                        border: Border.all(color: Colors.black12, width: 0.5),
                      ),
                      child: Stack(
                        children: [
                          if (col == 0)
                            Positioned(
                              left: 2,
                              top: 2,
                              child: Text(
                                '${8 - row}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isLight ? Colors.black54 : Colors
                                      .white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (row == 7)
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Text(
                                String.fromCharCode('a'.codeUnitAt(0) + col),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isLight ? Colors.black54 : Colors
                                      .white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (piece != null)
                            Center(
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    piece.symbol,
                                    style: const TextStyle(fontSize: 40),
                                  ),
                                ),
                              ),
                            ),
                          if (isValidMove && piece == null)
                            Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.black38,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          if (isValidMove && piece != null)
                            Center(
                              child: Container(
                                width: size / 10,
                                height: size / 10,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.red, width: 3),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
  Widget _buildMoveHistory() {
    return Container(
      height: 75,  // Reduced to fix overflow
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
            child: const Text(
              'Move History',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          Expanded(
            child: moveHistory.isEmpty
                ? Center(
              child: Text(
                'No moves yet',
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            )
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: (moveHistory.length / 2).ceil(),
              itemBuilder: (context, index) {
                final moveNumber = index + 1;
                final whiteMove = moveHistory[index * 2];
                final blackMove = index * 2 + 1 < moveHistory.length
                    ? moveHistory[index * 2 + 1]
                    : null;

                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$moveNumber.',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        whiteMove,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (blackMove != null)
                        Text(
                          blackMove,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
