import 'package:flutter/material.dart';
import 'package:se7ty/core/appcolors.dart';
import 'package:se7ty/screens/appointments_page.dart';
import 'package:se7ty/screens/homepage.dart';
import 'package:se7ty/screens/search_doctors_page.dart';
import 'package:se7ty/screens/settings_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    SearchDoctorsPage(),
    AppointmentsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontFamily: "Cairo"),
          unselectedLabelStyle: const TextStyle(fontFamily: "Cairo"),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "الرئيسية"),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: "ابحث"),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "المواعيد"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "حسابي"),
          ],
        ),
      ),
    );
  }
}
