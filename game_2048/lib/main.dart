import 'package:flutter/material.dart';
import 'core/game_engine.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '2048 Flutter',
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final ge = GameEngine(size: 4);

  @override
  void initState() {
    super.initState();
    ge.newGame();
  }

  void _doMove(Direction d) {
    setState(() {
      ge.move(d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = ge.size;
    return Scaffold(
      backgroundColor: const Color(0xfffaf8ef),
      appBar: AppBar(
        title: Text('2048 • Score ${ge.score} • Best ${ge.bestScore}'),
        actions: [
          IconButton(
            onPressed: () => setState(() => ge.newGame()),
            icon: const Icon(Icons.refresh),
            tooltip: 'Nouvelle partie',
          ),
        ],
        backgroundColor: const Color(0xffbbada0),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xffbbada0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: n,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: n * n,
                    itemBuilder: (context, index) {
                      final r = index ~/ n;
                      final c = index % n;
                      final v = ge.board[r][c];
                      return Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: v == 0
                              ? const Color(0xffcdc1b4)
                              : const Color(0xffeee4da),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          v == 0 ? '' : '$v',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            color: v <= 4
                                ? const Color(0xff776e65)
                                : Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Contrôles simples (on ajoutera le swipe après)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                IconButton(
                  onPressed: () => _doMove(Direction.up),
                  icon: const Icon(Icons.keyboard_arrow_up, size: 36),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => _doMove(Direction.left),
                      icon: const Icon(Icons.keyboard_arrow_left, size: 36),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () => _doMove(Direction.right),
                      icon: const Icon(Icons.keyboard_arrow_right, size: 36),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => _doMove(Direction.down),
                  icon: const Icon(Icons.keyboard_arrow_down, size: 36),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
