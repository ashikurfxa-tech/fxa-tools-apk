import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── Theme ────────────────────────────────────────────────────────────────
const Color kBg        = Color(0xFF00FF66);
const Color kPanel     = Color(0xFF0A0F0A);
const Color kPanel2    = Color(0xFF111A11);
const Color kCrimson   = Color(0xFF8B0000);
const Color kNeon      = Color(0xFF00B7FF);
const Color kPink      = Color(0xFFFF2FD0);
const Color kText      = Color(0xFFE8FFE8);
const String kMono     = 'monospace';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CommandCenterApp());
}

class CommandCenterApp extends StatelessWidget {
  const CommandCenterApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '1UP Team.JAILBREAK — Command Center',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        fontFamily: kMono,
        useMaterial3: true,
      ),
      home: const CommandCenterScreen(),
    );
  }
}

// ── Data ────────────────────────────────────────────────────────────────
class CommandEntry {
  final String cmd;
  final String desc;
  const CommandEntry(this.cmd, this.desc);
}

const List<CommandEntry> kCommands = [
  CommandEntry('/help', 'show available commands'),
  CommandEntry('/menu', 'open main menu'),
  CommandEntry('/code', 'generate or modify code'),
  CommandEntry('/debug', 'analyze errors'),
  CommandEntry('/explain', 'explain code or concepts'),
  CommandEntry('/optimize', 'improve performance'),
  CommandEntry('/review', 'review code quality'),
  CommandEntry('/build', 'scaffold a project'),
  CommandEntry('/status', 'show system status'),
  CommandEntry('/reset', 'reset session state'),
];

class PanelData {
  final String id;
  final String label;
  final String heading;
  final List<(String, String)> cards;
  const PanelData(this.id, this.label, this.heading, this.cards);
}

const List<PanelData> kPanels = [
  PanelData('dashboard', 'Dashboard', 'SYSTEM OVERVIEW', [
    ('SYSTEM STATUS', 'All systems operational'),
    ('VERSION', 'Command Center v1.0.0'),
    ('ACTIVE PANELS', '8 modules loaded'),
    ('QUICK ACCESS', 'Use the sidebar to navigate.'),
  ]),
  PanelData('commands', 'Command Directory', 'COMMAND DIRECTORY', []),
  PanelData('codelab', 'Code Lab', 'CODE LAB', [
    ('Python', 'Scripts, automation, data pipelines.'),
    ('JavaScript', 'Web apps, Node services, tooling.'),
    ('HTML/CSS', 'Responsive interfaces and layouts.'),
    ('C#', 'Desktop apps and services.'),
    ('Unity', 'Game mechanics and systems.'),
    ('Android', 'Kotlin/Java app development.'),
    ('API Development', 'REST, GraphQL, auth, validation.'),
    ('Architecture', 'Project structure and planning.'),
  ]),
  PanelData('tools', 'Developer Tools', 'DEVELOPER TOOLS', [
    ('Code Generator', 'Scaffold modules and boilerplate.'),
    ('Bug Analyzer', 'Trace errors and edge cases.'),
    ('UI Architect', 'Design component layouts.'),
    ('File Planner', 'Map project structure.'),
    ('Performance Analyzer', 'Find bottlenecks and hot paths.'),
    ('Documentation Writer', 'Generate READMEs and API docs.'),
  ]),
  PanelData('security', 'Security Center', 'SECURITY CENTER', [
    ('Secure Coding', 'Validate input, encode output, least privilege.'),
    ('Permission Reviews', 'Audit scopes and access levels.'),
    ('Input Validation', 'Sanitize all external data.'),
    ('Dependency Auditing', 'Check for known vulnerabilities.'),
    ('Privacy Protection', 'Minimize collected data.'),
    ('Authorized Testing', 'Only test systems you own or have written permission to test.'),
  ]),
  PanelData('terms', 'Terms of Service', 'TERMS OF SERVICE', [
    ('Authorized Usage', 'Use only on systems you own or are permitted to access.'),
    ('Privacy', 'No hidden data collection in this interface.'),
    ('Responsible Development', 'Build safe, maintainable software.'),
    ('Intellectual Property', 'Respect licenses and attribution.'),
    ('Accountability', 'You are responsible for your use of generated code.'),
  ]),
  PanelData('settings', 'Settings', 'SETTINGS', [
    ('Interface Settings', 'Layout and density options.'),
    ('Theme Information', 'Green / crimson / neon blue / pink accent theme.'),
    ('Reset Selections', 'Reload the page to reset state.'),
  ]),
  PanelData('about', 'About', 'ABOUT', [
    ('1UP Team.JAILBREAK', 'Advanced software development assistant.'),
    ('Developer', 'Maintained by the 1UP Team.'),
    ('Version', 'Command Center v1.0.0'),
  ]),
];

// ── Screen ──────────────────────────────────────────────────────────────
class CommandCenterScreen extends StatefulWidget {
  const CommandCenterScreen({super.key});
  @override
  State<CommandCenterScreen> createState() => _CommandCenterScreenState();
}

class _CommandCenterScreenState extends State<CommandCenterScreen> {
  int _idx = 0;
  String _search = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 720;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: kPanel,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: kPink, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: kPink.withOpacity(0.55),
                      blurRadius: 40,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _Header(),
                    Expanded(
                      child: isNarrow
                          ? Column(children: [
                              _NavBar(
                                idx: _idx,
                                onSelect: (i) => setState(() => _idx = i),
                                horizontal: true,
                              ),
                              Expanded(child: _buildPanel()),
                            ])
                          : Row(children: [
                              _NavBar(
                                idx: _idx,
                                onSelect: (i) => setState(() => _idx = i),
                                horizontal: false,
                              ),
                              Expanded(child: _buildPanel()),
                            ]),
                    ),
                    _Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel() {
    final panel = kPanels[_idx];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            panel.heading,
            style: const TextStyle(
              color: kNeon,
              fontSize: 16,
              fontFamily: kMono,
              letterSpacing: 1,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          if (panel.id == 'commands') _buildCommands() else _buildCards(panel),
        ],
      ),
    );
  }

  Widget _buildCards(PanelData panel) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w < 480 ? 1 : (w < 900 ? 2 : 3);
        final cardW = (w - (cols - 1) * 12) / cols;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: panel.cards.map((c) {
            return SizedBox(
              width: cardW,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kPanel2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kCrimson),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.$1,
                      style: const TextStyle(
                        color: kPink,
                        fontSize: 13,
                        fontFamily: kMono,
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.$2,
                      style: const TextStyle(
                        color: kText,
                        fontSize: 12,
                        fontFamily: kMono,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildCommands() {
    final filtered = kCommands
        .where((c) =>
            c.cmd.toLowerCase().contains(_search.toLowerCase()) ||
            c.desc.toLowerCase().contains(_search.toLowerCase()))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF04140A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kNeon),
          ),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: kText, fontFamily: kMono, fontSize: 14),
            cursorColor: kNeon,
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              hintText: 'Search commands...',
              hintStyle: TextStyle(color: Color(0x8060FFA0), fontFamily: kMono),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        const SizedBox(height: 14),
        ...filtered.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _CmdRow(entry: c),
            )),
      ],
    );
  }
}

class _CmdRow extends StatefulWidget {
  final CommandEntry entry;
  const _CmdRow({required this.entry});
  @override
  State<_CmdRow> createState() => _CmdRowState();
}

class _CmdRowState extends State<_CmdRow> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.entry.cmd));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: kPanel2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kCrimson),
      ),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: kText,
                  fontSize: 13,
                  fontFamily: kMono,
                ),
                children: [
                  TextSpan(
                    text: widget.entry.cmd,
                    style: const TextStyle(
                      color: kNeon,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: ' — ${widget.entry.desc}'),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _copy,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kPink),
              ),
              child: Text(
                _copied ? 'COPIED' : 'COPY',
                style: const TextStyle(
                  color: kPink,
                  fontSize: 11,
                  fontFamily: kMono,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kCrimson, Color(0xFF1A0000), Color(0xFF001A2E)],
        ),
        border: Border(bottom: BorderSide(color: kPink, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '1UP TEAM.JAILBREAK — COMMAND CENTER',
              style: TextStyle(
                color: kPink,
                fontSize: 15,
                fontFamily: kMono,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(color: kPink.withOpacity(0.8), blurRadius: 12),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: const Color(0xFF00FF88),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF00FF88).withOpacity(0.8), blurRadius: 8),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'v1.0.0 • ONLINE',
                style: TextStyle(
                  color: kNeon,
                  fontSize: 11,
                  fontFamily: kMono,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: kPink, width: 2)),
      ),
      child: const Text(
        '1UP TEAM.JAILBREAK • v1.0.0 • LOCAL INTERFACE',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: kNeon,
          fontSize: 10,
          fontFamily: kMono,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int idx;
  final ValueChanged<int> onSelect;
  final bool horizontal;
  const _NavBar({
    required this.idx,
    required this.onSelect,
    required this.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final buttons = List.generate(kPanels.length, (i) {
      final active = i == idx;
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontal ? 4 : 0,
          vertical: horizontal ? 0 : 4,
        ),
        child: GestureDetector(
          onTap: () => onSelect(i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: active ? kPink.withOpacity(0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? kPink : Colors.transparent,
              ),
              boxShadow: active
                  ? [BoxShadow(color: kPink.withOpacity(0.35), blurRadius: 14)]
                  : null,
            ),
            child: Text(
              kPanels[i].label,
              style: TextStyle(
                color: active ? kPink : kText,
                fontSize: 13,
                fontFamily: kMono,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      );
    });

    if (horizontal) {
      return Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: kPanel2,
          border: Border(bottom: BorderSide(color: kCrimson, width: 2)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(8),
          child: Row(children: buttons),
        ),
      );
    }

    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: kPanel2,
        border: Border(right: BorderSide(color: kCrimson, width: 2)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: buttons,
        ),
      ),
    );
  }
}
