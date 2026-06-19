class StepState {
  const StepState({
    required this.day,
    required this.steps,
    required this.goal,
    required this.isPaused,
    required this.isLoading,
    required this.sensorAvailable,
    required this.status,
  });

  factory StepState.initial() => StepState(
    day: DateTime.now(),
    steps: 0,
    goal: 10000,
    isPaused: false,
    isLoading: true,
    sensorAvailable: true,
    status: 'Starting counter',
  );

  final DateTime day;
  final int steps;
  final int goal;
  final bool isPaused;
  final bool isLoading;
  final bool sensorAvailable;
  final String status;

  double get progress => goal == 0 ? 0 : (steps / goal).clamp(0, 1);

  StepState copyWith({
    DateTime? day,
    int? steps,
    int? goal,
    bool? isPaused,
    bool? isLoading,
    bool? sensorAvailable,
    String? status,
  }) => StepState(
    day: day ?? this.day,
    steps: steps ?? this.steps,
    goal: goal ?? this.goal,
    isPaused: isPaused ?? this.isPaused,
    isLoading: isLoading ?? this.isLoading,
    sensorAvailable: sensorAvailable ?? this.sensorAvailable,
    status: status ?? this.status,
  );
}
