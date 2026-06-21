import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Стрим фильмов
  Stream<List<Movie>> streamMovies() {
    return _db.collection('movies').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Movie.fromFirestore(doc)).toList());
  }

  // 2. Стрим сеансов для конкретного фильма
  Stream<List<Showtime>> streamShowtimes(String movieId) {
    return _db
        .collection('showtimes')
        .where('movieId', isEqualTo: movieId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Showtime.fromFirestore(doc)).toList());
  }

  // 3. Получить информацию о зале
  Future<Hall> getHall(String hallId) async {
    var doc = await _db.collection('halls').doc(hallId).get();
    return Hall.fromFirestore(doc);
  }

  // 4. Стрим занятых мест на сеанс (возвращает список строк вида "ряд-место", например "2-5")
  Stream<List<String>> streamOccupiedSeats(String showtimeId) {
    return _db
        .collection('reservations')
        .where('showtimeId', isEqualTo: showtimeId)
        // ИСПРАВЛЕНО ТУТ: используем whereIn вместо temptations
        .where('status', whereIn: const ['PENDING', 'CONFIRMED']) 
        .snapshots()
        .map((snapshot) {
          List<String> occupied = [];
          for (var doc in snapshot.docs) {
            var seatsList = doc.data()['seats'] as List<dynamic>? ?? [];
            for (var seat in seatsList) {
              occupied.add(seat.toString()); // добавляет "3-4"
            }
          }
          return occupied;
        });
  }

  // 5. Создать бронирование (статус PENDING)
  Future<String> createReservation({
    required String userId,
    required String showtimeId,
    required List<String> selectedSeats,
    required double totalPrice,
  }) async {
    var docRef = await _db.collection('reservations').add({
      'userId': userId,
      'showtimeId': showtimeId,
      'seats': selectedSeats,
      'status': 'PENDING',
      'totalPrice': totalPrice,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(minutes: 10))), // Бронь на 10 минут
    });
    return docRef.id;
  }

  // 6. Подтвердить оплату (перевод в CONFIRMED)
  Future<void> confirmPayment(String reservationId) async {
    await _db.collection('reservations').doc(reservationId).update({
      'status': 'CONFIRMED',
    });
  }

  // 7. Получить детальную информацию о бронировании
  Stream<DocumentSnapshot> streamReservation(String reservationId) {
    return _db.collection('reservations').doc(reservationId).snapshots();
  }

  // Функция НАПОЛНЕНИЯ базы данных (оставляем без изменений)
  Future<void> seedDatabase() async {
    final hallRef = _db.collection('halls').doc('hall_1');
    await hallRef.set({
      'name': 'Зал 1 (IMAX)',
      'rows': 6,
      'cols': 8,
    });

    final movies = [
      {
        'id': 'movie_dune',
        'title': 'Дюна: Часть вторая',
        'description': 'Пол Атрейдес объединяется с Чани и фременами, чтобы отомстить заговорщикам, уничтожившим его семью.',
        'posterUrl': 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=500&q=80',
        'duration': 166,
        'genre': 'Фантастика, Боевик',
      },
      {
        'id': 'movie_oppenheimer',
        'title': 'Оппенгеймер',
        'description': 'История жизни американского физика Роберта Оппенгеймера, который стоял во главе первых разработок ядерного оружия.',
        'posterUrl': 'https://images.unsplash.com/photo-1440404653325-ab127d49abc1?w=500&q=80',
        'duration': 180,
        'genre': 'Биография, Драма',
      },
      {
        'id': 'movie_interstellar',
        'title': 'Интерстеллар',
        'description': 'Группа исследователей путешествует сквозь червоточину в космосе, чтобы спасти человечество.',
        'posterUrl': 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=500&q=80',
        'duration': 169,
        'genre': 'Фантастика, Драма',
      }
    ];

    for (var m in movies) {
      await _db.collection('movies').doc(m['id'] as String).set(m);
    }

    final now = DateTime.now();
    
    final oldShowtimes = await _db.collection('showtimes').get();
    for (var doc in oldShowtimes.docs) {
      await doc.reference.delete();
    }

    final showtimes = [
      {
        'movieId': 'movie_dune',
        'hallId': 'hall_1',
        'startTime': Timestamp.fromDate(DateTime(now.year, now.month, now.day, 14, 0)),
        'price': 350.0,
      },
      {
        'movieId': 'movie_dune',
        'hallId': 'hall_1',
        'startTime': Timestamp.fromDate(DateTime(now.year, now.month, now.day, 19, 30)),
        'price': 450.0,
      },
      {
        'movieId': 'movie_oppenheimer',
        'hallId': 'hall_1',
        'startTime': Timestamp.fromDate(DateTime(now.year, now.month, now.day, 16, 0)),
        'price': 300.0,
      },
      {
        'movieId': 'movie_interstellar',
        'hallId': 'hall_1',
        'startTime': Timestamp.fromDate(DateTime(now.year, now.month, now.day, 21, 0)),
        'price': 400.0,
      }
    ];

    for (var s in showtimes) {
      await _db.collection('showtimes').add(s);
    }
  }
}