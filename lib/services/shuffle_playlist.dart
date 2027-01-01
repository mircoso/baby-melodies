import 'dart:collection';
import 'dart:math';

/// Endless shuffled playlist: every item plays once before any repeats, and the
/// first item of a new round is never the last item of the previous one.
class ShufflePlaylist<T> {
  ShufflePlaylist(List<T> items, {Random? random})
    : _items = List.unmodifiable(items),
      _random = random ?? Random() {
    if (items.isEmpty) {
      throw ArgumentError.value(items, 'items', 'The playlist needs at least one item.');
    }
  }

  final List<T> _items;
  final Random _random;
  final Queue<T> _queue = Queue<T>();
  T? _last;
  bool _hasLast = false;

  T next() {
    if (_queue.isEmpty) {
      _refill();
    }

    final item = _queue.removeFirst();
    _last = item;
    _hasLast = true;
    return item;
  }

  /// Forgets the current round so the next call starts a fresh shuffle.
  void reset() {
    _queue.clear();
    _hasLast = false;
    _last = null;
  }

  void _refill() {
    final round = List<T>.of(_items)..shuffle(_random);

    // Avoid hearing the same item twice in a row across rounds.
    if (_hasLast && round.length > 1 && round.first == _last) {
      final swapWith = 1 + _random.nextInt(round.length - 1);
      final first = round[0];
      round[0] = round[swapWith];
      round[swapWith] = first;
    }

    _queue.addAll(round);
  }
}
