import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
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
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    request.headers.contentType = ContentType.json;
    request.write('{}');
    final response =
        await request.close().timeout(const Duration(seconds: 20));
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response.');
    }
    if (response.statusCode != 200 || decoded['success'] != true) {
      throw Exception(decoded['error']?.toString() ?? 'ID assignment failed.');
    }
    final id = decoded['userId']?.toString() ?? '';
    final isGolden = decoded['isGoldenId'] == true;
    final validId = isGolden
        ? RegExp(r'^\d{5}$').hasMatch(id)
        : RegExp(r'^\d{10}$').hasMatch(id);
    if (!validId) {
      throw Exception(
        'ID server ne ghalat format bheja. Normal PlayZexo ID exactly 10 digits honi chahiye.',
      );
    }
    return {'userId': id, 'isGoldenId': isGolden};
  } finally {
    client.close(force: true);
  }
}

Future<void> createProfileIfMissing(User user) async {
  final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
  final existing = await ref.get();
  if (existing.exists) return;
  await ref.set({
    'uid': user.uid,
    'email': user.email ?? '',
    'name': 'PlayZexo User',
    'bio': 'Welcome to my PlayZexo profile!',
    'gender': 'None',
    'country': 'United Arab Emirates',
    'photoBase64': '',
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

class PlayZexoApp extends StatelessWidget {
  const PlayZexoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PlayZexo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: pageColor,
          colorScheme: ColorScheme.fromSeed(seedColor: royalBlue),
        ),
        home: const AuthGate(),
      );
}

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});
  @override
  State<StartupPage> createState() => _StartupPageState();
}
class _StartupPageState extends State<StartupPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthGate()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('PlayZexo Crown Gaming Emblem.png',
                    width: 190, height: 190, fit: BoxFit.contain),
                const SizedBox(height: 22),
                const Text('PlayZexo',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic)),
                const SizedBox(height: 12),
                const Text('CHAT  •  PARTY  •  GAME  •  FRIENDS',
                    style: TextStyle(
                        color: gold,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
                const SizedBox(height: 15),
                const Text('Play Together Connect Forever',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
                const SizedBox(height: 45),
                const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(gold)),
                const SizedBox(height: 15),
                const Text('Loading PlayZexo...',
                    style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.hasData
              ? const HomePage()
              : const LoginSignupPage();
        },
      );
}

class LoginSignupPage extends StatefulWidget {
  const LoginSignupPage({super.key});
  @override
  State<LoginSignupPage> createState() => _LoginSignupPageState();
}
class _LoginSignupPageState extends State<LoginSignupPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool isLogin = true, loading = false, hide = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  Future<void> submit() async {
    final mail = email.text.trim();
    if (!mail.contains('@')) {
      message('Please enter a valid email address.');
      return;
    }
    if (password.text.length < 6) {
      message('Password must be at least 6 characters.');
      return;
    }
    if (!isLogin && password.text != confirm.text) {
      message('Password and Confirm Password do not match.');
      return;
    }
    setState(() => loading = true);
    try {
      final credential = isLogin
          ? await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: mail, password: password.text)
          : await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: mail, password: password.text);
      final user = credential.user;
      if (user == null) throw Exception('Account could not be created.');
      // Create the Firestore profile even if the ID service needs repair.
      await createProfileIfMissing(user);
      await assignPlayZexoId(user);
    } on FirebaseAuthException catch (e) {
      final text = switch (e.code) {
        'email-already-in-use' => 'This email is already registered.',
        'invalid-email' => 'Invalid email address.',
        'weak-password' => 'Please choose a stronger password.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'Email or password is incorrect.',
        'network-request-failed' => 'Please check your internet connection.',
        _ => e.message ?? 'Authentication failed.',
      };
      message(text);
    } catch (_) {
      message('Account setup could not finish. Please login again to retry.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  InputDecoration decoration(String label, IconData icon) =>
      InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon, color: royalBlue),
        filled: true,
        fillColor: const Color(0xFFF6F8FF),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE4F6))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE4F6))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: royalBlue, width: 1.5)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [navy, royalBlue, navy],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight)),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Container(
                  padding: const EdgeInsets.all(23),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: gold, width: 2)),
                  child: Column(
                    children: [
                      Image.asset('PlayZexo Crown Gaming Emblem.png',
                          height: 115),
                      const SizedBox(height: 12),
                      const Text('PlayZexo',
                          style: TextStyle(
                              color: navy,
                              fontSize: 30,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text(isLogin ? 'Welcome Back' : 'Create Your Account',
                          style: const TextStyle(
                              color: royalBlue,
                              fontSize: 19,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 25),
                      TextField(
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          decoration:
                              decoration('Email Address', Icons.email_outlined)),
                      const SizedBox(height: 15),
                      TextField(
                        controller: password,
                        obscureText: hide,
                        decoration: decoration('Password', Icons.lock_outline)
                            .copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => hide = !hide),
                            icon: Icon(hide
                                ? Icons.visibility_off
                                : Icons.visibility),
                          ),
                        ),
                      ),
                      if (!isLogin) ...[
                        const SizedBox(height: 15),
                        TextField(
                          controller: confirm,
                          obscureText: hide,
                          decoration: decoration(
                              'Confirm Password', Icons.lock_reset_rounded),
                        ),
                      ],
                      const SizedBox(height: 23),
                      SizedBox(
                        width: double.infinity,
                        height: 53,
                        child: ElevatedButton(
                          onPressed: loading ? null : submit,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: royalBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15))),
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : Text(isLogin ? 'LOGIN' : 'CREATE ACCOUNT',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => setState(() => isLogin = !isLogin),
                        child: Text(
                            isLogin
                                ? "Don't have an account? Sign Up"
                                : 'Already have an account? Login',
                            style: const TextStyle(
                                color: royalBlue,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 4),
                      const Text('More sign-in options (coming soon)',
                          style: TextStyle(
                              color: Color(0xFF78839A),
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Expanded(child: _FutureAuthButton(label: 'Google')),
                          SizedBox(width: 8),
                          Expanded(child: _FutureAuthButton(label: 'Facebook')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const _FutureAuthButton(label: 'Mobile Number'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _FutureAuthButton extends StatelessWidget {
  final String label;
  const _FutureAuthButton({required this.label});
  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label sign-in will be connected later.'))),
        child: Text(label,
            style: const TextStyle(
                color: royalBlue, fontWeight: FontWeight.bold)),
      );
}

const Map<String, String> countryCodes = {
  'Afghanistan': 'AF',
  'Albania': 'AL',
  'Algeria': 'DZ',
  'American Samoa': 'AS',
  'Andorra': 'AD',
  'Angola': 'AO',
  'Anguilla': 'AI',
  'Antarctica': 'AQ',
  'Antigua and Barbuda': 'AG',
  'Argentina': 'AR',
  'Armenia': 'AM',
  'Aruba': 'AW',
  'Australia': 'AU',
  'Austria': 'AT',
  'Azerbaijan': 'AZ',
  'Bahamas': 'BS',
  'Bahrain': 'BH',
  'Bangladesh': 'BD',
  'Barbados': 'BB',
  'Belarus': 'BY',
  'Belgium': 'BE',
  'Belize': 'BZ',
  'Benin': 'BJ',
  'Bermuda': 'BM',
  'Bhutan': 'BT',
  'Bolivia': 'BO',
  'Bonaire, Sint Eustatius and Saba': 'BQ',
  'Bosnia and Herzegovina': 'BA',
  'Botswana': 'BW',
  'Bouvet Island': 'BV',
  'Brazil': 'BR',
  'British Indian Ocean Territory': 'IO',
  'Brunei': 'BN',
  'Brunei Darussalam': 'BN',
  'Bulgaria': 'BG',
  'Burkina Faso': 'BF',
  'Burundi': 'BI',
  'Cabo Verde': 'CV',
  'Cambodia': 'KH',
  'Cameroon': 'CM',
  'Canada': 'CA',
  'Cape Verde': 'CV',
  'Cayman Islands': 'KY',
  'Central African Republic': 'CF',
  'Chad': 'TD',
  'Chile': 'CL',
  'China': 'CN',
  'Christmas Island': 'CX',
  'Cocos (Keeling) Islands': 'CC',
  'Colombia': 'CO',
  'Comoros': 'KM',
  'Congo': 'CG',
  'Congo, The Democratic Republic of the': 'CD',
  'Cook Islands': 'CK',
  'Costa Rica': 'CR',
  'Croatia': 'HR',
  'Cuba': 'CU',
  'Curaçao': 'CW',
  'Cyprus': 'CY',
  'Czech Republic': 'CZ',
  'Czechia': 'CZ',
  "Côte d'Ivoire": 'CI',
  'Denmark': 'DK',
  'Djibouti': 'DJ',
  'Dominica': 'DM',
  'Dominican Republic': 'DO',
  'East Timor': 'TL',
  'Ecuador': 'EC',
  'Egypt': 'EG',
  'El Salvador': 'SV',
  'Equatorial Guinea': 'GQ',
  'Eritrea': 'ER',
  'Estonia': 'EE',
  'Eswatini': 'SZ',
  'Ethiopia': 'ET',
  'Falkland Islands (Malvinas)': 'FK',
  'Faroe Islands': 'FO',
  'Fiji': 'FJ',
  'Finland': 'FI',
  'France': 'FR',
  'French Guiana': 'GF',
  'French Polynesia': 'PF',
  'French Southern Territories': 'TF',
  'Gabon': 'GA',
  'Gambia': 'GM',
  'Georgia': 'GE',
  'Germany': 'DE',
  'Ghana': 'GH',
  'Gibraltar': 'GI',
  'Greece': 'GR',
  'Greenland': 'GL',
  'Grenada': 'GD',
  'Guadeloupe': 'GP',
  'Guam': 'GU',
  'Guatemala': 'GT',
  'Guernsey': 'GG',
  'Guinea': 'GN',
  'Guinea-Bissau': 'GW',
  'Guyana': 'GY',
  'Haiti': 'HT',
  'Heard Island and McDonald Islands': 'HM',
  'Holy See (Vatican City State)': 'VA',
  'Honduras': 'HN',
  'Hong Kong': 'HK',
  'Hungary': 'HU',
  'Iceland': 'IS',
  'India': 'IN',
  'Indonesia': 'ID',
  'Iran': 'IR',
  'Iraq': 'IQ',
  'Ireland': 'IE',
  'Isle of Man': 'IM',
  'Israel': 'IL',
  'Italy': 'IT',
  'Ivory Coast': 'CI',
  'Jamaica': 'JM',
  'Japan': 'JP',
  'Jersey': 'JE',
  'Jordan': 'JO',
  'Kazakhstan': 'KZ',
  'Kenya': 'KE',
  'Kiribati': 'KI',
  'Kuwait': 'KW',
  'Kyrgyzstan': 'KG',
  'Laos': 'LA',
  'Latvia': 'LV',
  'Lebanon': 'LB',
  'Lesotho': 'LS',
  'Liberia': 'LR',
  'Libya': 'LY',
  'Liechtenstein': 'LI',
  'Lithuania': 'LT',
  'Luxembourg': 'LU',
  'Macao': 'MO',
  'Macedonia': 'MK',
  'Madagascar': 'MG',
  'Malawi': 'MW',
  'Malaysia': 'MY',
  'Maldives': 'MV',
  'Mali': 'ML',
  'Malta': 'MT',
  'Marshall Islands': 'MH',
  'Martinique': 'MQ',
  'Mauritania': 'MR',
  'Mauritius': 'MU',
  'Mayotte': 'YT',
  'Mexico': 'MX',
  'Micronesia': 'FM',
  'Micronesia, Federated States of': 'FM',
  'Moldova': 'MD',
  'Monaco': 'MC',
  'Mongolia': 'MN',
  'Montenegro': 'ME',
  'Montserrat': 'MS',
  'Morocco': 'MA',
  'Mozambique': 'MZ',
  'Myanmar': 'MM',
  'Namibia': 'NA',
  'Nauru': 'NR',
  'Nepal': 'NP',
  'Netherlands': 'NL',
  'New Caledonia': 'NC',
  'New Zealand': 'NZ',
  'Nicaragua': 'NI',
  'Niger': 'NE',
  'Nigeria': 'NG',
  'Niue': 'NU',
  'Norfolk Island': 'NF',
  'North Korea': 'KP',
  'North Macedonia': 'MK',
  'Northern Mariana Islands': 'MP',
  'Norway': 'NO',
  'Oman': 'OM',
  'Pakistan': 'PK',
  'Palau': 'PW',
  'Palestine': 'PS',
  'Palestine, State of': 'PS',
  'Panama': 'PA',
  'Papua New Guinea': 'PG',
  'Paraguay': 'PY',
  'Peru': 'PE',
  'Philippines': 'PH',
  'Pitcairn': 'PN',
  'Poland': 'PL',
  'Portugal': 'PT',
  'Puerto Rico': 'PR',
  'Qatar': 'QA',
  'Romania': 'RO',
  'Russia': 'RU',
  'Russian Federation': 'RU',
  'Rwanda': 'RW',
  'Réunion': 'RE',
  'Saint Barthélemy': 'BL',
  'Saint Helena, Ascension and Tristan da Cunha': 'SH',
  'Saint Kitts and Nevis': 'KN',
  'Saint Lucia': 'LC',
  'Saint Martin (French part)': 'MF',
  'Saint Pierre and Miquelon': 'PM',
  'Saint Vincent and the Grenadines': 'VC',
  'Samoa': 'WS',
  'San Marino': 'SM',
  'Sao Tome and Principe': 'ST',
  'Saudi Arabia': 'SA',
  'Senegal': 'SN',
  'Serbia': 'RS',
  'Seychelles': 'SC',
  'Sierra Leone': 'SL',
  'Singapore': 'SG',
  'Sint Maarten (Dutch part)': 'SX',
  'Slovakia': 'SK',
  'Slovenia': 'SI',
  'Solomon Islands': 'SB',
  'Somalia': 'SO',
  'South Africa': 'ZA',
  'South Georgia and the South Sandwich Islands': 'GS',
  'South Korea': 'KR',
  'South Sudan': 'SS',
  'Spain': 'ES',
  'Sri Lanka': 'LK',
  'Sudan': 'SD',
  'Suriname': 'SR',
  'Svalbard and Jan Mayen': 'SJ',
  'Swaziland': 'SZ',
  'Sweden': 'SE',
  'Switzerland': 'CH',
  'Syria': 'SY',
  'Taiwan': 'TW',
  'Tajikistan': 'TJ',
  'Tanzania': 'TZ',
  'Thailand': 'TH',
  'Timor-Leste': 'TL',
  'Togo': 'TG',
  'Tokelau': 'TK',
  'Tonga': 'TO',
  'Trinidad and Tobago': 'TT',
  'Tunisia': 'TN',
  'Turkmenistan': 'TM',
  'Turks and Caicos Islands': 'TC',
  'Tuvalu': 'TV',
  'Türkiye': 'TR',
  'Uganda': 'UG',
  'Ukraine': 'UA',
  'United Arab Emirates': 'AE',
  'United Kingdom': 'GB',
  'United States': 'US',
  'United States Minor Outlying Islands': 'UM',
  'Uruguay': 'UY',
  'Uzbekistan': 'UZ',
  'Vanuatu': 'VU',
  'Venezuela': 'VE',
  'Vietnam': 'VN',
  'Virgin Islands, British': 'VG',
  'Virgin Islands, U.S.': 'VI',
  'Wallis and Futuna': 'WF',
  'Western Sahara': 'EH',
  'Yemen': 'YE',
  'Zambia': 'ZM',
  'Zimbabwe': 'ZW',
  'Åland Islands': 'AX'
};

String countryFlag(String country) {
  final code = countryCodes[country];
  if (code == null || code.length != 2) return '🌍';
  return String.fromCharCodes(
    code.codeUnits.map((c) => 0x1F1E6 + c - 65),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  final pages = ['Home', 'Room', 'Game', 'Wallet', 'Friend', 'Profile'];
  final navigationIcons = [
    Icons.home_rounded,
    Icons.headphones_rounded,
    Icons.sports_esports_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.groups_rounded,
    Icons.person_rounded
  ];
  final features = [
    'Daily Reward', 'Daily Event', 'Daily Update', 'New Reward', 'Daily Task'
  ];
  final featureIcons = [
    Icons.card_giftcard_rounded,
    Icons.calendar_month_rounded,
    Icons.update_rounded,
    Icons.diamond_rounded,
    Icons.assignment_turned_in_rounded
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: selectedIndex == 0
              ? buildHome()
              : selectedIndex == 5
                  ? const ProfilePage()
                  : Center(
                      child: Text(pages[selectedIndex],
                          style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: navy))),
        ),
        bottomNavigationBar: buildBottomNavigation(),
      );

  Widget buildHome() => Column(
        children: [
          buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
              child: Column(children: [
                buildWelcomeBanner(),
                const SizedBox(height: 25),
                ...List.generate(
                    features.length,
                    (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: buildFeatureCard(i)))
              ]),
            ),
          )
        ],
      );

  Widget buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
        child: Row(children: [
          roundButton(Icons.shopping_cart_rounded, gold,
              const Color(0xFFFFF9E8), () {}),
          const Spacer(),
          Column(children: [
            const Icon(Icons.workspace_premium_rounded, color: gold, size: 48),
            const Text.rich(
              TextSpan(children: [
                TextSpan(text: 'Play', style: TextStyle(color: navy)),
                TextSpan(text: 'Zexo', style: TextStyle(color: royalBlue))
              ]),
              style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -1.5),
            ),
            Container(
                width: 145,
                height: 4,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                    color: gold, borderRadius: BorderRadius.circular(20)))
          ]),
          const Spacer(),
          roundButton(Icons.settings_rounded, royalBlue, Colors.white, () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsPage()));
          })
        ]),
      );

  Widget roundButton(
          IconData icon, Color color, Color background, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 57,
          height: 57,
          decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: .16),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ]),
          child: Icon(icon, color: color, size: 29),
        ),
      );

  Widget buildWelcomeBanner() => Container(
        height: 215,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: gold, width: 3),
            boxShadow: [
              BoxShadow(
                  color: royalBlue.withValues(alpha: .25),
                  blurRadius: 15,
                  offset: const Offset(0, 7))
            ]),
        child: Image.asset('welcome_banner-1.png',
            width: double.infinity, height: double.infinity, fit: BoxFit.fill),
      );

  Widget buildFeatureCard(int index) => Container(
        height: 91,
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
            border: const Border(left: BorderSide(color: royalBlue, width: 6)),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF294A9B).withValues(alpha: .15),
                  blurRadius: 12,
                  offset: const Offset(0, 5))
            ]),
        child: Row(children: [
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
                        color: navy.withValues(alpha: .08),
                        blurRadius: 7,
                        offset: const Offset(0, 3))
                  ]),
              child: Icon(featureIcons[index],
                  color: index == 3 ? const Color(0xFF0787ED) : royalBlue,
                  size: 39)),
          const SizedBox(width: 15),
          Expanded(
              child: Text(features[index],
                  style: const TextStyle(
                      color: navy, fontSize: 18, fontWeight: FontWeight.w800))),
          const Icon(Icons.chevron_right_rounded, color: navy, size: 32),
          const SizedBox(width: 13)
        ]),
      );

  Widget buildBottomNavigation() => Container(
        margin: const EdgeInsets.fromLTRB(12, 5, 12, 12),
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: navy.withValues(alpha: .15),
                  blurRadius: 15,
                  offset: const Offset(0, 4))
            ]),
        child: Row(
          children: List.generate(pages.length, (index) {
            final selected = selectedIndex == index;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedIndex = index),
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
                                  color: royalBlue.withValues(alpha: .25),
                                  blurRadius: 9,
                                  offset: const Offset(0, 3))
                            ]
                          : []),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(navigationIcons[index],
                        size: 25,
                        color: selected ? Colors.white : Colors.black87),
                    const SizedBox(height: 4),
                    Text(pages[index],
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: selected ? Colors.white : Colors.black87))
                  ]),
                ),
              ),
            );
          }),
        ),
      );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic> profile = {};
  bool profileLoaded = false;
  bool profileError = false;
  String selectedCard = 'Royal Blue';
  String selectedFrame = 'Golden Frame';
  String selectedEntry = 'Entry 1';
  final Map<String, bool> badges = {
    'Millionaire': false,
    'Gifting': false,
    'Gaming': false,
    'Room': false,
    'Money': false,
  };

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    profile = {
      'name': user?.displayName ?? 'PlayZexo User',
      'bio': '',
      'gender': 'None',
      'country': 'United Arab Emirates',
      'userId': '—',
      'isGoldenId': false,
      'photoBase64': '',
    };
    // Load profile in the background. The page itself is displayed immediately.
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() { profileLoaded = true; profileError = true; });
      return;
    }
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    try {
      // Load the saved profile first. A temporary ID-server issue must not
      // hide the user's name, bio, country or photo.
      var doc = await ref.get();
      if (!doc.exists) {
        await createProfileIfMissing(user);
        doc = await ref.get();
      }
      final saved = doc.data() ?? <String, dynamic>{};
      final authName = (user.displayName?.trim().isNotEmpty == true)
          ? user.displayName!.trim()
          : (user.email?.split('@').first ?? 'PlayZexo User');
      if (mounted) {
        setState(() {
          profile = {
            ...profile,
            ...saved,
            'name': (saved['name']?.toString().trim().isNotEmpty == true)
                ? saved['name'].toString()
                : authName,
          };
          profileLoaded = true;
          profileError = false;
        });
      }

      // Never treat a legacy six-digit value as a PlayZexo ID.
      final savedId = saved['userId']?.toString() ?? '';
      final savedGolden = saved['isGoldenId'] == true;
      final savedIdValid = savedGolden
          ? RegExp(r'\d{5}$').hasMatch(savedId)
          : RegExp(r'\d{10}$').hasMatch(savedId);
      if (!savedIdValid) {
        try {
          final idData = await assignPlayZexoId(user);
          await ref.set({
            'uid': user.uid,
            'email': user.email ?? '',
            'userId': idData['userId'],
            'isGoldenId': idData['isGoldenId'],
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
          if (!mounted) return;
          setState(() {
            profile['userId'] = idData['userId'];
            profile['isGoldenId'] = idData['isGoldenId'];
          });
        } catch (idError) {
          debugPrint('PlayZexo ID assignment error: $idError');
          // Keep the rest of the profile visible even if ID assignment
          // is temporarily unavailable.
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        profileLoaded = true;
        profileError = true;
      });
      debugPrint('PlayZexo profile load error: $e');
    }
  }

  void refresh() {
    setState(() {
      profileLoaded = false;
      profileError = false;
    });
    loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    final d = profile;
    final currentUser = FirebaseAuth.instance.currentUser;
    final fallbackName = currentUser?.displayName?.trim().isNotEmpty == true
        ? currentUser!.displayName!.trim()
        : (currentUser?.email?.split('@').first ?? 'PlayZexo User');
    final storedName = d['name']?.toString().trim() ?? '';
    final name = storedName.isEmpty || storedName == 'PlayZexo User'
        ? fallbackName
        : storedName;
    final bio = d['bio']?.toString() ?? '';
    final gender = d['gender']?.toString() ?? 'None';
    final country = d['country']?.toString() ?? 'United Arab Emirates';
    final id = d['userId']?.toString() ?? '—';
    final isGolden = d['isGoldenId'] == true;
    final photoBase64 = d['photoBase64']?.toString() ?? '';
    MemoryImage? profileImage;
    if (photoBase64.isNotEmpty) {
      try {
        profileImage = MemoryImage(base64Decode(photoBase64));
      } catch (_) {}
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(children: [
        Row(children: [
          const Text('My Profile',
              style: TextStyle(
                  color: navy, fontSize: 25, fontWeight: FontWeight.w900)),
          const Spacer(),
          if (profileError)
            IconButton(
              tooltip: 'Retry profile loading',
              onPressed: refresh,
              icon: const Icon(Icons.refresh_rounded, color: royalBlue),
            ),
          IconButton(
            tooltip: 'Edit Profile',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfilePage(
                    initialData: d,
                    onSaved: refresh,
                  ),
                ),
              );
              refresh();
            },
            icon: const Icon(Icons.edit_rounded, color: royalBlue),
          ),
        ]),
        if (profileError)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7E5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Profile details abhi load nahi huin. Page use kar sakte hain; refresh icon se dobara try karein.',
              style: TextStyle(color: navy, fontSize: 12),
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFDCE5FF)),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: .08),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: gold, width: 3),
              ),
              child: CircleAvatar(
                radius: 54,
                backgroundColor: const Color(0xFFEAF0FF),
                backgroundImage: profileImage,
                child: profileImage == null
                    ? const Icon(Icons.person_rounded,
                        size: 65, color: royalBlue)
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(name,
                style: const TextStyle(
                    color: navy, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            if (id != '—' && isGolden && RegExp(r'\d{5}$').hasMatch(id))
              GoldenIdCard(userId: id)
            else
              Text(
                id == '—' ? 'PlayZexo ID is being assigned' : 'ID: $id',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(countryFlag(country),
                  style: const TextStyle(fontSize: 23)),
              if (gender == 'Male')
                const Icon(Icons.male, color: royalBlue, size: 25),
              if (gender == 'Female')
                const Icon(Icons.female, color: gold, size: 25),
            ]),
            const SizedBox(height: 12),
            Text(bio,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF66718A), fontSize: 14)),
            const SizedBox(height: 20),
            const Row(children: [
              _ProfileStat(
                  value: '0',
                  label: 'Followers',
                  icon: Icons.people_alt_rounded),
              _ProfileStat(
                  value: '0',
                  label: 'Following',
                  icon: Icons.person_add_alt_1_rounded),
              _ProfileStat(
                  value: '0',
                  label: 'Visitors',
                  icon: Icons.visibility_rounded),
              _ProfileStat(
                  value: '0',
                  label: 'Gifts',
                  icon: Icons.card_giftcard_rounded),
            ]),
          ]),
        ),
        const SizedBox(height: 15),
        Text('Profile Card: $selectedCard   •   $selectedFrame',
            style: const TextStyle(color: navy, fontSize: 12)),
      ]),
    );
  }
}

class GoldenIdCard extends StatefulWidget {
  final String userId;
  const GoldenIdCard({super.key, required this.userId});
  @override
  State<GoldenIdCard> createState() => _GoldenIdCardState();
}
class _GoldenIdCardState extends State<GoldenIdCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat();
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Transform.translate(
          offset: const Offset(0, -1),
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: const LinearGradient(
                    colors: [Color(0xFF704600), Color(0xFFFFE9A3),
                      Color(0xFFB8860B), Color(0xFFFFF2C0)]),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFFB8860B).withValues(alpha: .35),
                      blurRadius: 12,
                      offset: const Offset(0, 5))
                ]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                      begin: Alignment(-1.5 + controller.value * 3, -1),
                      end: Alignment(1.5 + controller.value * 3, 1),
                      colors: const [
                        Color(0xFF8B5A00),
                        Color(0xFFFFE9A3),
                        Color(0xFFD4A017),
                        Color(0xFFFFF6D6),
                        Color(0xFF8B5A00)
                      ])),
              child: Column(children: [
                const Text('✦  GOLDEN MEMBER ID  ✦',
                    style: TextStyle(
                        color: Color(0xFF4A3000),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2)),
                const SizedBox(height: 3),
                Text(widget.userId,
                    style: const TextStyle(
                        color: Color(0xFFFFE45C),
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2)),
              ]),
            ),
          ),
        ),
      );
}

class _ProfileStat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _ProfileStat(
      {required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Icon(icon, color: royalBlue, size: 21),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  color: navy, fontSize: 17, fontWeight: FontWeight.w900)),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Color(0xFF68738C),
                  fontSize: 10,
                  fontWeight: FontWeight.w700))
        ]),
      );
}


class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> initialData;
  final VoidCallback onSaved;

  const EditProfilePage({
    super.key,
    required this.initialData,
    required this.onSaved,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController name;
  late final TextEditingController bio;
  late String gender;
  late String country;

  Uint8List? photoBytes;
  String byline = 'Classic';
  String frame = 'Golden Frame';
  String theme = 'Royal';
  String ornament = 'Classic';
  String party = 'Party Classic';
  String entry = 'Entry 1';
  final Set<String> chosenBadges = {};
  bool saving = false;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(
      text: widget.initialData['name']?.toString() ?? '',
    );
    bio = TextEditingController(
      text: widget.initialData['bio']?.toString() ?? '',
    );
    gender = widget.initialData['gender']?.toString() ?? 'None';
    country = widget.initialData['country']?.toString() ??
        'United Arab Emirates';

    final savedPhoto =
        widget.initialData['photoBase64']?.toString() ?? '';
    if (savedPhoto.isNotEmpty) {
      try {
        photoBytes = base64Decode(savedPhoto);
      } catch (_) {
        photoBytes = null;
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    super.dispose();
  }

  void showMessage(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> choosePhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (picked == null || !mounted) return;

    final sourceBytes = await picked.readAsBytes();
    if (!mounted) return;

    final result = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(
        builder: (_) => PhotoCropPage(imageBytes: sourceBytes),
      ),
    );

    if (result != null && mounted) {
      setState(() => photoBytes = result);
    }
  }

  Future<void> save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      showMessage('Please login again.');
      return;
    }
    if (name.text.trim().isEmpty) {
      showMessage('Please enter your name.');
      return;
    }

    setState(() => saving = true);
    try {
      final data = <String, dynamic>{
        'name': name.text.trim(),
        'bio': bio.text.trim(),
        'gender': gender,
        'country': country,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (photoBytes != null) {
        final encoded = base64Encode(photoBytes!);
        if (encoded.length > 450000) {
          throw Exception(
            'Photo is too large. Please choose another photo and crop it smaller.',
          );
        }
        data['photoBase64'] = encoded;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'email': user.email ?? '',
        ...data,
      }, SetOptions(merge: true));

      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      showMessage('Profile save failed: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 9),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );

  Widget choices(
    String title,
    List<String> options,
    String selected,
    ValueChanged<String> onChange,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE5FF)),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(title,
          style: const TextStyle(
              color: navy, fontWeight: FontWeight.w900, fontSize: 15)),
    );
  }

  Widget _badgeChoice(String value, IconData icon) {
    final active = chosenBadges.contains(value);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      child: OutlinedButton.icon(
        onPressed: () {
          setState(() {
            if (active) {
              chosenBadges.remove(value);
            } else {
              chosenBadges.add(value);
            }
          });
        },
        icon: Icon(icon, color: active ? Colors.white : royalBlue, size: 23),
        label: Text(value,
            style: TextStyle(
                color: active ? Colors.white : navy,
                fontWeight: FontWeight.w900)),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          backgroundColor: active ? royalBlue : const Color(0xFFF2F5FF),
          side: BorderSide(color: active ? gold : const Color(0xFFDCE5FF)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        ),
      ),
    );
  }

  Widget genderChoice(String value, IconData icon, Color iconColor) {
    final active = gender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => gender = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEAF0FF) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? royalBlue : const Color(0xFFDCE5FF),
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: iconColor, size: 28),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget yellowHeading(String title) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 23, bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: gold,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Edit Profile',
            style: TextStyle(color: navy, fontWeight: FontWeight.w900),
          ),
          backgroundColor: Colors.white,
          foregroundColor: navy,
        ),
        body: ListView(
          padding: const EdgeInsets.all(17),
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 3),
                    ),
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: const Color(0xFFEAF0FF),
                      backgroundImage:
                          photoBytes == null ? null : MemoryImage(photoBytes!),
                      child: photoBytes == null
                          ? const Icon(
                              Icons.person,
                              size: 60,
                              color: royalBlue,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      onPressed: choosePhoto,
                      icon: const Icon(Icons.camera_alt),
                      style: IconButton.styleFrom(
                        backgroundColor: royalBlue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Tap the camera to select and crop your photo',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ),
            sectionTitle('Name'),
            TextField(
              controller: name,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Your name',
              ),
            ),
            sectionTitle('Bio'),
            TextField(
              controller: bio,
              maxLength: 300,
              minLines: 4,
              maxLines: 6,
              style: const TextStyle(fontSize: 16, color: navy),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Write your bio',
              ),
            ),
            sectionTitle('Gender'),
            Row(
              children: [
                genderChoice('Male', Icons.male, royalBlue),
                const SizedBox(width: 8),
                genderChoice('Female', Icons.female, gold),
                const SizedBox(width: 8),
                genderChoice('None', Icons.remove_circle_outline, navy),
              ],
            ),
            sectionTitle('Country'),
            DropdownButtonFormField<String>(
              value: countryCodes.containsKey(country)
                  ? country
                  : 'United Arab Emirates',
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: countryCodes.keys
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text('${countryFlag(value)}  $value'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => country = value);
              },
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: saving ? null : save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: royalBlue,
                  foregroundColor: Colors.white,
                ),
                child: saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'SAVE CHANGES',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
              ),
            ),
            yellowHeading('CARD'),
            choices(
              'Byline Box',
              ['Classic', 'Royal', 'Premium', 'Legend'],
              byline,
              (value) => byline = value,
            ),
            choices(
              'Frame Box',
              ['Golden Frame', 'Royal Frame', 'Diamond Frame'],
              frame,
              (value) => frame = value,
            ),
            choices(
              'Themes Box',
              ['Royal', 'Ocean', 'Midnight', 'Golden'],
              theme,
              (value) => theme = value,
            ),
            choices(
              'Ornament Box',
              ['Classic', 'Royal Ornament', 'Diamond Ornament'],
              ornament,
              (value) => ornament = value,
            ),
            choices(
              'Party Box',
              ['Party Classic', 'Royal Party', 'Diamond Party'],
              party,
              (value) => party = value,
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDCE5FF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Entry Box',
                      style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w900,
                          fontSize: 15)),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            yellowHeading('BADGE'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDCE5FF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _badgeChoice('Millionaire', Icons.workspace_premium_rounded),
                  _badgeChoice('Gifting', Icons.card_giftcard_rounded),
                  _badgeChoice('Gaming', Icons.sports_esports_rounded),
                  _badgeChoice('Room', Icons.meeting_room_rounded),
                  _badgeChoice('Money', Icons.payments_rounded),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'CARD and BADGE selections are previews only. Permanent saving and profile effects will be connected later.',
              style: TextStyle(color: Color(0xFF68738C), fontSize: 12),
            ),
          ],
        ),
      );
}

class PhotoCropPage extends StatefulWidget {
  final Uint8List imageBytes;

  const PhotoCropPage({super.key, required this.imageBytes});

  @override
  State<PhotoCropPage> createState() => _PhotoCropPageState();
}

class _PhotoCropPageState extends State<PhotoCropPage> {
  final GlobalKey cropKey = GlobalKey();
  final TransformationController transformController =
      TransformationController();
  bool processing = false;
  double zoom = 1.0;
  int quarterTurns = 0;

  @override
  void dispose() {
    transformController.dispose();
    super.dispose();
  }

  void setZoom(double value) {
    setState(() => zoom = value);
    transformController.value = Matrix4.identity()..scale(value);
  }

  Future<void> done() async {
    if (processing) return;
    setState(() => processing = true);
    try {
      final boundary =
          cropKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final captured = await boundary.toImage(pixelRatio: 1.5);
      final png = await captured.toByteData(format: ui.ImageByteFormat.png);
      captured.dispose();
      if (png == null) throw Exception('Could not crop photo.');

      final raw = png.buffer.asUint8List();
      Uint8List? compressed;
      for (final width in [280, 240, 200, 160]) {
        final codec = await ui.instantiateImageCodec(
          raw,
          targetWidth: width,
          targetHeight: width,
        );
        final frame = await codec.getNextFrame();
        final data = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        frame.image.dispose();
        codec.dispose();
        if (data == null) continue;
        compressed = data.buffer.asUint8List();
        if (base64Encode(compressed).length <= 450000) break;
      }

      if (compressed == null || base64Encode(compressed).length > 450000) {
        throw Exception('Photo is still too large. Please choose another.');
      }
      if (mounted) Navigator.pop(context, compressed);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Crop failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }

  Widget blueAction(String label, VoidCallback? onPressed) => SizedBox(
        height: 43,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: royalBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: gold, width: 1),
            ),
          ),
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w900)),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Row(
                  children: [
                    blueAction(
                      'Cancel',
                      processing ? null : () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const Text(
                      'Edit Profile Photo',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900),
                    ),
                    const Spacer(),
                    blueAction(
                      processing ? 'Saving…' : 'Done',
                      processing ? null : done,
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Photo ko drag karein aur zoom slider se size adjust karein.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = (constraints.maxWidth * .94)
                        .clamp(270.0, 460.0)
                        .toDouble();
                    return Center(
                      child: RepaintBoundary(
                        key: cropKey,
                        child: ClipOval(
                          child: SizedBox(
                            width: size,
                            height: size,
                            child: InteractiveViewer(
                              transformationController: transformController,
                              minScale: .7,
                              maxScale: 4,
                              boundaryMargin: const EdgeInsets.all(500),
                              child: RotatedBox(
                                  quarterTurns: quarterTurns,
                                  child: Image.memory(
                                    widget.imageBytes,
                                    width: size * 1.35,
                                    height: size * 1.35,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Rotate left',
                      onPressed: processing
                          ? null
                          : () => setState(() => quarterTurns = (quarterTurns + 3) % 4),
                      icon: const Icon(Icons.rotate_left, color: Colors.white, size: 30),
                    ),
                    const Text('Rotate photo',
                        style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                    IconButton(
                      tooltip: 'Rotate right',
                      onPressed: processing
                          ? null
                          : () => setState(() => quarterTurns = (quarterTurns + 1) % 4),
                      icon: const Icon(Icons.rotate_right, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 10, 25, 24),
                child: Row(
                  children: [
                    const Icon(Icons.zoom_out, color: Colors.white),
                    Expanded(
                      child: Slider(
                        value: zoom.clamp(1.0, 4.0),
                        min: 1,
                        max: 4,
                        divisions: 30,
                        activeColor: royalBlue,
                        inactiveColor: Colors.white24,
                        onChanged: processing ? null : setZoom,
                      ),
                    ),
                    const Icon(Icons.zoom_in, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Settings',
                style: TextStyle(color: navy, fontWeight: FontWeight.w900)),
            backgroundColor: Colors.white,
            foregroundColor: navy),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SettingsTile(
                title: 'Account Link',
                subtitle: 'Google, Facebook and mobile number',
                icon: Icons.link_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const InfoPage(
                        title: 'Account Link',
                        description:
                            'Connect Google, Facebook or a mobile number to your PlayZexo account. These linking options will be activated in a future update.')))),
            _SettingsTile(
                title: 'Account Information',
                subtitle: 'Email, password and personal information',
                icon: Icons.manage_accounts_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AccountInfoPage()))),
            _SettingsTile(
                title: 'Help Center',
                subtitle: 'Help and support information',
                icon: Icons.help_outline_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const InfoPage(
                        title: 'Help Center',
                        description:
                            'Welcome to PlayZexo Help Center. For account, profile, room, game or wallet questions, support features will be added here.')))),
            _SettingsTile(
                title: 'Logout Account',
                subtitle: 'Sign out from this device',
                icon: Icons.logout_rounded,
                onTap: () async {
                  final yes = await confirm(
                    context,
                    'Logout',
                    'Do you want to log out of PlayZexo?',
                  );
                  if (yes != true) return;
                  await FirebaseAuth.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const LoginSignupPage(),
                    ),
                    (route) => false,
                  );
                }),
            _SettingsTile(
                title: 'Delete Account',
                subtitle: 'Permanent account deletion information',
                icon: Icons.delete_forever_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const DeleteAccountPage()))),
            _SettingsTile(
                title: 'About the App',
                subtitle: 'Discover the PlayZexo experience',
                icon: Icons.info_outline_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AboutPage())))
          ],
        ),
      );
}

class _SettingsTile extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _SettingsTile(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 13),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: const Border(left: BorderSide(color: royalBlue, width: 5)),
            boxShadow: [
              BoxShadow(
                  color: navy.withValues(alpha: .09),
                  blurRadius: 11,
                  offset: const Offset(0, 4))
            ]),
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          leading: Container(
              width: 47,
              height: 47,
              decoration: BoxDecoration(
                  color: const Color(0xFFF0F4FF),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: royalBlue)),
          title: Text(title,
              style: const TextStyle(
                  color: navy, fontWeight: FontWeight.w900)),
          subtitle: Text(subtitle,
              style: const TextStyle(color: Color(0xFF778198), fontSize: 11)),
          trailing: const Icon(Icons.chevron_right, color: navy),
        ),
      );
}

Future<bool?> confirm(
    BuildContext context, String title, String description) {
  return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
            title: Text(title),
            content: Text(description),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('CANCEL')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('CONFIRM'))
            ],
          ));
}

class AccountInfoPage extends StatefulWidget {
  const AccountInfoPage({super.key});
  @override
  State<AccountInfoPage> createState() => _AccountInfoPageState();
}
class _AccountInfoPageState extends State<AccountInfoPage> {
  final currentPassword = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();
  final dob = TextEditingController();
  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }
  Future<void> load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (mounted) {
        setState(() {
          data = doc.data() ?? {};
          loading = false;
        });
      }
    } else if (mounted) {
      setState(() => loading = false);
    }
  }
  @override
  void dispose() {
    currentPassword.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    dob.dispose();
    super.dispose();
  }

  Widget field(String label, TextEditingController c,
          {bool secret = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
            controller: c,
            obscureText: secret,
            decoration: InputDecoration(
                labelText: label, border: const OutlineInputBorder())),
      );

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (loading) return const Scaffold(
        body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Account Information')),
      body: ListView(padding: const EdgeInsets.all(17), children: [
        const Text('Account Email',
            style: TextStyle(color: navy, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        SelectableText(user?.email ?? 'No email available'),
        const SizedBox(height: 20),
        const Text('Change Password',
            style: TextStyle(color: navy, fontSize: 18,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        field('Current Password', currentPassword, secret: true),
        field('New Password', newPassword, secret: true),
        field('Confirm New Password', confirmPassword, secret: true),
        SizedBox(
            height: 48,
            child: ElevatedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Password change will be securely connected later.'))),
                child: const Text('CHANGE PASSWORD'))),
        const SizedBox(height: 22),
        const Text('Personal Information',
            style: TextStyle(color: navy, fontSize: 18,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _readOnlyInfo('Name', data?['name']?.toString() ?? ''),
        _readOnlyInfo('Country', data?['country']?.toString() ?? ''),
        field('Date of Birth', dob),
        const Text(
            'Account information and password controls are display/UI only for now. Date of Birth is not being saved.',
            style: TextStyle(color: Color(0xFF778198), fontSize: 12))
      ]),
    );
  }
}

Widget _readOnlyInfo(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          child: Text(value.isEmpty ? 'Not set' : value)),
    );

class InfoPage extends StatelessWidget {
  final String title, description;
  const InfoPage({super.key, required this.title, required this.description});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Padding(
            padding: const EdgeInsets.all(22),
            child: Text(description,
                style: const TextStyle(
                    color: navy, fontSize: 16, height: 1.6))),
      );
}

class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Delete Account')),
        body: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Colors.red, size: 55),
                const SizedBox(height: 15),
                const Text('Permanent Account Deletion',
                    style: TextStyle(
                        color: navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                const Text(
                    'Deleting an account may permanently remove access to its profile and account data. Please be certain before continuing.',
                    style: TextStyle(fontSize: 15, height: 1.5)),
                const SizedBox(height: 18),
                const Text(
                    'The deletion action is not connected yet. This screen does not delete your account or data.',
                    style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                        onPressed: () => showDialog<void>(
                            context: context,
                            builder: (_) => AlertDialog(
                                  title: const Text('Deletion not available'),
                                  content: const Text(
                                      'Account deletion will be connected later. No account data has been deleted.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: const Text('OK'))
                                  ],
                                )),
                        child: const Text('DELETE ACCOUNT')))
              ]),
        ),
      );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About PlayZexo')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Center(
              child: Image.asset('PlayZexo Crown Gaming Emblem.png',
                  width: 125, height: 125)),
          const Center(
              child: Text('PlayZexo',
                  style: TextStyle(
                      color: navy, fontSize: 29, fontWeight: FontWeight.w900))),
          const SizedBox(height: 18),
          const Text(
              'PlayZexo is designed as a social entertainment space where people can connect, enjoy shared activities and build friendly communities.',
              style: TextStyle(color: navy, fontSize: 15, height: 1.6)),
          const SizedBox(height: 18),
          _aboutFeature(Icons.chat_rounded, 'Chat & Friends',
              'Connect with friends and enjoy conversations.'),
          _aboutFeature(Icons.headphones_rounded, 'Party Rooms',
              'Join social rooms and spend time with a community.'),
          _aboutFeature(Icons.sports_esports_rounded, 'Gaming',
              'Enjoy games and friendly competition.'),
          _aboutFeature(Icons.card_giftcard_rounded, 'Gifts & Rewards',
              'Discover gifting, rewards, events and daily activities.'),
          _aboutFeature(Icons.person_rounded, 'Your Profile',
              'Personalise your profile and show your PlayZexo identity.'),
          const SizedBox(height: 20),
          const Center(
              child: Text('Play Together • Connect Forever',
                  style: TextStyle(
                      color: royalBlue, fontWeight: FontWeight.w900)))
        ]),
      );
}

Widget _aboutFeature(IconData icon, String title, String body) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE5FF))),
      child: Row(children: [
        Icon(icon, color: royalBlue, size: 30),
        const SizedBox(width: 13),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: navy, fontWeight: FontWeight.w900)),
          Text(body, style: const TextStyle(color: Color(0xFF68738C)))
        ]))
      ]),
    );
