import 'package:flutter/material.dart';
import 'package:my_project_new/mainComp/appscafold.dart';
import 'package:my_project_new/mainComp/historyTable.dart'; // تأكد أن هذا المسار صحيح
import 'package:my_project_new/mainComp/homepage.dart';
import 'package:my_project_new/mainComp/profile.dart';
import 'package:my_project_new/mainComp/study.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomePageState();
}

class _HomePageState extends State<Home> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 25, 49, 85),
              Color.fromARGB(255, 129, 134, 146),
              Color.fromARGB(255, 120, 122, 124),
            ],
          ),
        ),
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          children: [
            AppScaffold(child: HomeComp(), title: 'Home Page'),
            AppScaffold(child: HistoryTable(), title: 'Booking History'), 
            AppScaffold(child: Study(), title: 'Study Materials'),
            AppScaffold(child: Profile(), title: 'My Profile'),
          ],
        ),
      ),

       bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });

            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          backgroundColor: Colors.transparent,
          selectedItemColor: const Color.fromARGB(255, 25, 49, 85), // أضفت const
          unselectedItemColor: Colors.white70,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
              icon: Icon(Icons.book_online),
              label: "Bookings",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book),
              label: "Study",
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      ),
    );
  }
}