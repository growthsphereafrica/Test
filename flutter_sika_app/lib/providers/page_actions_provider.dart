import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PageAction {
  final String key;
  final String label;
  final VoidCallback action;

  const PageAction({
    required this.key,
    required this.label,
    required this.action,
  });
}

final pageActionsProvider = StateNotifierProvider<PageActionsNotifier, List<PageAction>>((ref) {
  return PageActionsNotifier();
});

class PageActionsNotifier extends StateNotifier<List<PageAction>> {
  PageActionsNotifier() : super([]);

  void register(String key, String label, VoidCallback action) {
    state = [
      ...state.where((a) => a.key != key),
      PageAction(key: key, label: label, action: action),
    ];
  }

  void clear() {
    state = [];
  }

  PageAction? findByKey(String key) {
    try {
      return state.firstWhere((a) => a.key == key);
    } catch (_) {
      return null;
    }
  }
}
