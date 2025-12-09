import 'package:flutter/material.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_top_bar.dart';
import 'home_content_screen.dart';
import 'suggestions_screen.dart';
import 'services_screen.dart';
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
  int _currentIndex = 0;
  late List<Widget> _screens;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeContentScreen(onNavigateToTab: _onTap),
      SuggestionsScreen(),
      ServicesScreen(),
      MapScreen(),
      ProfileScreen(),
      MyReserveScreen(),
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
