class Story {
  final String id;
  final String title;
  final String author;
  final String content;
  final String coverImage;

  Story({
    required this.id,
    required this.title,
    required this.author,
    required this.content,
    required this.coverImage,
  });

  // Factory to create a Story from JSON data
  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      content: json['content'],
      coverImage: json['coverImage'],
    );
  }
}
