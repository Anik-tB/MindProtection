import 'package:isar/isar.dart';

import '../../features/blocking/data/models/screen_time_model.dart';
import '../../features/focus/data/models/focus_session_model.dart';
import '../../features/gamification/data/models/gamification_model.dart';
import '../../features/habits/data/models/habit_model.dart';
import '../../features/planner/data/models/goal_model.dart';
import '../../features/planner/data/models/routine_model.dart';
import '../../features/planner/data/models/task_model.dart';
import '../../features/recovery/data/models/recovery_event_model.dart';
import '../../features/recovery/data/models/sobriety_model.dart';
import '../../features/wellbeing/data/models/wellbeing_model.dart';

class IsarService {
  static Future<Isar> open(String directory, {String name = Isar.defaultName}) => Isar.open(
        [
          FocusSessionModelSchema,
          TaskModelSchema,
          HabitModelSchema,
          ScreenTimeModelSchema,
          SobrietyModelSchema,
          RecoveryEventModelSchema,
          RoutineModelSchema,
          GoalModelSchema,
          WellbeingLogModelSchema,
          GamificationModelSchema,
        ],
        directory: directory,
        name: name,
      );
}
