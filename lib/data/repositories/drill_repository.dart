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
    id: 'bh_two_ball_pound',
    name: 'Two-Ball Pound Dribble',
    category: 'ball_handling',
    description:
        'Pound two basketballs synchronously to build finger power, forearm endurance, and symmetrical control.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 3,
    restSeconds: 30,
    equipment: ['ball'],
    solo: true,
    instructions: [
      'Drop into a deep, balanced athletic stance with knees bent and chest up.',
      'Pound both basketballs simultaneously waist-high using only fingertips.',
      'Keep eyes focused forward—never look down at the balls.',
      'Maintain a rapid, rhythmic cadence without losing grip.',
    ],
    coachingTips: [
      'Drive down with force; do not just bounce them.',
      'Keep fingertips spread wide across the seams.',
    ],
    safety: ['Perform on a dry, level court surface.'],
    goals: ['handle', 'coordination', 'finger strength'],
    tags: ['stationary', 'warmup', 'two-ball'],
  ),
  const Drill(
    id: 'bh_crossover_series',
    name: 'Crossover & Combo Series',
    category: 'ball_handling',
    description:
        'Master the primary crossover, between-the-legs, and behind-the-back combo rhythm in an athletic stance.',
    difficulty: 'intermediate',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 45,
    sets: 4,
    restSeconds: 30,
    equipment: ['ball', 'cones'],
    solo: true,
    instructions: [
      'Begin stationary: 1 pound, 1 cross, 1 between legs, 1 behind back.',
      'Snap the ball below knee height on every direction change.',
      'Shift body weight slightly to sell the fake on the first crossover.',
      'Alternate starting hand each set.',
    ],
    coachingTips: [
      'Keep the ball low and tight to your frame.',
      'Violent change of direction makes defenders hesitate.',
    ],
    safety: ['Warm up wrists and shoulders before high-speed combos.'],
    goals: ['handle', 'shiftiness', 'combos'],
    tags: ['combos', 'footwork', 'rhythm'],
  ),
  const Drill(
    id: 'bh_figure_eight',
    name: 'Figure 8 Speed Dribble',
    category: 'ball_handling',
    description:
        'Weave the ball through and around your legs in a continuous figure-8 pattern at maximum speed.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 3,
    restSeconds: 30,
    equipment: ['ball'],
    solo: true,
    instructions: [
      'Take a wide stance with feet wider than shoulder-width.',
      'Dribble the ball from front to back through your left leg, around, then through the right leg.',
      'Keep the ball low and maintain fingertip contact.',
      'Reverse the direction on alternate sets.',
    ],
    coachingTips: [
      'Stay in a quarter squat; do not bend from your waist.',
      'Keep ball below shin level.',
    ],
    safety: ['Avoid rounding the lower back excessively.'],
    goals: ['handle', 'hand speed'],
    tags: ['stationary', 'warmup'],
  ),
  const Drill(
    id: 'sh_form_shooting',
    name: 'One-Hand Form Shooting',
    category: 'shooting',
    description:
        'Calibrate your shooting arc, follow-through, and wrist snap directly in front of the rim.',
    difficulty: 'beginner',
    type: 'reps',
    tracking: 'makes',
    sets: 4,
    reps: 10,
    restSeconds: 20,
    secondsPerRep: 4,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Stand 4-5 feet in front of the rim in your shooting stance.',
      'Place shooting hand under the ball; tuck guide hand behind your back.',
      'Lift with your legs, extend your elbow directly up and snap the wrist.',
      'Hold follow-through until the ball goes through the net.',
    ],
    coachingTips: [
      'Elbow under the ball, fingers pointed at rim on release.',
      'Listen for a clean swish without touching the rim.',
    ],
    safety: ['Watch out for the ball landing on your feet under the rim.'],
    goals: ['form', 'accuracy', 'arc'],
    tags: ['spot shooting', 'warmup', 'swish'],
  ),
  const Drill(
    id: 'sh_catch_and_shoot',
    name: '5-Spot Spot-Up Shooting',
    category: 'shooting',
    description:
        'Rotate across the 5 perimeter spots (corners, wings, top) catching on balance and knocking down jumpers.',
    difficulty: 'intermediate',
    type: 'reps',
    tracking: 'makes',
    sets: 5,
    reps: 10,
    restSeconds: 45,
    secondsPerRep: 5,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Spin the ball out to spot 1 (corner), step into the catch with a 1-2 step.',
      'Rise straight up on balance with no forward drift.',
      'Hold follow-through high; chase rebound and move to the next spot.',
      'Hit 10 attempts at each spot: corner, wing, top, wing, corner.',
    ],
    coachingTips: [
      'Dip the ball naturally to generate consistent rhythm.',
      'Land in the exact same footprint you leapt from.',
    ],
    safety: ['Stay aware of perimeter boundary lines.'],
    goals: ['shooting', 'range', 'consistency'],
    tags: ['catch and shoot', 'perimeter', '3-point'],
  ),
  const Drill(
    id: 'sh_off_the_dribble',
    name: '1-2 Pull-Up Jumper',
    category: 'shooting',
    description:
        'Attack downhill, plant your footwork abruptly, and elevate into a balanced midrange pull-up.',
    difficulty: 'intermediate',
    type: 'reps',
    tracking: 'makes',
    sets: 4,
    reps: 8,
    restSeconds: 40,
    secondsPerRep: 5,
    equipment: ['ball', 'hoop', 'cones'],
    solo: true,
    instructions: [
      'Start outside the 3-point line, attack a cone representing a defender with 2 hard dribbles.',
      'Brake sharply using inside-outside 1-2 footwork.',
      'Gather the ball on the rise into your shooting pocket.',
      'Elevate and release at the peak of your jump.',
    ],
    coachingTips: [
      'Lower hips to decelerate; do not drift sideways.',
      'Snap the gather quickly so defenders cannot strip the ball.',
    ],
    safety: ['Ensure non-slip court surface for hard stops.'],
    goals: ['pull-up', 'deceleration', 'midrange'],
    tags: ['off dribble', 'midrange', 'scoring'],
  ),
  const Drill(
    id: 'fn_mikan_drill',
    name: 'Classic Mikan Drill',
    category: 'finishing',
    description:
        'The quintessential finishing foundation: rhythmic alternating right and left hook layups under the rim.',
    difficulty: 'beginner',
    type: 'reps',
    tracking: 'makes',
    sets: 4,
    reps: 14,
    restSeconds: 30,
    secondsPerRep: 3,
    equipment: ['ball', 'hoop'],
    solo: true,
    instructions: [
      'Start directly underneath the basket facing the baseline.',
      'Step with left foot, jump off left, and finish with a high right-hand hook off the glass.',
      'Catch the ball before it hits the floor.',
      'Immediately step with right foot and finish with left-hand hook off the opposite glass.',
    ],
    coachingTips: [
      'Keep the ball above your chin throughout the entire drill.',
      'Use soft touch against the top corners of the backboard box.',
    ],
    safety: ['Do not let the ball hit your face on the descent.'],
    goals: ['touch', 'both hands', 'rhythm'],
    tags: ['layup', 'hook', 'footwork'],
  ),
  const Drill(
    id: 'fn_euro_step',
    name: 'Euro-Step Finishing',
    category: 'finishing',
    description:
        'Sell a violent drive one way, step laterally across the defender hips, and finish smoothly at the rim.',
    difficulty: 'intermediate',
    type: 'reps',
    tracking: 'makes',
    sets: 4,
    reps: 8,
    restSeconds: 40,
    secondsPerRep: 5,
    equipment: ['ball', 'hoop', 'cones'],
    solo: true,
    instructions: [
      'Dribble hard from the wing toward a cone placed at the paint line.',
      'Plant hard on the outside foot, faking toward the baseline.',
      'Take an elongated, explosive sideways step with the inside foot across the lane.',
      'Extend away from the imaginary rim protector and lay it in softly.',
    ],
    coachingTips: [
      'Swing the ball high over the defender reach (rip through).',
      'Emphasize lateral distance over vertical jump on the second step.',
    ],
    safety: ['Keep ankles firm on the hard lateral plant.'],
    goals: ['finishing', 'euro step', 'paint touch'],
    tags: ['layup', 'footwork', 'slashing'],
  ),
  const Drill(
    id: 'df_defensive_slides',
    name: 'Zig-Zag Defensive Slides',
    category: 'defense',
    description:
        'Condition lateral speed and active hands by sliding at 45-degree angles baseline to half court.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 45,
    sets: 4,
    restSeconds: 35,
    equipment: ['cones'],
    solo: true,
    instructions: [
      'Start at baseline in a wide, low defensive stance (hips lower than knees).',
      'Slide 4-5 paces diagonally to the first cone without crossing your feet.',
      'Drop step, pivot hips, and slide diagonally to the opposite cone.',
      'Keep hands high and wide with palms facing out.',
    ],
    coachingTips: [
      'Push off the back foot; lead foot opens the direction.',
      'Never let feet click together or stand up during slides.',
    ],
    safety: ['Stay on balls of feet, keep head over center of gravity.'],
    goals: ['lateral speed', 'stance', 'stamina'],
    tags: ['conditioning', 'stance', 'agility'],
  ),
  const Drill(
    id: 'df_closeout_and_slide',
    name: 'Sprint Closeout & Contain',
    category: 'defense',
    description:
        'Simulate closing out to an open shooter, breaking down into chopper feet, and sliding to contain the drive.',
    difficulty: 'intermediate',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 45,
    sets: 4,
    restSeconds: 40,
    equipment: ['cones'],
    solo: true,
    instructions: [
      'Start in the paint; sprint 100% effort toward the 3-point line.',
      'The last 3 feet, chop your feet rapidly with high hands to contest without fouling.',
      'Immediately slide 3 paces laterally to contest the simulated drive.',
      'Backpedal to paint and repeat.',
    ],
    coachingTips: [
      'Weight back on the chop feet so you do not blow by the shooter.',
      'High hand contests the shot, low hand mirrors the ball.',
    ],
    safety: ['Watch court boundaries when closing out at full speed.'],
    goals: ['closeout', 'footwork', 'discipline'],
    tags: ['perimeter', 'hustle', 'defense'],
  ),
  const Drill(
    id: 'at_rim_touches',
    name: 'Rim Touches / Board Taps',
    category: 'athleticism',
    description:
        'Build reactive explosive vertical leap and fast second-jump ability off consecutive max jumps.',
    difficulty: 'intermediate',
    type: 'reps',
    tracking: 'reps',
    sets: 4,
    reps: 8,
    restSeconds: 60,
    secondsPerRep: 3,
    equipment: ['hoop'],
    solo: true,
    instructions: [
      'Stand under the backboard or rim.',
      'Load hips and jump as high as possible, touching rim or backboard with both hands.',
      'Upon landing, immediately absorb and explode straight back up with minimal ground contact time.',
      'Complete 8 max-effort jumps per set.',
    ],
    coachingTips: [
      'Spend as little time on the ground as possible (plyometric recoil).',
      'Land softly on balls of feet with knees tracking over toes.',
    ],
    safety: ['Do not hang on rims that are not breakaway certified.'],
    goals: ['vertical leap', 'plyometrics', 'explosion'],
    tags: ['jumping', 'rebounding', 'power'],
  ),
  const Drill(
    id: 'at_line_hops',
    name: 'Quick Lateral Line Hops',
    category: 'athleticism',
    description:
        'Develop lightning-fast ankle elasticity, calf stiffness, and lateral change-of-direction quickness.',
    difficulty: 'beginner',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 30,
    sets: 4,
    restSeconds: 30,
    equipment: ['none'],
    solo: true,
    instructions: [
      'Find any court line (sideline, lane line).',
      'Keep feet together and hop side to side over the line as fast as possible.',
      'Only the balls of your feet touch the floor.',
      'Count how many total touches you achieve in 30 seconds.',
    ],
    coachingTips: [
      'Ankles spring like rubber bands; keep knees slightly bent.',
      'Arms stay up in a defensive ready position.',
    ],
    safety: ['Keep surface dry to prevent slipping on court lines.'],
    goals: ['quickness', 'ankle stability', 'speed'],
    tags: ['agility', 'foot speed', 'warmup'],
  ),
  const Drill(
    id: 'cd_lane_agility',
    name: 'Lane Agility T-Test',
    category: 'conditioning',
    description:
        'The NBA combine standard: sprint, lateral slide, backpedal, and change direction around the key.',
    difficulty: 'intermediate',
    type: 'timed',
    tracking: 'none',
    durationSeconds: 45,
    sets: 4,
    restSeconds: 45,
    equipment: ['cones'],
    solo: true,
    instructions: [
      'Sprint up the right lane line from baseline to elbow.',
      'Slide laterally across the free-throw line to the left elbow.',
      'Backpedal down the left lane line to the baseline.',
      'Slide laterally across the baseline back to starting spot. Reverse direction immediately.',
    ],
    coachingTips: [
      'Touch each cone/corner to ensure honest depth.',
      'Low center of gravity on transitions.',
    ],
    safety: ['Clean court lines to ensure traction.'],
    goals: ['conditioning', 'combine agility', 'stamina'],
    tags: ['combine', 'agility', 'speed'],
  ),
];
