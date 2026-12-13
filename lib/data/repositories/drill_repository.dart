import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:bankai_basketball/domain/models/drill.dart';

/// Repository responsible for loading and querying drill content from assets/content/drills.json.
///
/// Follows PRD section 13.5 and AGENTS.md section 8.
class DrillRepository {
  DrillRepository({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;
  List<Drill>? _cachedDrills;

  /// Loads all drills from assets/content/drills.json.
  Future<List<Drill>> loadDrills() async {
    if (_cachedDrills != null) {
      return _cachedDrills!;
    }

    try {
      final jsonString = await _assetBundle.loadString(
        'assets/content/drills.json',
      );
      final list = jsonDecode(jsonString) as List<dynamic>;
      final drills = list
          .map((item) => Drill.fromJson(item as Map<String, dynamic>))
          .toList();
      _cachedDrills = drills;
      return drills;
    } catch (_) {
      // Fallback: If asset loading fails or in isolated tests, provide default drills
      return defaultDrillCatalog;
    }
  }

  /// Synchronously returns cached drills or defaults if already loaded.
  List<Drill> getDrillsSync() {
    return _cachedDrills ?? defaultDrillCatalog;
  }
}

/// In-memory drill catalog used for immediate startup and unit tests.
final List<Drill> defaultDrillCatalog = [
  const Drill(
    id: 'bh_basic_control',
    name: 'Basic Dribble Control',
    category: 'ball_handling',
    description:
        'Pound and change hands in a low stance to build fingertip control.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 3,
    restSeconds: 20,
    equipment: ['ball'],
    solo: true,
    instructions: [
      'Set a low stance with knees bent and chest up.',
      'Pound the ball waist-high with your fingertips, eyes forward.',
      'Switch hands every few dribbles for 30 seconds.',
    ],
    coachingTips: [
      'Keep the ball below your knee on every pound.',
      'Push through the floor, not the ball.',
    ],
    safety: ['Use a dry, level court surface.'],
    goals: ['handle', 'control'],
    tags: ['stationary', 'warmup', 'control'],
  ),
  const Drill(
    id: 'sh_close_form',
    name: 'Close-Range Form Shot',
    category: 'shooting',
    description:
        'Shoot close to the rim to lock in a straight elbow and a high follow-through.',
    difficulty: 'beginner',
    type: 'reps',
    tracking: 'makes',
    sets: 3,
    reps: 10,
    restSeconds: 20,
    secondsPerRep: 4,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Stand one step from the rim.',
      'Shoot one-handed with your guide hand behind your back.',
      'Hold the follow-through until the ball drops through.',
    ],
    coachingTips: [
      'Line the elbow under the ball.',
      'Finish with your fingers pointing at the rim.',
    ],
    safety: ['Keep the landing area under the rim clear.'],
    goals: ['form', 'accuracy'],
    tags: ['form', 'warmup', 'close range'],
  ),
  const Drill(
    id: 'fn_mikan_layup',
    name: 'Mikan Layup',
    category: 'finishing',
    description:
        'Alternate right and left hand layups under the rim to build touch with both hands.',
    difficulty: 'beginner',
    type: 'reps',
    tracking: 'makes',
    sets: 3,
    reps: 12,
    restSeconds: 25,
    secondsPerRep: 3,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Start under the basket facing the baseline.',
      'Finish a right-hand layup off the glass, then catch the ball.',
      'Finish a left-hand layup off the opposite side.',
    ],
    coachingTips: [
      'Keep the ball above your chin.',
      'Aim for the top corner of the box.',
    ],
    safety: ['Do not let the ball hit your face on the way down.'],
    goals: ['touch', 'both hands'],
    tags: ['layup', 'warmup', 'touch'],
  ),
  const Drill(
    id: 'fw_athletic_stance',
    name: 'Athletic Stance',
    category: 'footwork',
    description: 'Build a balanced, ready base for every move on the court.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 3,
    restSeconds: 20,
    equipment: ['none'],
    solo: true,
    instructions: [
      'Stand with feet wider than your shoulders.',
      'Bend your knees and lift your chest.',
      'Hold the stance and shift your weight without standing up.',
    ],
    coachingTips: [
      'Keep your weight on the balls of your feet.',
      'Head over hips, hips over a wide base.',
    ],
    safety: ['Keep your knees behind your toes.'],
    goals: ['balance', 'stance'],
    tags: ['stance', 'warmup', 'base'],
  ),
  const Drill(
    id: 'df_basic_slide',
    name: 'Basic Defensive Slide',
    category: 'defense',
    description:
        'Slide side to side in a low stance without crossing your feet.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 3,
    restSeconds: 25,
    equipment: ['none'],
    solo: true,
    instructions: [
      'Start in the athletic stance with hands up.',
      'Push off the back foot and slide left without crossing your feet.',
      'Slide right on the next beat.',
    ],
    coachingTips: ['Stay low for the whole set.', 'Keep hands high and wide.'],
    safety: ['Slide on a clean, dry surface.'],
    goals: ['stance', 'lateral speed'],
    tags: ['defense', 'stance', 'slides'],
  ),
  const Drill(
    id: 'ps_chest_pass',
    name: 'Wall Chest Pass',
    category: 'passing',
    description:
        'Snap crisp two-hand chest passes off a wall to build accurate, fast hands.',
    difficulty: 'beginner',
    type: 'reps',
    tracking: 'reps',
    sets: 3,
    reps: 12,
    restSeconds: 20,
    secondsPerRep: 3,
    equipment: ['ball', 'wall'],
    solo: true,
    instructions: [
      'Stand eight feet from a flat wall.',
      'Step in and snap a chest pass with thumbs down on the follow-through.',
      'Catch with two hands and repeat.',
    ],
    coachingTips: [
      'Push with your legs and core.',
      'Aim at chest height every time.',
    ],
    safety: ['Use a solid wall away from windows.'],
    goals: ['passing', 'accuracy'],
    tags: ['wall', 'chest pass', 'fundamentals'],
  ),
  const Drill(
    id: 'at_line_hops',
    name: 'Line Hops',
    category: 'athleticism',
    description:
        'Hop quickly over a court line to wake up your ankles and feet.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 3,
    restSeconds: 25,
    equipment: ['none'],
    solo: true,
    instructions: [
      'Stand beside any court line with feet together.',
      'Hop side to side over the line as fast as you can.',
      'Land on the balls of your feet only.',
    ],
    coachingTips: [
      'Keep your knees soft.',
      'Stay tall and quiet on every landing.',
    ],
    safety: ['Keep the court line clean and dry.'],
    goals: ['quickness', 'ankle stability'],
    tags: ['agility', 'warmup', 'foot speed'],
  ),
  const Drill(
    id: 'bh_crossover',
    name: 'Crossover Dribble',
    category: 'ball_handling',
    description: 'Move the ball hand to hand with a low, sharp crossover.',
    difficulty: 'intermediate',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 40,
    sets: 4,
    restSeconds: 25,
    equipment: ['ball'],
    solo: true,
    instructions: [
      'Dribble low with your right hand.',
      'Push the ball across your body below the knee.',
      'Catch it with your left hand and repeat.',
    ],
    coachingTips: [
      'Keep your shoulders over your toes.',
      'Sell the move with your eyes.',
    ],
    safety: ['Warm up your wrists before the set.'],
    goals: ['handle', 'change of direction'],
    tags: ['crossover', 'stationary', 'separation'],
  ),
  const Drill(
    id: 'sh_one_dribble_pull_up',
    name: 'One-Dribble Pull-Up',
    category: 'shooting',
    description:
        'Dribble once, plant your feet, and rise into a balanced midrange shot.',
    difficulty: 'intermediate',
    type: 'reps',
    tracking: 'makes',
    sets: 3,
    reps: 8,
    restSeconds: 30,
    secondsPerRep: 5,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Start on the wing outside the arc.',
      'Take one hard dribble toward the elbow.',
      'Plant both feet and shoot at the top of the jump.',
    ],
    coachingTips: [
      'Gather the ball on the rise.',
      'Land in the same spot you left.',
    ],
    safety: ['Use a non-slip surface for the hard stop.'],
    goals: ['pull-up', 'balance'],
    tags: ['off dribble', 'midrange', 'scoring'],
  ),
  const Drill(
    id: 'fn_finishing_move',
    name: 'Finishing Move',
    category: 'finishing',
    description:
        'Attack the paint with one go-to move and finish through contact.',
    difficulty: 'intermediate',
    type: 'reps',
    tracking: 'makes',
    sets: 3,
    reps: 8,
    restSeconds: 30,
    secondsPerRep: 5,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Start on the wing with the ball.',
      'Drive two dribbles into the lane.',
      'Use a pro-hop or a long step and finish off the glass.',
    ],
    coachingTips: [
      'Keep the ball high on the last dribble.',
      'Finish with a soft wrist.',
    ],
    safety: ['Land on two balanced feet in the paint.'],
    goals: ['finishing', 'paint touch'],
    tags: ['drive', 'layup', 'contact'],
  ),
  const Drill(
    id: 'df_slide_recover',
    name: 'Slide-and-Recover Footwork',
    category: 'defense',
    description:
        'Slide to stop a drive, then turn your hips and sprint to recover.',
    difficulty: 'intermediate',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 40,
    sets: 4,
    restSeconds: 30,
    equipment: ['none'],
    solo: true,
    instructions: [
      'Slide three steps in the defensive stance.',
      'Open your outside hip and sprint two steps.',
      'Square up and slide again.',
    ],
    coachingTips: [
      'Stay low through the hip turn.',
      'Recover with short, fast steps.',
    ],
    safety: ['Check the space beside you before you sprint.'],
    goals: ['recovery', 'lateral speed'],
    tags: ['recovery', 'defense', 'hip turn'],
  ),
  const Drill(
    id: 'bh_combo_dribble',
    name: 'Combo Dribble',
    category: 'ball_handling',
    description:
        'Chain between-the-legs and behind-the-back dribbles at game speed.',
    difficulty: 'advanced',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 45,
    sets: 4,
    restSeconds: 30,
    equipment: ['ball'],
    solo: true,
    instructions: [
      'Pound once, then cross between your legs.',
      'Follow with a behind-the-back dribble to the same hand.',
      'Repeat the combo without stopping.',
    ],
    coachingTips: [
      'Keep every dribble below the knee.',
      'Stay low and let the ball do the work.',
    ],
    safety: ['Warm up wrists and shoulders first.'],
    goals: ['handle', 'combos'],
    tags: ['combo', 'between the legs', 'behind the back'],
  ),
  const Drill(
    id: 'fn_floater_euro',
    name: 'Floater & Euro-Step',
    category: 'finishing',
    description: 'Finish over size with a high floater or a long Euro-step.',
    difficulty: 'advanced',
    type: 'reps',
    tracking: 'makes',
    sets: 4,
    reps: 8,
    restSeconds: 35,
    secondsPerRep: 5,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Drive two dribbles into the lane.',
      'On odd reps, stop and float the ball high off your fingertips.',
      'On even reps, step across the lane and finish at the rim.',
    ],
    coachingTips: [
      'Push the floater with your palm, no wrist snap.',
      'Keep the Euro-step long, not high.',
    ],
    safety: ['Keep ankles firm on the lateral plant.'],
    goals: ['finishing', 'touch'],
    tags: ['floater', 'euro step', 'rim'],
  ),
  const Drill(
    id: 'cd_tempo',
    name: 'Tempo Conditioning',
    category: 'conditioning',
    description:
        'Sprint, backpedal, and slide on a steady tempo to build fourth-quarter legs.',
    difficulty: 'advanced',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 45,
    sets: 4,
    restSeconds: 40,
    equipment: ['none'],
    solo: true,
    instructions: [
      'Sprint to the far free-throw line.',
      'Backpedal to the baseline.',
      'Slide across the lane and repeat for 45 seconds.',
    ],
    coachingTips: [
      'Stay tall while you sprint.',
      'Control your breath in the rest set.',
    ],
    safety: ['Keep the court clear of bags and bottles.'],
    goals: ['conditioning', 'stamina'],
    tags: ['sprint', 'tempo', 'conditioning'],
  ),
];
