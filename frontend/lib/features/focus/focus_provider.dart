import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/features/focus/focus_service.dart';

enum FocusMode { focus, shortBreak, longBreak }

class FocusTimerState {
  final int timeLeft; // in seconds
  final bool isRunning;
  final FocusMode mode;
  final int sessionCount;
  final String currentGoal;

  FocusTimerState({
    required this.timeLeft,
    required this.isRunning,
    required this.mode,
    required this.sessionCount,
    required this.currentGoal,
  });

  FocusTimerState copyWith({
    int? timeLeft,
    bool? isRunning,
    FocusMode? mode,
    int? sessionCount,
    String? currentGoal,
  }) {
    return FocusTimerState(
      timeLeft: timeLeft ?? this.timeLeft,
      isRunning: isRunning ?? this.isRunning,
      mode: mode ?? this.mode,
      sessionCount: sessionCount ?? this.sessionCount,
      currentGoal: currentGoal ?? this.currentGoal,
    );
  }
}

class FocusTimerNotifier extends StateNotifier<FocusTimerState> {
  FocusTimerNotifier() : super(_initialState());

  static FocusTimerState _initialState() {
    return FocusTimerState(
      timeLeft: 25 * 60,
      isRunning: false,
      mode: FocusMode.focus,
      sessionCount: FocusService.instance.getTodaySessionCount(),
      currentGoal: '',
    );
  }

  Timer? _timer;

  void setMode(FocusMode mode) {
    stop();
    int seconds = 25 * 60;
    if (mode == FocusMode.shortBreak) seconds = 5 * 60;
    if (mode == FocusMode.longBreak) seconds = 15 * 60;
    state = state.copyWith(mode: mode, timeLeft: seconds);
  }

  void updateGoal(String goal) {
    state = state.copyWith(currentGoal: goal);
  }

  void start() {
    if (state.isRunning) return;
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timeLeft > 0) {
        state = state.copyWith(timeLeft: state.timeLeft - 1);
      } else {
        _onFinished();
      }
    });
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void stop() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
    setMode(state.mode); // Reset to current mode duration
  }

  Future<void> _onFinished() async {
    pause();
    if (state.mode == FocusMode.focus) {
      await FocusService.instance.completeSession(
        goal: state.currentGoal.isEmpty ? 'Focus Session' : state.currentGoal,
        durationMinutes: 25,
      );
      state = state.copyWith(
        sessionCount: FocusService.instance.getTodaySessionCount(),
      );
    }
    // Chime handled in UI listener
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final focusTimerProvider = StateNotifierProvider<FocusTimerNotifier, FocusTimerState>((ref) {
  return FocusTimerNotifier();
});
