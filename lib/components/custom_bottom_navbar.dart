import 'package:csc234_proj_g1/models/device.dart';
import 'package:csc234_proj_g1/pages/add_device.dart';
import 'package:csc234_proj_g1/pages/homepage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:csc234_proj_g1/components/goal_pop.dart';
import 'package:csc234_proj_g1/pages/recordpage.dart';
import 'package:csc234_proj_g1/pages/tutorialpage.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.black,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                Icons.home,
                size: 30,
                color: currentIndex == 0 ? Colors.orange : Colors.white,
              ),
              onPressed: () {
                onTabSelected(0);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                );
              },
            ),
            IconButton(
              icon: Icon(
                Icons.track_changes,
                size: 28,
                color: currentIndex == 1 ? Colors.orange : Colors.white,
              ),
              onPressed: () {
                onTabSelected(1);
                showDialog(
                  context: context,
                  builder: (context) => const GoalPop(),
                );
              },
            ),
            const SizedBox(width: 40),
            IconButton(
              icon: Icon(
                Icons.auto_graph,
                size: 30,
                color: currentIndex == 2 ? Colors.orange : Colors.white,
              ),
              onPressed: () {
                onTabSelected(2);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RecordPage()),
                );
              },
            ),
            IconButton(
              icon: Icon(
                Icons.help_outline,
                size: 30,
                color: currentIndex == 3 ? Colors.orange : Colors.white,
              ),
              onPressed: () {
                onTabSelected(3);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TutorialPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
