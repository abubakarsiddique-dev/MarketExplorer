class Plaza {
  const Plaza({required this.id, required this.name});

  final int id;
  final String name;

  factory Plaza.fromJson(Map<String, dynamic> json) => Plaza(
        id: json['id'] as int,
        name: json['name'] as String,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}