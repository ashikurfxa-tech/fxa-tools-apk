import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

// ═══════════════════════════════════════════════════════════
//  THEME CONSTANTS
// ═══════════════════════════════════════════════════════════
const Color kBg       = Color(0xFF0A0514);
const Color kSurface  = Color(0xFF130A2E);
const Color kSurface2 = Color(0xFF1E0F3A);
const Color kBorder   = Color(0x40A855F7);
const Color kPrimary  = Color(0xFFA855F7);
const Color kPink     = Color(0xFFEC4899);
const Color kCyan     = Color(0xFF06B6D4);
const Color kSuccess  = Color(0xFF10B981);
const Color kDanger   = Color(0xFFEF4444);
const Color kWarning  = Color(0xFFF59E0B);
const Color kText     = Color(0xFFF1F5F9);
const Color kText2    = Color(0xFF94A3B8);
const Color kText3    = Color(0xFF64748B);

// ═══════════════════════════════════════════════════════════
//  ENTRY POINT
// ═══════════════════════════════════════════════════════════
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: kSurface, // fixed: was navigationBarColor
    ),
  );
  runApp(const FXAToolsApp());
}

class FXAToolsApp extends StatelessWidget {
  const FXAToolsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FXA Tools',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: kPrimary,
          secondary: kCyan,
          surface: kSurface,
          background: kBg,
        ),
        scaffoldBackgroundColor: kBg,
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kSurface2,
          hintStyle: const TextStyle(color: kText3, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x30FFFFFF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kPrimary, width: 2),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: kSurface,
          indicatorColor: kPrimary.withOpacity(0.18),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  MAIN SCREEN — BottomNavigationBar + 3 tabs
// ═══════════════════════════════════════════════════════════
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;

  final List<_TabDef> _tabs = const [
    _TabDef(label: 'Phone',    icon: Icons.phone_android_rounded,    screen: PhoneScreen()),
    _TabDef(label: 'Telegram', icon: Icons.send_rounded,             screen: TelegramScreen()),
    _TabDef(label: 'Email',    icon: Icons.alternate_email_rounded,  screen: EmailScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_idx].screen,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0x20FFFFFF), width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _idx,
          onDestinationSelected: (i) => setState(() => _idx = i),
          destinations: _tabs.map((t) => NavigationDestination(
            icon: Icon(t.icon, color: kText3),
            selectedIcon: Icon(t.icon, color: kPrimary),
            label: t.label,
          )).toList(),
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
//  SHARED WIDGETS
// ═══════════════════════════════════════════════════════════

/// Top app bar used by all three screens
class FXAAppBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  const FXAAppBar({super.key, required this.title, required this.subtitle, required this.icon, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20, right: 20, bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF1A0A3A), kSurface],
        ),
        border: Border(bottom: BorderSide(color: Color(0x20FFFFFF))),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [iconColor.withOpacity(0.3), iconColor.withOpacity(0.1)]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: iconColor.withOpacity(0.4)),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [kPrimary, kPink],
                ).createShader(b),
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
              ),
              Text(subtitle, style: const TextStyle(color: kText3, fontSize: 12)),
            ],
          ),
          const Spacer(),
          Text('MAFIA', style: TextStyle(color: kPrimary.withOpacity(0.5), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Gradient search button
class SearchButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool loading;
  const SearchButton({super.key, required this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        height: 52,
        width: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kPrimary, kPink]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Center(
          child: loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : const Text('Search', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
        ),
      ),
    );
  }
}

/// Reusable glass card
class GlassCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  const GlassCard({super.key, required this.child, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: kSurface.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? const Color(0x25FFFFFF)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: child,
    );
  }
}

/// A key-value row inside a result card
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;
  const InfoRow({super.key, required this.label, required this.value, this.valueColor, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: kText3, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: valueColor ?? kText, fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Section divider line inside a card
Widget _divider() => const Divider(color: Color(0x15FFFFFF), thickness: 1, height: 20);

/// Quick action button (WhatsApp, Telegram, Copy, etc.)
class ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const ActionButton({super.key, required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.35)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  STATUS BADGE
// ═══════════════════════════════════════════════════════════
class StatusBadge extends StatelessWidget {
  final bool ok;
  final String textOk;
  final String textFail;
  const StatusBadge({super.key, required this.ok, this.textOk = 'Valid', this.textFail = 'Unverified'});

  @override
  Widget build(BuildContext context) {
    final color = ok ? kSuccess : kWarning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(ok ? textOk : textFail, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  OSINT SERVICE
// ═══════════════════════════════════════════════════════════
class OsintService {

  // BD operator table
  static const Map<String, List<String>> _ops = {
    '011': ['Teletalk',      '#00A651'],
    '013': ['Grameenphone',  '#009BDE'],
    '014': ['Banglalink',    '#FF6600'],
    '015': ['Teletalk',      '#00A651'],
    '016': ['Airtel / Robi', '#EF233C'],
    '017': ['Grameenphone',  '#009BDE'],
    '018': ['Robi',          '#E2001A'],
    '019': ['Banglalink',    '#FF6600'],
  };

  static const Map<String, String> _mnc = {
    '013': '01', '017': '01',
    '014': '03', '019': '03',
    '018': '72', '016': '07',
    '015': '04', '011': '04',
  };

  /// Parse a BD phone number — no network call needed
  static Map<String, dynamic> parsePhone(String raw) {
    String n = raw.replaceAll(RegExp(r'\D'), '');
    if (n.startsWith('880')) n = '0${n.substring(3)}';
    final prefix = n.length >= 3 ? n.substring(0, 3) : '';
    final isBD   = n.startsWith('0') && n.length == 11;
    final opData = _ops[prefix];
    final intl   = n.startsWith('0') ? '+880${n.substring(1)}' : '+$n';
    return {
      'raw'       : raw,
      'normalized': n,
      'intl'      : intl,
      'country'   : isBD ? 'Bangladesh 🇧🇩' : 'Unknown 🌐',
      'operator'  : opData?[0] ?? 'Unknown',
      'opColor'   : opData?[1] ?? '#64748B',
      'valid'     : isBD && opData != null,
      'mcc'       : isBD ? '470' : 'N/A',
      'mnc'       : _mnc[prefix] ?? 'N/A',
      'type'      : 'Mobile (GSM)',
      'waLink'    : 'https://wa.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
      'tgLink'    : 'https://t.me/${intl.replaceAll(RegExp(r'[+\s]'), '')}',
    };
  }

  /// Look up a Telegram username via t.me public page
  static Future<Map<String, dynamic>> lookupTelegram(String username) async {
    final u = username.replaceAll('@', '').trim();
    final target = 'https://t.me/$u';
    final proxyUrl = 'https://api.allorigins.win/get?url=${Uri.encodeComponent(target)}';

    try {
      final res = await http.get(Uri.parse(proxyUrl), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));

      if (res.statusCode != 200) return {'found': false, 'username': u};

      final j    = jsonDecode(res.body) as Map<String, dynamic>;
      final html = j['contents'] as String? ?? '';

      if (!html.contains('tgme_page_title')) return {'found': false, 'username': u};

      // Extract display name
      String name = '';
      final nMatch = RegExp(
        r'<div class="tgme_page_title"[^>]*>.*?<span[^>]*>(.*?)</span>',
        dotAll: true,
      ).firstMatch(html);
      if (nMatch != null) {
        name = nMatch.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
      }

      // Extract bio
      String bio = '';
      final bMatch = RegExp(
        r'<div class="tgme_page_description"[^>]*>(.*?)</div>',
        dotAll: true,
      ).firstMatch(html);
      if (bMatch != null) {
        bio = bMatch.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
        if (bio.length > 200) bio = '${bio.substring(0, 200)}…';
      }

      // Member count
      String members = '';
      final mMatch = RegExp(r'([\d\s,]+)\s*(members?|subscribers?)', caseSensitive: false).firstMatch(html);
      if (mMatch != null) members = mMatch.group(1)?.trim() ?? '';

      // Channel or user?
      final isChannel = html.contains('tgme_page_extra');

      return {
        'found'  : true,
        'username': u,
        'name'   : name,
        'bio'    : bio,
        'members': members,
        'isChannel': isChannel,
        'avatarUrl': 'https://t.me/i/userpic/320/$u.jpg',
        'profileUrl': target,
      };
    } catch (e) {
      return {'found': false, 'username': u, 'error': e.toString()};
    }
  }

  /// Check email against XposedOrNot breach database
  static Future<Map<String, dynamic>?> checkEmail(String email) async {
    final enc = Uri.encodeComponent(email);
    final directUrl = 'https://api.xposedornot.com/v1/check-email/$enc';

    // Try direct first (XposedOrNot allows CORS)
    try {
      final r = await http.get(Uri.parse(directUrl), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
      if (r.statusCode == 404) return {'breaches_details': []};
    } catch (_) {}

    // Fallback through allorigins proxy
    try {
      final proxyUrl = 'https://api.allorigins.win/get?url=${Uri.encodeComponent(directUrl)}';
      final pr = await http.get(Uri.parse(proxyUrl)).timeout(const Duration(seconds: 14));
      if (pr.statusCode == 200) {
        final j = jsonDecode(pr.body) as Map<String, dynamic>;
        final contents = j['contents'] as String?;
        if (contents != null) return jsonDecode(contents) as Map<String, dynamic>;
      }
    } catch (_) {}

    return null; // Network error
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

class _PhoneScreenState extends State<PhoneScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _result;
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _search() {
    final raw = _ctrl.text.trim();
    if (raw.isEmpty) return;
    final result = OsintService.parsePhone(raw);
    setState(() => _result = result);
    _animCtrl.forward(from: 0);
    FocusScope.of(context).unfocus();
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Copied to clipboard'), backgroundColor: kSurface, duration: const Duration(seconds: 2)),
    );
  }

  Color _hexColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return kText2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const FXAAppBar(
          title: 'Phone Lookup',
          subtitle: 'Operator & Carrier Intelligence',
          icon: Icons.phone_android_rounded,
          iconColor: kPrimary,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Search bar
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PHONE NUMBER', style: TextStyle(color: kText3, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500),
                              decoration: const InputDecoration(hintText: '01712345678  or  +8801712345678'),
                              onSubmitted: (_) => _search(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SearchButton(onTap: _search),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Bangladesh & international E.164 format supported', style: TextStyle(color: kText3, fontSize: 11)),
                    ],
                  ),
                ),
              ),

              // Results
              if (_result != null)
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(_fadeAnim),
                    child: Column(
                      children: [

                        // ── Main profile card ──
                        GlassCard(
                          borderColor: kPrimary.withOpacity(0.3),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44, height: 44,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [kPrimary, kPink]),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.phone_android_rounded, color: Colors.white, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Phone Profile', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                        Text('Carrier & Network Data', style: TextStyle(color: kText3, fontSize: 12)),
                                      ],
                                    ),
                                    const Spacer(),
                                    StatusBadge(ok: _result!['valid'] == true),
                                  ],
                                ),
                                _divider(),
                                InfoRow(label: 'International', value: _result!['intl'] ?? '',
                                    valueColor: kCyan,
                                    trailing: IconButton(
                                      icon: const Icon(Icons.copy_rounded, size: 16, color: kText3),
                                      onPressed: () => _copy(_result!['intl'] ?? ''),
                                      padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                                    )),
                                InfoRow(label: 'Local Format',  value: _result!['normalized'] ?? ''),
                                InfoRow(label: 'Country',       value: _result!['country'] ?? ''),
                                InfoRow(label: 'Country Code',  value: _result!['country'] != null && _result!['country'].contains('Bangladesh') ? '+880' : 'N/A'),
                              ],
                            ),
                          ),
                        ),

                        // ── Carrier card ──
                        GlassCard(
                          borderColor: kCyan.withOpacity(0.25),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44, height: 44,
                                      decoration: BoxDecoration(
                                        color: kCyan.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: kCyan.withOpacity(0.3)),
                                      ),
                                      child: const Icon(Icons.cell_tower_rounded, color: kCyan, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Carrier & Network', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                        Text('Telecom Operator Details', style: TextStyle(color: kText3, fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),
                                _divider(),
                                InfoRow(
                                  label: 'Operator',
                                  value: _result!['operator'] ?? 'Unknown',
                                  valueColor: _hexColor(_result!['opColor'] ?? '#64748B'),
                                ),
                                InfoRow(label: 'Line Type', value: _result!['type'] ?? 'Mobile'),
                                InfoRow(label: 'MCC',       value: _result!['mcc'] ?? 'N/A'),
                                InfoRow(label: 'MNC',       value: _result!['mnc'] ?? 'N/A'),
                                InfoRow(label: 'Regulatory',value: 'BTRC Bangladesh'),
                              ],
                            ),
                          ),
                        ),

                        // ── Quick connect card ──
                        GlassCard(
                          borderColor: kSuccess.withOpacity(0.25),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44, height: 44,
                                      decoration: BoxDecoration(
                                        color: kSuccess.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: kSuccess.withOpacity(0.3)),
                                      ),
                                      child: const Icon(Icons.bolt_rounded, color: kSuccess, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Quick Connect', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                        Text('Open a conversation instantly', style: TextStyle(color: kText3, fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),
                                _divider(),
                                Row(
                                  children: [
                                    ActionButton(
                                      label: 'WhatsApp', icon: Icons.chat_rounded,
                                      color: const Color(0xFF25D366),
                                      onTap: () => _openUrl(_result!['waLink'] ?? ''),
                                    ),
                                    const SizedBox(width: 10),
                                    ActionButton(
                                      label: 'Telegram', icon: Icons.send_rounded,
                                      color: const Color(0xFF0088CC),
                                      onTap: () => _openUrl(_result!['tgLink'] ?? ''),
                                    ),
                                    const SizedBox(width: 10),
                                    ActionButton(
                                      label: 'Copy', icon: Icons.copy_all_rounded,
                                      color: kPrimary,
                                      onTap: () => _copy(_result!['intl'] ?? ''),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                ),

              if (_result == null) ...[
                const SizedBox(height: 40),
                _emptyState(
                  icon: Icons.phone_android_rounded,
                  title: 'Phone Intelligence',
                  body: 'Enter a Bangladesh phone number above to get operator, carrier, and quick connect details instantly.',
                ),
              ],
            ],
          ),
        ),
      ],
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

class _TelegramScreenState extends State<TelegramScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _result;
  bool _loading = false;
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final u = _ctrl.text.trim();
    if (u.isEmpty) return;
    setState(() { _loading = true; _result = null; });
    FocusScope.of(context).unfocus();
    final result = await OsintService.lookupTelegram(u);
    setState(() { _result = result; _loading = false; });
    _animCtrl.forward(from: 0);
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final found  = _result?['found'] == true;
    final username = _result?['username'] ?? '';
    final name     = _result?['name'] ?? '';
    final bio      = _result?['bio'] ?? '';
    final members  = _result?['members'] ?? '';
    final isChannel= _result?['isChannel'] == true;
    final avatarUrl= _result?['avatarUrl'] ?? '';
    final profileUrl = _result?['profileUrl'] ?? '';

    return Column(
      children: [
        const FXAAppBar(
          title: 'Telegram Lookup',
          subtitle: 'Public Profile Intelligence',
          icon: Icons.send_rounded,
          iconColor: Color(0xFF0088CC),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TELEGRAM USERNAME', style: TextStyle(color: kText3, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500),
                              decoration: const InputDecoration(hintText: 'username  (without @)'),
                              onSubmitted: (_) => _search(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SearchButton(onTap: _search, loading: _loading),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Enter any public Telegram username or channel', style: TextStyle(color: kText3, fontSize: 11)),
                    ],
                  ),
                ),
              ),

              if (_result != null)
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(_fadeAnim),
                    child: GlassCard(
                      borderColor: found ? const Color(0xFF0088CC).withOpacity(0.4) : kWarning.withOpacity(0.3),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // Avatar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(32),
                                  child: found
                                      ? Image.network(
                                          avatarUrl,
                                          width: 64, height: 64, fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => _avatarPlaceholder(),
                                        )
                                      : _avatarPlaceholder(),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name.isNotEmpty ? name : '@$username',
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text('@$username', style: const TextStyle(color: kCyan, fontSize: 13, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 6),
                                      StatusBadge(
                                        ok: found,
                                        textOk: isChannel ? 'Channel / Group' : 'Public Profile',
                                        textFail: 'Private or Not Found',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (found) ...[
                              _divider(),
                              if (bio.isNotEmpty) InfoRow(label: 'Bio', value: bio),
                              if (members.isNotEmpty) InfoRow(label: 'Members', value: members, valueColor: kSuccess),
                              InfoRow(label: 'Type', value: isChannel ? 'Channel / Group' : 'User Account'),
                              InfoRow(label: 'Profile URL', value: 't.me/$username', valueColor: kCyan),
                              _divider(),
                              Row(
                                children: [
                                  ActionButton(
                                    label: 'Open Profile', icon: Icons.open_in_new_rounded,
                                    color: const Color(0xFF0088CC),
                                    onTap: () => _openUrl(profileUrl),
                                  ),
                                  const SizedBox(width: 10),
                                  ActionButton(
                                    label: 'Copy Link', icon: Icons.copy_rounded,
                                    color: kPrimary,
                                    onTap: () {
                                      Clipboard.setData(ClipboardData(text: profileUrl));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Link copied'), backgroundColor: kSurface),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ] else ...[
                              _divider(),
                              const Row(
                                children: [
                                  Icon(Icons.lock_outline_rounded, color: kWarning, size: 18),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'This account is private or does not exist. Only public profiles can be viewed.',
                                      style: TextStyle(color: kText3, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              if (_result == null && !_loading)
                _emptyState(
                  icon: Icons.send_rounded,
                  title: 'Telegram Lookup',
                  body: 'Enter any public Telegram username to view profile information, bio, member count, and direct access link.',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _avatarPlaceholder() {
    return Container(
      width: 64, height: 64,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1A0A3A), kSurface2]),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: kBorder),
      ),
      child: const Icon(Icons.person_rounded, color: kText3, size: 32),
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

class _EmailScreenState extends State<EmailScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _rawResult;
  String? _error;
  bool _loading = false;
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final email = _ctrl.text.trim();
    if (email.isEmpty || !email.contains('@')) return;
    setState(() { _loading = true; _rawResult = null; _error = null; });
    FocusScope.of(context).unfocus();
    final result = await OsintService.checkEmail(email);
    setState(() {
      _loading = false;
      if (result == null) {
        _error = 'Network error. Check your connection and try again.';
      } else {
        _rawResult = result;
      }
    });
    if (_rawResult != null) _animCtrl.forward(from: 0);
  }

  List<Map<String, dynamic>> _getBreaches() {
    if (_rawResult == null) return [];
    final b = _rawResult!['breaches_details'] ?? _rawResult!['ExposedBreaches']?['breaches_details'];
    if (b is List) return List<Map<String, dynamic>>.from(b.map((e) => Map<String, dynamic>.from(e)));
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final breaches  = _getBreaches();
    final hasBreaches = breaches.isNotEmpty;

    return Column(
      children: [
        const FXAAppBar(
          title: 'Email Breach',
          subtitle: 'Data Leak Intelligence via XposedOrNot',
          icon: Icons.shield_rounded,
          iconColor: kDanger,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [

              // Search
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('EMAIL ADDRESS', style: TextStyle(color: kText3, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500),
                              decoration: const InputDecoration(hintText: 'user@example.com'),
                              onSubmitted: (_) => _search(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SearchButton(onTap: _search, loading: _loading),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Checks XposedOrNot — free, no account needed', style: TextStyle(color: kText3, fontSize: 11)),
                    ],
                  ),
                ),
              ),

              // Error
              if (_error != null)
                GlassCard(
                  borderColor: kDanger.withOpacity(0.4),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: kDanger, size: 24),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_error!, style: const TextStyle(color: kText2, fontSize: 14))),
                      ],
                    ),
                  ),
                ),

              // Results
              if (_rawResult != null)
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(_fadeAnim),
                    child: Column(
                      children: [

                        // Status summary card
                        GlassCard(
                          borderColor: (hasBreaches ? kDanger : kSuccess).withOpacity(0.4),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                Container(
                                  width: 56, height: 56,
                                  decoration: BoxDecoration(
                                    color: (hasBreaches ? kDanger : kSuccess).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: (hasBreaches ? kDanger : kSuccess).withOpacity(0.4)),
                                  ),
                                  child: Icon(
                                    hasBreaches ? Icons.gpp_bad_rounded : Icons.verified_user_rounded,
                                    color: hasBreaches ? kDanger : kSuccess, size: 28,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hasBreaches ? 'Account Compromised' : 'No Breaches Found',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800, fontSize: 16,
                                          color: hasBreaches ? kDanger : kSuccess,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        hasBreaches
                                            ? 'Found in ${breaches.length} data breach(es)'
                                            : 'Email appears clean in XposedOrNot database',
                                        style: const TextStyle(color: kText2, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Breach list
                        if (hasBreaches) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10, left: 4),
                            child: Text(
                              '${breaches.length} BREACH${breaches.length > 1 ? 'ES' : ''} DETECTED',
                              style: const TextStyle(color: kDanger, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2),
                            ),
                          ),
                          ...breaches.map((b) {
                            final name    = b['breach']       ?? b['breachID']     ?? 'Unknown';
                            final date    = b['xposed_date']  ?? b['breachedDate'] ?? 'N/A';
                            final records = b['xposed_records'] ?? b['exposedRecords'] ?? 0;
                            final domain  = b['domain'] ?? '';
                            final xData   = b['xposed_data'] as String? ?? '';
                            final dataList = xData.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty).take(5).toList();
                            final count   = records is int ? records : (int.tryParse(records.toString()) ?? 0);

                            return GlassCard(
                              borderColor: kDanger.withOpacity(0.2),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 40, height: 40,
                                          decoration: BoxDecoration(
                                            color: kDanger.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: kDanger.withOpacity(0.3)),
                                          ),
                                          child: const Icon(Icons.warning_amber_rounded, color: kDanger, size: 20),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                              if (domain.isNotEmpty)
                                                Text(domain, style: const TextStyle(color: kText3, fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: kWarning.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: kWarning.withOpacity(0.3)),
                                          ),
                                          child: Text(date, style: const TextStyle(color: kWarning, fontSize: 11, fontWeight: FontWeight.w600)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Icon(Icons.people_rounded, color: kText3, size: 15),
                                        const SizedBox(width: 5),
                                        Text(
                                          '${_formatCount(count)} accounts affected',
                                          style: const TextStyle(color: kText2, fontSize: 13, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                    if (dataList.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      const Text('Exposed data types:', style: TextStyle(color: kText3, fontSize: 11, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6, runSpacing: 6,
                                        children: dataList.map((d) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: kDanger.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: kDanger.withOpacity(0.2)),
                                          ),
                                          child: Text(d, style: const TextStyle(color: kText2, fontSize: 11)),
                                        )).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                ),

              if (_rawResult == null && !_loading && _error == null)
                _emptyState(
                  icon: Icons.shield_rounded,
                  title: 'Breach Check',
                  body: 'Enter an email address to check if it has appeared in known data breaches. Powered by XposedOrNot — free, no API key required.',
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000000) return '${(n / 1000000000).toStringAsFixed(1)}B';
    if (n >= 1000000)    return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000)       return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ═══════════════════════════════════════════════════════════
//  SHARED EMPTY STATE
// ═══════════════════════════════════════════════════════════
Widget _emptyState({required IconData icon, required String title, required String body}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
    child: Column(
      children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [kPrimary.withOpacity(0.15), kPink.withOpacity(0.1)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kBorder),
          ),
          child: Icon(icon, color: kPrimary, size: 38),
        ),
        const SizedBox(height: 18),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 10),
        Text(
          body,
          textAlign: TextAlign.center,
          style: const TextStyle(color: kText2, fontSize: 14, height: 1.6),
        ),
      ],
    ),
  );
}
