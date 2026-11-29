
import 'package:flutter/material.dart';

void main() {
  runApp(const PlayZexoApp());
}

const navy = Color(0xFF07164B);
const royalBlue = Color(0xFF0755E9);
const gold = Color(0xFFFFC52E);
const pageColor = Color(0xFFF2F5FF);

class PlayZexoApp extends StatelessWidget {
  const PlayZexoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlayZexo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageColor,
        colorScheme: ColorScheme.fromSeed(seedColor: royalBlue),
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

  final List<IconData> navigationIcons = [
    Icons.home_rounded,
    Icons.headphones_rounded,
    Icons.sports_esports_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.groups_rounded,
    Icons.person_rounded,
  ];

  final List<String> features = [
    'Daily Reward',
    'Daily Event',
    'Daily Update',
    'New Reward',
    'Daily Task',
  ];

  final List<IconData> featureIcons = [
    Icons.card_giftcard_rounded,
    Icons.calendar_month_rounded,
    Icons.update_rounded,
    Icons.diamond_rounded,
    Icons.assignment_turned_in_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: selectedIndex == 0
            ? _buildHome()
            : Center(
                child: Text(
                  pages[selectedIndex],
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHome() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
            child: Column(
              children: [
                _buildWelcomeBanner(),
                const SizedBox(height: 25),
                ...List.generate(
                  features.length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: _buildFeatureCard(index),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      child: Row(
        children: [
          _roundButton(
            Icons.shopping_cart_rounded,
            gold,
            const Color(0xFFFFF9E8),
          ),
          const Spacer(),
          Column(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: gold,
                size: 48,
              ),
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Play',
                      style: TextStyle(color: navy),
                    ),
                    TextSpan(
                      text: 'Zexo',
                      style: TextStyle(color: royalBlue),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -1.5,
                ),
              ),
              Container(
                width: 145,
                height: 4,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
          const Spacer(),
          _roundButton(
            Icons.settings_rounded,
            royalBlue,
            Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _roundButton(
    IconData icon,
    Color color,
    Color background,
  ) {
    return Container(
      width: 57,
      height: 57,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 29),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      height: 215,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF07133F),
            Color(0xFF073EAD),
            Color(0xFF00143D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: gold, width: 3),
        boxShadow: [
          BoxShadow(
            color: royalBlue.withValues(alpha: 0.25),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -65,
            child: Transform.rotate(
              angle: -0.4,
              child: Container(
                width: 150,
                height: 320,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withValues(alpha: 0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 27, 10, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Play',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: 'Zexo',
                        style: TextStyle(color: gold),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 37,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Play  •  Chat  •  Win',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 13),
                Container(
                  width: 135,
                  height: 3,
                  color: gold,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Play Together\nConnect Forever 💛',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: Icon(
              Icons.people_alt_rounded,
              size: 105,
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 5,
              color: gold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(int index) {
    return Container(
      height: 91,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border(
          left: const BorderSide(color: royalBlue, width: 6),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF294A9B).withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 13),
          Container(
            height: 67,
            width: 67,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE6EBF8)),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: 0.08),
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              featureIcons[index],
              color: index == 3 ? const Color(0xFF0787ED) : royalBlue,
              size: 39,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              features[index],
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: navy,
            size: 32,
          ),
          const SizedBox(width: 13),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 5, 12, 12),
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: List.generate(
          pages.length,
          (index) {
            final selected = selectedIndex == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: selected ? royalBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: royalBlue.withValues(alpha: 0.25),
                              blurRadius: 9,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        navigationIcons[index],
                        size: 25,
                        color: selected ? Colors.white : Colors.black87,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pages[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
