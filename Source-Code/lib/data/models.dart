import 'package:material_ui/material_ui.dart';

class StarterItem {
  const StarterItem({required this.name, required this.approxCost, required this.note});
  final String name;
  final String approxCost;
  final String note;
}

class ChallengeDay {
  const ChallengeDay({
    required this.day,
    required this.title,
    required this.minutes,
    required this.prompt,
  });
  final int day;
  final String title;
  final int minutes;
  final String prompt;
}

class Hobby {
  const Hobby({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.description,
    required this.accent,
    required this.prompt,
    required this.starterItems,
    required this.challengeDays,
  });
  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final String description;
  final Color accent;
  final String prompt;
  final List<StarterItem> starterItems;
  final List<ChallengeDay> challengeDays;
}

class MoodEntry {
  const MoodEntry({
    required this.id,
    required this.hobbyId,
    required this.day,
    required this.score,
    required this.emoji,
    this.note = '',
    required this.createdAt,
  });
  final String id;
  final String hobbyId;
  final int day;
  final int score;
  final String emoji;
  final String note;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hobbyId': hobbyId,
        'day': day,
        'score': score,
        'emoji': emoji,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        hobbyId: json['hobbyId'] as String,
        day: json['day'] as int,
        score: json['score'] as int,
        emoji: json['emoji'] as String,
        note: json['note'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class SavedCreation {
  const SavedCreation({
    required this.id,
    required this.hobbyId,
    required this.pngBase64,
    required this.createdAt,
  });
  final String id;
  final String hobbyId;
  final String pngBase64;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hobbyId': hobbyId,
        'pngBase64': pngBase64,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedCreation.fromJson(Map<String, dynamic> json) => SavedCreation(
        id: json['id'] as String,
        hobbyId: json['hobbyId'] as String,
        pngBase64: json['pngBase64'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
