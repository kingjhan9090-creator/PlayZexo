
import 'package:flutter/material.dart';

void main() {
  runApp(const PlayZexoApp());
}

class PlayZexoApp extends StatelessWidget {
  const PlayZexoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlayZexo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1746A2),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<String> pages = [
    'Home',
    'Room',
    'Game',
    'Wallet',
    'Friend',
    'Profile',
  ];

  final List<IconData> icons = [
    Icons.home_rounded,
    Icons.mic_rounded,
    Icons.sports_esports_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.people_rounded,
    Icons.person_rounded,
  ];

  final List<String> features = [
    'Daily Reward',
    'Daily Event',
    'Daily Update',
    'New Reward',
    'Daily Task',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 18,
        title: const Row(
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              color: Color(0xFFE0A526),
              size: 30,
            ),
            SizedBox(width: 8),
            Text(
              'PlayZexo',
              style: TextStyle(
                color: Color(0xFF1746A2),
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.shopping_cart_rounded,
              color: Color(0xFFE0A526),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.settings_rounded,
              color: Color(0xFF1746A2),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: selectedIndex == 0
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1746A2),
                          Color(0xFF3269C7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.18),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome to PlayZexo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Play • Chat • Win',
                          style: TextStyle(
                            color: Color(0xFFFFD66B),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Play Together Connect Forever',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 18),
                        Icon(
                          Icons.people_alt_rounded,
                          color: Color(0xFFFFD66B),
                          size: 48,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...features.map(
                    (feature) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 13),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 21,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFD66B),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 9,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            color: Color(0xFFE0A526),
                            size: 27,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(
                                color: Color(0xFF1746A2),
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Color(0xFF1746A2),
                            size: 17,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: Text(
                pages[selectedIndex],
                style: const TextStyle(
                  color: Color(0xFF1746A2),
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1746A2),
        unselectedItemColor: Colors.grey,
        items: List.generate(
          pages.length,
          (index) => BottomNavigationBarItem(
            icon: Icon(icons[index]),
            label: pages[index],
          ),
        ),
      ),
    );
  }
}
