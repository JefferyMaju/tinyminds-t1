import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session_result.dart';

class ActivityResultsNotifier extends Notifier<List<ActivityResult>> {
  @override
  List<ActivityResult> build() => [];

  void addResult(ActivityResult result) {
    state = [...state, result];
  }

  void clear() {
    state = [];
  }
}

final activityResultsProvider =
    NotifierProvider<ActivityResultsNotifier, List<ActivityResult>>(ActivityResultsNotifier.new);
