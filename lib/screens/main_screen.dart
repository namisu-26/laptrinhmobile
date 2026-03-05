import 'package:flutter/material.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/exercise_list_screen.dart';
import 'package:myapp/screens/workout_management_screen.dart';
import 'package:myapp/services/localization_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    ExerciseListScreen(),
    WorkoutManagementScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            // label can also show app name or a simpler home icon; use constant to keep consistent
            label: 'body gym',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.fitness_center),
            label: LocalizationService.get('exercises'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.edit),
            label: LocalizationService.get('create_workout'),
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF21BDCA),
        unselectedItemColor: const Color(0xFF888888),
        onTap: _onItemTapped,
      ),
    );
  }
}
