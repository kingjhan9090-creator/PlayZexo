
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
      home: const StartupPage(),
    );
  }
}

// STARTUP LOADING PAGE

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  @override
  void initState() {
    super.initState();
    _openHome();
  }

  Future<void> _openHome() async {
    await Future.delayed(const Duration(seconds: 10));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const HomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF07164B),
              Color(0xFF0755E9),
              Color(0xFF07164B),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'PlayZexo Crown Gaming Emblem.png',
                width: 190,
                height: 190,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 22),
              const Text(
                'PlayZexo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'CHAT  •  PARTY  •  GAME  •  FRIENDS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: gold,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Play Together Connect Forever',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 45),
              const SizedBox(
                width: 38,
                height: 38,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(gold),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Loading PlayZexo...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HOME PAGE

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
      child: Image.asset(
        'welcome_banner-1.png',
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.fill,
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
