/// Keys of the two questions whose answers must never overlap
/// (the API answers 422 if the same note is in both lists).
abstract final class PerfumeQuestionKeys {
  static const String notes = 'notes';
  static const String avoid = 'avoid';
}

String _firstFilled(List<dynamic> values) {
  for (final v in values) {
    final s = v?.toString().trim() ?? '';
    if (s.isNotEmpty) return s;
  }
  return '';
}

bool _asBool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';

class PerfumeOption {
  const PerfumeOption({required this.id, required this.name, this.image});

  /// String on purpose: `for-her`, `summer`, `strong` or a numeric note id.
  final String id;
  final String name;
  final String? image;

  factory PerfumeOption.fromApi(Map<String, dynamic> json) {
    final image = _firstFilled([json['image']]);
    return PerfumeOption(
      id: json['id'].toString(),
      // With Accept-Language: ar the API puts the Arabic text in `name`.
      name: _firstFilled([json['name'], json['name_ar']]),
      image: image.isEmpty ? null : image,
    );
  }
}

class PerfumeQuestion {
  const PerfumeQuestion({
    required this.id,
    required this.prompt,
    required this.isMultiple,
    required this.isOptional,
    required this.options,
  });

  static const int maxMultiSelection = 5;

  /// Also the key used in the POST body (audience, season, notes, avoid, strength).
  final String id;
  final String prompt;
  final bool isMultiple;
  final bool isOptional;
  final List<PerfumeOption> options;

  factory PerfumeQuestion.fromApi(Map<String, dynamic> json) {
    final id = json['id'].toString();
    final type = (json['type'] ?? '').toString().toLowerCase();
    final rawOptions = json['options'];

    return PerfumeQuestion(
      id: id,
      prompt: _firstFilled([json['prompt'], json['ar_prompt']]),
      isMultiple: type.contains('multi') ||
          id == PerfumeQuestionKeys.notes ||
          id == PerfumeQuestionKeys.avoid,
      isOptional: _asBool(json['optional']),
      options: rawOptions is List
          ? rawOptions
              .whereType<Map>()
              .map((e) => PerfumeOption.fromApi(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}
