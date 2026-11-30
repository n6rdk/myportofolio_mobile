import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Work, research, volunteer, and other experience from the portfolio API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.thumbnail,
    this.startedAt,
    this.endedAt,
    this.id,
  });

  static const categories = <String>[
    'internship',
    'research',
    'volunteer',
    'part-time',
    'full-time',
    'freelance',
    'competition',
  ];

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  @JsonKey(defaultValue: 'full-time')
  final String category;
  final String? thumbnail;
  final int? startedAt;
  final int? endedAt;

  bool get isOngoing => endedAt == null;

  bool get isBlankStart => startedAt == null;

  /// Matches the date formatting used by the Django experience view.
  String get timeDisplay {
    final start = startedAt;
    final end = endedAt;

    if (start != null && end != null) return '$start - $end';
    if (start != null) return '$start - Present';
    return end?.toString() ?? 'Date not specified';
  }

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
