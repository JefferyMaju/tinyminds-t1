import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/child.dart';
import '../models/learning_profile.dart';
import '../api/mock_api.dart';

import 'app_settings_provider.dart';

final childProvider = FutureProvider<Child>((ref) => MockApi.getChild());

final profileProvider = FutureProvider<LearningProfile>((ref) => MockApi.getLearningProfile());

final weeklyProgressProvider = FutureProvider<Map<String, List<int>>>((ref) => MockApi.getProgress());

class ChildStateNotifier extends Notifier<AsyncValue<Child>> {
  @override
  AsyncValue<Child> build() {
    final canonicalBuddy = ref.watch(appSettingsProvider.select((s) => s.buddy));
    return AsyncValue.data(MockApi.defaultChild.copyWith(buddy: canonicalBuddy));
  }

  Future<void> load() async {
    final canonicalBuddy = ref.read(appSettingsProvider).buddy;
    final child = await MockApi.getChild();
    state = AsyncValue.data(child.copyWith(buddy: canonicalBuddy));
  }

  void update(Child Function(Child) fn) {
    final canonicalBuddy = ref.read(appSettingsProvider).buddy;
    state.whenData((c) => state = AsyncValue.data(fn(c).copyWith(buddy: canonicalBuddy)));
  }
}

final childStateProvider = NotifierProvider<ChildStateNotifier, AsyncValue<Child>>(ChildStateNotifier.new);
