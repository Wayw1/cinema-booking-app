import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../database_service.dart';
import '../models.dart';

class TicketScreen extends StatelessWidget {
  final String reservationId;
  final Movie movie;
  final Showtime showtime;
  final DatabaseService _dbService = DatabaseService();

  TicketScreen({
    super.key,
    required this.reservationId,
    required this.movie,
    required this.showtime,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ваш Билет'),
        centerTitle: true,
        // Запрещаем возвращаться назад кнопкой назад, чтобы не создавать дубли брони
        automaticallyImplyLeading: false, 
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _dbService.streamReservation(reservationId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Бронирование не найдено'));
          }

          final reservation = snapshot.data!;
          final status = reservation['status'] ?? 'PENDING';
          final seats = List<String>.from(reservation['seats'] ?? []);
          final totalPrice = (reservation['totalPrice'] ?? 0.0).toDouble();
          final timeString = DateFormat('dd.MM.yyyy HH:mm').format(showtime.startTime);

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: const Color(0xFF1E1E1E),
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          movie.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'Сеанс: $timeString',
                        style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'Ряд и Места: ${seats.join(', ')}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Стоимость: ${totalPrice.toInt()} ₽',
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),

                      // Логика переключения между оплатой и QR-кодом
                      if (status == 'PENDING') ...[
                        const Icon(Icons.pending_actions, size: 80, color: Colors.amber),
                        const SizedBox(height: 16),
                        const Text(
                          'Для получения билета подтвердите оплату',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () async {
                            await _dbService.confirmPayment(reservationId);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Оплата успешно проведена!')),
                            );
                          },
                          child: const Text(
                            'Имитировать оплату (3DS Sandbox)',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ] else ...[
                        // Если статус CONFIRMED — генерируем QR-код с уникальным ID бронирования!
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: 'TICKET-ID:$reservationId', // Данные зашифрованные в QR
                            version: QrVersions.auto,
                            size: 200.0,
                            gapless: false,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Покажите этот QR-код на входе в зал',
                          style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            // Возвращаемся на главный экран
                            Navigator.popUntil(context, (route) => route.isFirst);
                          },
                          child: const Text('На главную', style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}