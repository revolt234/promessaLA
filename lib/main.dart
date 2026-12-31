import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:web/web.dart' as web;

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

class _InvitoHomePageState extends State<InvitoHomePage>
    with SingleTickerProviderStateMixin {
  // Gestione Video Busta
  late VideoPlayerController _videoController;
  bool _videoReady = false;
  bool _videoError = false;
  bool _videoStarted = false;
  bool _showInvitation = false;

  // Animazione ambiente (luce dorata, pulviscolo e foglie d'ulivo)
  late final AnimationController _ambientController;

  // Gestione Countdown
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  final DateTime _eventDate = DateTime(2027, 6, 2, 0, 0, 0);

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _initVideo();
    _updateCountdown();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _updateCountdown(),
    );
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset('assets/busta.mp4');
    try {
      await _videoController.initialize();
      _videoController.addListener(_onVideoProgress);
      if (mounted) {
        setState(() => _videoReady = true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _videoError = true);
      }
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
      // Consente di accedere all'invito solo se il caricamento del video è fallito.
      if (_videoError) {
        setState(() => _showInvitation = true);
      }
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

  Future<void> _apriCalendarioApple() async {
    // Risolve l'URL rispetto al <base href> reale (funziona anche in sottopercorso come /promessaLA/)
    final icsUri = Uri.parse(
      web.document.baseURI,
    ).resolve('promessa-lorenzo-angela.ics');
    await launchUrl(icsUri, webOnlyWindowName: '_self');
  }


  @override
  void dispose() {
    _ambientController.dispose();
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
                  onPressed: (_videoReady || _videoError) ? _apriInvito : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: InvitoApp.oroChampagne,
                    foregroundColor: InvitoApp.verdeBosco,
                    disabledBackgroundColor:
                        InvitoApp.oroChampagne.withValues(alpha: 0.65),
                    disabledForegroundColor:
                        InvitoApp.verdeBosco.withValues(alpha: 0.85),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 6,
                  ),
                  child: (_videoReady || _videoError)
                      ? const Text(
                          'APRI L\'INVITO',
                          style: TextStyle(
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: InvitoApp.verdeBosco.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'CARICAMENTO...',
                              style: TextStyle(
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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
      child: Stack(
        children: [
          // Sfondo continuo (cielo dorato + foglie + ulivo in basso) così gli
          // angoli sotto la curva dell'header coincidono esattamente con il resto.
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double footerReserve = 112.0;
                    final double usableHeight =
                        (constraints.maxHeight - footerReserve)
                            .clamp(0.0, double.infinity);
                    final double maxTreeHeight = usableHeight * 0.50;
                    // Evita che l'ulivo (16:9 con chioma centrata) venga troppo ritagliato su smartphone.
                    final double preferredHeightForWidth =
                        constraints.maxWidth * 1.35;
                    final double treeHeight =
                        preferredHeightForWidth > 0 &&
                                preferredHeightForWidth < maxTreeHeight
                            ? preferredHeightForWidth
                            : maxTreeHeight;
                    final double treeTop = usableHeight - treeHeight;
                    final double skyHeight =
                        (treeTop + treeHeight * 0.22).clamp(0.0, usableHeight);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (skyHeight > 0)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: skyHeight,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _CieloUlivoPainter(
                                  progress: _ambientController,
                                ),
                              ),
                            ),
                          ),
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
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // Header curvo, contenuto centrale e footer sopra lo stesso sfondo continuo.
          Column(
            children: [
              // Header Verde Bosco con pulviscolo dorato e bordo inferiore curvo
              ClipPath(
                clipper: const _HeaderCurvaClipper(curveDrop: 28),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [InvitoApp.verdeBosco, InvitoApp.verdeSalvia],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _HeaderAtmosferaPainter(
                                progress: _ambientController,
                                curveDrop: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 72, 24, 88),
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
                            // Ritaglia i margini trasparenti del canvas (1728x2304) attorno al logo centrato.
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 280),
                              child: ClipRect(
                                child: Align(
                                  alignment: Alignment.center,
                                  widthFactor: 0.78,
                                  heightFactor: 0.39,
                                  child: Image.asset(
                                    'assets/logo.png',
                                    fit: BoxFit.contain,
                                    semanticLabel: 'Lorenzo e Angela',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: 280,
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
                    ],
                  ),
                ),
              ),

              // Contenuto centrale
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

                  // Card Comune (Promessa)
                  _buildCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.location_city_outlined,
                          color: InvitoApp.oroChampagne,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Comune di Felitto',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                            color: InvitoApp.verdeBosco,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Piazza Mercato, 1, 84055 Felitto SA',
                          style: TextStyle(
                            color: InvitoApp.verdeSalvia,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time_outlined,
                              color: InvitoApp.oroChampagne,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Ore --:--',
                              style: TextStyle(
                                color: InvitoApp.verdeSalvia,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Orario in fase di definizione',
                          style: TextStyle(
                            color: Colors.black54,
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          onPressed: () => _apriLink(
                            'https://www.google.com/maps/search/?api=1&query=Comune+di+Felitto+Piazza+Mercato+1+84055+Felitto+SA',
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

                  // Card Ristorante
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
                          'Via Chiazzino, 20 84069, di Tempalta SA',
                          style: TextStyle(
                            color: InvitoApp.verdeSalvia,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Roccadaspide (SA)',
                          style: TextStyle(
                            color: InvitoApp.verdeSalvia,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time_outlined,
                              color: InvitoApp.oroChampagne,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Ore --:--',
                              style: TextStyle(
                                color: InvitoApp.verdeSalvia,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Orario in fase di definizione',
                          style: TextStyle(
                            color: Colors.black54,
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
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
                              onPressed: _apriCalendarioApple,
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

          // Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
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

class _CieloUlivoPainter extends CustomPainter {
  _CieloUlivoPainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;

  static const _motes = <({double x, double y, double r, double phase, bool gold})>[
    (x: 0.10, y: 0.24, r: 2.8, phase: 0.2, gold: true),
    (x: 0.22, y: 0.58, r: 3.6, phase: 1.4, gold: false),
    (x: 0.30, y: 0.38, r: 2.4, phase: 2.1, gold: true),
    (x: 0.43, y: 0.78, r: 3.2, phase: 0.7, gold: true),
    (x: 0.56, y: 0.28, r: 4.0, phase: 3.0, gold: true),
    (x: 0.68, y: 0.51, r: 2.6, phase: 1.9, gold: false),
    (x: 0.77, y: 0.34, r: 3.4, phase: 4.1, gold: true),
    (x: 0.88, y: 0.66, r: 2.9, phase: 2.8, gold: false),
    (x: 0.16, y: 0.82, r: 2.5, phase: 5.0, gold: true),
    (x: 0.36, y: 0.26, r: 3.0, phase: 3.6, gold: false),
    (x: 0.61, y: 0.81, r: 3.5, phase: 0.9, gold: true),
    (x: 0.83, y: 0.22, r: 2.7, phase: 4.7, gold: true),
    (x: 0.06, y: 0.48, r: 3.3, phase: 2.4, gold: true),
    (x: 0.93, y: 0.42, r: 3.1, phase: 1.1, gold: false),
    (x: 0.49, y: 0.52, r: 2.3, phase: 5.5, gold: true),
    (x: 0.72, y: 0.74, r: 2.9, phase: 3.9, gold: true),
    (x: 0.14, y: 0.42, r: 2.8, phase: 1.6, gold: true),
    (x: 0.86, y: 0.54, r: 3.2, phase: 4.3, gold: true),
    (x: 0.28, y: 0.70, r: 2.4, phase: 0.5, gold: false),
    (x: 0.66, y: 0.39, r: 3.0, phase: 2.7, gold: true),
  ];

  static const _leaves = <({
    double x,
    double y,
    double length,
    double sway,
    double angle,
    double phase,
    int freq,
    bool gold,
  })>[
    (x: 0.10, y: 0.28, length: 20, sway: 22, angle: 0.6, phase: 0.3, freq: 1, gold: false),
    (x: 0.24, y: 0.52, length: 16, sway: 18, angle: -0.5, phase: 1.7, freq: 2, gold: true),
    (x: 0.42, y: 0.36, length: 18, sway: 16, angle: 0.9, phase: 2.9, freq: 1, gold: false),
    (x: 0.64, y: 0.60, length: 19, sway: 20, angle: -0.7, phase: 0.8, freq: 1, gold: false),
    (x: 0.78, y: 0.30, length: 17, sway: 24, angle: 0.4, phase: 4.0, freq: 2, gold: true),
    (x: 0.89, y: 0.46, length: 21, sway: 18, angle: -0.9, phase: 2.2, freq: 1, gold: false),
    (x: 0.08, y: 0.68, length: 15, sway: 15, angle: 0.3, phase: 3.5, freq: 2, gold: true),
    (x: 0.92, y: 0.76, length: 17, sway: 16, angle: -0.4, phase: 5.1, freq: 1, gold: false),
    (x: 0.18, y: 0.38, length: 18, sway: 20, angle: -0.3, phase: 1.2, freq: 1, gold: true),
    (x: 0.84, y: 0.64, length: 16, sway: 17, angle: 0.7, phase: 2.6, freq: 2, gold: false),
    (x: 0.05, y: 0.55, length: 19, sway: 14, angle: 0.5, phase: 4.8, freq: 1, gold: false),
    (x: 0.94, y: 0.34, length: 18, sway: 19, angle: -0.6, phase: 0.4, freq: 1, gold: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final twoPi = math.pi * 2;
    final w = size.width;
    final h = size.height;

    // 1. Alone solare dorato continuo fin dietro gli angoli dell'header.
    final glowAlpha = 0.20 + 0.05 * math.sin(p * twoPi);
    final glowCenter = Offset(w * 0.5, h * 0.26);
    final glowRadius = math.max(w * 0.65, h * 0.72);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          InvitoApp.oroChampagne.withValues(alpha: glowAlpha),
          InvitoApp.oroChampagne.withValues(alpha: glowAlpha * 0.42),
          InvitoApp.oroChampagne.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawRect(Offset.zero & size, glowPaint);

    // 2. Raggi di luce diagonali che scendono in continuità da dietro la curva dell'header.
    final rayOrigin = Offset(w * 0.5, h * 0.08);
    final raySpread = math.min(w * 0.46, 360.0);
    final rayDefs = [
      (offset: -raySpread * 0.75, width: raySpread * 0.40, alpha: 0.095),
      (offset: raySpread * 0.05, width: raySpread * 0.34, alpha: 0.08),
      (offset: raySpread * 0.72, width: raySpread * 0.42, alpha: 0.09),
    ];
    for (final ray in rayDefs) {
      final rayPath = Path()
        ..moveTo(rayOrigin.dx - ray.width * 0.18, rayOrigin.dy)
        ..lineTo(rayOrigin.dx + ray.width * 0.18, rayOrigin.dy)
        ..lineTo(rayOrigin.dx + ray.offset + ray.width, h)
        ..lineTo(rayOrigin.dx + ray.offset - ray.width, h)
        ..close();
      final rayPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            InvitoApp.oroChampagne.withValues(alpha: ray.alpha),
            InvitoApp.oroChampagne.withValues(alpha: ray.alpha * 0.45),
            InvitoApp.oroChampagne.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Offset.zero & size);
      canvas.drawPath(rayPath, rayPaint);
    }

    // 3. Pulviscolo dorato / salvia che sale lentamente.
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in _motes) {
      final t = (m.y - p) % 1.0;
      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      final twinkle = 0.60 + 0.40 * math.sin(p * twoPi * 2 + m.phase);
      final baseColor = m.gold ? InvitoApp.oroChampagne : InvitoApp.verdeSalvia;
      final alpha = (m.gold ? 0.46 : 0.32) * fade * twinkle;
      if (alpha <= 0.01) continue;

      final x = m.x * w + 12 * math.sin(p * twoPi + m.phase);
      final y = t * h;
      motePaint.color = baseColor.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), m.r, motePaint);
    }

    // 4. Piccole foglie d'ulivo stilizzate che fluttuano dolcemente.
    final leafPaint = Paint()..style = PaintingStyle.fill;
    final veinPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (final l in _leaves) {
      final t = (l.y + p) % 1.0;
      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      final baseColor = l.gold ? InvitoApp.oroChampagne : InvitoApp.verdeSalvia;
      final alpha = (l.gold ? 0.40 : 0.36) * fade;
      if (alpha <= 0.01) continue;

      final x = l.x * w + l.sway * math.sin(p * twoPi * l.freq + l.phase);
      final y = t * h;
      final angle = l.angle + 0.38 * math.sin(p * twoPi * l.freq + l.phase);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);

      final half = l.length / 2;
      final width = l.length * 0.30;
      final leafPath = Path()
        ..moveTo(0, -half)
        ..quadraticBezierTo(width, -half * 0.15, 0, half)
        ..quadraticBezierTo(-width, -half * 0.15, 0, -half)
        ..close();

      leafPaint.color = baseColor.withValues(alpha: alpha);
      canvas.drawPath(leafPath, leafPaint);

      veinPaint.color = Colors.white.withValues(alpha: alpha * 0.65);
      canvas.drawLine(Offset(0, -half * 0.75), Offset(0, half * 0.75), veinPaint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CieloUlivoPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _HeaderCurvaClipper extends CustomClipper<Path> {
  const _HeaderCurvaClipper({required this.curveDrop});

  final double curveDrop;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height - curveDrop)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + curveDrop,
        size.width,
        size.height - curveDrop,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _HeaderCurvaClipper oldClipper) =>
      oldClipper.curveDrop != curveDrop;
}

class _HeaderAtmosferaPainter extends CustomPainter {
  _HeaderAtmosferaPainter({
    required this.progress,
    required this.curveDrop,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final double curveDrop;

  static const _motes = <({double x, double y, double r, double phase, bool warm})>[
    (x: 0.06, y: 0.22, r: 2.3, phase: 0.4, warm: true),
    (x: 0.14, y: 0.68, r: 2.8, phase: 1.8, warm: false),
    (x: 0.22, y: 0.38, r: 2.0, phase: 3.1, warm: true),
    (x: 0.29, y: 0.78, r: 2.6, phase: 0.9, warm: true),
    (x: 0.37, y: 0.20, r: 2.2, phase: 4.2, warm: false),
    (x: 0.45, y: 0.62, r: 2.7, phase: 2.5, warm: true),
    (x: 0.53, y: 0.32, r: 1.9, phase: 5.0, warm: true),
    (x: 0.61, y: 0.74, r: 3.0, phase: 1.3, warm: false),
    (x: 0.69, y: 0.26, r: 2.4, phase: 3.7, warm: true),
    (x: 0.77, y: 0.58, r: 2.2, phase: 0.2, warm: true),
    (x: 0.85, y: 0.36, r: 2.8, phase: 2.9, warm: false),
    (x: 0.93, y: 0.68, r: 2.3, phase: 4.6, warm: true),
    (x: 0.11, y: 0.48, r: 1.8, phase: 2.1, warm: true),
    (x: 0.66, y: 0.48, r: 2.0, phase: 5.4, warm: true),
    (x: 0.42, y: 0.84, r: 2.1, phase: 1.1, warm: false),
    (x: 0.81, y: 0.16, r: 2.3, phase: 3.3, warm: true),
    (x: 0.19, y: 0.14, r: 2.5, phase: 0.7, warm: true),
    (x: 0.33, y: 0.54, r: 1.8, phase: 4.1, warm: true),
    (x: 0.48, y: 0.18, r: 2.4, phase: 2.3, warm: false),
    (x: 0.58, y: 0.46, r: 2.9, phase: 3.5, warm: true),
    (x: 0.74, y: 0.82, r: 2.1, phase: 1.6, warm: true),
    (x: 0.89, y: 0.24, r: 2.5, phase: 5.1, warm: true),
    (x: 0.08, y: 0.76, r: 2.2, phase: 2.8, warm: false),
    (x: 0.26, y: 0.88, r: 2.0, phase: 0.5, warm: true),
    (x: 0.51, y: 0.72, r: 2.6, phase: 4.4, warm: true),
    (x: 0.64, y: 0.14, r: 1.9, phase: 1.9, warm: false),
    (x: 0.79, y: 0.44, r: 2.7, phase: 3.8, warm: true),
    (x: 0.94, y: 0.52, r: 2.2, phase: 0.8, warm: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final twoPi = math.pi * 2;
    final w = size.width;
    final h = size.height;

    // 1. Bagliore caldo più evidente dietro ai nomi.
    final center = Offset(w * 0.5, h * 0.44);
    final glowRadius = math.max(w * 0.42, h * 0.90);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          InvitoApp.oroChampagne.withValues(alpha: 0.24),
          InvitoApp.oroChampagne.withValues(alpha: 0.08),
          InvitoApp.oroChampagne.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawRect(Offset.zero & size, glowPaint);

    // 2. Micro-pulviscolo dorato e avorio con leggero alone luminoso.
    final haloPaint = Paint()..style = PaintingStyle.fill;
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in _motes) {
      final t = (m.y - p) % 1.0;
      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      final twinkle = 0.50 + 0.50 * math.sin(p * twoPi * 2 + m.phase);
      final baseColor = m.warm ? InvitoApp.oroChampagne : Colors.white;
      final alpha = (m.warm ? 0.82 : 0.58) * fade * twinkle;
      if (alpha <= 0.01) continue;

      final x = m.x * w + 10 * math.sin(p * twoPi + m.phase);
      final y = t * (h - curveDrop * 0.45);
      final pos = Offset(x, y);

      haloPaint.color = baseColor.withValues(alpha: alpha * 0.28);
      canvas.drawCircle(pos, m.r * 2.2, haloPaint);

      motePaint.color = baseColor.withValues(alpha: alpha);
      canvas.drawCircle(pos, m.r, motePaint);
    }

    // 3. Doppia riga oro champagne più decisa lungo il bordo inferiore curvo.
    final outerArc = Path()
      ..moveTo(0, h - curveDrop - 2.0)
      ..quadraticBezierTo(w / 2, h + curveDrop - 2.0, w, h - curveDrop - 2.0);
    canvas.drawPath(
      outerArc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = InvitoApp.oroChampagne.withValues(alpha: 0.92),
    );

    final innerArc = Path()
      ..moveTo(0, h - curveDrop - 9.5)
      ..quadraticBezierTo(w / 2, h + curveDrop - 9.5, w, h - curveDrop - 9.5);
    canvas.drawPath(
      innerArc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = InvitoApp.oroChampagne.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant _HeaderAtmosferaPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.curveDrop != curveDrop;
}