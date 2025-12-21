import 'package:csc234_proj_g1/components/background_scaffold.dart';
import 'package:csc234_proj_g1/components/custom_appbar.dart';
import 'package:csc234_proj_g1/pages/homepage.dart';
import 'package:flutter/material.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  final List<Map<String, String>> tutorialPages = [
    {
      'title': 'Set Your Goal',
      'content': 'Set your monthly\nelectricity budget target',
      'image': 'lib/assets/images/tutorial-goal.png',
    },
    {
      'title': 'Add Device',
      'content':
          '1. Clicking "Add Device"\n2. Entering device details\n3. Tapping "Save Device"',
      'image': 'lib/assets/images/tutorial-add.png',
    },
    {
      'title': 'Edit Device',
      'content': 'You can edit or delete devices',
      'image': 'lib/assets/images/tutorial-edit.png',
    },
    {
      'title': 'After Setting goal and devices',
      'content':
          'The app will calculate your estimated monthly electricity cost',
      'image': 'lib/assets/images/tutorial-green.png',
    },
    {
      'title': 'Warning',
      'content':
          'If electricity costs exceed your budget,\na red alert will appear',
      'image': 'lib/assets/images/tutorial-red.png',
    },
    {
      'title': 'Record Monthly',
      'content': 'You can save your monthly electricity costs',
      'image': 'lib/assets/images/tutorial-graph.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const CustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: tutorialPages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return TutorialSlide(
                  title: tutorialPages[index]['title']!,
                  content: tutorialPages[index]['content']!,
                  imagePath: tutorialPages[index]['image']!,
                  currentPage: _currentPage,
                  totalPages: tutorialPages.length,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentPage > 0)
                  ElevatedButton(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'Back',
                      style: TextStyle(color: Colors.black87),
                    ),
                  )
                else
                  const SizedBox(width: 80),

                if (_currentPage < tutorialPages.length - 1)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Skip Tutorial',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  const SizedBox.shrink(),

                if (_currentPage < tutorialPages.length - 1)
                  ElevatedButton(
                    onPressed: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(tutorialPages.length, (index) {
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      _currentPage == index
                          ? Colors.orange
                          : Colors.grey.withOpacity(0.4),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class TutorialSlide extends StatelessWidget {
  final String title;
  final String content;
  final String imagePath;
  final int currentPage;
  final int totalPages;

  const TutorialSlide({
    super.key,
    required this.title,
    required this.content,
    required this.imagePath,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 16, 16, 16), // Changed to black
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.only(
          // Adjusted padding
          top: 20,
          left: 20,
          right: 20,
          bottom: 30,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start, // Align to top
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image at the top
            Container(
              margin: const EdgeInsets.only(bottom: 20), // Space below image
              child: Image.asset(
                imagePath,
                width: 1000,
                height: 350,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 1000,
                    height: 300,
                    color: Colors.grey[800],
                    child: Center(
                      child: Text(
                        'Image not found',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Title and content
            Text(
              title,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: Color.fromARGB(255, 238, 238, 238), // Changed to white
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              content,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: Color.fromARGB(255, 225, 225, 225), // Changed to white
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
