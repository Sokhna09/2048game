// lib/core/game_engine.dart
import 'dart:math';

/// Directions possibles
enum Direction { up, down, left, right }

/// Moteur de jeu 2048 — logique pure (aucun widget Flutter ici).
class GameEngine {
  GameEngine({this.size = 4, Random? rng})
      : assert(size >= 2),
        _rng = rng ?? Random() {
    board = List.generate(size, (_) => List.filled(size, 0));
  }

  /// Taille du plateau (N x N)
  final int size;

  /// RNG (injectable pour les tests)
  final Random _rng;

  /// Plateau
  late List<List<int>> board;

  /// Score courant
  int score = 0;

  /// Meilleur score (à persister côté appli si besoin)
  int bestScore = 0;

  /// Hooks pour tests (rendent le spawn déterministe si fournis)
  int Function(int emptiesCount)? onChooseEmptyIndexForTest; // 0..n-1
  int Function()? onChooseTileValueForTest; // retourne 2 ou 4

  /// Indique si plus aucun coup n’est possible
  bool get isGameOver => _isGameOver();

  // ---------------------------------------------------------------------------
  // API publique
  // ---------------------------------------------------------------------------

  /// Réinitialise le plateau et ajoute 2 tuiles.
  void newGame() {
    score = 0;
    board = List.generate(size, (_) => List.filled(size, 0));
    _spawnRandomTile();
    _spawnRandomTile();
  }

  /// Effectue un mouvement. Retourne true si le plateau a changé.
  bool move(Direction dir) {
    final before = _clone(board);

    switch (dir) {
      case Direction.left:
        _moveLeftAll();
        break;
      case Direction.right:
        _reverseRows();
        _moveLeftAll();
        _reverseRows();
        break;
      case Direction.up:
        _transpose();
        _moveLeftAll();
        _transpose();
        break;
      case Direction.down:
        _transpose();
        _reverseRows();
        _moveLeftAll();
        _reverseRows();
        _transpose();
        break;
    }

    final changed = !_equals(before, board);
    if (changed) {
      _spawnRandomTile();
      if (score > bestScore) bestScore = score;
    }
    return changed;
  }

  // ---------------------------------------------------------------------------
  // Cœur de logique
  // ---------------------------------------------------------------------------

  /// Applique "compression à gauche + fusion" pour chaque ligne.
  void _moveLeftAll() {
    for (var r = 0; r < size; r++) {
      final res = _compressAndMergeRow(board[r]);
      board[r] = res.row;
      score += res.gained;
    }
  }

  /// Compresse à gauche et fusionne une seule fois par paire adjacente.
  /// ex: [2,2,2,0] -> [4,2,0,0], score += 4
  _RowResult _compressAndMergeRow(List<int> row) {
    final nonZero = row.where((v) => v != 0).toList();
    int gained = 0;
    final merged = <int>[];

    int i = 0;
    while (i < nonZero.length) {
      if (i < nonZero.length - 1 && nonZero[i] == nonZero[i + 1]) {
        final v = nonZero[i] * 2;
        merged.add(v);
        gained += v;
        i += 2; // on saute la paire fusionnée
      } else {
        merged.add(nonZero[i]);
        i += 1;
      }
    }
    // padding à droite pour garder la longueur = size
    while (merged.length < size) {
      merged.add(0);
    }
    return _RowResult(List<int>.from(merged), gained);
  }

  /// Fait apparaître une tuile 2 (90%) ou 4 (10%) sur une case vide aléatoire.
  void _spawnRandomTile() {
    final empties = <(int, int)>[];
    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        if (board[i][j] == 0) empties.add((i, j));
      }
    }
    if (empties.isEmpty) return;

    final idx = onChooseEmptyIndexForTest != null
        ? onChooseEmptyIndexForTest!(empties.length)
        : _rng.nextInt(empties.length);

    final (r, c) = empties[idx];

    final value = onChooseTileValueForTest != null
        ? onChooseTileValueForTest!()
        : (_rng.nextDouble() < 0.9 ? 2 : 4);

    board[r][c] = value;
  }

  bool _isGameOver() {
    // 1) Case vide disponible ?
    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        if (board[i][j] == 0) return false;
      }
    }
    // 2) Fusion adjacente possible ?
    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        final v = board[i][j];
        if (i + 1 < size && board[i + 1][j] == v) return false;
        if (j + 1 < size && board[i][j + 1] == v) return false;
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Utils matrice
  // ---------------------------------------------------------------------------

  void _transpose() {
    for (var i = 0; i < size; i++) {
      for (var j = i + 1; j < size; j++) {
        final tmp = board[i][j];
        board[i][j] = board[j][i];
        board[j][i] = tmp;
      }
    }
  }

  void _reverseRows() {
    for (var i = 0; i < size; i++) {
      board[i] = board[i].reversed.toList();
    }
  }

  static List<List<int>> _clone(List<List<int>> m) =>
      [for (final r in m) List<int>.from(r)];

  static bool _equals(List<List<int>> a, List<List<int>> b) {
    for (var i = 0; i < a.length; i++) {
      for (var j = 0; j < a[i].length; j++) {
        if (a[i][j] != b[i][j]) return false;
      }
    }
    return true;
  }
}

/// Résultat de la compression/fusion d’une ligne
class _RowResult {
  final List<int> row;
  final int gained;
  _RowResult(this.row, this.gained);
}
