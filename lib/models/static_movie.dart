class StaticMovie {
  final String name;
  final String image;

  StaticMovie({
    required this.name,
    required this.image,
  });

  factory StaticMovie.fromJson(Map<String, dynamic> json) {
    return StaticMovie(
      name: json['name'] as String,
      image: json['image'] as String,
    );
  }
}
