class ReviewModel {
  final int id;
  final String authorName;
  final String authorNim;
  final double rating;
  final String comment;
  final String timeAgo;

  ReviewModel({
    required this.id,
    required this.authorName,
    required this.authorNim,
    required this.rating,
    required this.comment,
    required this.timeAgo,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 1,
      authorName: json['author_name'] ?? json['authorName'] ?? json['userName'] ?? 'Mahasiswa UPN',
      authorNim: json['author_nim'] ?? json['authorNim'] ?? json['userNim'] ?? '124240147',
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 5.0,
      comment: json['comment'] ?? '',
      timeAgo: json['time_ago'] ?? json['timeAgo'] ?? 'Baru saja',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_name': authorName,
      'author_nim': authorNim,
      'rating': rating,
      'comment': comment,
      'time_ago': timeAgo,
    };
  }
}
