import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/child.dart';
import '../models/learning_profile.dart';
import '../api/mock_api.dart';

final childProvider = FutureProvider<Child>((ref) => MockApi.getChild());

final profileProvider = FutureProvider<LearningProfile>((ref) => MockApi.getLearningProfile());

final weeklyProgressProvider = FutureProvider<Map<String, List<int>>>((ref) => MockApi.getProgress());

class ChildStateNotifier extends Notifier<AsyncValue<Child>> {
  @override
  AsyncValue<Child> build() {
    return const AsyncValue.data(MockApi.defaultChild);
  }

  Future<void> load() async {
    state = await AsyncValue.guard(() => MockApi.getChild());
  }

  void update(Child Function(Child) fn) {
    state.whenData((c) => state = AsyncValue.data(fn(c)));
  }
}

final childStateProvider = NotifierProvider<ChildStateNotifier, AsyncValue<Child>>(ChildStateNotifier.new);
