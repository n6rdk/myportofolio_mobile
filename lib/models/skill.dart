import 'package:json_annotation/json_annotation.dart';

part 'skill.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Skill {
  const Skill({
    required this.field,
    this.icon = 'lucide:code',
    this.techStack = const [],
    this.id,
  });

  factory Skill.fromJson(Map<String, dynamic> json) => _$SkillFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String field;
  @JsonKey(defaultValue: 'lucide:code')
  final String icon;
  @JsonKey(defaultValue: <dynamic>[])
  final List<dynamic> techStack;

  Map<String, dynamic> toJson() => _$SkillToJson(this);
}
