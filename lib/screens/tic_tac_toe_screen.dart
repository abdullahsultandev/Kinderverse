import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../widgets/animated_background.dart';
import '../services/haptic_service.dart';
import '../providers/audio_provider.dart';

enum GameMode { solo, multiplayer }

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  late List<String> board;
  late bool xTurn;
  String? winner;
  bool isDraw = false;
  late ConfettiController _confettiController;
  GameMode _gameMode = GameMode.solo;
  bool _isBotThinking = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _resetGame();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      xTurn = true;
      winner = null;
      isDraw = false;
      _isBotThinking = false;
    });
    _confettiController.stop();
  }

  void _handleTap(int index) {
    if (board[index] != '' || winner != null || isDraw || _isBotThinking) return;

    HapticService.light();
    _makeMove(index);

    if (_gameMode == GameMode.solo && winner == null && !isDraw && !xTurn) {
      _botMove();
    }
  }

  void _makeMove(int index) {
    setState(() {
      board[index] = xTurn ? 'X' : 'O';
      _checkWinner();
      // Only toggle turn if the game is still going
      if (winner == null && !isDraw) {
        xTurn = !xTurn;
      }
    });
  }

  Future<void> _botMove() async {
    setState(() => _isBotThinking = true);
    await Future.delayed(const Duration(milliseconds: 600));

    int move = _getBestMove();
    if (move != -1) {
      _makeMove(move);
    }
    setState(() => _isBotThinking = false);
  }

  int _getBestMove() {
    // 1. Can bot win?
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        if (_checkWinPreview(board) == 'O') {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }

    // 2. Can bot block player?
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'X';
        if (_checkWinPreview(board) == 'X') {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }

    // 3. Strategic moves: center, then corners, then random
    if (board[4] == '') return 4;

    List<int> corners = [0, 2, 6, 8];
    corners.shuffle();
    for (int corner in corners) {
      if (board[corner] == '') return corner;
    }

    // 4. Random available move
    List<int> available = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') available.add(i);
    }
    if (available.isNotEmpty) {
      return (available..shuffle()).first;
    }

    return -1;
  }

  String? _checkWinPreview(List<String> b) {
    List<List<int>> winConditions = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (var condition in winConditions) {
      if (b[condition[0]] != '' &&
          b[condition[0]] == b[condition[1]] &&
          b[condition[0]] == b[condition[2]]) {
        return b[condition[0]];
      }
    }
    return null;
  }

  void _checkWinner() {
    List<List<int>> winConditions = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (var condition in winConditions) {
      if (board[condition[0]] != '' &&
          board[condition[0]] == board[condition[1]] &&
          board[condition[0]] == board[condition[2]]) {
        winner = board[condition[0]];

        // Only celebrate if it's NOT the bot winning in solo mode
        bool isBotWin = _gameMode == GameMode.solo && winner == 'O';
        if (!isBotWin) {
          _confettiController.play();
          HapticService.celebration();
          context.read<AudioProvider>().playSound('audio/congrats.mp3');
        } else {
          HapticService.medium();
        }
        return;
      }
    }

    if (!board.contains('')) {
      isDraw = true;
    }
  }

  Widget _modeButton(String title, GameMode mode) {
    bool isActive = _gameMode == mode;
    return GestureDetector(
      onTap: () {
        if (_gameMode != mode) {
          setState(() {
            _gameMode = mode;
            _resetGame();
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color:
              isActive
                  ? Colors.deepPurple
                  : Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color:
                isActive
                    ? Colors.deepPurple
                    : Colors.deepPurple.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.deepPurple.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.deepPurple,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String statusText = '';
    if (winner != null) {
      statusText = _gameMode == GameMode.solo && winner == 'O'
          ? '🤖 Bot Wins!'
          : 'Winner: $winner';
    } else if (isDraw) {
      statusText = "It's a Draw!";
    } else if (_isBotThinking) {
      statusText = '🤖 Bot is thinking...';
    } else if (_gameMode == GameMode.multiplayer) {
      statusText = 'Turn: ${xTurn ? 'X' : 'O'}';
    }

    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // Custom header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.deepPurple,
                              size: 28,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const Align(
                          alignment: Alignment.center,
                          child: Text(
                            '🎮 Tic Tac Toe',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Mode Selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _modeButton('Solo', GameMode.solo),
                      const SizedBox(width: 12),
                      _modeButton('Friends', GameMode.multiplayer),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Fixed height status area to prevent layout shifts
                  SizedBox(
                    height: 60,
                    child: statusText.isNotEmpty
                        ? Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.deepPurple.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                              ),
                              child: Text(
                                statusText,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                        itemCount: 9,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _handleTap(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.deepPurpleAccent.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(4, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  board[index],
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        board[index] == 'X'
                                            ? Colors.orange
                                            : Colors.green,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: ElevatedButton(
                      onPressed: _resetGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Restart Game',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
