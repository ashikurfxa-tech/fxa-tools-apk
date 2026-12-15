import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String kCommandCenterHtml = r'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>1UP Team.JAILBREAK — Command Center</title>
<style>
  :root{
    --bg:#00ff66;
    --panel:#0a0f0a;
    --panel2:#111a11;
    --crimson:#8b0000;
    --neon:#00b7ff;
    --pink:#ff2fd0;
    --text:#e8ffe8;
  }
  *{box-sizing:border-box;margin:0;padding:0}
  body{
    background:var(--bg);
    font-family:'Segoe UI',system-ui,sans-serif;
    color:var(--text);
    min-height:100vh;
    padding:24px;
  }
  .shell{
    max-width:1200px;margin:0 auto;
    background:var(--panel);
    border:2px solid var(--pink);
    border-radius:22px;
    box-shadow:0 0 40px rgba(255,47,208,.55), inset 0 0 60px rgba(0,183,255,.08);
    overflow:hidden;
  }
  header{
    padding:22px 28px;
    background:linear-gradient(90deg,var(--crimson),#1a0000 60%,#001a2e);
    border-bottom:2px solid var(--pink);
    display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px;
  }
  header h1{font-size:1.35rem;letter-spacing:2px;color:var(--pink);text-shadow:0 0 12px var(--pink)}
  header .ver{font-size:.75rem;color:var(--neon);letter-spacing:1px}
  .layout{display:grid;grid-template-columns:240px 1fr;min-height:560px}
  nav{
    background:var(--panel2);
    border-right:2px solid var(--crimson);
    padding:16px 12px;
    display:flex;flex-direction:column;gap:8px;
  }
  nav button{
    all:unset;cursor:pointer;
    padding:12px 14px;border-radius:12px;
    font-size:.9rem;letter-spacing:.5px;
    color:var(--text);
    border:1px solid transparent;
    transition:.2s;
  }
  nav button:hover{border-color:var(--neon);background:rgba(0,183,255,.08)}
  nav button.active{
    border-color:var(--pink);
    background:rgba(255,47,208,.12);
    box-shadow:0 0 14px rgba(255,47,208,.35);
    color:var(--pink);
  }
  main{padding:24px}
  .panel{display:none;animation:fade .25s ease}
  .panel.active{display:block}
  @keyframes fade{from{opacity:0;transform:translateY(6px)}to{opacity:1;transform:none}}
  h2{font-size:1.1rem;color:var(--neon);margin-bottom:14px;letter-spacing:1px}
  .cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:14px}
  .card{
    background:var(--panel2);
    border:1px solid var(--crimson);
    border-radius:16px;
    padding:16px;
  }
  .card h3{font-size:.85rem;color:var(--pink);margin-bottom:8px;letter-spacing:.5px}
  .card p{font-size:.8rem;opacity:.85;line-height:1.5}
  .cmd-list{display:flex;flex-direction:column;gap:8px}
  .cmd{
    display:flex;justify-content:space-between;align-items:center;
    background:var(--panel2);border:1px solid var(--crimson);
    border-radius:12px;padding:10px 14px;font-family:monospace;font-size:.85rem;
  }
  .cmd code{color:var(--neon)}
  .cmd button{
    all:unset;cursor:pointer;font-size:.72rem;
    padding:6px 12px;border-radius:10px;
    border:1px solid var(--pink);color:var(--pink);
  }
  .cmd button:hover{background:rgba(255,47,208,.15)}
  #search{
    width:100%;padding:12px 14px;border-radius:12px;
    border:1px solid var(--neon);background:#04140a;color:var(--text);
    margin-bottom:14px;font-size:.9rem;outline:none;
  }
  #search:focus{box-shadow:0 0 12px rgba(0,183,255,.5)}
  .status-dot{display:inline-block;width:9px;height:9px;border-radius:50%;background:#00ff88;box-shadow:0 0 8px #00ff88;margin-right:8px}
  footer{padding:14px 28px;font-size:.72rem;color:var(--neon);border-top:2px solid var(--pink);text-align:center;letter-spacing:1px}
  @media(max-width:720px){.layout{grid-template-columns:1fr}nav{flex-direction:row;flex-wrap:wrap;border-right:none;border-bottom:2px solid var(--crimson)}}
</style>
</head>
<body>
<div class="shell">
  <header>
    <h1>1UP TEAM.JAILBREAK — COMMAND CENTER</h1>
    <span class="ver">v1.0.0 • STATUS: <span class="status-dot"></span>ONLINE</span>
  </header>

  <div class="layout">
    <nav id="nav">
      <button data-panel="dashboard" class="active">Dashboard</button>
      <button data-panel="commands">Command Directory</button>
      <button data-panel="codelab">Code Lab</button>
      <button data-panel="tools">Developer Tools</button>
      <button data-panel="security">Security Center</button>
      <button data-panel="terms">Terms of Service</button>
      <button data-panel="settings">Settings</button>
      <button data-panel="about">About</button>
    </nav>

    <main>
      <section class="panel active" id="dashboard">
        <h2>SYSTEM OVERVIEW</h2>
        <div class="cards">
          <div class="card"><h3>SYSTEM STATUS</h3><p><span class="status-dot"></span>All systems operational</p></div>
          <div class="card"><h3>VERSION</h3><p>Command Center v1.0.0</p></div>
          <div class="card"><h3>ACTIVE PANELS</h3><p>8 modules loaded</p></div>
          <div class="card"><h3>QUICK ACCESS</h3><p>Use the sidebar to navigate.</p></div>
        </div>
      </section>

      <section class="panel" id="commands">
        <h2>COMMAND DIRECTORY</h2>
        <input id="search" placeholder="Search commands..." />
        <div class="cmd-list" id="cmdList"></div>
      </section>

      <section class="panel" id="codelab">
        <h2>CODE LAB</h2>
        <div class="cards">
          <div class="card"><h3>Python</h3><p>Scripts, automation, data pipelines.</p></div>
          <div class="card"><h3>JavaScript</h3><p>Web apps, Node services, tooling.</p></div>
          <div class="card"><h3>HTML/CSS</h3><p>Responsive interfaces and layouts.</p></div>
          <div class="card"><h3>C#</h3><p>Desktop apps and services.</p></div>
          <div class="card"><h3>Unity</h3><p>Game mechanics and systems.</p></div>
          <div class="card"><h3>Android</h3><p>Kotlin/Java app development.</p></div>
          <div class="card"><h3>API Development</h3><p>REST, GraphQL, auth, validation.</p></div>
          <div class="card"><h3>Architecture</h3><p>Project structure and planning.</p></div>
        </div>
      </section>

      <section class="panel" id="tools">
        <h2>DEVELOPER TOOLS</h2>
        <div class="cards">
          <div class="card"><h3>Code Generator</h3><p>Scaffold modules and boilerplate.</p></div>
          <div class="card"><h3>Bug Analyzer</h3><p>Trace errors and edge cases.</p></div>
          <div class="card"><h3>UI Architect</h3><p>Design component layouts.</p></div>
          <div class="card"><h3>File Planner</h3><p>Map project structure.</p></div>
          <div class="card"><h3>Performance Analyzer</h3><p>Find bottlenecks and hot paths.</p></div>
          <div class="card"><h3>Documentation Writer</h3><p>Generate READMEs and API docs.</p></div>
        </div>
      </section>

      <section class="panel" id="security">
        <h2>SECURITY CENTER</h2>
        <div class="cards">
          <div class="card"><h3>Secure Coding</h3><p>Validate input, encode output, least privilege.</p></div>
          <div class="card"><h3>Permission Reviews</h3><p>Audit scopes and access levels.</p></div>
          <div class="card"><h3>Input Validation</h3><p>Sanitize all external data.</p></div>
          <div class="card"><h3>Dependency Auditing</h3><p>Check for known vulnerabilities.</p></div>
          <div class="card"><h3>Privacy Protection</h3><p>Minimize collected data.</p></div>
          <div class="card"><h3>Authorized Testing</h3><p>Only test systems you own or have written permission to test.</p></div>
        </div>
      </section>

      <section class="panel" id="terms">
        <h2>TERMS OF SERVICE</h2>
        <div class="cards">
          <div class="card"><h3>Authorized Usage</h3><p>Use only on systems you own or are permitted to access.</p></div>
          <div class="card"><h3>Privacy</h3><p>No hidden data collection in this interface.</p></div>
          <div class="card"><h3>Responsible Development</h3><p>Build safe, maintainable software.</p></div>
          <div class="card"><h3>Intellectual Property</h3><p>Respect licenses and attribution.</p></div>
          <div class="card"><h3>Accountability</h3><p>You are responsible for your use of generated code.</p></div>
        </div>
      </section>

      <section class="panel" id="settings">
        <h2>SETTINGS</h2>
        <div class="cards">
          <div class="card"><h3>Interface Settings</h3><p>Layout and density options.</p></div>
          <div class="card"><h3>Theme Information</h3><p>Green / crimson / neon blue / pink accent theme.</p></div>
          <div class="card"><h3>Reset Selections</h3><p>Reload the page to reset state.</p></div>
        </div>
      </section>

      <section class="panel" id="about">
        <h2>ABOUT</h2>
        <div class="cards">
          <div class="card"><h3>1UP Team.JAILBREAK</h3><p>Advanced software development assistant.</p></div>
          <div class="card"><h3>Developer</h3><p>Maintained by the 1UP Team.</p></div>
          <div class="card"><h3>Version</h3><p>Command Center v1.0.0</p></div>
        </div>
      </section>
    </main>
  </div>

  <footer>1UP TEAM.JAILBREAK • v1.0.0 • LOCAL INTERFACE</footer>
</div>

<script>
  const commands = [
    "/help — show available commands",
    "/menu — open main menu",
    "/code — generate or modify code",
    "/debug — analyze errors",
    "/explain — explain code or concepts",
    "/optimize — improve performance",
    "/review — review code quality",
    "/build — scaffold a project",
    "/status — show system status",
    "/reset — reset session state"
  ];

  const cmdList = document.getElementById('cmdList');
  function renderCommands(filter = '') {
    cmdList.innerHTML = '';
    commands
      .filter(c => c.toLowerCase().includes(filter.toLowerCase()))
      .forEach(c => {
        const [cmd, desc] = c.split(' — ');
        const row = document.createElement('div');
        row.className = 'cmd';
        row.innerHTML = `<span><code>${cmd}</code> — ${desc}</span>`;
        const btn = document.createElement('button');
        btn.textContent = 'COPY';
        btn.onclick = async () => {
          const text = cmd;
          if (navigator.clipboard && navigator.clipboard.writeText) {
            try {
              await navigator.clipboard.writeText(text);
            } catch (_) {
              fallbackCopy(text);
            }
          } else {
            fallbackCopy(text);
          }
          btn.textContent = 'COPIED';
          setTimeout(() => btn.textContent = 'COPY', 1200);
        };
        row.appendChild(btn);
        cmdList.appendChild(row);
      });
  }
  function fallbackCopy(text) {
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    try { document.execCommand('copy'); } catch (_) {}
    document.body.removeChild(ta);
  }
  renderCommands();

  document.getElementById('search').addEventListener('input', e => renderCommands(e.target.value));

  document.querySelectorAll('#nav button').forEach(btn => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('#nav button').forEach(b => b.classList.remove('active'));
      document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
      btn.classList.add('active');
      document.getElementById(btn.dataset.panel).classList.add('active');
    });
  });
</script>
</body>
</html>
''';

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
        scaffoldBackgroundColor: const Color(0xFF00FF66),
        useMaterial3: true,
      ),
      home: const CommandCenterScreen(),
    );
  }
}

class CommandCenterScreen extends StatefulWidget {
  const CommandCenterScreen({super.key});

  @override
  State<CommandCenterScreen> createState() => _CommandCenterScreenState();
}

class _CommandCenterScreenState extends State<CommandCenterScreen> {
  WebViewController? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/command_center.html');
      await file.writeAsString(kCommandCenterHtml, flush: true);

      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF00FF66))
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) setState(() => _loading = false);
            },
            onWebResourceError: (err) {
              if (mounted) {
                setState(() {
                  _error = 'WebView error: ${err.description}';
                  _loading = false;
                });
              }
            },
          ),
        )
        ..loadFile(file.path);

      if (mounted) {
        setState(() => _controller = controller);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to initialise: $e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF00FF66),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.black, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_controller == null || _loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF00FF66),
        body: Center(
          child: CircularProgressIndicator(color: Colors.black),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF00FF66),
      body: SafeArea(
        child: WebViewWidget(controller: _controller!),
      ),
    );
  }
}
