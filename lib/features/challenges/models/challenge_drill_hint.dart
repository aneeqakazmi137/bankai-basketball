import 'package:bankai_basketball/features/challenges/models/challenge_models.dart';

/// A drill that helps complete a challenge, with a one-line coaching cue.
class ChallengeDrillHint {
  const ChallengeDrillHint({
    required this.drillId,
    required this.drillName,
    required this.cue,
  });

  final String drillId;
  final String drillName;
  final String cue;
}

const Map<String, ChallengeDrillHint> _hintsByCategory = {
  'ball_handling': ChallengeDrillHint(
    drillId: 'bh_crossover',
    drillName: 'Crossover Dribble',
    cue: 'Crossover Dribble puts the ball in your hands at speed.',
  ),
  'shooting': ChallengeDrillHint(
    drillId: 'sh_close_form',
    drillName: 'Close-Range Form Shot',
    cue: 'Close-Range Form Shot builds makes with a clean release.',
  ),
  'finishing': ChallengeDrillHint(
    drillId: 'fn_mikan_layup',
    drillName: 'Mikan Layup',
    cue: 'Mikan Layup adds soft finishes with both hands.',
  ),
  'passing': ChallengeDrillHint(
    drillId: 'ps_chest_pass',
    drillName: 'Wall Chest Pass',
    cue: 'Wall Chest Pass sharpens quick, accurate hands.',
  ),
  'footwork': ChallengeDrillHint(
    drillId: 'fw_athletic_stance',
    drillName: 'Athletic Stance',
    cue: 'Athletic Stance builds the balanced base for every move.',
  ),
  'defense': ChallengeDrillHint(
    drillId: 'df_basic_slide',
    drillName: 'Basic Defensive Slide',
    cue: 'Basic Defensive Slide trains low, quick lateral movement.',
  ),
  'athleticism': ChallengeDrillHint(
    drillId: 'at_line_hops',
    drillName: 'Line Hops',
    cue: 'Line Hops wakes up your feet before the session.',
  ),
  'conditioning': ChallengeDrillHint(
    drillId: 'cd_tempo',
    drillName: 'Tempo Conditioning',
    cue: 'Tempo Conditioning adds game-speed work in minutes.',
  ),
};

const ChallengeDrillHint _shortSessionHint = ChallengeDrillHint(
  drillId: 'bh_basic_control',
  drillName: 'Basic Dribble Control',
  cue: 'Basic Dribble Control is the quickest way to log a session.',
);

const ChallengeDrillHint _minuteHint = ChallengeDrillHint(
  drillId: 'cd_tempo',
  drillName: 'Tempo Conditioning',
  cue: 'Tempo Conditioning adds minutes fast with one timed drill.',
);

const ChallengeDrillHint _makeHint = ChallengeDrillHint(
  drillId: 'sh_close_form',
  drillName: 'Close-Range Form Shot',
  cue: 'Close-Range Form Shot adds tracked makes near the rim.',
);

/// Picks a drill that fits [challenge] so the card can offer a direct start.
ChallengeDrillHint drillHintForChallenge(ChallengeItem challenge) {
  final category = challenge.category?.trim().toLowerCase().replaceAll(
    ' ',
    '_',
  );
  if (category != null) {
    final hint = _hintsByCategory[category];
    if (hint != null) return hint;
  }

  final description = challenge.description.toLowerCase();
  if (description.contains('make') || description.contains('makes')) {
    return _makeHint;
  }
  if (challenge.unitLabel.toLowerCase().contains('min')) {
    return _minuteHint;
  }
  return _shortSessionHint;
}
