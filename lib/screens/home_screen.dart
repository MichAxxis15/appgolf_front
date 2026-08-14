import 'package:flutter/material.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_top_bar.dart';
import 'home_content_screen.dart';
import 'reportes_screen.dart';
import 'proximamente_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import './reserve/my_reserve_screen.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  // Orden de la bottom nav (Figma Home v2): Home · Ticket · Bandera ·
  // Documento · Mapa · Perfil. Ticket = MyReserveScreen, antes solo
  // alcanzable desde el "+" de la stat card de Home.
  static const int _homeTabIndex = 0;
  static const int _reservacionesTabIndex = 1;
  static const int _reportesTabIndex = 2;

  int _currentIndex = 0;
  late List<Widget> _screens;
  bool isLoading = false;

  final GlobalKey<MyReserveScreenState> _reserveKey =
      GlobalKey<MyReserveScreenState>();

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeContentScreen(),
      MyReserveScreen(key: _reserveKey),
      const ReportesScreen(),
      const ProximamenteScreen(),
      MapScreen(),
      ProfileScreen(),
    ];
  }

  void _onTap(int index) async {
    if (_currentIndex == index) return;
    setState(() => isLoading = true);

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _currentIndex = index;
      isLoading = false;
    });

    // Cambiar de tab en el IndexedStack no es un evento de ruta, así que
    // RouteAware/didPopNext no dispara aquí: hay que forzar la recarga a
    // mano para que la instancia persistente de MyReserveScreen refleje
    // reservas creadas/canceladas mientras el usuario estaba en otro tab.
    if (index == _reservacionesTabIndex) {
      _reserveKey.currentState?.recargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _screens.map((screen) {
              return Stack(
                children: [
                  screen,
                  if (isLoading) const LoadingWidget(message: 'Cargando...'),
                ],
              );
            }).toList(),
          ),
          // HomeContentScreen y ReportesScreen ya traen su propio header
          // (verde, con título) — mostrar también CustomTopBar ahí duplica
          // la franja verde. Se oculta en esos dos tabs; el rediseño de
          // CustomTopBar para el resto es aparte.
          if (_currentIndex != _homeTabIndex && _currentIndex != _reportesTabIndex)
            const Positioned(top: 0, left: 0, right: 0, child: CustomTopBar()),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTap,
      ),
    );
  }
}
