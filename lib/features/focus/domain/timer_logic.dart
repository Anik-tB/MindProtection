enum TimerStatus { idle, running, paused, completed }

enum FocusMode { pomodoro, shortBreak, longBreak, custom, stopwatch }

/// The state of the timer. While it runs only the moment of the start or the end
/// is kept, and the shown time is worked out from the clock. That way it stays
/// right when Android stops the app or the screen is off.
class FocusTimerState {
  const FocusTimerState({
    this.status = TimerStatus.idle,
    this.mode = FocusMode.pomodoro,
    this.subject = 'General',
    this.isDeepFocus = false,
    this.totalDurationSeconds = 1500,
    this.durationSecondsRemaining = 1500,
    this.anchor,
    this.startedAt,
    this.finishedRounds = 0,
  });

  final TimerStatus status;
  final FocusMode mode;
  final String subject;
  final bool isDeepFocus;
  final int totalDurationSeconds;

  /// Seconds left, or seconds gone for the stopwatch.
  final int durationSecondsRemaining;

  /// While running: the end, or for the stopwatch the (moved) start.
  final DateTime? anchor;

  /// When this session was first started.
  final DateTime? startedAt;

  /// Pomodoros finished today, for the long break after every fourth.
  final int finishedRounds;

  bool get isWork => mode != FocusMode.shortBreak && mode != FocusMode.longBreak;
  bool get isStopwatch => mode == FocusMode.stopwatch;

  static int secondsFor(FocusMode mode) => switch (mode) {
        FocusMode.pomodoro => 25 * 60,
        FocusMode.shortBreak => 5 * 60,
        FocusMode.longBreak => 15 * 60,
        FocusMode.custom => 30 * 60,
        FocusMode.stopwatch => 0,
      };

  FocusTimerState copyWith({
    TimerStatus? status,
    FocusMode? mode,
    String? subject,
    bool? isDeepFocus,
    int? totalDurationSeconds,
    int? durationSecondsRemaining,
    DateTime? anchor,
    DateTime? startedAt,
    int? finishedRounds,
  }) =>
      FocusTimerState(
        status: status ?? this.status,
        mode: mode ?? this.mode,
        subject: subject ?? this.subject,
        isDeepFocus: isDeepFocus ?? this.isDeepFocus,
        totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
        durationSecondsRemaining: durationSecondsRemaining ?? this.durationSecondsRemaining,
        anchor: anchor ?? this.anchor,
        startedAt: startedAt ?? this.startedAt,
        finishedRounds: finishedRounds ?? this.finishedRounds,
      );

  FocusTimerState start(DateTime now) => copyWith(
        status: TimerStatus.running,
        startedAt: status == TimerStatus.paused ? startedAt : now,
        anchor: isStopwatch
            ? now.subtract(Duration(seconds: durationSecondsRemaining))
            : now.add(Duration(seconds: durationSecondsRemaining)),
      );

  /// The state at [now]. The status becomes completed once the end is reached.
  FocusTimerState at(DateTime now) {
    if (status != TimerStatus.running || anchor == null) return this;
    if (isStopwatch) {
      return copyWith(durationSecondsRemaining: now.difference(anchor!).inSeconds.clamp(0, 1 << 30));
    }
    // Rounded up: a second that has begun is still shown.
    final left = (anchor!.difference(now).inMilliseconds / 1000).ceil();
    if (left <= 0) return copyWith(status: TimerStatus.completed, durationSecondsRemaining: 0);
    return copyWith(durationSecondsRemaining: left > totalDurationSeconds ? totalDurationSeconds : left);
  }

  /// Ready again, with the full time.
  FocusTimerState cleared() => FocusTimerState(
        mode: mode,
        subject: subject,
        isDeepFocus: isDeepFocus,
        totalDurationSeconds: totalDurationSeconds,
        durationSecondsRemaining: isStopwatch ? 0 : totalDurationSeconds,
        finishedRounds: finishedRounds,
      );

  FocusTimerState inMode(FocusMode mode) => FocusTimerState(
        mode: mode,
        subject: subject,
        isDeepFocus: isDeepFocus,
        totalDurationSeconds: secondsFor(mode),
        durationSecondsRemaining: secondsFor(mode),
        finishedRounds: finishedRounds,
      );

  /// What comes after this one: a break after work, work after a break.
  FocusMode get nextMode {
    if (!isWork) return FocusMode.pomodoro;
    return finishedRounds > 0 && finishedRounds % 4 == 0 ? FocusMode.longBreak : FocusMode.shortBreak;
  }

  Map<String, dynamic> toJson() => {
        'status': status.name,
        'mode': mode.name,
        'subject': subject,
        'deep': isDeepFocus,
        'total': totalDurationSeconds,
        'left': durationSecondsRemaining,
        'anchor': anchor?.millisecondsSinceEpoch,
        'startedAt': startedAt?.millisecondsSinceEpoch,
        'rounds': finishedRounds,
      };

  factory FocusTimerState.fromJson(Map<String, dynamic> json) {
    DateTime? time(String key) =>
        json[key] is int ? DateTime.fromMillisecondsSinceEpoch(json[key] as int) : null;
    return FocusTimerState(
      status: TimerStatus.values.asNameMap()[json['status']] ?? TimerStatus.idle,
      mode: FocusMode.values.asNameMap()[json['mode']] ?? FocusMode.pomodoro,
      subject: '${json['subject'] ?? 'General'}',
      isDeepFocus: json['deep'] == true,
      totalDurationSeconds: (json['total'] as num?)?.toInt() ?? 1500,
      durationSecondsRemaining: (json['left'] as num?)?.toInt() ?? 1500,
      anchor: time('anchor'),
      startedAt: time('startedAt'),
      finishedRounds: (json['rounds'] as num?)?.toInt() ?? 0,
    );
  }
}
