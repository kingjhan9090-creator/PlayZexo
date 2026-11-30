
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PlayZexoApp());
}

const navy = Color(0xFF07164B);
const royalBlue = Color(0xFF0755E9);
const gold = Color(0xFFFFC52E);
const pageColor = Color(0xFFF2F5FF);

const String playZexoServer =
    'https://playzexo-id-server.abuzarshah909404.workers.dev';

// =====================================================
// CLOUDFLARE PLAYZEXO ID SYSTEM
// =====================================================

Future<Map<String, dynamic>> assignPlayZexoId(User user) async {
  final token = await user.getIdToken(true);

  if (token == null || token.isEmpty) {
    throw Exception('Could not verify your account.');
  }

  final client = HttpClient();

  try {
    final request = await client
        .postUrl(Uri.parse('$playZexoServer/assign'))
        .timeout(const Duration(seconds: 20));

    request.headers.set(
      HttpHeaders.authorizationHeader,
      'Bearer $token',
    );

    request.headers.contentType = ContentType.json;
    request.write('{}');

    final response = await request
        .close()
        .timeout(const Duration(seconds: 20));

    final responseBody =
        await response.transform(utf8.decoder).join();

    final decoded = jsonDecode(responseBody);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response.');
    }

    if (response.statusCode != 200 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['error']?.toString() ??
            'ID assignment failed.',
      );
    }

    final userId = decoded['userId']?.toString();

    if (userId == null || userId.isEmpty) {
      throw Exception('PlayZexo ID was not received.');
    }

    return {
      'userId': userId,
      'isGoldenId': decoded['isGoldenId'] == true,
    };
  } finally {
    client.close(force: true);
  }
}

// =====================================================
// CREATE FIRESTORE PROFILE
// ID IS NOT STORED OR EDITED IN FIRESTORE
// =====================================================

Future<void> createProfileIfMissing(User user) async {
  final db = FirebaseFirestore.instance;
  final profileRef = db.collection('users').doc(user.uid);

  final existing = await profileRef.get();

  if (existing.exists) {
    return;
  }

  await profileRef.set({
    'uid': user.uid,
    'email': user.email ?? '',
    'name': 'PlayZexo User',
    'bio': 'Welcome to my PlayZexo profile!',
    'gender': 'None',
    'country': 'United Arab Emirates',
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

// =====================================================
// APP
// =====================================================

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

// =====================================================
// STARTUP PAGE
// =====================================================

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
      MaterialPageRoute(builder: (_) => const AuthGate()),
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
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 45),
              const SizedBox(
                width: 38,
                height: 38,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation(gold),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Loading PlayZexo...',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// AUTH GATE
// =====================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomePage();
        }

        return const LoginSignupPage();
      },
    );
  }
}

// =====================================================
// LOGIN AND SIGNUP
// =====================================================

class LoginSignupPage extends StatefulWidget {
  const LoginSignupPage({super.key});

  @override
  State<LoginSignupPage> createState() => _LoginSignupPageState();
}

class _LoginSignupPageState extends State<LoginSignupPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      _message('Please enter a valid email address.');
      return;
    }

    if (password.length < 6) {
      _message('Password must be at least 6 characters.');
      return;
    }

    setState(() => _loading = true);

    try {
      User? user;

      if (_isLogin) {
        final credential =
            await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        user = credential.user;
      } else {
        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        user = credential.user;
      }

      if (user == null) {
        throw Exception('Account could not be created.');
      }

      // Cloudflare returns the same ID for an existing UID.
      await assignPlayZexoId(user);

      // Create profile only if it does not already exist.
      await createProfileIfMissing(user);

    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;
        case 'invalid-email':
          message = 'Invalid email address.';
          break;
        case 'weak-password':
          message = 'Please choose a stronger password.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Email or password is incorrect.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Authentication failed.';
      }

      _message(message);
    } catch (e) {
      _message(
        'Account setup could not finish. Please login again to retry.',
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [navy, royalBlue, navy],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Container(
                padding: const EdgeInsets.all(23),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: gold, width: 2),
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'PlayZexo Crown Gaming Emblem.png',
                      height: 115,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'PlayZexo',
                      style: TextStyle(
                        color: navy,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin ? 'Welcome Back' : 'Create Your Account',
                      style: const TextStyle(
                        color: royalBlue,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 25),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _authDecoration(
                        'Email Address',
                        Icons.email_outlined,
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _passwordController,
                      obscureText: _hidePassword,
                      decoration: _authDecoration(
                        'Password',
                        Icons.lock_outline_rounded,
                      ).copyWith(
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 23),
                    SizedBox(
                      width: double.infinity,
                      height: 53,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: royalBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                _isLogin ? 'LOGIN' : 'CREATE ACCOUNT',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () {
                              setState(() {
                                _isLogin = !_isLogin;
                              });
                            },
                      child: Text(
                        _isLogin
                            ? "Don't have an account? Sign Up"
                            : 'Already have an account? Login',
                        style: const TextStyle(
                          color: royalBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

  InputDecoration _authDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: royalBlue),
      filled: true,
      fillColor: const Color(0xFFF6F8FF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE4F6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE4F6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: royalBlue, width: 1.5),
      ),
    );
  }
}

// =====================================================
// COUNTRY LIST
// =====================================================

const Map<String, String> countryCodes = {
  'Afghanistan': 'AF',
  'Albania': 'AL',
  'Algeria': 'DZ',
  'Argentina': 'AR',
  'Australia': 'AU',
  'Austria': 'AT',
  'Bahrain': 'BH',
  'Bangladesh': 'BD',
  'Belgium': 'BE',
  'Brazil': 'BR',
  'Canada': 'CA',
  'China': 'CN',
  'Denmark': 'DK',
  'Egypt': 'EG',
  'Finland': 'FI',
  'France': 'FR',
  'Germany': 'DE',
  'Greece': 'GR',
  'India': 'IN',
  'Indonesia': 'ID',
  'Iran, Islamic Republic of': 'IR',
  'Iraq': 'IQ',
  'Ireland': 'IE',
  'Italy': 'IT',
  'Japan': 'JP',
  'Jordan': 'JO',
  'Kenya': 'KE',
  'Kuwait': 'KW',
  'Lebanon': 'LB',
  'Malaysia': 'MY',
  'Maldives': 'MV',
  'Mexico': 'MX',
  'Nepal': 'NP',
  'Netherlands': 'NL',
  'New Zealand': 'NZ',
  'Nigeria': 'NG',
  'Norway': 'NO',
  'Oman': 'OM',
  'Pakistan': 'PK',
  'Palestine, State of': 'PS',
  'Philippines': 'PH',
  'Poland': 'PL',
  'Portugal': 'PT',
  'Qatar': 'QA',
  'Russian Federation': 'RU',
  'Saudi Arabia': 'SA',
  'Singapore': 'SG',
  'Somalia': 'SO',
  'South Africa': 'ZA',
  'South Korea': 'KR',
  'Spain': 'ES',
  'Sri Lanka': 'LK',
  'Sudan': 'SD',
  'Sweden': 'SE',
  'Switzerland': 'CH',
  'Syrian Arab Republic': 'SY',
  'Thailand': 'TH',
  'Türkiye': 'TR',
  'Ukraine': 'UA',
  'United Arab Emirates': 'AE',
  'United Kingdom': 'GB',
  'United States': 'US',
  'Uzbekistan': 'UZ',
  'Yemen': 'YE',
  'Zimbabwe': 'ZW',
};

String _countryFlag(String country) {
  final code = countryCodes[country];

  if (code == null) return '🌍';

  return String.fromCharCodes(
    code.codeUnits.map((c) => 0x1F1E6 + c - 65),
  );
}

// =====================================================
// PROFILE PAGE
// =====================================================

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<Map<String, dynamic>> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    // Get authoritative ID from Cloudflare.
    final idData = await assignPlayZexoId(user);

    // Get profile information from Firestore.
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists) {
      throw Exception('Profile not found.');
    }

    return {
      ...?doc.data(),
      'userId': idData['userId'],
      'isGoldenId': idData['isGoldenId'],
    };
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<Map<String, dynamic>>(
        future: _loadProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: royalBlue,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load your profile.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {});
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Profile not found.'),
            );
          }

          final data = snapshot.data!;
          final name = data['name'] ?? 'PlayZexo User';
          final bio =
              data['bio'] ?? 'Welcome to my PlayZexo profile!';
          final gender = data['gender'] ?? 'None';
          final country =
              data['country'] ?? 'United Arab Emirates';
          final userId = data['userId']?.toString() ?? 'Not assigned';
          final isGolden = data['isGoldenId'] == true;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'My Profile',
                      style: TextStyle(
                        color: navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: _logout,
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: royalBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(27),
                    border: Border.all(
                      color: const Color(0xFFDCE5FF),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: navy.withValues(alpha: .08),
                        blurRadius: 18,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: gold,
                            width: 3,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 54,
                          backgroundColor: Color(0xFFEAF0FF),
                          child: Icon(
                            Icons.person_rounded,
                            size: 65,
                            color: royalBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name.toString(),
                        style: const TextStyle(
                          color: navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'ID: $userId',
                        style: TextStyle(
                          color: isGolden
                              ? const Color(0xFFB8860B)
                              : royalBlue,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      if (isGolden)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'GOLDEN ID',
                            style: TextStyle(
                              color: Color(0xFFB8860B),
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _countryFlag(country.toString()),
                            style: const TextStyle(fontSize: 23),
                          ),
                          if (gender == 'Male') ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.male_rounded,
                              color: royalBlue,
                              size: 24,
                            ),
                          ],
                          if (gender == 'Female') ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.female_rounded,
                              color: Color(0xFFE83E91),
                              size: 24,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        bio.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF66718A),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Row(
                        children: [
                          _ProfileStat(
                            value: '0',
                            label: 'Followers',
                            icon: Icons.people_alt_rounded,
                          ),
                          _ProfileStat(
                            value: '0',
                            label: 'Following',
                            icon: Icons.person_add_alt_1_rounded,
                          ),
                          _ProfileStat(
                            value: '0',
                            label: 'Visitors',
                            icon: Icons.visibility_rounded,
                          ),
                          _ProfileStat(
                            value: '0',
                            label: 'Gifts',
                            icon: Icons.card_giftcard_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Profile editing will be connected to Firebase in the next step.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF78839A),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// =====================================================
// PROFILE STAT
// =====================================================

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _ProfileStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: royalBlue, size: 21),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF68738C),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// HOME PAGE
// =====================================================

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
            : selectedIndex == 5
                ? const ProfilePage()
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
        border: const Border(
          left: BorderSide(color: royalBlue, width: 6),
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
              border: Border.all(
                color: const Color(0xFFE6EBF8),
              ),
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
              color: index == 3
                  ? const Color(0xFF0787ED)
                  : royalBlue,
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
                    color: selected
                        ? royalBlue
                        : Colors.transparent,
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
                        color: selected
                            ? Colors.white
                            : Colors.black87,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pages[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: selected
                              ? Colors.white
                              : Colors.black87,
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
