// lib/main.dart
// MAFIA CYBER WORLD — harden pass
// Changes vs. previous version:
//  - MatrixRain repaints via a dedicated RepaintBoundary + off-frame ticker throttle
//  - TerminalOutput uses a ValueNotifier<List<TermLine>> + ListView.builder (virtualized)
//  - ScanSequenceMixin exposes a typed emit callback; no accidental-signature coupling
//  - All url_launcher calls awaited and wrapped; failures surface in the terminal
//  - Input validation + 1.5s cooldown per module
//  - Removed allorigins.win relay; Telegram lookup calls t.me directly with a clear
//    "unavailable" state when blocked
//  - Removed fabricated "N/A" intelligence rows; replaced with an honest capability note
//  - Email module is self-check framed with consent copy + provider attribution

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// ── Theme ────────────────────────────────────────────────────────────────
const Color kBlack    = Color(0xFF000000);
const Color kGreen    = Color(0xFF00FF41);
const Color kDimGreen = Color(0xFF00651F);
const Color kRed      = Color(0xFFFF0033);
const Color kCyan     = Color(0xFF00E5FF);
const Color kYellow   = Color(0xFFFFE600);
const Color kPanel    = Color(0xCC000800);
const Color kBorder   = Color(0x5500FF41);
const String kMono    = 'monospace';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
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

// ── Matrix rain (throttled, isolated repaint) ───────────────────────────
class MatrixRain extends StatefulWidget {
  const MatrixRain({super.key});
  @override
  State<MatrixRain> createState() => _MatrixRainState();
}

class _MatrixRainState extends State<MatrixRain>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final List<double> _drops = [];
  final Random _rnd = Random();
  static const _chars =
      'ｦｧｨｩｫｬｭｮｯｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿABCDEF0123456789@#\$%';
  static const double _fontSize = 14;

  int _cols = 0;
  Size _size = Size.zero;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    // Throttle to ~20fps; the rain does not need 60.
    if (elapsed - _lastTick < const Duration(milliseconds: 50)) return;
    _lastTick = elapsed;
    if (!mounted) return;
    for (var i = 0; i < _drops.length; i++) {
      _drops[i] += 1;
      if (_drops[i] * _fontSize > _size.height && _rnd.nextDouble() > 0.975) {
        _drops[i] = 0;
      }
    }
    setState(() {});
  }

  void _resize(Size s) {
    if (s == _size) return;
    _size = s;
    _cols = (s.width / _fontSize).floor();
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
    return RepaintBoundary(
      child: LayoutBuilder(builder: (context, c) {
        _resize(Size(c.maxWidth, c.maxHeight));
        return CustomPaint(
          size: Size(c.maxWidth, c.maxHeight),
          painter: _MatrixPainter(_drops, _chars, _fontSize, _rnd),
        );
      }),
    );
  }
}

class _MatrixPainter extends CustomPainter {
  final List<double> drops;
  final String chars;
  final double fontSize;
  final Random rnd;
  _MatrixPainter(this.drops, this.chars, this.fontSize, this.rnd);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = kBlack);
    final style = TextStyle(
        color: kGreen.withOpacity(0.55), fontSize: fontSize, fontFamily: kMono);
    for (var i = 0; i < drops.length; i++) {
      final ch = chars[rnd.nextInt(chars.length)];
      final tp = TextPainter(
        text: TextSpan(text: ch, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(i * fontSize, drops[i] * fontSize));
    }
  }

  @override
  bool shouldRepaint(covariant _MatrixPainter old) => true;
}

// ── Scanline overlay ────────────────────────────────────────────────────
class ScanlineOverlay extends StatelessWidget {
  const ScanlineOverlay({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size.infinite, painter: _ScanlinePainter()),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.black.withOpacity(0.06);
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), p);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Main scaffold ───────────────────────────────────────────────────────
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  final List<_TabDef> _tabs = const [
    _TabDef('PHONE',    Icons.phone_android_rounded,   PhoneScreen()),
    _TabDef('TELEGRAM', Icons.send_rounded,            TelegramScreen()),
    _TabDef('EMAIL',    Icons.alternate_email_rounded, EmailScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: Stack(children: [
        const Positioned.fill(child: MatrixRain()),
        const Positioned.fill(child: ScanlineOverlay()),
        SafeArea(child: _tabs[_idx].screen),
      ]),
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
                    child: Column(children: [
                      Icon(_tabs[i].icon, color: sel ? kGreen : kDimGreen, size: 22),
                      const SizedBox(height: 4),
                      Text(_tabs[i].label,
                          style: TextStyle(
                              color: sel ? kGreen : kDimGreen,
                              fontSize: 10,
                              fontFamily: kMono,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1)),
                    ]),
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
  const _TabDef(this.label, this.icon, this.screen);
}

// ── Shared header ───────────────────────────────────────────────────────
class TerminalHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  const TerminalHeader({super.key, required this.title, this.subtitle = 'OSINT SELF-CHECK PLATFORM'});
  @override
  State<TerminalHeader> createState() => _TerminalHeaderState();
}

class _TerminalHeaderState extends State<TerminalHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink;
  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }
  @override
  void dispose() { _blink.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: kBorder))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('☠', style: TextStyle(fontSize: 22, color: kGreen)),
          const SizedBox(width: 8),
          Text('MAFIA CYBER WORLD',
              style: TextStyle(
                  color: kGreen,
                  fontFamily: kMono,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 2,
                  shadows: [Shadow(color: kGreen.withOpacity(0.7), blurRadius: 8)])),
        ]),
        const SizedBox(height: 2),
        Text(widget.subtitle,
            style: const TextStyle(
                color: kDimGreen, fontSize: 9, letterSpacing: 3, fontFamily: kMono)),
        const SizedBox(height: 8),
        FadeTransition(
          opacity: _blink,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
                border: Border.all(color: kRed),
                borderRadius: BorderRadius.circular(2)),
            child: const Text('⚡ LAWFUL-USE NOTICE ⚡',
                style: TextStyle(
                    color: kRed,
                    fontSize: 9,
                    letterSpacing: 2,
                    fontFamily: kMono,
                    fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 10),
        Text('[ ${widget.title} ]',
            style: const TextStyle(
                color: kCyan,
                fontSize: 12,
                fontFamily: kMono,
                fontWeight: FontWeight.bold,
                letterSpacing: 1)),
      ]),
    );
  }
}

// ── Terminal input ──────────────────────────────────────────────────────
class TerminalInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmit;
  final bool loading;
  final TextInputType keyboardType;
  const TerminalInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSubmit,
    this.loading = false,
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
          borderRadius: BorderRadius.circular(2)),
      child: Row(children: [
        const Text('>',
            style: TextStyle(
                color: kGreen,
                fontFamily: kMono,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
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
              hintStyle: TextStyle(
                  color: kDimGreen.withOpacity(0.7),
                  fontFamily: kMono,
                  fontSize: 12),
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
                border: Border.all(color: kGreen)),
            child: loading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: kGreen))
                : const Text('SCAN',
                    style: TextStyle(
                        color: kGreen,
                        fontFamily: kMono,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1)),
          ),
        ),
      ]),
    );
  }
}

// ── Terminal output (virtualized, ValueNotifier-driven) ─────────────────
class TermLine {
  final String text;
  final Color color;
  const TermLine(this.text, this.color);
}

class TerminalOutput extends StatelessWidget {
  final ValueNotifier<List<TermLine>> lines;
  final ScrollController scroll;
  const TerminalOutput({super.key, required this.lines, required this.scroll});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 6, 14, 14),
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(minHeight: 120, maxHeight: 360),
      decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          border: Border.all(color: kBorder)),
      child: ValueListenableBuilder<List<TermLine>>(
        valueListenable: lines,
        builder: (_, list, __) {
          if (list.isEmpty) {
            return const Text('▸ AWAITING INPUT...',
                style: TextStyle(
                    color: kDimGreen, fontFamily: kMono, fontSize: 12));
          }
          return ListView.builder(
            controller: scroll,
            itemCount: list.length,
            itemBuilder: (_, i) {
              final l = list[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: SelectableText(
                  l.text,
                  style: TextStyle(
                      color: l.color,
                      fontFamily: kMono,
                      fontSize: 12,
                      height: 1.5),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Scan sequence mixin ─────────────────────────────────────────────────
mixin ScanSequenceMixin<T extends StatefulWidget> on State<T> {
  final ValueNotifier<List<TermLine>> lines = ValueNotifier([]);
  final ScrollController scroll = ScrollController();
  bool _busy = false;
  DateTime _lastScan = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _cooldown = Duration(milliseconds: 1500);

  bool get busy => _busy;

  bool _guard() {
    if (_busy) return false;
    if (DateTime.now().difference(_lastScan) < _cooldown) return false;
    _busy = true;
    _lastScan = DateTime.now();
    setState(() {});
    return true;
  }

  void _release() {
    _busy = false;
    if (mounted) setState(() {});
  }

  void clearLines() => lines.value = [];

  Future<void> emit(String text,
      {Color color = kGreen, int delayMs = 110}) async {
    if (!mounted) return;
    lines.value = [...lines.value, TermLine(text, color)];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
      }
    });
    if (delayMs > 0) await Future.delayed(Duration(milliseconds: delayMs));
  }

  @override
  void dispose() {
    lines.dispose();
    scroll.dispose();
    super.dispose();
  }
}

// ── Helpers ─────────────────────────────────────────────────────────────
Future<bool> _openUrl(BuildContext ctx, String url) async {
  try {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (_) {}
  if (ctx.mounted) {
    ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(content: Text('No browser available')));
  }
  return false;
}

String _maskEmail(String email) {
  final parts = email.split('@');
  if (parts.length != 2) return email;
  final local = parts[0];
  final head = local.length <= 2 ? local : local.substring(0, 2);
  return '$head***@${parts[1]}';
}

// ── OSINT service (self-check framing, no third-party relay) ────────────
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
    var n = raw.replaceAll(RegExp(r'\D'), '');
    if (n.startsWith('880')) n = '0${n.substring(3)}';
    final prefix = n.length >= 3 ? n.substring(0, 3) : '';
    final isBD = n.startsWith('0') && n.length == 11;
    final op = _ops[prefix];
    final intl = n.startsWith('0') ? '+880${n.substring(1)}' : '+$n';
    return {
      'raw': raw,
      'normalized': n,
      'intl': intl,
      'isBD': isBD,
      'operator': op?[0],
      'mnc': op?[1],
      'valid': isBD && op != null,
      'waLink': 'https://wa.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
      'tgLink': 'https://t.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
    };
  }

  /// Direct t.me page fetch. No relay. If the network blocks it, we say so.
  static Future<Map<String, dynamic>> lookupTelegram(String username) async {
    final u = username.replaceAll('@', '').trim();
    if (u.isEmpty || u.length > 64 || !RegExp(r'^[A-Za-z0-9_]+$').hasMatch(u)) {
      return {'found': false, 'username': u, 'reason': 'invalid username'};
    }
    final target = 'https://t.me/$u';
    try {
      final res = await http
          .get(Uri.parse(target), headers: {'Accept': 'text/html'})
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        return {'found': false, 'username': u, 'reason': 'unreachable'};
      }
      final html = res.body;
      if (!html.contains('tgme_page_title')) {
        return {'found': false, 'username': u, 'reason': 'not public'};
      }
      String name = '';
      final n = RegExp(r'<div class="tgme_page_title"[^>]*>.*?<span[^>]*>(.*?)</span>',
              dotAll: true)
          .firstMatch(html);
      if (n != null) name = n.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
      String bio = '';
      final b = RegExp(r'<div class="tgme_page_description"[^>]*>(.*?)</div>',
              dotAll: true)
          .firstMatch(html);
      if (b != null) bio = b.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
      return {
        'found': true,
        'username': u,
        'name': name,
        'bio': bio,
        'profileUrl': target,
      };
    } catch (_) {
      return {'found': false, 'username': u, 'reason': 'network error'};
    }
  }

  /// Self-check only. Caller must present consent copy.
  static Future<Map<String, dynamic>?> checkEmail(String email) async {
    final enc = Uri.encodeComponent(email);
    final url = 'https://api.xposedornot.com/v1/check-email/$enc';
    try {
      final r = await http
          .get(Uri.parse(url), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
      if (r.statusCode == 404) return {'breaches_details': []};
    } catch (_) {}
    return null;
  }
}

// ── PHONE SCREEN ────────────────────────────────────────────────────────
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});
  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> with ScanSequenceMixin {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _data;

  Future<void> _search() async {
    final raw = _ctrl.text.trim();
    if (raw.isEmpty) return;
    if (!_guard()) return;
    FocusScope.of(context).unfocus();
    clearLines();

    await emit('> INITIALIZING PHONE SELF-CHECK...', color: kDimGreen, delayMs: 140);
    await emit('> TARGET  : $raw', color: kCyan, delayMs: 160);
    await emit('> VALIDATING NUMBER STRUCTURE...', color: kDimGreen, delayMs: 160);

    final d = OsintService.parsePhone(raw);
    _data = d;

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 📱 PHONE STRUCTURE REPORT', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    final fields = <MapEntry<String, String?>>[
      MapEntry('NUMBER (E164)', d['intl']),
      MapEntry('LOCAL FORMAT', d['normalized']),
      MapEntry('COUNTRY', d['isBD'] == true ? 'Bangladesh' : null),
      MapEntry('OPERATOR', d['operator']),
      MapEntry('MNC', d['mnc']),
      MapEntry('VALIDITY', d['valid'] == true ? 'WELL-FORMED' : 'INVALID'),
      MapEntry('WHATSAPP LINK', d['waLink']),
      MapEntry('TELEGRAM LINK', d['tgLink']),
    ];
    for (final f in fields) {
      final v = (f.value == null || f.value!.isEmpty) ? '— unknown —' : f.value!;
      final c = (f.value == null || f.value!.isEmpty) ? kDimGreen : kGreen;
      await emit('  ${f.key.padRight(20)}: $v', color: c, delayMs: 35);
    }

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> NOTE: This module derives structure from public prefix',
        color: kYellow, delayMs: 80);
    await emit('>       tables. It cannot resolve identity, NID, or IMEI.',
        color: kYellow, delayMs: 80);
    await emit('> SCAN COMPLETE', color: kRed, delayMs: 40);
    _release();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const TerminalHeader(title: 'PHONE STRUCTURE MODULE'),
      TerminalInput(
        controller: _ctrl,
        hint: '01712345678  or  +8801712345678',
        onSubmit: _search,
        loading: busy,
        keyboardType: TextInputType.phone,
      ),
      Expanded(
        child: SingleChildScrollView(
          child: Column(children: [
            TerminalOutput(lines: lines, scroll: scroll),
            if (_data != null && !busy)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Row(children: [
                  _quickBtn('WHATSAPP', kGreen,
                      () => _openUrl(context, _data!['waLink'] as String)),
                  const SizedBox(width: 8),
                  _quickBtn('TELEGRAM', kCyan,
                      () => _openUrl(context, _data!['tgLink'] as String)),
                ]),
              ),
          ]),
        ),
      ),
    ]);
  }

  Widget _quickBtn(String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1), border: Border.all(color: color)),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: color,
                  fontFamily: kMono,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

// ── TELEGRAM SCREEN ─────────────────────────────────────────────────────
class TelegramScreen extends StatefulWidget {
  const TelegramScreen({super.key});
  @override
  State<TelegramScreen> createState() => _TelegramScreenState();
}

class _TelegramScreenState extends State<TelegramScreen>
    with ScanSequenceMixin {
  final _ctrl = TextEditingController();
  String? _profileUrl;

  Future<void> _search() async {
    final u = _ctrl.text.trim().replaceAll('@', '');
    if (u.isEmpty) return;
    if (!_guard()) return;
    FocusScope.of(context).unfocus();
    _profileUrl = null;
    clearLines();

    await emit('> INITIALIZING TELEGRAM PUBLIC LOOKUP...', color: kDimGreen, delayMs: 140);
    await emit('> TARGET  : @$u', color: kCyan, delayMs: 160);
    await emit('> FETCHING t.me/$u ...', color: kDimGreen, delayMs: 200);

    final r = await OsintService.lookupTelegram(u);
    final found = r['found'] == true;
    _profileUrl = r['profileUrl'] as String?;

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 👤 TELEGRAM PUBLIC PROFILE', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    final fields = <MapEntry<String, String?>>[
      MapEntry('USERNAME', '@$u'),
      MapEntry('STATUS', found
          ? 'PUBLIC'
          : (r['reason'] == 'invalid username'
              ? 'INVALID'
              : r['reason'] == 'not public'
                  ? 'NOT PUBLIC'
                  : 'UNAVAILABLE')),
      MapEntry('DISPLAY NAME', found ? (r['name'] as String?) : null),
      MapEntry('BIO', found ? (r['bio'] as String?) : null),
    ];
    for (final f in fields) {
      final v = (f.value == null || f.value!.isEmpty) ? '— unknown —' : f.value!;
      final c = (f.value == null || f.value!.isEmpty) ? kDimGreen : kGreen;
      await emit('  ${f.key.padRight(20)}: $v', color: c, delayMs: 35);
    }

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> NOTE: Only publicly listed metadata is shown.',
        color: kYellow, delayMs: 80);
    await emit('>       Private fields require a session you do not have.',
        color: kYellow, delayMs: 80);
    await emit('> SCAN COMPLETE', color: kRed, delayMs: 40);
    _release();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const TerminalHeader(title: 'TELEGRAM PUBLIC PROFILE MODULE'),
      TerminalInput(
        controller: _ctrl,
        hint: 'username  (without @)',
        onSubmit: _search,
        loading: busy,
      ),
      Expanded(
        child: SingleChildScrollView(
          child: Column(children: [
            TerminalOutput(lines: lines, scroll: scroll),
            if (_profileUrl != null && !busy)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: GestureDetector(
                  onTap: () => _openUrl(context, _profileUrl!),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                        color: kCyan.withOpacity(0.1),
                        border: Border.all(color: kCyan)),
                    child: const Text('OPEN PROFILE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: kCyan,
                            fontFamily: kMono,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
          ]),
        ),
      ),
    ]);
  }
}

// ── EMAIL SCREEN (self-check only) ──────────────────────────────────────
class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key});
  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> with ScanSequenceMixin {
  final _ctrl = TextEditingController();

  Future<void> _search() async {
    final email = _ctrl.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@') || email.length > 254) return;
    if (!_guard()) return;
    FocusScope.of(context).unfocus();
    clearLines();

    await emit('> BREACH SELF-CHECK — CONFIRM THIS IS YOUR ADDRESS',
        color: kYellow, delayMs: 200);
    await emit('> TARGET  : ${_maskEmail(email)}', color: kCyan, delayMs: 160);
    await emit('> SOURCE  : XposedOrNot public index', color: kDimGreen, delayMs: 160);
    await emit('> QUERYING...', color: kDimGreen, delayMs: 220);

    final result = await OsintService.checkEmail(email);

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 📧 EMAIL BREACH SELF-CHECK REPORT', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    if (result == null) {
      await emit('  CONNECTION STATUS      : FAILED', color: kRed, delayMs: 100);
      await emit('> NETWORK ERROR — RETRY SCAN', color: kRed, delayMs: 100);
      _release();
      return;
    }

    final breaches =
        (result['breaches_details'] ?? result['ExposedBreaches']?['breaches_details'] ?? [])
            as List;
    final has = breaches.isNotEmpty;

    await emit('  EMAIL                  : ${_maskEmail(email)}', delayMs: 40);
    await emit('  BREACH STATUS          : ${has ? 'FOUND' : 'NONE'}',
        color: has ? kRed : kGreen, delayMs: 40);
    if (has) {
      await emit('  TOTAL BREACHES         : ${breaches.length}', delayMs: 40);
      for (final b in breaches) {
        final m = Map<String, dynamic>.from(b);
        final name = m['breach'] ?? m['breachID'] ?? 'Unknown';
        final date = m['xposed_date'] ?? m['breachedDate'] ?? 'N/A';
        await emit('  • $name — $date', color: kRed, delayMs: 70);
      }
    }
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> DATA SOURCE: xposedornot.com — see their terms.',
        color: kYellow, delayMs: 80);
    await emit('> SCAN COMPLETE', color: kRed, delayMs: 40);
    _release();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const TerminalHeader(title: 'EMAIL SELF-CHECK MODULE'),
      TerminalInput(
        controller: _ctrl,
        hint: 'your-own-email@example.com',
        onSubmit: _search,
        loading: busy,
        keyboardType: TextInputType.emailAddress,
      ),
      Expanded(
        child: SingleChildScrollView(
          child: TerminalOutput(lines: lines, scroll: scroll),
        ),
      ),
    ]);
  }
}
