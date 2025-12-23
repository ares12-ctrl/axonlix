class McqQuestion {
  final int id;
  final String questionType;
  final String sourceType;
  final String text;
  final String? image;
  final bool isTbl;
  final bool isFlipped;
  final List<Option> options;
  final int? correctOptionId;
  final String? explanation;

  McqQuestion({
    required this.id,
    required this.questionType,
    required this.sourceType,
    required this.text,
    this.image,
    required this.isTbl,
    required this.isFlipped,
    required this.options,
    this.correctOptionId,
    this.explanation,
  });

  factory McqQuestion.fromJson(Map<String, dynamic> json) => McqQuestion(
        id: json["id"],
        questionType: json["question_type"],
        sourceType: json["source_type"],
        text: json["text"],
        image: json["image"],
        isTbl: json["is_tbl"],
        isFlipped: json["is_flipped"],
        options:
            List<Option>.from(json["options"].map((x) => Option.fromJson(x))),
        correctOptionId: json["correct_option_id"],
        explanation: json["explanation"],
      );

  McqQuestion copyWith({
    int? correctOptionId,
    String? explanation,
  }) {
    return McqQuestion(
      id: id,
      questionType: questionType,
      sourceType: sourceType,
      text: text,
      image: image,
      isTbl: isTbl,
      isFlipped: isFlipped,
      options: options,
      correctOptionId: correctOptionId ?? this.correctOptionId,
      explanation: explanation ?? this.explanation,
    );
  }
}

class Option {
  final int id;
  final String text;

  Option({
    required this.id,
    required this.text,
  });

  factory Option.fromJson(Map<String, dynamic> json) => Option(
        id: json["id"],
        text: json["text"],
      );
}