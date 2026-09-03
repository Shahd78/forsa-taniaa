import 'package:flutter/material.dart';
import '../../core/styles/app_colors.dart';
import '../home/home_screen.dart';
import '../product_creation/camera/camera_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigatorScreen extends StatefulWidget {
  const MainNavigatorScreen({super.key});

  @override
  State<MainNavigatorScreen> createState() => _MainNavigatorScreenState();
}

class _MainNavigatorScreenState extends State<MainNavigatorScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SizedBox(),
    ProfileScreen(),
  ];

  void _onTabTapped(int index) {
    if (index == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CameraScreen()),
      );
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  backgroundColor: Theme.of(context).brightness == Brightness.dark
      ? Colors.black
      : Colors.white,
      extendBody: false, 
      body: IndexedStack(
        index: _currentIndex == 1 ? 0 : _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12, top: 4),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: SizedBox(
                height: 64,
                child: BottomNavigationBar(
                  elevation: 0,
                  backgroundColor: AppColors.primary,
                  currentIndex: _currentIndex == 1 ? 0 : _currentIndex,
                  onTap: _onTabTapped,
                  showSelectedLabels: true,
                  showUnselectedLabels: true,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white.withOpacity(0.6), 
                  selectedFontSize: 11,
                  unselectedFontSize: 11,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined, size: 22),
                      activeIcon: Icon(Icons.home, size: 22),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.add, color: AppColors.primaryDark, size: 20),
                      ),
                      label: 'Add',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline, size: 22, color: Colors.white),
                      activeIcon: Icon(Icons.person, size: 22, color: Colors.white),
                      label: 'My account',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}