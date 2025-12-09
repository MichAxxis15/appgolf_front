import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NewReserve extends StatefulWidget {
  const NewReserve({super.key});

  @override
  State<NewReserve> createState() => _NewReserveState();
}

class _NewReserveState extends State<NewReserve> {
  String? servicioSeleccionado;
  DateTime? fechaSeleccionada;

  final servicios = [
    {'nombre': 'Golf', 'icono': Icons.golf_course, 'color': Colors.orange},
    {'nombre': 'Tennis', 'icono': Icons.sports_tennis, 'color': Colors.blue},
    {'nombre': 'Padel', 'icono': Icons.sports, 'color': Colors.green},
    {'nombre': 'Spa', 'icono': Icons.spa, 'color': Colors.red},
    {'nombre': 'Estética', 'icono': Icons.face, 'color': Colors.brown},
    {'nombre': 'Yoga', 'icono': Icons.self_improvement, 'color': Colors.pinkAccent},
    {'nombre': 'Vista Lago', 'icono': Icons.landscape, 'color': Colors.black},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "¿Qué quieres reservar?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Lista de servicios
            ...servicios.map((serv) {
              return ListTile(
                leading: Icon(serv['icono'] as IconData, color: serv['color'] as Color),
                title: Text(serv['nombre'] as String),
                trailing: servicioSeleccionado == serv['nombre']
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () => setState(() => servicioSeleccionado = serv['nombre'] as String),
                selected: servicioSeleccionado == serv['nombre'],
              );
            }),

            const SizedBox(height: 20),
            const Text(
              "Escoge fecha y horario",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // Botón de seleccionar fecha
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final fecha = await showDatePicker(
                  locale: const Locale('es', 'ES'),
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: Colors.green, // cabecera
                          onPrimary: Colors.white, // texto cabecera
                          onSurface: Colors.black, // texto del body
                        ),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.green[700], // botones
                          ),
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (fecha != null) setState(() => fechaSeleccionada = fecha);
              },
              child: Text(
                fechaSeleccionada == null
                    ? "Seleccionar fecha"
                    : DateFormat('EEEE, d MMMM y', 'es_ES')
                        .format(fechaSeleccionada!)
                        .replaceFirst(
                          fechaSeleccionada!.toString()[0],
                          fechaSeleccionada!.toString()[0].toUpperCase(),
                        ), 
                        style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 20),

            // Horario específico para Golf
            if (servicioSeleccionado == "Golf") const HorarioHoyo1(),
          ],
        ),
      ),
    );
  }
}

// Componente para mostrar los horarios de Golf
class HorarioHoyo1 extends StatelessWidget {
  const HorarioHoyo1({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hoyo 1',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              _buildTimeButton('08:05', true),
              _buildTimeButton('08:18', true),
              _buildTimeButton('08:31', true),
              _buildTimeButton('08:44', false),
              _buildTimeButton('08:57', true),
              _buildTimeButton('09:10', true),
              _buildTimeButton('09:23', true),
              _buildTimeButton('09:31', true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeButton(String time, bool isAvailable) {
    final Color buttonColor = isAvailable ? Colors.green[700]! : Colors.grey[400]!;
    return Container(
      decoration: BoxDecoration(
        color: buttonColor,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        time,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}
