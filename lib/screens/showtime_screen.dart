import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // для красивого вывода даты/времени
import '../database_service.dart';
import '../models.dart';
import 'hall_screen.dart';

class ShowtimeScreen extends StatelessWidget {
  final Movie movie;
  final DatabaseService _dbService = DatabaseService();

  ShowtimeScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Мини-инфо о фильме вверху
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(movie.posterUrl, width: 70, height: 100, fit: BoxFit.cover),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movie.genre, style: const TextStyle(color: Colors.redAccent)),
                      const SizedBox(height: 5),
                      Text('${movie.duration} минут', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.grey),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Выберите сеанс на сегодня:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          // Список сеансов
          Expanded(
            child: StreamBuilder<List<Showtime>>(
              stream: _dbService.streamShowtimes(movie.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final showtimes = snapshot.data ?? [];

                if (showtimes.isEmpty) {
                  return const Center(child: Text('На сегодня сеансов больше нет.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: showtimes.length,
                  itemBuilder: (context, index) {
                    final showtime = showtimes[index];
                    final timeString = DateFormat('HH:mm').format(showtime.startTime);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      color: const Color(0xFF1E1E1E),
                      child: ListTile(
                        leading: const Icon(Icons.access_time, color: Colors.redAccent, size: 28),
                        title: Text(
                          'Время: $timeString',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Зал: IMAX • Цена: ${showtime.price.toInt()} ₽'),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                        onTap: () {
                          // Переход к выбору мест
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HallScreen(showtime: showtime, movie: movie),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}