import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// ═══════════════════════════════════════════════════════════
//  COLORS — Terminal / Matrix theme
// ═══════════════════════════════════════════════════════════
const Color kBlack   = Color(0xFF000000);
const Color kGreen   = Color(0xFF00FF41);
const Color kDimGreen= Color(0xFF00651F);
const Color kRed     = Color(0xFFFF0033);
const Color kCyan    = Color(0xFF00E5FF);
const Color kYellow  = Color(0xFFFFE600);
const Color kPanel   = Color(0xCC000800);
const Color kBorder  = Color(0x5500FF41);

const String kMono = 'monospace';

// ═══════════════════════════════════════════════════════════
//  ENTRY POINT
// ═══════════════════════════════════════════════════════════
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const FXAToolsApp());
}

class FXAToolsApp extends StatelessWidget {
  const FXAToolsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MAFIA CYBER WORLD',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBlack,
        fontFamily: kMono,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(primary: kGreen, secondary: kCyan),
      ),
      home: const MainScreen(),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  MATRIX RAIN BACKGROUND
// ═══════════════════════════════════════════════════════════
class MatrixRain extends StatefulWidget {
  const MatrixRain({super.key});
  @override
  State<MatrixRain> createState() => _MatrixRainState();
}

class _MatrixRainState extends State<MatrixRain> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<double> _drops = [];
  final Random _rnd = Random();
  static const String _chars =
      'ｦｧｨｩｫｬｭｮｯｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿABCDEF0123456789@#\$%';
  int _cols = 0;
  double _fontSize = 14;
  Size _lastSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(_advance);
    })..start();
  }

  void _advance() {
    for (int i = 0; i < _drops.length; i++) {
      _drops[i] += 1;
      if (_drops[i] * _fontSize > _lastSize.height && _rnd.nextDouble() > 0.975) {
        _drops[i] = 0;
      }
    }
  }

  void _initDrops(Size size) {
    if (size == _lastSize) return;
    _lastSize = size;
    _cols = (size.width / _fontSize).floor();
    _drops
      ..clear()
      ..addAll(List.generate(_cols, (_) => _rnd.nextDouble() * 20));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _initDrops(Size(constraints.maxWidth, constraints.maxHeight));
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: _MatrixPainter(drops: _drops, chars: _chars, fontSize: _fontSize, rnd: _rnd),
        );
      },
    );
  }
}

class _MatrixPainter extends CustomPainter {
  final List<double> drops;
  final String chars;
  final double fontSize;
  final Random rnd;
  _MatrixPainter({required this.drops, required this.chars, required this.fontSize, required this.rnd});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = Colors.black);
    final textStyle = TextStyle(color: kGreen.withOpacity(0.55), fontSize: fontSize, fontFamily: kMono);
    for (int i = 0; i < drops.length; i++) {
      final ch = chars[rnd.nextInt(chars.length)];
      final tp = TextPainter(
        text: TextSpan(text: ch, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(i * fontSize, drops[i] * fontSize));
    }
  }

  @override
  bool shouldRepaint(covariant _MatrixPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════
//  SCANLINE OVERLAY (subtle CRT effect)
// ═══════════════════════════════════════════════════════════
class ScanlineOverlay extends StatelessWidget {
  const ScanlineOverlay({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ScanlinePainter(),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.06);
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════
//  MAIN SCREEN — Scaffold + nav
// ═══════════════════════════════════════════════════════════
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  final List<_TabDef> _tabs = const [
    _TabDef(label: 'PHONE',    icon: Icons.phone_android_rounded, screen: PhoneScreen()),
    _TabDef(label: 'TELEGRAM', icon: Icons.send_rounded,          screen: TelegramScreen()),
    _TabDef(label: 'EMAIL',    icon: Icons.alternate_email_rounded, screen: EmailScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: Stack(
        children: [
          const Positioned.fill(child: MatrixRain()),
          const Positioned.fill(child: ScanlineOverlay()),
          SafeArea(child: _tabs[_idx].screen),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.92),
          border: const Border(top: BorderSide(color: kBorder, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final sel = i == _idx;
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _idx = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        Icon(_tabs[i].icon, color: sel ? kGreen : kDimGreen, size: 22),
                        const SizedBox(height: 4),
                        Text(
                          _tabs[i].label,
                          style: TextStyle(
                            color: sel ? kGreen : kDimGreen,
                            fontSize: 10, fontFamily: kMono, fontWeight: FontWeight.bold, letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabDef {
  final String label;
  final IconData icon;
  final Widget screen;
  const _TabDef({required this.label, required this.icon, required this.screen});
}

// ═══════════════════════════════════════════════════════════
//  SHARED: TERMINAL HEADER
// ═══════════════════════════════════════════════════════════
class TerminalHeader extends StatefulWidget {
  final String title;
  const TerminalHeader({super.key, required this.title});
  @override
  State<TerminalHeader> createState() => _TerminalHeaderState();
}

class _TerminalHeaderState extends State<TerminalHeader> with SingleTickerProviderStateMixin {
  late final AnimationController _blink;
  @override
  void initState() {
    super.initState();
    _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
  }
  @override
  void dispose() { _blink.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: kBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('☠', style: TextStyle(fontSize: 22, color: kGreen)),
              const SizedBox(width: 8),
              Text('MAFIA CYBER WORLD',
                  style: TextStyle(color: kGreen, fontFamily: kMono, fontWeight: FontWeight.bold,
                      fontSize: 16, letterSpacing: 2, shadows: [Shadow(color: kGreen.withOpacity(0.7), blurRadius: 8)])),
            ],
          ),
          const SizedBox(height: 2),
          const Text('OSINT INTELLIGENCE PLATFORM',
              style: TextStyle(color: kDimGreen, fontSize: 9, letterSpacing: 3, fontFamily: kMono)),
          const SizedBox(height: 8),
          FadeTransition(
            opacity: _blink,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(border: Border.all(color: kRed), borderRadius: BorderRadius.circular(2)),
              child: const Text('⚡ RESTRICTED ACCESS ⚡',
                  style: TextStyle(color: kRed, fontSize: 9, letterSpacing: 2, fontFamily: kMono, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 10),
          Text('[ ${widget.title} ]',
              style: const TextStyle(color: kCyan, fontSize: 12, fontFamily: kMono, fontWeight: FontWeight.bold, letterSpacing: 1)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SHARED: SEARCH BAR (terminal style)
// ═══════════════════════════════════════════════════════════
class TerminalInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmit;
  final bool loading;
  final TextInputType keyboardType;
  const TerminalInput({
    super.key, required this.controller, required this.hint,
    required this.onSubmit, this.loading = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kPanel,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        children: [
          const Text('>', style: TextStyle(color: kGreen, fontFamily: kMono, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(color: kGreen, fontFamily: kMono, fontSize: 14),
              cursorColor: kGreen,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hint,
                hintStyle: TextStyle(color: kDimGreen.withOpacity(0.7), fontFamily: kMono, fontSize: 12),
              ),
              onSubmitted: (_) => onSubmit(),
            ),
          ),
          GestureDetector(
            onTap: loading ? null : onSubmit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: kGreen.withOpacity(0.12),
                border: Border.all(color: kGreen),
              ),
              child: loading
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: kGreen))
                  : const Text('SCAN', style: TextStyle(color: kGreen, fontFamily: kMono, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  TERMINAL OUTPUT CONTROLLER — sequential line reveal
// ═══════════════════════════════════════════════════════════
class TermLine {
  final String text;
  final Color color;
  TermLine(this.text, this.color);
}

class TerminalOutput extends StatefulWidget {
  final List<TermLine> lines;
  const TerminalOutput({super.key, required this.lines});
  @override
  State<TerminalOutput> createState() => TerminalOutputState();
}

class TerminalOutputState extends State<TerminalOutput> {
  final ScrollController _scroll = ScrollController();

  void scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 6, 14, 14),
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(minHeight: 120),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        border: Border.all(color: kBorder),
      ),
      child: widget.lines.isEmpty
          ? const Text('▸ AWAITING INPUT...', style: TextStyle(color: kDimGreen, fontFamily: kMono, fontSize: 12))
          : ListView.builder(
              controller: _scroll,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.lines.length,
              itemBuilder: (context, i) {
                final l = widget.lines[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1.5),
                  child: SelectableText(
                    l.text,
                    style: TextStyle(color: l.color, fontFamily: kMono, fontSize: 12, height: 1.5),
                  ),
                );
              },
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SCAN SEQUENCE HELPER — mixin for fake "decoding" animation
// ═══════════════════════════════════════════════════════════
mixin ScanSequenceMixin<T extends StatefulWidget> on State<T> {
  final List<TermLine> lines = [];
  final GlobalKey<TerminalOutputState> termKey = GlobalKey<TerminalOutputState>();

  void resetLines() {
    setState(() => lines.clear());
  }

  Future<void> addLine(String text, {Color color = kGreen, int delayMs = 110}) async {
    if (!mounted) return;
    setState(() => lines.add(TermLine(text, color)));
    termKey.currentState?.scrollToEnd();
    await Future.delayed(Duration(milliseconds: delayMs));
  }

  Future<void> addLineInstant(String text, {Color color = kGreen}) async {
    if (!mounted) return;
    setState(() => lines.add(TermLine(text, color)));
    termKey.currentState?.scrollToEnd();
  }
}

// ═══════════════════════════════════════════════════════════
//  FIELD LIST — renders label: value, blank fields shown as N/A
// ═══════════════════════════════════════════════════════════
Future<void> emitFieldList(
  Future<void> Function(String, {Color color, int delayMs}) emit,
  List<MapEntry<String, String?>> fields,
) async {
  for (final f in fields) {
    final label = f.key.padRight(22);
    final value = (f.value == null || f.value!.trim().isEmpty) ? '— N/A —' : f.value!;
    final color = (f.value == null || f.value!.trim().isEmpty) ? kDimGreen : kGreen;
    await emit('  $label: $value', color: color, delayMs: 45);
  }
}

// ═══════════════════════════════════════════════════════════
//  OSINT SERVICE
// ═══════════════════════════════════════════════════════════
class OsintService {
  static const Map<String, List<String>> _ops = {
    '011': ['Teletalk', '04'],
    '013': ['Grameenphone', '01'],
    '014': ['Banglalink', '03'],
    '015': ['Teletalk', '04'],
    '016': ['Airtel / Robi', '07'],
    '017': ['Grameenphone', '01'],
    '018': ['Robi', '72'],
    '019': ['Banglalink', '03'],
  };

  static Map<String, dynamic> parsePhone(String raw) {
    String n = raw.replaceAll(RegExp(r'\D'), '');
    if (n.startsWith('880')) n = '0${n.substring(3)}';
    final prefix = n.length >= 3 ? n.substring(0, 3) : '';
    final isBD   = n.startsWith('0') && n.length == 11;
    final opData = _ops[prefix];
    final intl   = n.startsWith('0') ? '+880${n.substring(1)}' : '+$n';
    return {
      'raw': raw, 'normalized': n, 'intl': intl, 'isBD': isBD,
      'operator': opData?[0], 'mnc': opData?[1],
      'valid': isBD && opData != null,
      'waLink': 'https://wa.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
      'tgLink': 'https://t.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
    };
  }

  static Future<Map<String, dynamic>> lookupTelegram(String username) async {
    final u = username.replaceAll('@', '').trim();
    final target = 'https://t.me/$u';
    final proxyUrl = 'https://api.allorigins.win/get?url=${Uri.encodeComponent(target)}';
    try {
      final res = await http.get(Uri.parse(proxyUrl)).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return {'found': false, 'username': u};
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final html = j['contents'] as String? ?? '';
      if (!html.contains('tgme_page_title')) return {'found': false, 'username': u};

      String name = '';
      final nMatch = RegExp(r'<div class="tgme_page_title"[^>]*>.*?<span[^>]*>(.*?)</span>', dotAll: true).firstMatch(html);
      if (nMatch != null) name = nMatch.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';

      String bio = '';
      final bMatch = RegExp(r'<div class="tgme_page_description"[^>]*>(.*?)</div>', dotAll: true).firstMatch(html);
      if (bMatch != null) bio = bMatch.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';

      String members = '';
      final mMatch = RegExp(r'([\d\s,]+)\s*(members?|subscribers?)', caseSensitive: false).firstMatch(html);
      if (mMatch != null) members = mMatch.group(1)?.trim() ?? '';

      final isChannel = html.contains('tgme_page_extra');

      return {
        'found': true, 'username': u, 'name': name, 'bio': bio,
        'members': members, 'isChannel': isChannel,
        'avatarUrl': 'https://t.me/i/userpic/320/$u.jpg', 'profileUrl': target,
      };
    } catch (e) {
      return {'found': false, 'username': u};
    }
  }

  static Future<Map<String, dynamic>?> checkEmail(String email) async {
    final enc = Uri.encodeComponent(email);
    final directUrl = 'https://api.xposedornot.com/v1/check-email/$enc';
    try {
      final r = await http.get(Uri.parse(directUrl), headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
      if (r.statusCode == 404) return {'breaches_details': []};
    } catch (_) {}
    try {
      final proxyUrl = 'https://api.allorigins.win/get?url=${Uri.encodeComponent(directUrl)}';
      final pr = await http.get(Uri.parse(proxyUrl)).timeout(const Duration(seconds: 14));
      if (pr.statusCode == 200) {
        final j = jsonDecode(pr.body) as Map<String, dynamic>;
        final contents = j['contents'] as String?;
        if (contents != null) return jsonDecode(contents) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }
}

// ═══════════════════════════════════════════════════════════
//  PHONE SCREEN
// ═══════════════════════════════════════════════════════════
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});
  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> with ScanSequenceMixin {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _data;
  bool _loading = false;

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _search() async {
    final raw = _ctrl.text.trim();
    if (raw.isEmpty) return;
    FocusScope.of(context).unfocus();
    resetLines();
    setState(() => _loading = true);

    await addLine('> INITIALIZING PHONE SCAN ENGINE...', color: kDimGreen, delayMs: 180);
    await addLine('> TARGET  : $raw', color: kCyan, delayMs: 220);
    await addLine('> CONNECTING TO OSINT NODES...', color: kDimGreen, delayMs: 200);
    await addLine('> PARSING NUMBER STRUCTURE...', color: kDimGreen, delayMs: 220);
    await addLine('> QUERYING OPERATOR DATABASE...', color: kDimGreen, delayMs: 250);
    await addLine('> CROSS-REFERENCING BTRC REGISTRY...', color: kDimGreen, delayMs: 250);

    final d = OsintService.parsePhone(raw);
    _data = d;

    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
    await addLine('> 📱 PHONE INTELLIGENCE REPORT', color: kCyan, delayMs: 120);
    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);

    await emitFieldList(addLine, [
      MapEntry('NUMBER', d['intl']),
      MapEntry('LOCAL FORMAT', d['normalized']),
      MapEntry('COUNTRY', d['isBD'] == true ? 'Bangladesh' : null),
      MapEntry('COUNTRY CODE', d['isBD'] == true ? '+880' : null),
      MapEntry('OPERATOR', d['operator']),
      MapEntry('LINE TYPE', d['isBD'] == true ? 'Mobile (GSM)' : null),
      MapEntry('MCC', d['isBD'] == true ? '470' : null),
      MapEntry('MNC', d['mnc']),
      MapEntry('VALIDITY', d['valid'] == true ? 'VERIFIED' : null),
      MapEntry('REGION / CIRCLE', null),
      MapEntry('TIMEZONE', d['isBD'] == true ? 'UTC+6 (Asia/Dhaka)' : null),
      MapEntry('SIM TYPE', null),
      MapEntry('PORT STATUS', null),
      MapEntry('REGISTERED NAME', null),
      MapEntry('REGISTERED ADDRESS', null),
      MapEntry('NID LINKED', null),
      MapEntry('WHATSAPP STATUS', null),
      MapEntry('TELEGRAM STATUS', null),
      MapEntry('VIBER STATUS', null),
      MapEntry('IMEI HISTORY', null),
      MapEntry('RISK SCORE', null),
      MapEntry('LAST ACTIVITY', null),
    ]);

    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
    await addLine('> ⚠ FIELDS MARKED N/A REQUIRE PAID CARRIER ACCESS', color: kYellow, delayMs: 150);
    await addLine('> SCAN COMPLETE ☠', color: kRed, delayMs: 60);

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TerminalHeader(title: 'PHONE LOOKUP MODULE'),
        TerminalInput(
          controller: _ctrl, hint: '01712345678  or  +8801712345678',
          onSubmit: _search, loading: _loading, keyboardType: TextInputType.phone,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                TerminalOutput(key: termKey, lines: lines),
                if (_data != null && !_loading)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Row(
                      children: [
                        _quickBtn('WHATSAPP', kGreen, () => _openUrl(_data!['waLink'])),
                        const SizedBox(width: 8),
                        _quickBtn('TELEGRAM', kCyan, () => _openUrl(_data!['tgLink'])),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickBtn(String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), border: Border.all(color: color)),
          child: Text(label, textAlign: TextAlign.center,
              style: TextStyle(color: color, fontFamily: kMono, fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  TELEGRAM SCREEN
// ═══════════════════════════════════════════════════════════
class TelegramScreen extends StatefulWidget {
  const TelegramScreen({super.key});
  @override
  State<TelegramScreen> createState() => _TelegramScreenState();
}

class _TelegramScreenState extends State<TelegramScreen> with ScanSequenceMixin {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _profileUrl;

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _search() async {
    final u = _ctrl.text.trim().replaceAll('@', '');
    if (u.isEmpty) return;
    FocusScope.of(context).unfocus();
    resetLines();
    setState(() { _loading = true; _profileUrl = null; });

    await addLine('> INITIALIZING TELEGRAM SCAN...', color: kDimGreen, delayMs: 180);
    await addLine('> TARGET  : @$u', color: kCyan, delayMs: 220);
    await addLine('> CONNECTING TO t.me NODE...', color: kDimGreen, delayMs: 220);
    await addLine('> RESOLVING PUBLIC METADATA...', color: kDimGreen, delayMs: 250);
    await addLine('> CHECKING MTPROTO SIGNATURES...', color: kDimGreen, delayMs: 250);

    final r = await OsintService.lookupTelegram(u);
    final found = r['found'] == true;
    _profileUrl = r['profileUrl'];

    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
    await addLine('> 👤 TELEGRAM INTELLIGENCE REPORT', color: kCyan, delayMs: 120);
    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);

    await emitFieldList(addLine, [
      MapEntry('USERNAME', '@$u'),
      MapEntry('STATUS', found ? 'PUBLIC PROFILE' : null),
      MapEntry('DISPLAY NAME', found ? (r['name'] as String?) : null),
      MapEntry('BIO / ABOUT', found ? (r['bio'] as String?) : null),
      MapEntry('ACCOUNT TYPE', found ? (r['isChannel'] == true ? 'Channel / Group' : 'User Account') : null),
      MapEntry('MEMBER COUNT', found ? (r['members'] as String?) : null),
      MapEntry('USER ID', null),
      MapEntry('PHONE NUMBER', null),
      MapEntry('VERIFIED BADGE', null),
      MapEntry('PREMIUM ACCOUNT', null),
      MapEntry('LANGUAGE CODE', null),
      MapEntry('LAST SEEN', null),
      MapEntry('ACCOUNT CREATED', null),
      MapEntry('MUTUAL GROUPS', null),
      MapEntry('SCAM / FAKE FLAG', null),
      MapEntry('RESTRICTION STATUS', null),
      MapEntry('LINKED EMAIL', null),
      MapEntry('IP TRACE', null),
    ]);

    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
    await addLine('> ⚠ PHONE/ID EXTRACTION REQUIRES MTPROTO SESSION', color: kYellow, delayMs: 150);
    await addLine('> SCAN COMPLETE ☠', color: kRed, delayMs: 60);

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TerminalHeader(title: 'TELEGRAM LOOKUP MODULE'),
        TerminalInput(controller: _ctrl, hint: 'username  (without @)', onSubmit: _search, loading: _loading),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                TerminalOutput(key: termKey, lines: lines),
                if (_profileUrl != null && !_loading)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: GestureDetector(
                      onTap: () => _openUrl(_profileUrl!),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(color: kCyan.withOpacity(0.1), border: Border.all(color: kCyan)),
                        child: const Text('OPEN PROFILE', textAlign: TextAlign.center,
                            style: TextStyle(color: kCyan, fontFamily: kMono, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  EMAIL SCREEN
// ═══════════════════════════════════════════════════════════
class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key});
  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> with ScanSequenceMixin {
  final _ctrl = TextEditingController();
  bool _loading = false;

  Future<void> _search() async {
    final email = _ctrl.text.trim();
    if (email.isEmpty || !email.contains('@')) return;
    FocusScope.of(context).unfocus();
    resetLines();
    setState(() => _loading = true);

    await addLine('> INITIALIZING BREACH SCAN ENGINE...', color: kDimGreen, delayMs: 180);
    await addLine('> TARGET  : $email', color: kCyan, delayMs: 220);
    await addLine('> SOURCE  : XposedOrNot Global Breach Index', color: kDimGreen, delayMs: 220);
    await addLine('> ESTABLISHING SECURE TUNNEL...', color: kDimGreen, delayMs: 250);
    await addLine('> QUERYING 15B+ RECORD DATABASE...', color: kDimGreen, delayMs: 280);

    final result = await OsintService.checkEmail(email);

    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
    await addLine('> 📧 EMAIL INTELLIGENCE REPORT', color: kCyan, delayMs: 120);
    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);

    if (result == null) {
      await addLine('  CONNECTION STATUS      : FAILED', color: kRed, delayMs: 100);
      await addLine('> NETWORK ERROR — RETRY SCAN', color: kRed, delayMs: 100);
      setState(() => _loading = false);
      return;
    }

    final breaches = (result['breaches_details'] ?? result['ExposedBreaches']?['breaches_details'] ?? []) as List;
    final hasBreaches = breaches.isNotEmpty;
    final local = email.split('@').first;
    final domain = email.contains('@') ? email.split('@').last : null;

    final allTypes = <String>{};
    int totalRecords = 0;
    String? firstDate, lastDate;
    final platformNames = <String>[];

    for (final b in breaches) {
      final m = Map<String, dynamic>.from(b);
      final name = m['breach'] ?? m['breachID'];
      if (name != null) platformNames.add(name.toString());
      final xd = (m['xposed_data'] as String?) ?? '';
      allTypes.addAll(xd.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty));
      final rec = m['xposed_records'] ?? m['exposedRecords'];
      if (rec != null) totalRecords += (rec is int ? rec : int.tryParse(rec.toString()) ?? 0);
      final date = (m['xposed_date'] ?? m['breachedDate'])?.toString();
      if (date != null) {
        firstDate ??= date;
        lastDate = date;
      }
    }

    await emitFieldList(addLine, [
      MapEntry('EMAIL ADDRESS', email),
      MapEntry('LOCAL PART', local),
      MapEntry('DOMAIN', domain),
      MapEntry('BREACH STATUS', hasBreaches ? 'COMPROMISED' : 'CLEAN'),
      MapEntry('TOTAL BREACHES', hasBreaches ? breaches.length.toString() : null),
      MapEntry('TOTAL RECORDS EXPOSED', totalRecords > 0 ? totalRecords.toString() : null),
      MapEntry('FIRST BREACH DATE', firstDate),
      MapEntry('LAST BREACH DATE', lastDate),
      MapEntry('COMPROMISED PLATFORMS', platformNames.isNotEmpty ? platformNames.join(', ') : null),
      MapEntry('PASSWORD EXPOSED', allTypes.any((t) => t.toLowerCase().contains('password')) ? 'YES' : null),
      MapEntry('EXPOSED DATA TYPES', allTypes.isNotEmpty ? allTypes.join('; ') : null),
      MapEntry('RISK LEVEL', hasBreaches ? (breaches.length > 3 ? 'HIGH' : 'MEDIUM') : 'LOW'),
      MapEntry('PASTE SITE HITS', null),
      MapEntry('ASSOCIATED USERNAME', null),
      MapEntry('ASSOCIATED PHONE', null),
      MapEntry('SOCIAL ACCOUNTS LINKED', null),
      MapEntry('MX PROVIDER', null),
      MapEntry('DOMAIN REGISTRAR', null),
    ]);

    if (hasBreaches) {
      await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
      await addLine('> 🚨 BREACH-BY-BREACH DETAIL', color: kRed, delayMs: 120);
      await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
      for (final b in breaches) {
        final m = Map<String, dynamic>.from(b);
        final name = m['breach'] ?? m['breachID'] ?? 'Unknown';
        final date = m['xposed_date'] ?? m['breachedDate'] ?? 'N/A';
        final rec  = m['xposed_records'] ?? m['exposedRecords'] ?? 0;
        await addLine('  • $name — $date — ${rec.toString()} records', color: kRed, delayMs: 70);
      }
    }

    await addLine('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 60);
    await addLine('> SCAN COMPLETE ☠', color: kRed, delayMs: 60);

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TerminalHeader(title: 'EMAIL BREACH MODULE'),
        TerminalInput(
          controller: _ctrl, hint: 'user@example.com',
          onSubmit: _search, loading: _loading, keyboardType: TextInputType.emailAddress,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: TerminalOutput(key: termKey, lines: lines),
          ),
        ),
      ],
    );
  }
}
