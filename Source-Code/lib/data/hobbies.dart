import 'package:material_ui/material_ui.dart';

import 'models.dart';

/// Exactly three simple, friendly hobbies.
abstract final class HobbyHuntData {
  static const List<Hobby> hobbies = [
    Hobby(
      id: 'drawing',
      name: 'Drawing',
      emoji: '✏️',
      tagline: 'Doodle, sketch & play with color',
      description: 'No skill needed. Just move your mouse and see what appears.',
      accent: Color(0xFF2E9E8B),
      prompt: 'Draw something that would make today feel lighter.',
      starterItems: [
        StarterItem(name: 'Any pen or pencil', approxCost: '₹10 / \$1', note: 'You probably already have one'),
        StarterItem(name: 'Plain notebook', approxCost: '₹40 / \$2', note: 'Any scrap paper works too'),
        StarterItem(name: 'Color pencils', approxCost: '₹60 / \$3', note: 'Optional, for a little joy'),
      ],
      challengeDays: [
        ChallengeDay(day: 1, title: 'Three happy shapes', minutes: 5, prompt: 'Draw circles, stars and squiggles. Fill them with your favorite colors.'),
        ChallengeDay(day: 2, title: 'Your mug', minutes: 5, prompt: 'Sketch the cup or glass nearest to you.'),
        ChallengeDay(day: 3, title: 'Mood scribble', minutes: 6, prompt: 'Let your hand move without planning. No erasing allowed!'),
        ChallengeDay(day: 4, title: 'A tiny monster', minutes: 7, prompt: 'Give it three eyes and a silly name.'),
        ChallengeDay(day: 5, title: 'Window view', minutes: 8, prompt: 'Draw just one thing you can see outside.'),
        ChallengeDay(day: 6, title: 'Colorcomfort', minutes: 6, prompt: 'Fill a whole page using only two colors you love.'),
        ChallengeDay(day: 7, title: 'Postcard to you', minutes: 10, prompt: 'Draw your favorite moment from this week and save it.'),
      ],
    ),
    Hobby(
      id: 'mandala',
      name: 'Mandala Art',
      emoji: '🌀',
      tagline: 'Calm, repeating patterns',
      description: 'Slow, symmetrical patterns that quietly settle a busy mind.',
      accent: Color(0xFF9B7BE8),
      prompt: 'One gentle stroke at a time — let the pattern grow.',
      starterItems: [
        StarterItem(name: 'Fine liner pen', approxCost: '₹30 / \$1', note: 'Any dark pen will do'),
        StarterItem(name: 'Round plate', approxCost: '₹0', note: 'Trace it for a perfect circle'),
        StarterItem(name: 'Colored gel pens', approxCost: '₹80 / \$4', note: 'Optional, two colors are plenty'),
      ],
      challengeDays: [
        ChallengeDay(day: 1, title: 'First circle', minutes: 5, prompt: 'Draw one circle and add petals around it.'),
        ChallengeDay(day: 2, title: 'Six-fold petals', minutes: 6, prompt: 'Repeat one simple shape six times around the center.'),
        ChallengeDay(day: 3, title: 'Dots & dashes', minutes: 6, prompt: 'Decorate the rings with tiny dots and short lines.'),
        ChallengeDay(day: 4, title: 'Two colors', minutes: 7, prompt: 'Alternate two colors as you build outward.'),
        ChallengeDay(day: 5, title: 'Inner glow', minutes: 8, prompt: 'Fill the center with your calmest color.'),
        ChallengeDay(day: 6, title: 'Layered rings', minutes: 8, prompt: 'Add three new rings, each with a different motif.'),
        ChallengeDay(day: 7, title: 'Your signature mandala', minutes: 10, prompt: 'Finish your piece and save it as a little keepsake.'),
      ],
    ),
    Hobby(
      id: 'makeup',
      name: 'Makeup Artist',
      emoji: '💄',
      tagline: 'Playful looks, zero pressure',
      description: 'Mix colors and try tiny looks just for fun, on a friendly face canvas.',
      accent: Color(0xFFE87FB3),
      prompt: 'Try a color you would never normally pick — just for fun.',
      starterItems: [
        StarterItem(name: 'One tinted lip balm', approxCost: '₹80 / \$3', note: 'A gentle place to start'),
        StarterItem(name: 'Everyday pencil', approxCost: '₹20 / \$1', note: 'Great for practicing lines'),
        StarterItem(name: 'Small mirror', approxCost: '₹50 / \$2', note: 'Or use your phone camera'),
      ],
      challengeDays: [
        ChallengeDay(day: 1, title: 'Lip color swap', minutes: 5, prompt: 'Try one new lip shade and notice how it feels.'),
        ChallengeDay(day: 2, title: 'Soft blush', minutes: 5, prompt: 'Add the tiniest touch of color to your cheeks.'),
        ChallengeDay(day: 3, title: 'One liner line', minutes: 6, prompt: 'Practice a single clean line above the eye.'),
        ChallengeDay(day: 4, title: 'Colorful lid', minutes: 6, prompt: 'Pick one bright shade for the eyelid.'),
        ChallengeDay(day: 5, title: 'Fresh face', minutes: 5, prompt: 'Try a bare, glowing look with just balm.'),
        ChallengeDay(day: 6, title: 'Day-to-night', minutes: 8, prompt: 'Add one small sparkle to a simple look.'),
        ChallengeDay(day: 7, title: 'Your signature look', minutes: 10, prompt: 'Put together your favorite combo and save it.'),
      ],
    ),
  ];

  static Hobby byId(String id) => hobbies.firstWhere(
        (h) => h.id == id,
        orElse: () => hobbies.first,
      );
}
