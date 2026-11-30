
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


// PROFILE PAGE

String _countryFlag(String country) {
  const codes = <String, String>{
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
  'Bolivia, Plurinational State of': 'BO',
  'Bonaire, Sint Eustatius and Saba': 'BQ',
  'Bosnia and Herzegovina': 'BA',
  'Botswana': 'BW',
  'Bouvet Island': 'BV',
  'Brazil': 'BR',
  'British Indian Ocean Territory': 'IO',
  'Brunei Darussalam': 'BN',
  'Bulgaria': 'BG',
  'Burkina Faso': 'BF',
  'Burundi': 'BI',
  'Cabo Verde': 'CV',
  'Cambodia': 'KH',
  'Cameroon': 'CM',
  'Canada': 'CA',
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
  'Czechia': 'CZ',
  'Côte d\'Ivoire': 'CI',
  'Denmark': 'DK',
  'Djibouti': 'DJ',
  'Dominica': 'DM',
  'Dominican Republic': 'DO',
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
  'Iran, Islamic Republic of': 'IR',
  'Iraq': 'IQ',
  'Ireland': 'IE',
  'Isle of Man': 'IM',
  'Israel': 'IL',
  'Italy': 'IT',
  'Jamaica': 'JM',
  'Japan': 'JP',
  'Jersey': 'JE',
  'Jordan': 'JO',
  'Kazakhstan': 'KZ',
  'Kenya': 'KE',
  'Kiribati': 'KI',
  'Korea, Democratic People\'s Republic of': 'KP',
  'Korea, Republic of': 'KR',
  'Kuwait': 'KW',
  'Kyrgyzstan': 'KG',
  'Lao People\'s Democratic Republic': 'LA',
  'Latvia': 'LV',
  'Lebanon': 'LB',
  'Lesotho': 'LS',
  'Liberia': 'LR',
  'Libya': 'LY',
  'Liechtenstein': 'LI',
  'Lithuania': 'LT',
  'Luxembourg': 'LU',
  'Macao': 'MO',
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
  'Micronesia, Federated States of': 'FM',
  'Moldova, Republic of': 'MD',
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
  'North Macedonia': 'MK',
  'Northern Mariana Islands': 'MP',
  'Norway': 'NO',
  'Oman': 'OM',
  'Pakistan': 'PK',
  'Palau': 'PW',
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
  'South Sudan': 'SS',
  'Spain': 'ES',
  'Sri Lanka': 'LK',
  'Sudan': 'SD',
  'Suriname': 'SR',
  'Svalbard and Jan Mayen': 'SJ',
  'Sweden': 'SE',
  'Switzerland': 'CH',
  'Syrian Arab Republic': 'SY',
  'Taiwan, Province of China': 'TW',
  'Tajikistan': 'TJ',
  'Tanzania, United Republic of': 'TZ',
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
  'Venezuela, Bolivarian Republic of': 'VE',
  'Viet Nam': 'VN',
  'Virgin Islands, British': 'VG',
  'Virgin Islands, U.S.': 'VI',
  'Wallis and Futuna': 'WF',
  'Western Sahara': 'EH',
  'Yemen': 'YE',
  'Zambia': 'ZM',
  'Zimbabwe': 'ZW',
  'Åland Islands': 'AX',
  'Kosovo': 'XK'
  };
  final code = codes[country];
  if (code == null || code.length != 2) return '🌍';
  return String.fromCharCodes(code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 65));
}


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = 'PlayZexo User';
  String _bio = 'Welcome to my PlayZexo profile!';
  String _gender = 'None';
  String _country = 'United Arab Emirates';
  DateTime? _dateOfBirth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            Row(
              children: [
                const Text('My Profile', style: TextStyle(
                  color: navy, fontSize: 25, fontWeight: FontWeight.w900)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _openEditProfile,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit Profile'),
                  style: TextButton.styleFrom(
                    foregroundColor: royalBlue,
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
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
                border: Border.all(color: const Color(0xFFDCE5FF)),
                boxShadow: [BoxShadow(
                  color: navy.withValues(alpha: .08),
                  blurRadius: 18, offset: const Offset(0, 7))],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 3),
                    ),
                    child: const CircleAvatar(
                      radius: 54,
                      backgroundColor: Color(0xFFEAF0FF),
                      child: Icon(Icons.person_rounded, size: 65, color: royalBlue),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(_name, style: const TextStyle(
                    color: navy, fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  const Text('ID: 123456', style: TextStyle(
                    color: royalBlue, fontSize: 14, fontWeight: FontWeight.w800,
                    letterSpacing: 1.2)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_countryFlag(_country), style: const TextStyle(fontSize: 23)),
                      if (_gender == 'Male') ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.male_rounded, color: royalBlue, size: 24),
                      ],
                      if (_gender == 'Female') ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.female_rounded, color: Color(0xFFE83E91), size: 24),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(_bio, textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF66718A), fontSize: 14)),
                  const SizedBox(height: 20),
                  Row(
                    children: const [
                      _ProfileStat(value: '0', label: 'Followers', icon: Icons.people_alt_rounded),
                      _ProfileStat(value: '0', label: 'Following', icon: Icons.person_add_alt_1_rounded),
                      _ProfileStat(value: '0', label: 'Visitors', icon: Icons.visibility_rounded),
                      _ProfileStat(value: '0', label: 'Gifts', icon: Icons.card_giftcard_rounded),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final result = await Navigator.push<_ProfileEditResult>(
      context,
      MaterialPageRoute(
        builder: (_) => _EditProfilePage(
          name: _name, bio: _bio, gender: _gender,
          country: _country, dateOfBirth: _dateOfBirth,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _name = result.name;
        _bio = result.bio;
        _gender = result.gender;
        _country = result.country;
        _dateOfBirth = result.dateOfBirth;
      });
    }
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const _ProfileStat({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Icon(icon, color: royalBlue, size: 21),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.w900)),
        Text(label, textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF68738C), fontSize: 10, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _ProfileSection({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0E7F7)),
        boxShadow: [BoxShadow(color: navy.withValues(alpha: .06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        Row(children: [
          Container(width: 8, height: 28, decoration: BoxDecoration(
            color: gold, borderRadius: BorderRadius.circular(8))),
          const SizedBox(width: 11),
          Icon(icon, color: royalBlue, size: 25),
          const SizedBox(width: 7),
          Text(title, style: const TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: gold),
        ]),
        const SizedBox(height: 13),
        ...children,
      ]),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  const _ProfileTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 11),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FF), borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EBF8)),
      ),
      child: Row(children: [
        Icon(icon, color: royalBlue, size: 28),
        const SizedBox(width: 15),
        Expanded(child: Text(title, style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800))),
        const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA5BD), size: 25),
      ]),
    );
  }
}

class _ProfileEditResult {
  final String name, bio, gender, country;
  final DateTime? dateOfBirth;
  const _ProfileEditResult({
    required this.name, required this.bio, required this.gender,
    required this.country, required this.dateOfBirth,
  });
}

class _EditProfilePage extends StatefulWidget {
  final String name, bio, gender, country;
  final DateTime? dateOfBirth;
  const _EditProfilePage({
    required this.name, required this.bio, required this.gender,
    required this.country, required this.dateOfBirth,
  });

  @override
  State<_EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<_EditProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late String _gender;
  late String _country;
  DateTime? _dob;
  int? _birthDay;
  int? _birthMonth;
  int? _birthYear;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _bioController = TextEditingController(text: widget.bio);
    _gender = widget.gender;
    _country = widget.country;
    _dob = widget.dateOfBirth;
    _birthDay = _dob?.day;
    _birthMonth = _dob?.month;
    _birthYear = _dob?.year;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: pageColor, foregroundColor: navy, elevation: 0,
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
          children: [
            Center(
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gold, width: 3)),
                  child: const CircleAvatar(radius: 45, backgroundColor: Color(0xFFEAF0FF),
                    child: Icon(Icons.person_rounded, size: 55, color: royalBlue)),
                ),
                TextButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('DP picker will be connected in the next step.'))),
                  icon: const Icon(Icons.camera_alt_rounded), label: const Text('Change DP'),
                ),
              ]),
            ),
            _editLabel('Change Name'),
            TextField(controller: _nameController,
              decoration: _inputDecoration('Enter at least 20 characters')),
            _editLabel('Bio'),
            TextField(controller: _bioController, maxLength: 200, minLines: 3, maxLines: 4,
              decoration: _inputDecoration('Write your bio (up to 200 characters)')),
            _editLabel('Date of Birth'),
            Row(children: [
              Expanded(child: _birthDropdown<int>(
                hint: 'Date', value: _birthDay,
                items: List.generate(31, (i) => i + 1),
                onChanged: (v) => setState(() => _birthDay = v),
              )),
              const SizedBox(width: 8),
              Expanded(child: _birthDropdown<int>(
                hint: 'Month', value: _birthMonth,
                items: List.generate(12, (i) => i + 1),
                onChanged: (v) => setState(() => _birthMonth = v),
              )),
              const SizedBox(width: 8),
              Expanded(child: _birthDropdown<int>(
                hint: 'Year', value: _birthYear,
                items: List.generate(DateTime.now().year - 1899, (i) => DateTime.now().year - i),
                onChanged: (v) => setState(() => _birthYear = v),
              )),
            ]),
            _editLabel('Gender'),
            Row(children: [
              _genderButton('Male', Icons.male_rounded, royalBlue),
              const SizedBox(width: 8),
              _genderButton('Female', Icons.female_rounded, const Color(0xFFE83E91)),
              const SizedBox(width: 8),
              _genderButton('None', Icons.remove_circle_outline_rounded, const Color(0xFF75819A)),
            ]),
            _editLabel('Country'),
            DropdownButtonFormField<String>(
              value: _country,
              isExpanded: true,
              decoration: _inputDecoration('Select your country'),
              items: (const <String, String>{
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
  'Bolivia, Plurinational State of': 'BO',
  'Bonaire, Sint Eustatius and Saba': 'BQ',
  'Bosnia and Herzegovina': 'BA',
  'Botswana': 'BW',
  'Bouvet Island': 'BV',
  'Brazil': 'BR',
  'British Indian Ocean Territory': 'IO',
  'Brunei Darussalam': 'BN',
  'Bulgaria': 'BG',
  'Burkina Faso': 'BF',
  'Burundi': 'BI',
  'Cabo Verde': 'CV',
  'Cambodia': 'KH',
  'Cameroon': 'CM',
  'Canada': 'CA',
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
  'Czechia': 'CZ',
  'Côte d\'Ivoire': 'CI',
  'Denmark': 'DK',
  'Djibouti': 'DJ',
  'Dominica': 'DM',
  'Dominican Republic': 'DO',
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
  'Iran, Islamic Republic of': 'IR',
  'Iraq': 'IQ',
  'Ireland': 'IE',
  'Isle of Man': 'IM',
  'Israel': 'IL',
  'Italy': 'IT',
  'Jamaica': 'JM',
  'Japan': 'JP',
  'Jersey': 'JE',
  'Jordan': 'JO',
  'Kazakhstan': 'KZ',
  'Kenya': 'KE',
  'Kiribati': 'KI',
  'Korea, Democratic People\'s Republic of': 'KP',
  'Korea, Republic of': 'KR',
  'Kuwait': 'KW',
  'Kyrgyzstan': 'KG',
  'Lao People\'s Democratic Republic': 'LA',
  'Latvia': 'LV',
  'Lebanon': 'LB',
  'Lesotho': 'LS',
  'Liberia': 'LR',
  'Libya': 'LY',
  'Liechtenstein': 'LI',
  'Lithuania': 'LT',
  'Luxembourg': 'LU',
  'Macao': 'MO',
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
  'Micronesia, Federated States of': 'FM',
  'Moldova, Republic of': 'MD',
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
  'North Macedonia': 'MK',
  'Northern Mariana Islands': 'MP',
  'Norway': 'NO',
  'Oman': 'OM',
  'Pakistan': 'PK',
  'Palau': 'PW',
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
  'South Sudan': 'SS',
  'Spain': 'ES',
  'Sri Lanka': 'LK',
  'Sudan': 'SD',
  'Suriname': 'SR',
  'Svalbard and Jan Mayen': 'SJ',
  'Sweden': 'SE',
  'Switzerland': 'CH',
  'Syrian Arab Republic': 'SY',
  'Taiwan, Province of China': 'TW',
  'Tajikistan': 'TJ',
  'Tanzania, United Republic of': 'TZ',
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
  'Venezuela, Bolivarian Republic of': 'VE',
  'Viet Nam': 'VN',
  'Virgin Islands, British': 'VG',
  'Virgin Islands, U.S.': 'VI',
  'Wallis and Futuna': 'WF',
  'Western Sahara': 'EH',
  'Yemen': 'YE',
  'Zambia': 'ZM',
  'Zimbabwe': 'ZW',
  'Åland Islands': 'AX',
  'Kosovo': 'XK'
}).entries.map((entry) => DropdownMenuItem<String>(
                value: entry.key,
                child: Text('${_countryFlag(entry.key)}  ${entry.key}', overflow: TextOverflow.ellipsis),
              )).toList(),
              onChanged: (value) { if (value != null) setState(() => _country = value); },
            ),
            const SizedBox(height: 20),
            SizedBox(height: 54, child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: royalBlue, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
              ),
              child: const Text('SAVE CHANGES', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            )),
            const SizedBox(height: 22),
            _ProfileSection(
              title: 'CARD',
              icon: Icons.style_rounded,
              children: const [
                _ProfileTile(icon: Icons.crop_portrait_rounded, title: 'Frames'),
                _ProfileTile(icon: Icons.palette_rounded, title: 'Themes'),
                _ProfileTile(icon: Icons.auto_awesome_rounded, title: 'Ornament'),
                _ProfileTile(icon: Icons.login_rounded, title: 'Entry'),
                _ProfileTile(icon: Icons.inventory_2_rounded, title: 'My Valley'),
              ],
            ),
            const SizedBox(height: 18),
            _ProfileSection(
              title: 'BADGE',
              icon: Icons.workspace_premium_rounded,
              children: const [
                _ProfileTile(icon: Icons.monetization_on_rounded, title: 'Millioner Badge'),
                _ProfileTile(icon: Icons.sports_esports_rounded, title: 'Game Badge'),
                _ProfileTile(icon: Icons.card_giftcard_rounded, title: 'Gift Badge'),
                _ProfileTile(icon: Icons.meeting_room_rounded, title: 'Room Badge'),
                _ProfileTile(icon: Icons.redeem_rounded, title: 'Receive Badge'),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Name-change limits and profile saving across devices require a connected account/database.',
              textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF78839A), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _editLabel(String text) => Padding(
    padding: const EdgeInsets.only(top: 17, bottom: 8),
    child: Text(text, style: const TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 15)),
  );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint, filled: true, fillColor: Colors.white,
    counterStyle: const TextStyle(color: royalBlue),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDCE4F6))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDCE4F6))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: royalBlue, width: 1.5)),
  );

  Widget _genderButton(String value, IconData icon, Color color) {
    final selected = _gender == value;
    return Expanded(child: InkWell(
      onTap: () => setState(() => _gender = value),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .10) : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: selected ? color : const Color(0xFFDCE4F6), width: selected ? 1.7 : 1),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      ),
    ));
  }

  Widget _birthDropdown<T>({required String hint, required T? value, required List<T> items, required ValueChanged<T?> onChanged}) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: _inputDecoration(hint),
      items: items.map((item) => DropdownMenuItem<T>(value: item, child: Text('$item'))).toList(),
      onChanged: onChanged,
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your name.')));
      return;
    }
    if (name.length < 20) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name must contain at least 20 characters.')));
      return;
    }
    DateTime? selectedDob;
    if (_birthDay != null && _birthMonth != null && _birthYear != null) {
      final candidate = DateTime(_birthYear!, _birthMonth!, _birthDay!);
      if (candidate.year == _birthYear && candidate.month == _birthMonth && candidate.day == _birthDay && !candidate.isAfter(DateTime.now())) {
        selectedDob = candidate;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a valid date of birth.')));
        return;
      }
    }
    Navigator.pop(context, _ProfileEditResult(
      name: name, bio: _bioController.text.trim(), gender: _gender,
      country: _country, dateOfBirth: selectedDob,
    ));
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
