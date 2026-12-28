import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const InvitoApp());
}

class InvitoApp extends StatelessWidget {
  const InvitoApp({super.key});

  static const Color verdeBosco = Color(0xFF213A2D);
  static const Color verdeSalvia = Color(0xFF4A6B57);
  static const Color verdeChiaro = Color(0xFFEEF3EF);
  static const Color oroChampagne = Color(0xFFC9A96E);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lorenzo e Angela - Promessa di Matrimonio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: verdeChiaro,
        colorScheme: ColorScheme.fromSeed(
          seedColor: verdeBosco,
          primary: verdeBosco,
          secondary: oroChampagne,
        ),
        textTheme: GoogleFonts.montserratTextTheme(),
      ),
      home: const InvitoHomePage(),
    );
  }
}

class InvitoHomePage extends StatefulWidget {
  const InvitoHomePage({super.key});

  @override
  State<InvitoHomePage> createState() => _InvitoHomePageState();
}

class _InvitoHomePageState extends State<InvitoHomePage> {
  // Sovrapposizione (in px) tra il bordo inferiore degli uccelli e la chioma dell'ulivo.
  // Aumenta per sovrapporre di più; imposta 0 per farli solo toccare; negativo per creare spazio.
  static const double _birdsTreeOverlapPx = 5.0;
  // Margine superiore vuoto interno di ulivo.gif (20 px su 720 px).
  static const double _ulivoTopPaddingRatio = 20 / 720;

  // Gestione Video Busta
  late VideoPlayerController _videoController;
  bool _videoReady = false;
  bool _videoStarted = false;
  bool _showInvitation = false;

  // Gestione Countdown
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  final DateTime _eventDate = DateTime(2027, 6, 2, 0, 0, 0);

  @override
  void initState() {
    super.initState();
    _initVideo();
    _updateCountdown();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _updateCountdown(),
    );
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset('assets/busta.mp4');
    await _videoController.initialize();
    _videoController.addListener(_onVideoProgress);
    if (mounted) {
      setState(() => _videoReady = true);
    }
  }

  void _onVideoProgress() {
    if (!_videoStarted || _showInvitation) return;
    final position = _videoController.value.position;
    final duration = _videoController.value.duration;
    // Passa all'invito quando il video finisce
    if (duration > Duration.zero && position >= duration) {
      setState(() => _showInvitation = true);
    }
  }

  void _apriInvito() {
    if (!_videoReady) {
      setState(() => _showInvitation = true);
      return;
    }
    setState(() => _videoStarted = true);
    _videoController.play();
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final diff = _eventDate.difference(now);
    if (mounted) {
      setState(() {
        _remaining = diff.isNegative ? Duration.zero : diff;
      });
    }
  }

  Future<void> _apriLink(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }


  @override
  void dispose() {
    _videoController.removeListener(_onVideoProgress);
    _videoController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Contenuto principale dell'invito
          _buildInvitationContent(),

          // 2. Overlay Video della busta con dissolvenza finale
          IgnorePointer(
            ignoring: _showInvitation,
            child: AnimatedOpacity(
              opacity: _showInvitation ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              child: _buildVideoIntro(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoIntro() {
    return Container(
      color: InvitoApp.verdeBosco,
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_videoReady)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              ),
            ),
          if (!_videoStarted)
            Container(
              color: Colors.black.withValues(alpha: 0.28),
              width: double.infinity,
              height: double.infinity,
            ),
          if (!_videoStarted)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _apriInvito,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: InvitoApp.oroChampagne,
                    foregroundColor: InvitoApp.verdeBosco,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 6,
                  ),
                  child: const Text(
                    'APRI L\'INVITO',
                    style: TextStyle(
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          // Pulsante discreto "Salta" se il video sta andando
          if (_videoStarted && !_showInvitation)
            Positioned(
              bottom: 24,
              right: 24,
              child: TextButton(
                onPressed: () => setState(() => _showInvitation = true),
                child: const Text(
                  'Salta',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInvitationContent() {
    final days = _remaining.inDays;
    final hours = _remaining.inHours.remainder(24);
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header Verde Bosco
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [InvitoApp.verdeBosco, InvitoApp.verdeSalvia],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'PROMESSA DI MATRIMONIO',
                  style: TextStyle(
                    color: InvitoApp.oroChampagne,
                    letterSpacing: 3.5,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Lorenzo e Angela',
                  style: GoogleFonts.alexBrush(
                    fontSize: 64,
                    color: Colors.white,
                    height: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  width: 60,
                  height: 1.5,
                  color: InvitoApp.oroChampagne,
                ),
                const SizedBox(height: 16),
                Text(
                  '2 Giugno 2027',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 28,
                    color: Colors.white.withValues(alpha: 0.95),
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // Contenuto centrale con ulivo di sfondo
          SizedBox(
            width: double.infinity,
            child: ClipRect(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double maxTreeHeight =
                              constraints.maxHeight * 0.62;
                          // Evita che l'ulivo (16:9 con chioma centrata) venga troppo ritagliato su smartphone.
                          final double preferredHeightForWidth =
                              constraints.maxWidth * 1.35;
                          final double treeHeight =
                              preferredHeightForWidth > 0 &&
                                      preferredHeightForWidth < maxTreeHeight
                                  ? preferredHeightForWidth
                                  : maxTreeHeight;
                          final double treeTop =
                              constraints.maxHeight - treeHeight;
                          final double crownTopOffset =
                              treeHeight * _ulivoTopPaddingRatio;
                          final double birdsBottom =
                              treeTop + crownTopOffset + _birdsTreeOverlapPx;

                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              Positioned(
                                top: treeTop,
                                height: treeHeight,
                                left: 0,
                                right: 0,
                                child: OverflowBox(
                                  minWidth: 0,
                                  maxWidth: double.infinity,
                                  minHeight: treeHeight,
                                  maxHeight: treeHeight,
                                  alignment: Alignment.topCenter,
                                  // Rende trasparente lo sfondo nero della GIF preservando i colori dell'ulivo.
                                  child: ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      1, 0, 0, 0, 0,
                                      0, 1, 0, 0, 0,
                                      0, 0, 1, 0, 0,
                                      1.794, 3.522, 0.684, 0, -90,
                                    ]),
                                    child: Image.asset(
                                      'assets/ulivo.gif',
                                      height: treeHeight,
                                      fit: BoxFit.fitHeight,
                                      alignment: Alignment.topCenter,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 0,
                                bottom: constraints.maxHeight - birdsBottom,
                                left: 0,
                                right: 0,
                                child: Transform.scale(
                                  scale: 1.25,
                                  alignment: Alignment.bottomCenter,
                                  // Rimuove lo sfondo nero della GIF e rende neri gli uccelli chiari.
                                  child: ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      0, 0, 0, 0, 0,
                                      0, 0, 0, 0, 0,
                                      0, 0, 0, 0, 0,
                                      1.794, 3.522, 0.684, 0, -90,
                                    ]),
                                    child: Image.asset(
                                      'assets/ucelli.gif',
                                      fit: BoxFit.contain,
                                      alignment: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  // Countdown
                  Text(
                    'MANCANO ALL\'EVENTO',
                    style: TextStyle(
                      color: InvitoApp.verdeSalvia,
                      letterSpacing: 2.5,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _countdownBox('$days', 'GIORNI'),
                      _countdownBox('$hours', 'ORE'),
                      _countdownBox('$minutes', 'MIN'),
                      _countdownBox('$seconds', 'SEC'),
                    ],
                  ),
                  const SizedBox(height: 44),

                  // Card Dettagli
                  _buildCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: InvitoApp.oroChampagne,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tenuta Porta Ventura',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                            color: InvitoApp.verdeBosco,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Roccadaspide (SA)',
                          style: TextStyle(
                            color: InvitoApp.verdeSalvia,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Orario di inizio in fase di definizione',
                          style: TextStyle(
                            color: Colors.black54,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          onPressed: () => _apriLink(
                            'https://www.google.com/maps/search/?api=1&query=Tenuta+Porta+Ventura+Roccadaspide',
                          ),
                          icon: const Icon(Icons.map_outlined, size: 18),
                          label: const Text('APRI SU GOOGLE MAPS'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: InvitoApp.verdeBosco,
                            side: const BorderSide(color: InvitoApp.verdeBosco),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Card Orario
                  _buildCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.access_time_outlined,
                          color: InvitoApp.oroChampagne,
                          size: 30,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Orario',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: InvitoApp.verdeBosco,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ore --:--',
                          style: TextStyle(
                            color: InvitoApp.verdeSalvia,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Card Calendario (Google + Apple/iOS)
                  _buildCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: InvitoApp.oroChampagne,
                          size: 30,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Salva la data',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: InvitoApp.verdeBosco,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _apriLink(
                                'https://calendar.google.com/calendar/render?action=TEMPLATE'
                                    '&text=Promessa+di+Matrimonio+-+Lorenzo+e+Angela'
                                    '&dates=20270602/20270603'
                                    '&location=Tenuta+Porta+Ventura,+Roccadaspide+(SA)'
                                    '&details=Promessa+di+Matrimonio+di+Lorenzo+e+Angela.+Orario+in+fase+di+definizione.',
                              ),
                              icon: const Icon(Icons.event, size: 18),
                              label: const Text('Google Calendar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: InvitoApp.verdeBosco,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _apriLink('${Uri.base.origin}/promessa-lorenzo-angela.ics'),
                              icon: const Icon(Icons.apple, size: 18),
                              label: const Text('Apple / iOS (.ics)'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: InvitoApp.verdeBosco,
                                side: const BorderSide(
                                  color: InvitoApp.oroChampagne,
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Card Conferma Presenza
                  _buildCard(
                    child: Column(
                      children: [
                        Text(
                          'Conferma la tua presenza',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: InvitoApp.verdeBosco,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Per confermare, contattaci ai numeri:',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black87, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        _buildRsvpContact(
                          name: 'Lorenzo',
                          displayPhone: '389 482 2431',
                          rawPhone: '3894822431',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Divider(
                            color: InvitoApp.oroChampagne.withValues(alpha: 0.3),
                            height: 1,
                          ),
                        ),
                        _buildRsvpContact(
                          name: 'Angela',
                          displayPhone: '338 852 9671',
                          rawPhone: '3388529671',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
                ],
              ),
            ),
          ),

          // Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            color: InvitoApp.verdeBosco,
            child: Column(
              children: [
                Text(
                  'Lorenzo e Angela',
                  style: GoogleFonts.alexBrush(
                    fontSize: 32,
                    color: InvitoApp.oroChampagne,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '2 Giugno 2027 • Roccadaspide',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _countdownBox(String value, String label) {
    return Container(
      width: 72,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: InvitoApp.oroChampagne.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: InvitoApp.verdeBosco.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: InvitoApp.verdeBosco,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              color: InvitoApp.verdeSalvia,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRsvpContact({
    required String name,
    required String displayPhone,
    required String rawPhone,
  }) {
    return Column(
      children: [
        Text(
          '$name • $displayPhone',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: InvitoApp.verdeBosco,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _apriLink(
                'https://wa.me/39$rawPhone?text=Ciao!%20Confermo%20la%20mia%20presenza%20alla%20promessa%20di%20Lorenzo%20e%20Angela',
              ),
              icon: const Icon(Icons.chat, size: 18),
              label: const Text('WhatsApp'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _apriLink('tel:+39$rawPhone'),
              icon: const Icon(Icons.phone, size: 18),
              label: const Text('Chiama ora'),
              style: OutlinedButton.styleFrom(
                foregroundColor: InvitoApp.verdeBosco,
                side: const BorderSide(
                  color: InvitoApp.verdeBosco,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: InvitoApp.oroChampagne.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: InvitoApp.verdeBosco.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}