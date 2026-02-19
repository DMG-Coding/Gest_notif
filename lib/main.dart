import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';

final FlutterLocalNotificationsPlugin notifPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await notifPlugin.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  ));

  // Mande pèmisyon notifikasyon 
  await notifPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  runApp(const MaterialApp(
      debugShowCheckedModeBanner: false, home: SplashScreen()));
}


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))
        ..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    Timer(
        const Duration(seconds: 3),
        () => Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const HomeScreen())));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D0D1A), Color(0xFF0F3460)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ScaleTransition(
                scale: Tween(begin: 0.9, end: 1.1).animate(
                    CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut)),
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                        colors: [Color(0xFF00D4FF), Color(0xFF7F00FF)]),
                    boxShadow: [BoxShadow(
                        color: const Color(0xFF00D4FF).withOpacity(0.5),
                        blurRadius: 30)],
                  ),
                  child: const Icon(Icons.notifications_active,
                      size: 50, color: Colors.white),
                ),
              ),
              const SizedBox(height: 28),
              const Text('GEST_Notif',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900,
                      color: Colors.white, letterSpacing: 4)),
              const SizedBox(height: 8),
              const Text('Jere lavi w entèlijan',
                  style: TextStyle(color: Color(0xFF00D4FF), letterSpacing: 2)),
              const SizedBox(height: 50),
              const CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF))),
            ]),
          ),
        ),
      );
}

//ekran
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  bool _showOverlay = false;
  String _overlayTitle = '';
  String _overlayBody = '';
  Color _overlayColor = Colors.blue;
  IconData _overlayIcon = Icons.notifications;
  Timer? _timer;

  final List<Map<String, dynamic>> _btns = [
    {
      'label': 'Platfòm mwen',
      'desc': 'Verifye Facebook, WhatsApp, IG, LinkedIn, TikTok',
      'icon': Icons.hub_rounded,
      'c1': Color(0xFF00D4FF), 'c2': Color(0xFF0066FF),
      'title': '🔔 Platfòm ou yo',
      'body': 'Facebook • WhatsApp • IG • LinkedIn • TikTok\n\nOu ka gen yon mesaj enpòtan ki ap tann ou!\nAle verifye kounye a.',
      'id': 1,
    },
    {
      'label': 'Etid & Pwojè',
      'desc': 'Verifye devwa, leson ak pwojè an kou',
      'icon': Icons.school_rounded,
      'c1': Color(0xFF7F00FF), 'c2': Color(0xFFE100FF),
      'title': '📚 Etid & Pwojè',
      'body': 'Devwa fèt? ✅   Leson repase? ✅\n\nSi tout sa yo fèt deja —\npouse travay sou pwojè pwogramasyon\nou poko fini a! 💻\n\nChak minit konte. Pa pèdi moman an!',
      'id': 2,
    },
    {
      'label': 'Sante mwen',
      'desc': 'Pwogram spò ak orè antrenman ou',
      'icon': Icons.fitness_center_rounded,
      'c1': Color(0xFF00F5A0), 'c2': Color(0xFF00D9F5),
      'title': '💪 Pwogram Spò',
      'body': 'Lendi   : Pecs + Triceps\nMadi    : Janm + Abdo\nMèkredi : Biceps + Do\nJedi     : Biceps + Zepòl + Janm\nVandredi: Zepòl + Do\nSamdi   : Pecs + Triceps + Janm\n\n⏰ Maten: 6h - 8h30\n⏰ Apremidi: 6h - 9h',
      'id': 3,
    },
    {
      'label': 'Objektif mwen',
      'desc': 'Rèv, motivasyon ak bi jounen an',
      'icon': Icons.emoji_events_rounded,
      'c1': Color(0xFFFF6B35), 'c2': Color(0xFFFF1493),
      'title': '🎯 Objektif Mwen',
      'body': '• Eske w ap pwoche bò kote rèv ou jodia?\n• Travay sou yon pwojè ki gen sans\n• Aprann yon bagay ki fè w grandi\n• Pa gaspiye jounen an\n\n🔥 Chak jou se yon chans. Profite li!',
      'id': 4,
    },
  ];

  late final List<AnimationController> _scales = List.generate(
      4,
      (_) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 120)));

  late final AnimationController _overlayCtrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  late final Animation<double> _overlayScale =
      CurvedAnimation(parent: _overlayCtrl, curve: Curves.easeOutBack);
  late final Animation<double> _overlayFade =
      CurvedAnimation(parent: _overlayCtrl, curve: Curves.easeIn);

  Future<void> _fire(int i) async {
    final b = _btns[i];

    // Notifikasyon sistèm 
    await notifPlugin.show(
      b['id'] as int,
      b['title'] as String,
      b['body'] as String,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'ch_${b['id']}', b['label'] as String,
          importance: Importance.max,
          priority: Priority.max,
          color: b['c1'] as Color,
          playSound: true,
          enableVibration: true,
          styleInformation: BigTextStyleInformation(b['body'] as String),
        ),
      ),
    );

    
    setState(() {
      _overlayTitle = b['title'] as String;
      _overlayBody  = b['body'] as String;
      _overlayColor = b['c1'] as Color;
      _overlayIcon  = b['icon'] as IconData;
      _showOverlay  = true;
    });
    _overlayCtrl.forward(from: 0);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 5), _closeOverlay);
  }

  void _closeOverlay() {
    _overlayCtrl.reverse().then((_) {
      if (mounted) setState(() => _showOverlay = false);
    });
  }

  @override
  void dispose() {
    for (var c in _scales) c.dispose();
    _overlayCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D0D1A), Color(0xFF1A1A2E), Color(0xFF0F3460)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(child: Column(children: [
            
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF00D4FF), Color(0xFF7F00FF)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.notifications_active,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('GEST_Notif',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
                          color: Colors.white, letterSpacing: 2)),
                  Text('Jere lavi w entèlijan',
                      style: TextStyle(
                          fontSize: 11, color: Color(0xFF00D4FF), letterSpacing: 1)),
                ]),
              ]),
            ),

           
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: 4,
                itemBuilder: (ctx, i) {
                  final b = _btns[i];
                  final c1 = b['c1'] as Color;
                  final c2 = b['c2'] as Color;
                  return GestureDetector(
                    onTapDown: (_) => _scales[i].forward(),
                    onTapUp: (_) { _scales[i].reverse(); _fire(i); },
                    onTapCancel: () => _scales[i].reverse(),
                    child: ScaleTransition(
                      scale: Tween(begin: 1.0, end: 0.94).animate(
                          CurvedAnimation(
                              parent: _scales[i], curve: Curves.easeInOut)),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(colors: [
                            c1.withOpacity(0.13), c2.withOpacity(0.07)
                          ]),
                          border: Border.all(
                              color: c1.withOpacity(0.25), width: 1.5),
                          boxShadow: [BoxShadow(
                              color: c1.withOpacity(0.12),
                              blurRadius: 15, offset: const Offset(0, 5))],
                        ),
                        child: Row(children: [
                          Container(
                            width: 50, height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [c1, c2],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(
                                  color: c1.withOpacity(0.4),
                                  blurRadius: 10, offset: const Offset(0, 3))],
                            ),
                            child: Icon(b['icon'] as IconData,
                                color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(b['label'] as String,
                                style: const TextStyle(color: Colors.white,
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(b['desc'] as String,
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 11)),
                          ])),
                          Icon(Icons.notifications_rounded,
                              color: c1.withOpacity(0.7), size: 18),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Text('Klike pou voye notifikasyon',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.25),
                      fontSize: 11, letterSpacing: 1)),
            ),
          ])),
        ),

        //OVERLAY TOUT EKRAN 
        if (_showOverlay)
          GestureDetector(
            onTap: _closeOverlay,
            child: FadeTransition(
              opacity: _overlayFade,
              child: Container(
                color: Colors.black.withOpacity(0.75),
                child: Center(
                  child: ScaleTransition(
                    scale: _overlayScale,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 28),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: _overlayColor.withOpacity(0.5), width: 2),
                        boxShadow: [BoxShadow(
                            color: _overlayColor.withOpacity(0.35),
                            blurRadius: 40, spreadRadius: 2)],
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [
                              _overlayColor, _overlayColor.withOpacity(0.5)
                            ]),
                            boxShadow: [BoxShadow(
                                color: _overlayColor.withOpacity(0.5),
                                blurRadius: 20)],
                          ),
                          child: Icon(_overlayIcon, color: Colors.white, size: 32),
                        ),
                        const SizedBox(height: 20),
                        Text(_overlayTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _overlayColor,
                                fontSize: 18, fontWeight: FontWeight.w800,
                                letterSpacing: 0.5)),
                        const SizedBox(height: 16),
                        Container(height: 1,
                            color: _overlayColor.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        Text(_overlayBody,
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13, height: 1.7)),
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: _closeOverlay,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                _overlayColor, _overlayColor.withOpacity(0.6)
                              ]),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text('OK, mèsi!',
                                style: TextStyle(color: Colors.white,
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}