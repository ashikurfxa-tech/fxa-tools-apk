import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// ═══════════════════════════════════════════════════════════
//  COLORS
// ═══════════════════════════════════════════════════════════
const Color kBlack    = Color(0xFF000000);
const Color kGreen    = Color(0xFF00FF41);
const Color kDimGreen = Color(0xFF00651F);
const Color kRed      = Color(0xFFFF0033);
const Color kCyan     = Color(0xFF00E5FF);
const Color kYellow   = Color(0xFFFFE600);
const Color kPanel    = Color(0xCC000800);
const Color kBorder   = Color(0x5500FF41);
const String kMono    = 'monospace';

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
      title: 'FXA DARK BD',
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
//  DENSER SCROLLING MATRIX RAIN
// ═══════════════════════════════════════════════════════════
class MatrixRain extends StatefulWidget {
  const MatrixRain({super.key});
  @override
  State<MatrixRain> createState() => _MatrixRainState();
}

class _MatrixRainState extends State<MatrixRain>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final List<double> _drops = [];
  final List<int> _colorSeed = [];
  final List<int> _glyphSeed = [];
  final Random _rnd = Random();
  static const String _chars =
      'ｦｧｨｩｫｬｭｮｯｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿABCDEF0123456789@#\$%&*+=<>';
  // Denser: smaller font size => more columns per screen width
  static const double _fontSize = 8;
  // Longer trail per column for a thicker "falling code" look
  static const int _trailLen = 7;
  static const List<Color> _palette = [
    kGreen, kGreen, kGreen, kGreen, kCyan, kRed, kYellow, Colors.white,
  ];

  int _cols = 0;
  Size _size = Size.zero;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    if (elapsed - _last < const Duration(milliseconds: 32)) return;
    _last = elapsed;
    if (!mounted) return;
    for (var i = 0; i < _drops.length; i++) {
      _drops[i] += 2.0; // faster fall for denser streaming effect
      _glyphSeed[i] = (_glyphSeed[i] + 1) % _chars.length;
      if (_drops[i] * _fontSize > _size.height && _rnd.nextDouble() > 0.92) {
        _drops[i] = 0;
        _colorSeed[i] = _rnd.nextInt(_palette.length);
      }
    }
    setState(() {});
  }

  void _resize(Size s) {
    if (s == _size) return;
    _size = s;
    _cols = (s.width / _fontSize).floor() + 6;
    _drops
      ..clear()
      ..addAll(List.generate(_cols, (_) => _rnd.nextDouble() * 40));
    _colorSeed
      ..clear()
      ..addAll(List.generate(_cols, (_) => _rnd.nextInt(_palette.length)));
    _glyphSeed
      ..clear()
      ..addAll(List.generate(_cols, (_) => _rnd.nextInt(_chars.length)));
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
          painter: _MatrixPainter(_drops, _colorSeed, _glyphSeed, _palette,
              _chars, _fontSize, _trailLen, _rnd),
        );
      }),
    );
  }
}

class _MatrixPainter extends CustomPainter {
  final List<double> drops;
  final List<int> colorSeed;
  final List<int> glyphSeed;
  final List<Color> palette;
  final String chars;
  final double fontSize;
  final int trailLen;
  final Random rnd;

  _MatrixPainter(this.drops, this.colorSeed, this.glyphSeed, this.palette,
      this.chars, this.fontSize, this.trailLen, this.rnd);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = kBlack,
    );
    for (var i = 0; i < drops.length; i++) {
      for (var k = 0; k < trailLen; k++) {
        final y = (drops[i] - k) * fontSize;
        if (y < 0 || y > size.height) continue;
        final chIdx = (glyphSeed[i] + k) % chars.length;
        final ch = chars[chIdx];
        final color = palette[colorSeed[i] % palette.length];
        final fade = (1 - (k / trailLen)).clamp(0.0, 1.0);
        final style = TextStyle(
          color: color.withOpacity(k == 0 ? 0.95 : fade * 0.45),
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          fontFamily: kMono,
          shadows: k == 0
              ? [Shadow(color: color.withOpacity(0.9), blurRadius: 5)]
              : null,
        );
        final tp = TextPainter(
          text: TextSpan(text: ch, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(i * fontSize, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MatrixPainter old) => true;
}

// ═══════════════════════════════════════════════════════════
//  SCANLINE OVERLAY — thin, sharp laser sweep
// ═══════════════════════════════════════════════════════════
class ScanlineOverlay extends StatefulWidget {
  const ScanlineOverlay({super.key});
  @override
  State<ScanlineOverlay> createState() => _ScanlineOverlayState();
}

class _ScanlineOverlayState extends State<ScanlineOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          return CustomPaint(
            size: Size.infinite,
            painter: _ScanlinePainter(_ctrl.value),
          );
        },
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final double progress;
  _ScanlinePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.black.withOpacity(0.06);
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), p);
    }
    final y = size.height * progress;
    // Narrow, restrained glow — "laser" rather than broad band
    final glow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          kCyan.withOpacity(0.0),
          kCyan.withOpacity(0.16),
          kCyan.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, y - 4, size.width, 8));
    canvas.drawRect(Rect.fromLTWH(0, y - 4, size.width, 8), glow);
    // Crisp hairline core
    final core = Paint()
      ..color = kCyan.withOpacity(1.0)
      ..isAntiAlias = true;
    canvas.drawRect(Rect.fromLTWH(0, y - 0.4, size.width, 0.8), core);
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter old) => old.progress != progress;
}

// ═══════════════════════════════════════════════════════════
//  MAIN SCREEN
// ═══════════════════════════════════════════════════════════
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  final List<_TabDef> _tabs = const [
    _TabDef('PHONE', Icons.phone_android_rounded, PhoneScreen()),
    _TabDef('TELEGRAM', Icons.send_rounded, TelegramScreen()),
    _TabDef('EMAIL', Icons.alternate_email_rounded, EmailScreen()),
    _TabDef('HACK', Icons.terminal_rounded, HackTerminalScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: Stack(
        children: [
          const Positioned.fill(child: MatrixRain()),
          const Positioned.fill(child: ScanlineOverlay()),
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: _tabs[_idx].screen,
            ),
          ),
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
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_tabs[i].icon,
                            color: sel ? kGreen : kDimGreen, size: 21),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _tabs[i].label,
                            maxLines: 1,
                            style: TextStyle(
                              color: sel ? kGreen : kDimGreen,
                              fontSize: 9.5,
                              fontFamily: kMono,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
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
  const _TabDef(this.label, this.icon, this.screen);
}

// ═══════════════════════════════════════════════════════════
//  TERMINAL HEADER
// ═══════════════════════════════════════════════════════════
class TerminalHeader extends StatefulWidget {
  final String title;
  const TerminalHeader({super.key, required this.title});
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
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }
  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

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
              Text(
                'FXA DARK BD',
                style: TextStyle(
                  color: kGreen,
                  fontFamily: kMono,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(color: kGreen.withOpacity(0.7), blurRadius: 8),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'OSINT INTELLIGENCE PLATFORM',
            style: TextStyle(
              color: kDimGreen,
              fontSize: 9,
              letterSpacing: 3,
              fontFamily: kMono,
            ),
          ),
          const SizedBox(height: 8),
          FadeTransition(
            opacity: _blink,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: kRed),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text(
                '⚡ RESTRICTED ACCESS ⚡',
                style: TextStyle(
                  color: kRed,
                  fontSize: 9,
                  letterSpacing: 2,
                  fontFamily: kMono,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '[ ${widget.title} ]',
            style: const TextStyle(
              color: kCyan,
              fontSize: 12,
              fontFamily: kMono,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  TERMINAL INPUT
// ═══════════════════════════════════════════════════════════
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
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        children: [
          const Text(
            '>',
            style: TextStyle(
              color: kGreen,
              fontFamily: kMono,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(
                color: kGreen,
                fontFamily: kMono,
                fontSize: 14,
              ),
              cursorColor: kGreen,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hint,
                hintStyle: TextStyle(
                  color: kDimGreen.withOpacity(0.7),
                  fontFamily: kMono,
                  fontSize: 12,
                ),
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
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kGreen,
                      ),
                    )
                  : const Text(
                      'SCAN',
                      style: TextStyle(
                        color: kGreen,
                        fontFamily: kMono,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  TERMINAL OUTPUT
// ═══════════════════════════════════════════════════════════
class TermLine {
  final String text;
  final Color color;
  const TermLine(this.text, this.color);
}

class TerminalOutput extends StatelessWidget {
  final ValueNotifier<List<TermLine>> lines;
  final ScrollController scroll;
  const TerminalOutput({
    super.key,
    required this.lines,
    required this.scroll,
  });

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
      child: ValueListenableBuilder<List<TermLine>>(
        valueListenable: lines,
        builder: (_, list, __) {
          if (list.isEmpty) {
            return const Text(
              '▸ AWAITING INPUT...',
              style: TextStyle(
                color: kDimGreen,
                fontFamily: kMono,
                fontSize: 12,
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: list.map((l) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: RichText(
                  text: TextSpan(
                    text: l.text,
                    style: TextStyle(
                      color: l.color,
                      fontFamily: kMono,
                      fontSize: 12,
                      height: 1.5,
                    ),
                    children: const [
                      TextSpan(
                        text: ' ▌',
                        style: TextStyle(color: kGreen, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SCAN SEQUENCE MIXIN — typewriter-style progressive reveal
// ═══════════════════════════════════════════════════════════
mixin ScanSequenceMixin<T extends StatefulWidget> on State<T> {
  final ValueNotifier<List<TermLine>> lines = ValueNotifier([]);
  final ScrollController scroll = ScrollController();
  bool _busy = false;
  DateTime _lastScan = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _cooldown = Duration(milliseconds: 1500);
  final Random _rnd = Random();

  bool get busy => _busy;

  bool _guard() {
    if (_busy) return false;
    if (DateTime.now().difference(_lastScan) < _cooldown) return false;
    _busy = true;
    _lastScan = DateTime.now();
    if (mounted) setState(() {});
    return true;
  }

  void _release() {
    _busy = false;
    if (mounted) setState(() {});
  }

  void clearLines() => lines.value = [];

  /// Reveals [text] as a typewriter / decode animation, one chunk at a
  /// time, then pauses [delayMs] before the next line begins. [stepMs]
  /// controls the speed of the per-chunk reveal within this line.
  Future<void> emit(
    String text, {
    Color color = kGreen,
    int delayMs = 110,
    int stepMs = 9,
  }) async {
    if (!mounted) return;

    final list = List<TermLine>.from(lines.value)..add(TermLine('', color));
    final idx = list.length - 1;
    lines.value = list;

    final total = text.length;
    if (total == 0) {
      if (delayMs > 0) await Future.delayed(Duration(milliseconds: delayMs));
      return;
    }

    // Chunk size scales with length so long lines don't crawl forever
    final chunk = total <= 20 ? 1 : (total / 16).ceil().clamp(1, 5);
    var shown = 0;

    while (shown < total) {
      if (!mounted) return;
      shown = (shown + chunk).clamp(0, total);
      final updated = List<TermLine>.from(lines.value);
      if (idx < updated.length) {
        updated[idx] = TermLine(text.substring(0, shown), color);
        lines.value = updated;
      }
      if (shown < total) {
        await Future.delayed(Duration(milliseconds: stepMs));
      }
    }

    if (delayMs > 0) await Future.delayed(Duration(milliseconds: delayMs));
  }

  /// A fast flicker of pseudo-hex tokens to simulate active decoding.
  Future<void> emitCodeBurst({int count = 6}) async {
    const hex = '0123456789ABCDEF';
    for (var i = 0; i < count; i++) {
      final buf = StringBuffer();
      for (var j = 0; j < 24; j++) {
        buf.write(hex[_rnd.nextInt(hex.length)]);
      }
      await emit('  0x${buf.toString()}',
          color: kDimGreen, delayMs: 30, stepMs: 4);
    }
  }

  Future<void> emitField(
    String label,
    String? value, {
    String? unavailableReason,
    int delayMs = 120,
  }) async {
    final found = value != null && value.trim().isNotEmpty && value != '—';
    final mark = found ? '✓' : '✗';
    final color = found ? kGreen : kRed;
    final shown = found ? value : (unavailableReason ?? 'NOT FOUND');
    final padded = label.padRight(22);
    await emit('  $mark $padded: $shown', color: color, delayMs: delayMs);
  }

  @override
  void dispose() {
    lines.dispose();
    scroll.dispose();
    super.dispose();
  }
}

// ═══════════════════════════════════════════════════════════
//  HELPERS
// ═══════════════════════════════════════════════════════════
Future<void> _openUrl(BuildContext ctx, String url) async {
  try {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (_) {
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(content: Text('No browser available')),
      );
    }
  }
}

const Map<String, String> kCountryByPrefix = {
  '+880': 'Bangladesh',
  '+91': 'India',
  '+92': 'Pakistan',
  '+93': 'Afghanistan',
  '+94': 'Sri Lanka',
  '+95': 'Myanmar',
  '+60': 'Malaysia',
  '+62': 'Indonesia',
  '+63': 'Philippines',
  '+65': 'Singapore',
  '+66': 'Thailand',
  '+84': 'Vietnam',
  '+86': 'China',
  '+81': 'Japan',
  '+82': 'South Korea',
  '+44': 'United Kingdom',
  '+1': 'United States / Canada',
  '+61': 'Australia',
  '+49': 'Germany',
  '+33': 'France',
  '+39': 'Italy',
  '+34': 'Spain',
  '+7': 'Russia / Kazakhstan',
  '+971': 'United Arab Emirates',
  '+966': 'Saudi Arabia',
  '+974': 'Qatar',
  '+968': 'Oman',
  '+965': 'Kuwait',
  '+973': 'Bahrain',
  '+20': 'Egypt',
  '+27': 'South Africa',
  '+90': 'Turkey',
  '+98': 'Iran',
  '+55': 'Brazil',
  '+52': 'Mexico',
};

String? _countryFor(String intl) {
  final match = RegExp(r'^\+\d{1,3}').firstMatch(intl);
  if (match == null) return null;
  final p = match.group(0)!;
  if (kCountryByPrefix.containsKey(p)) return kCountryByPrefix[p];
  for (final entry in kCountryByPrefix.entries) {
    if (p.startsWith(entry.key)) return entry.value;
  }
  return null;
}

// ═══════════════════════════════════════════════════════════
//  OSINT SERVICE
// ═══════════════════════════════════════════════════════════
class OsintService {
  static const Map<String, List<String>> _opsBD = {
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
    final op = _opsBD[prefix];
    final intl = n.startsWith('0') ? '+880${n.substring(1)}' : '+$n';
    final country = isBD ? 'Bangladesh' : _countryFor(intl);
    final valid = isBD && op != null;
    return {
      'raw': raw,
      'normalized': n,
      'intl': intl,
      'isBD': isBD,
      'country': country,
      'operator': op?[0],
      'mnc': op?[1],
      'valid': valid,
      'waLink': 'https://wa.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
      'tgLink': 'https://t.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
    };
  }

  static Future<Map<String, dynamic>> lookupTelegram(String username) async {
    final u = username.replaceAll('@', '').trim();
    if (u.isEmpty ||
        u.length > 64 ||
        !RegExp(r'^[A-Za-z0-9_]+$').hasMatch(u)) {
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
      final n = RegExp(
        r'<div class="tgme_page_title"[^>]*>.*?<span[^>]*>(.*?)</span>',
        dotAll: true,
      ).firstMatch(html);
      if (n != null) {
        name = n.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
      }
      String bio = '';
      final b = RegExp(
        r'<div class="tgme_page_description"[^>]*>(.*?)</div>',
        dotAll: true,
      ).firstMatch(html);
      if (b != null) {
        bio = b.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
      }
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

  static Future<Map<String, dynamic>?> checkEmail(String email) async {
    final enc = Uri.encodeComponent(email);
    final url = 'https://api.xposedornot.com/v1/check-email/$enc';
    try {
      final r = await http
          .get(Uri.parse(url), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        return jsonDecode(r.body) as Map<String, dynamic>;
      }
      if (r.statusCode == 404) return {'breaches_details': []};
    } catch (_) {}
    return null;
  }

  // ─────────────────────────────────────────────────────────
  //  PUBLIC ACCOUNT DISCOVERY (by email)
  //  Gravatar is keyed directly by the email's hash — a genuine
  //  match. GitHub / Reddit / HackerNews are matched by a
  //  *guessed* username derived from the email's local-part,
  //  so those are flagged as unverified guesses, not confirmed.
  // ─────────────────────────────────────────────────────────

  static Future<List<Map<String, String>>> findPublicAccounts(
    String email,
    String localPart,
  ) async {
    final results = <Map<String, String>>[];

    final candidates = <String>{
      localPart,
      localPart.replaceAll(RegExp(r'[._+\-]'), ''),
      localPart.split(RegExp(r'[._+\-]')).first,
    }.where((s) => s.length >= 3).toList();

    final guessUsername = candidates.isNotEmpty ? candidates.first : localPart;

    final checks = await Future.wait([
      _checkGravatar(email),
      _checkGithub(guessUsername),
      _checkReddit(guessUsername),
      _checkHackerNews(guessUsername),
    ]);

    for (final c in checks) {
      if (c != null) results.add(c);
    }
    return results;
  }

  static Future<Map<String, String>?> _checkGravatar(String email) async {
    try {
      final hash =
          md5.convert(utf8.encode(email.trim().toLowerCase())).toString();
      final url = 'https://www.gravatar.com/$hash.json';
      final r =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 7));
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        final entries = data['entry'] as List?;
        if (entries != null && entries.isNotEmpty) {
          final e = entries.first as Map<String, dynamic>;
          final uname =
              (e['preferredUsername'] ?? hash.substring(0, 8)).toString();
          return {
            'platform': 'Gravatar',
            'url': 'https://gravatar.com/$uname',
            'info': (e['displayName'] ?? '').toString(),
            'note': 'confirmed — keyed directly by this email',
          };
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, String>?> _checkGithub(String username) async {
    try {
      final r = await http
          .get(
            Uri.parse('https://api.github.com/users/$username'),
            headers: {'Accept': 'application/vnd.github.v3+json'},
          )
          .timeout(const Duration(seconds: 7));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        return {
          'platform': 'GitHub',
          'url': 'https://github.com/$username',
          'info': '${d['public_repos'] ?? 0} repos · ${d['followers'] ?? 0} followers',
          'note': 'guessed username — verify manually',
        };
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, String>?> _checkReddit(String username) async {
    try {
      final r = await http
          .get(
            Uri.parse('https://www.reddit.com/user/$username/about.json'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 7));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        if (d['data'] != null) {
          final karma = d['data']['total_karma'] ?? 0;
          return {
            'platform': 'Reddit',
            'url': 'https://reddit.com/u/$username',
            'info': 'karma: $karma',
            'note': 'guessed username — verify manually',
          };
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, String>?> _checkHackerNews(String username) async {
    try {
      final r = await http
          .get(Uri.parse(
              'https://hacker-news.firebaseio.com/v0/user/$username.json'))
          .timeout(const Duration(seconds: 7));
      if (r.statusCode == 200 && r.body.trim() != 'null') {
        return {
          'platform': 'Hacker News',
          'url': 'https://news.ycombinator.com/user?id=$username',
          'info': '',
          'note': 'guessed username — verify manually',
        };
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

  Future<void> _search() async {
    final raw = _ctrl.text.trim();
    if (raw.isEmpty) return;
    if (!_guard()) return;
    FocusScope.of(context).unfocus();
    clearLines();

    await emit('> INITIALIZING PHONE SCAN ENGINE...', color: kDimGreen, delayMs: 140);
    await emit('> TARGET  : $raw', color: kCyan, delayMs: 160);
    await emit('> PARSING NUMBER STRUCTURE...', color: kDimGreen, delayMs: 160);
    await emitCodeBurst();

    final d = OsintService.parsePhone(raw);
    _data = d;

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 📱 PHONE INTELLIGENCE REPORT', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    await emitField('NUMBER (E164)', d['intl'] as String?);
    await emitField('LOCAL FORMAT', d['normalized'] as String?);
    await emitField('COUNTRY OF ORIGIN', d['country'] as String?, unavailableReason: 'UNKNOWN PREFIX');
    await emitField('OPERATOR', d['operator'] as String?, unavailableReason: 'NOT PUBLIC');
    await emitField('MNC', d['mnc'] as String?, unavailableReason: 'NOT PUBLIC');
    await emitField('LINE TYPE', d['isBD'] == true ? 'Mobile (GSM)' : null, unavailableReason: 'UNKNOWN');
    await emitField('VALIDITY', d['valid'] == true ? 'WELL-FORMED' : 'INVALID');
    await emitField('OWNER NAME', null, unavailableReason: 'NOT PUBLIC — REQUIRES CARRIER ACCESS');
    await emitField('REGISTERED ADDRESS', null, unavailableReason: 'NOT PUBLIC — REQUIRES CARRIER ACCESS');
    await emitField('NID / ID LINK', null, unavailableReason: 'NOT PUBLIC — REQUIRES GOV ACCESS');
    await emitField('WHATSAPP LINK', d['waLink'] as String?);
    await emitField('TELEGRAM LINK', d['tgLink'] as String?);

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> SCAN COMPLETE ☠', color: kRed, delayMs: 40);
    _release();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TerminalHeader(title: 'PHONE LOOKUP MODULE'),
        TerminalInput(
          controller: _ctrl,
          hint: '01712345678  or  +8801712345678',
          onSubmit: _search,
          loading: busy,
          keyboardType: TextInputType.phone,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                TerminalOutput(lines: lines, scroll: scroll),
                if (_data != null && !busy)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Row(
                      children: [
                        _quickBtn('WHATSAPP', kGreen,
                            () => _openUrl(context, _data!['waLink'] as String)),
                        const SizedBox(width: 8),
                        _quickBtn('TELEGRAM', kCyan,
                            () => _openUrl(context, _data!['tgLink'] as String)),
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
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            border: Border.all(color: color),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontFamily: kMono,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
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

    await emit('> INITIALIZING TELEGRAM SCAN...', color: kDimGreen, delayMs: 140);
    await emit('> TARGET  : @$u', color: kCyan, delayMs: 160);
    await emit('> CONNECTING TO t.me NODE...', color: kDimGreen, delayMs: 200);
    await emitCodeBurst();

    final r = await OsintService.lookupTelegram(u);
    final found = r['found'] == true;
    _profileUrl = r['profileUrl'] as String?;

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 👤 TELEGRAM PUBLIC PROFILE', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    await emitField('USERNAME', '@$u');
    await emitField(
      'PUBLIC PROFILE',
      found ? 'YES' : null,
      unavailableReason: r['reason'] == 'invalid username'
          ? 'INVALID USERNAME'
          : r['reason'] == 'not public'
              ? 'NOT PUBLIC'
              : 'UNAVAILABLE',
    );
    await emitField('DISPLAY NAME', found ? r['name'] as String? : null);
    await emitField('BIO / ABOUT', found ? r['bio'] as String? : null);
    await emitField('PHONE NUMBER', null, unavailableReason: 'NOT PUBLIC — API DOES NOT EXPOSE');
    await emitField('USER ID', null, unavailableReason: 'NOT PUBLIC — REQUIRES SESSION');

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> SCAN COMPLETE ☠', color: kRed, delayMs: 40);
    _release();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TerminalHeader(title: 'TELEGRAM LOOKUP MODULE'),
        TerminalInput(
          controller: _ctrl,
          hint: 'username  (without @)',
          onSubmit: _search,
          loading: busy,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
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
                          border: Border.all(color: kCyan),
                        ),
                        child: const Text(
                          'OPEN PROFILE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: kCyan,
                            fontFamily: kMono,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

  Future<void> _search() async {
    final email = _ctrl.text.trim();
    if (email.isEmpty || !email.contains('@') || email.length > 254) return;
    if (!_guard()) return;
    FocusScope.of(context).unfocus();
    clearLines();

    await emit('> INITIALIZING BREACH SCAN ENGINE...', color: kDimGreen, delayMs: 140);
    await emit('> TARGET  : $email', color: kCyan, delayMs: 160);
    await emit('> SOURCE  : XposedOrNot Breach Index', color: kDimGreen, delayMs: 160);
    await emit('> QUERYING DATABASE...', color: kDimGreen, delayMs: 200);
    await emitCodeBurst(count: 8);

    final result = await OsintService.checkEmail(email);

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 📧 EMAIL PUBLIC EXPOSURE REPORT', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    if (result == null) {
      await emitField('CONNECTION', null, unavailableReason: 'FAILED');
      await emit('> NETWORK ERROR — RETRY SCAN', color: kRed, delayMs: 100);
      _release();
      return;
    }

    final breaches = (result['breaches_details'] ??
            result['ExposedBreaches']?['breaches_details'] ??
            []) as List;
    final has = breaches.isNotEmpty;

    await emitField('EMAIL', email);
    await emitField('BREACH STATUS', has ? 'COMPROMISED' : 'CLEAN');
    await emitField('TOTAL BREACHES', has ? breaches.length.toString() : '0');

    if (has) {
      await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
          color: kDimGreen, delayMs: 40);
      await emit('> 🔎 PUBLIC PLATFORM LINKS (from breach index)',
          color: kCyan, delayMs: 100);
      await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
          color: kDimGreen, delayMs: 40);
      for (final b in breaches) {
        final m = Map<String, dynamic>.from(b);
        final name = (m['breach'] ?? m['breachID'] ?? 'Unknown').toString();
        final date = (m['xposed_date'] ?? m['breachedDate'] ?? 'N/A').toString();
        final rec = (m['xposed_records'] ?? m['exposedRecords'] ?? 0).toString();
        final details =
            (m['details'] ?? m['xposed_data'] ?? '').toString();
        final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
        final link = 'https://xposedornot.com/breach/$slug';
        await emit('  ✓ $name', color: kGreen, delayMs: 110, stepMs: 8);
        await emit('      date   : $date', color: kDimGreen, delayMs: 50, stepMs: 6);
        await emit('      records: $rec', color: kDimGreen, delayMs: 50, stepMs: 6);
        if (details.isNotEmpty) {
          await emit('      exposed: $details', color: kDimGreen, delayMs: 50, stepMs: 6);
        }
        await emit('      link   : $link', color: kCyan, delayMs: 70, stepMs: 6);
      }
    }

    // ── Public account discovery (by email) ─────────────────
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 🌐 SCANNING LINKED PUBLIC ACCOUNTS...', color: kDimGreen, delayMs: 160);
    await emitCodeBurst(count: 5);

    final localPart = email.split('@').first;
    final accounts = await OsintService.findPublicAccounts(email, localPart);

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> 🌐 PUBLIC ACCOUNT DISCOVERY', color: kCyan, delayMs: 100);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);

    if (accounts.isEmpty) {
      await emitField('LINKED PUBLIC ACCOUNTS', null,
          unavailableReason: 'NONE DETECTED VIA FREE OSINT APIs');
    } else {
      for (final acc in accounts) {
        await emit('  ✓ ${acc['platform']}', color: kGreen, delayMs: 100, stepMs: 8);
        await emit('      link: ${acc['url']}', color: kCyan, delayMs: 60, stepMs: 6);
        final info = acc['info'] ?? '';
        if (info.isNotEmpty) {
          await emit('      info: $info', color: kDimGreen, delayMs: 50, stepMs: 6);
        }
        final note = acc['note'] ?? '';
        if (note.isNotEmpty) {
          await emit('      note: $note', color: kYellow, delayMs: 60, stepMs: 6);
        }
      }
    }

    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> NOTE: Full platform coverage requires enterprise',
        color: kDimGreen, delayMs: 20, stepMs: 5);
    await emit('>       OSINT backend (Sherlock/Holehe-class tooling)',
        color: kDimGreen, delayMs: 60, stepMs: 5);
    await emit('> ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━', color: kDimGreen, delayMs: 40);
    await emit('> SCAN COMPLETE ☠', color: kRed, delayMs: 40);
    _release();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TerminalHeader(title: 'EMAIL BREACH MODULE'),
        TerminalInput(
          controller: _ctrl,
          hint: 'user@example.com',
          onSubmit: _search,
          loading: busy,
          keyboardType: TextInputType.emailAddress,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: TerminalOutput(lines: lines, scroll: scroll),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  HACK TERMINAL — gamified simulated breach console
//  (Entirely client-side / fictional game state — no real
//  network targets are contacted by anything in this screen.)
// ═══════════════════════════════════════════════════════════

class TargetSystem {
  final String id;
  final String name;
  final IconData icon;
  final String lockedLabel;
  final String hackedLabel;
  bool hacked;
  TargetSystem({
    required this.id,
    required this.name,
    required this.icon,
    required this.lockedLabel,
    required this.hackedLabel,
    this.hacked = false,
  });
}

List<TargetSystem> _defaultTargetSystems() => [
      TargetSystem(
        id: 'firewall',
        name: 'FIREWALL',
        icon: Icons.local_fire_department_rounded,
        lockedLabel: 'PROTECTED',
        hackedLabel: 'BREACHED',
      ),
      TargetSystem(
        id: 'database',
        name: 'DATABASE',
        icon: Icons.storage_rounded,
        lockedLabel: 'ENCRYPTED',
        hackedLabel: 'DECRYPTED',
      ),
      TargetSystem(
        id: 'server',
        name: 'SERVER',
        icon: Icons.dns_rounded,
        lockedLabel: 'ONLINE',
        hackedLabel: 'COMPROMISED',
      ),
      TargetSystem(
        id: 'admin',
        name: 'ADMIN',
        icon: Icons.person_rounded,
        lockedLabel: 'SECURED',
        hackedLabel: 'OVERRIDDEN',
      ),
      TargetSystem(
        id: 'network',
        name: 'NETWORK',
        icon: Icons.hub_rounded,
        lockedLabel: 'MONITORED',
        hackedLabel: 'BYPASSED',
      ),
      TargetSystem(
        id: 'vault',
        name: 'VAULT',
        icon: Icons.inventory_2_rounded,
        lockedLabel: 'LOCKED',
        hackedLabel: 'UNLOCKED',
      ),
    ];

class HackTerminalScreen extends StatefulWidget {
  const HackTerminalScreen({super.key});
  @override
  State<HackTerminalScreen> createState() => _HackTerminalScreenState();
}

class _HackTerminalScreenState extends State<HackTerminalScreen> {
  final List<TermLine> _log = [];
  final ScrollController _logScroll = ScrollController();
  final TextEditingController _cmdCtrl = TextEditingController();
  final Random _rnd = Random();

  late List<TargetSystem> _systems;
  int _systemsHacked = 0;
  int _hackingLevel = 1;
  int _reputation = 0;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _systems = _defaultTargetSystems();
    _printWelcome();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _logScroll.dispose();
    _cmdCtrl.dispose();
    super.dispose();
  }

  // ── Core helpers ─────────────────────────────────────────
  void _print(String text, Color color) {
    if (!mounted) return;
    setState(() {
      _log.add(TermLine(text, color));
      if (_log.length > 300) _log.removeAt(0);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScroll.hasClients) {
        _logScroll.animateTo(
          _logScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _printWelcome() {
    _print('System initialized...', kGreen);
    _print('Scanning for vulnerabilities...', kGreen);
    _print('Ready for infiltration!', kGreen);
    _print('Welcome to CyberHack Terminal!', kCyan);
    _print('Type "help" for commands, or tap a system to hack it.', kDimGreen);
  }

  Future<void> _burst({int count = 3}) async {
    const hex = '0123456789ABCDEF';
    for (var i = 0; i < count; i++) {
      final buf = StringBuffer();
      for (var j = 0; j < 20; j++) {
        buf.write(hex[_rnd.nextInt(hex.length)]);
      }
      _print('  0x${buf.toString()}', kDimGreen);
      await Future.delayed(const Duration(milliseconds: 55));
    }
  }

  void _ensureTimerRunning() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  String _fmtTime(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Actions ──────────────────────────────────────────────
  Future<void> _hackOne(TargetSystem sys, {bool silent = false}) async {
    _ensureTimerRunning();
    if (sys.hacked) {
      if (!silent) _print('> ${sys.name} ALREADY COMPROMISED', kYellow);
      return;
    }
    if (!silent) {
      _print('> TARGETING ${sys.name}...', kCyan);
      _print('> BYPASSING ${sys.lockedLabel}...', kDimGreen);
      await _burst(count: 3);
    }
    setState(() {
      sys.hacked = true;
      _systemsHacked++;
      _reputation += 10;
      if (_systemsHacked % 2 == 0) _hackingLevel++;
    });
    _print('> \u2713 ${sys.name} ${sys.hackedLabel}', kGreen);
  }

  Future<void> _startHack() async {
    if (_busy) return;
    setState(() => _busy = true);
    _ensureTimerRunning();
    _print('> \u2550\u2550\u2550 INITIATING FULL SYSTEM BREACH \u2550\u2550\u2550', kRed);
    for (final sys in _systems) {
      if (!sys.hacked) {
        await _hackOne(sys);
        await Future.delayed(const Duration(milliseconds: 250));
      }
    }
    _print('> \u2550\u2550\u2550 BREACH SEQUENCE COMPLETE \u2550\u2550\u2550', kRed);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _scanSystems() async {
    if (_busy) return;
    setState(() => _busy = true);
    _ensureTimerRunning();
    _print('> SCANNING ALL TARGET SYSTEMS...', kDimGreen);
    await _burst(count: 4);
    for (final sys in _systems) {
      final status = sys.hacked ? sys.hackedLabel : sys.lockedLabel;
      final color = sys.hacked ? kGreen : kRed;
      _print('  ${sys.hacked ? '\u2713' : '\u2717'} ${sys.name.padRight(10)}: $status', color);
      await Future.delayed(const Duration(milliseconds: 100));
    }
    _print('> SCAN COMPLETE', kCyan);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _deployVirus() async {
    if (_busy) return;
    setState(() => _busy = true);
    _ensureTimerRunning();
    _print('> DEPLOYING VIRUS PAYLOAD...', kRed);
    await _burst(count: 5);
    final targets = _systems.where((s) => !s.hacked).toList();
    if (targets.isEmpty) {
      _print('> ALL SYSTEMS ALREADY COMPROMISED', kYellow);
    } else {
      final victim = targets[_rnd.nextInt(targets.length)];
      await _hackOne(victim, silent: true);
      _print('> VIRUS SUCCESSFULLY INFECTED ${victim.name}', kGreen);
      _print('> \u2713 ${victim.name} ${victim.hackedLabel}', kGreen);
    }
    if (mounted) setState(() => _busy = false);
  }

  void _resetAll() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _systems = _defaultTargetSystems();
      _systemsHacked = 0;
      _hackingLevel = 1;
      _reputation = 0;
      _elapsed = Duration.zero;
      _busy = false;
      _log.clear();
    });
    _printWelcome();
  }

  void _handleCommand(String raw) {
    if (raw.trim().isEmpty) return;
    _print('hack@terminal:~\$ $raw', kGreen);
    final cmd = raw.trim().toLowerCase();
    _ensureTimerRunning();

    if (cmd == 'help') {
      _print('AVAILABLE COMMANDS:', kCyan);
      _print('  help            - show this list', kDimGreen);
      _print('  scan            - scan all target systems', kDimGreen);
      _print('  hack <system>   - hack one system', kDimGreen);
      _print('  deploy virus    - deploy virus payload', kDimGreen);
      _print('  status          - show current session stats', kDimGreen);
      _print('  clear           - clear the terminal', kDimGreen);
      _print('  reset           - reset entire session', kDimGreen);
    } else if (cmd == 'scan') {
      _scanSystems();
    } else if (cmd.startsWith('hack ')) {
      final target = cmd.substring(5).trim();
      TargetSystem? found;
      for (final s in _systems) {
        if (s.id == target || s.name.toLowerCase() == target) {
          found = s;
          break;
        }
      }
      if (found != null) {
        _hackOne(found);
      } else {
        _print('ERROR: unknown target "$target"', kRed);
        _print('valid targets: firewall, database, server, admin, network, vault', kDimGreen);
      }
    } else if (cmd == 'deploy virus' || cmd == 'virus') {
      _deployVirus();
    } else if (cmd == 'status') {
      _print('SYSTEMS HACKED : $_systemsHacked / ${_systems.length}', kCyan);
      _print('HACKING LEVEL  : $_hackingLevel', kCyan);
      _print('REPUTATION     : $_reputation', kCyan);
      _print('TIME ELAPSED   : ${_fmtTime(_elapsed)}', kCyan);
    } else if (cmd == 'clear') {
      setState(() => _log.clear());
    } else if (cmd == 'reset') {
      _resetAll();
    } else {
      _print('command not found: $raw', kRed);
    }
  }

  // ── UI pieces ────────────────────────────────────────────
  Widget _dot(Color c) => Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );

  Widget _header() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: kGreen, width: 1.4),
        borderRadius: BorderRadius.circular(4),
        boxShadow: [BoxShadow(color: kGreen.withOpacity(0.25), blurRadius: 14)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, color: kYellow, size: 20),
              const SizedBox(width: 8),
              Text(
                'CYBERHACK TERMINAL',
                style: TextStyle(
                  color: kGreen,
                  fontFamily: kMono,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  letterSpacing: 1,
                  shadows: [Shadow(color: kGreen.withOpacity(0.8), blurRadius: 8)],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.lock_rounded, color: kYellow, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Infiltrate \u2022 Exploit \u2022 Dominate',
            style: TextStyle(color: kDimGreen, fontFamily: kMono, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _terminalPanel() {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(3),
        color: Colors.black.withOpacity(0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('root@hackbox:~\$',
                  style: TextStyle(color: kGreen, fontFamily: kMono, fontSize: 11, fontWeight: FontWeight.bold)),
              const Spacer(),
              _dot(kRed), _dot(kYellow), _dot(kGreen),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Divider(color: kBorder, height: 1),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _logScroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _log
                    .map((l) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text(
                            l.text,
                            style: TextStyle(color: l.color, fontFamily: kMono, fontSize: 10.5, height: 1.4),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),
          const Divider(color: kBorder, height: 10),
          Row(
            children: [
              const Text('hack@terminal:~\$ ',
                  style: TextStyle(color: kGreen, fontFamily: kMono, fontSize: 10.5)),
              Expanded(
                child: TextField(
                  controller: _cmdCtrl,
                  style: const TextStyle(color: kGreen, fontFamily: kMono, fontSize: 11),
                  cursorColor: kGreen,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Enter command...',
                    hintStyle: TextStyle(color: kDimGreen, fontFamily: kMono, fontSize: 11),
                  ),
                  onSubmitted: (v) {
                    _handleCommand(v);
                    _cmdCtrl.clear();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _systemTile(TargetSystem sys) {
    final color = sys.hacked ? kGreen : kRed;
    return GestureDetector(
      onTap: _busy ? null : () => _hackOne(sys),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          border: Border.all(color: color.withOpacity(0.65)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(sys.icon, color: color, size: 18),
            const SizedBox(height: 5),
            Text(sys.name,
                style: TextStyle(color: color, fontFamily: kMono, fontSize: 9.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(
              sys.hacked ? sys.hackedLabel : sys.lockedLabel,
              style: TextStyle(color: color.withOpacity(0.85), fontFamily: kMono, fontSize: 8),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _targetsPanel() {
    final progress = _systemsHacked / _systems.length;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: kCyan.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TARGET SYSTEMS',
              style: TextStyle(color: kCyan, fontFamily: kMono, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: kDimGreen.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(kGreen),
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 0.95,
            children: _systems.map(_systemTile).toList(),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: _busy ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(_busy ? 0.05 : 0.14),
          border: Border.all(color: color.withOpacity(_busy ? 0.3 : 0.9)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(color: color, fontFamily: kMono, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, {Color color = kGreen}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(color: color, fontFamily: kMono, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: kDimGreen, fontFamily: kMono, fontSize: 9)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          _header(),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 640;
            final terminal = _terminalPanel();
            final targets = _targetsPanel();
            if (wide) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: terminal),
                    const SizedBox(width: 10),
                    Expanded(child: targets),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  terminal,
                  const SizedBox(height: 10),
                  targets,
                ],
              ),
            );
          }),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _actionButton('START HACK', Icons.flash_on_rounded, kGreen, _startHack),
                _actionButton('SCAN SYSTEMS', Icons.search_rounded, kCyan, _scanSystems),
                _actionButton('DEPLOY VIRUS', Icons.bug_report_rounded, kRed, _deployVirus),
                _actionButton('RESET', Icons.restart_alt_rounded, kYellow, _resetAll),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.3,
              children: [
                _statCard('$_systemsHacked', 'Systems Hacked'),
                _statCard('$_hackingLevel', 'Hacking Level', color: kCyan),
                _statCard('$_reputation', 'Reputation', color: kYellow),
                _statCard(_fmtTime(_elapsed), 'Time Elapsed', color: kRed),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
