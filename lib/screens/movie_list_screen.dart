import 'showtime_screen.dart';
   import 'package:flutter/material.dart';
import '../database_service.dart';
import '../models.dart';

class MovieListScreen extends StatelessWidget {
  final DatabaseService _dbService = DatabaseService();

  MovieListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Афиша Кино', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // Кнопка наполнения базы данных
          IconButton(
            icon: const Icon(Icons.cloud_download, color: Colors.greenAccent, size: 28),
            tooltip: 'Загрузить демо-данные в Firebase',
            onPressed: () async {
              try {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(child: CircularProgressIndicator()),
                );
                await _dbService.seedDatabase();
                Navigator.pop(context); // закрыть прогресс-бар
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('База данных успешно заполнена!')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Ошибка заполнения: $e')),
                );
              }
            },
          )
        ],
      ),
      body: StreamBuilder<List<Movie>>(
        stream: _dbService.streamMovies(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final movies = snapshot.data ?? [];

          if (movies.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off, size: 80, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      'База данных пуста!\n\nНажми зеленую иконку с облаком вверху справа, чтобы наполнить облако фильмами.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return Card(
                elevation: 6,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ShowtimeScreen(movie: movie),
                        ),
                      );
                    // Сюда мы добавим переход на экран сеансов на следующем шаге!
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Выбран фильм: ${movie.title}')),
                    );
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Красивый постер
                      Image.network(
                        movie.posterUrl,
                        width: 110,
                        height: 160,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 110,
                          height: 160,
                          color: Colors.grey[800],
                          child: const Icon(Icons.movie, size: 50, color: Colors.grey),
                        ),
                      ),
                      // Информация о фильме
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                movie.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                movie.genre,
                                style: TextStyle(color: Colors.redAccent[100], fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${movie.duration} мин.',
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                movie.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}