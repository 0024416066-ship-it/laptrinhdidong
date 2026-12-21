class Fact {
  const Fact({required this.fact});

  factory Fact.fromJson(Map<String, dynamic> json) {
    return Fact(fact: json['fact'] as String);
  }

  final String fact;
}
