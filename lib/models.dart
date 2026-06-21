import 'package:cloud_firestore/cloud_firestore.dart';

class Movie {
  final String id;
  final String title;
  final String description;
  final String posterUrl;
  final int duration; // в минутах
  final String genre;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.posterUrl,
    required this.duration,
    required this.genre,
  });

  factory Movie.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Movie(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      posterUrl: data['posterUrl'] ?? 'https://via.placeholder.com/150',
      duration: data['duration'] ?? 120,
      genre: data['genre'] ?? '',
    );
  }
}

class Showtime {
  final String id;
  final String movieId;
  final String hallId;
  final DateTime startTime;
  final double price;

  Showtime({
    required this.id,
    required this.movieId,
    required this.hallId,
    required this.startTime,
    required this.price,
  });

  factory Showtime.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Showtime(
      id: doc.id,
      movieId: data['movieId'] ?? '',
      hallId: data['hallId'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      price: (data['price'] ?? 0).toDouble(),
    );
  }
}

class Hall {
  final String id;
  final String name;
  final int rows;
  final int cols;

  Hall({required this.id, required this.name, required this.rows, required this.cols});

  factory Hall.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Hall(
      id: doc.id,
      name: data['name'] ?? '',
      rows: data['rows'] ?? 5,
      cols: data['cols'] ?? 6,
    );
  }
}
