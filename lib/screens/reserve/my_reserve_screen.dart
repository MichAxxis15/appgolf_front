import 'package:flutter/material.dart';
import 'new_reserve.dart';

class MyReserveScreen extends StatelessWidget {
  const MyReserveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFc5da50),
                      Color(0xFF8c9e4e),
                      Color(0xFF12362c),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Mis Reservas',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      _buildReservationCard('Golf Hoyo 1', '29 May 25 13:57', '5'),
                      _buildReservationCard('Tenis Cancha 4', '30 May 25 10:00', '2'),
                      _buildReservationCard('Vista al Lago', '30 May 25 19:30', '4'),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) => const NewReserve(),
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xFF8c9e4e),
                        child: Icon(Icons.add, color: Colors.white, size: 32),
                      ),
                      SizedBox(height: 8),
                      Text('Nueva Reserva', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReservationCard(String servicio, String fecha, String personas) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(flex: 4, child: Text(servicio, style: const TextStyle(fontWeight: FontWeight.bold))),
            Expanded(flex: 4, child: Text(fecha)),
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () {},
                child: Text(personas, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
