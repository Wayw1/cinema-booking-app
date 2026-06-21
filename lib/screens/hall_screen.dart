import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../database_service.dart';
import '../models.dart';
import 'ticket_screen.dart';

class HallScreen extends StatefulWidget {
  final Showtime showtime;
  final Movie movie;

  const HallScreen({super.key, required this.showtime, required this.movie});

  @override
  State<HallScreen> createState() => _HallScreenState();
}

class _HallScreenState extends State<HallScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<String> selectedSeats =
      []; // Список выбранных мест в формате "ряд-место"
  bool isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Выбор мест')),
      body: FutureBuilder<Hall>(
        future: _dbService.getHall(widget.showtime.hallId),
        builder: (context, hallSnapshot) {
          if (hallSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final hall = hallSnapshot.data;
          if (hall == null) {
            return const Center(child: Text('Ошибка загрузки схемы зала'));
          }

          return StreamBuilder<List<String>>(
            stream: _dbService.streamOccupiedSeats(widget.showtime.id),
            builder: (context, occupiedSnapshot) {
              if (occupiedSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final occupiedSeats = occupiedSnapshot.data ?? [];

              return Column(
                children: [
                  // 1. ВЕРХНЯЯ ЧАСТЬ (Скроллится, если не влезает)
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: 15),
                          // Визуализация экрана кинотеатра
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 40),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: Colors.redAccent.withOpacity(0.8),
                                  width: 4,
                                ),
                              ),
                            ),
                            child: const Text(
                              'ЭКРАН',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Сетка мест (горизонтальный и вертикальный скролл для надежности)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              width: hall.cols * 48.0, // Ширина сетки
                              height:
                                  hall.rows *
                                  48.0, // Высота сетки (фиксируем, чтобы GridView не ломался)
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: hall.cols,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                    ),
                                itemCount: hall.rows * hall.cols,
                                itemBuilder: (context, index) {
                                  final row = (index ~/ hall.cols) + 1;
                                  final col = (index % hall.cols) + 1;
                                  final seatKey = '$row-$col';

                                  bool isOccupied = occupiedSeats.contains(
                                    seatKey,
                                  );
                                  bool isSelected = selectedSeats.contains(
                                    seatKey,
                                  );

                                  Color seatColor =
                                      Colors.grey[700]!; // свободно
                                  if (isOccupied)
                                    seatColor = Colors.red; // занято
                                  if (isSelected)
                                    seatColor =
                                        Colors.greenAccent; // выбрано нами

                                  return GestureDetector(
                                    onTap: isOccupied
                                        ? null
                                        : () {
                                            setState(() {
                                              if (isSelected) {
                                                selectedSeats.remove(seatKey);
                                              } else {
                                                selectedSeats.add(seatKey);
                                              }
                                            });
                                          },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: seatColor,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$col',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Легенда цветов
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _legendItem(Colors.grey[700]!, 'Свободно'),
                                _legendItem(Colors.red, 'Занято'),
                                _legendItem(Colors.greenAccent, 'Выбрано'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        color: const Color(0xFF1E1E1E),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Выбрано мест: ${selectedSeats.length}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Сумма: ${(selectedSeats.length * widget.showtime.price).toInt()} ₽',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: selectedSeats.isEmpty || isSubmitting
                  ? null
                  : () async {
                      print("=== НАЧАЛО БРОНИРОВАНИЯ ===");
                      setState(() => isSubmitting = true);

                      try {
                        final user = FirebaseAuth.instance.currentUser;
                        print("Текущий пользователь Firebase: ${user?.uid}");

                        final userId = user?.uid ?? 'anonymous_test_user';
                        final totalPrice =
                            selectedSeats.length * widget.showtime.price;

                        print(
                          "Попытка записать в Firestore... Сеанс: ${widget.showtime.id}, Места: $selectedSeats",
                        );

                        // Создаем бронь в Firebase с таймаутом
                        final reservationId = await _dbService
                            .createReservation(
                              userId: userId,
                              showtimeId: widget.showtime.id,
                              selectedSeats: selectedSeats,
                              totalPrice: totalPrice,
                            )
                            .timeout(
                              const Duration(seconds: 10),
                              onTimeout: () {
                                throw 'Превышено время ожидания сервера.';
                              },
                            );

                        print("Успешно записано! ID брони: $reservationId");
                        print("Переходим на экран билета...");

                        if (!mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TicketScreen(
                              reservationId: reservationId,
                              movie: widget.movie,
                              showtime: widget.showtime,
                            ),
                          ),
                        );
                      } catch (e) {
                        print("КРИТИЧЕСКАЯ ОШИБКА БРОНИРОВАНИЯ: $e");
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Ошибка: $e'),
                            backgroundColor: Colors.red,
                            duration: const Duration(seconds: 5),
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                        print("=== КОНЕЦ ПРОЦЕССА ===");
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Забронировать',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
