import 'dart:async';
import 'package:flutter/material.dart';

class HarleyCallScreen extends StatefulWidget {
  final String phoneNumber;
  final String contactName;
  final bool isIncoming;

  const HarleyCallScreen({
    super.key,
    required this.phoneNumber,
    this.contactName = "UNKNOWN_TARGET",
    this.isIncoming = false,
  });

  @override
  State<HarleyCallScreen> createState() => _HarleyCallScreenState();
}

class _HarleyCallScreenState extends State<HarleyCallScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  Timer? _callTimer;
  int _secondsElapsed = 0;
  bool _isMuted = false;
  bool _isSpeaker = false;
  bool _isConnected = false;

  final Color neonGreen = const Color(0xFF00FF41);
  final Color neonCyan = const Color(0xFF00F3FF);
  final Color neonRed = const Color(0xFFFF003C);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    if (!widget.isIncoming) {
      _startCallTimer();
    }
  }

  void _startCallTimer() {
    setState(() => _isConnected = true);
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsElapsed++);
    });
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _callTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050608),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // الشريط العلوي
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "// HARLEY_VOICE_LINK",
                    style: TextStyle(color: neonCyan, letterSpacing: 1.5),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: neonGreen),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "SIM_ACTIVE",
                      style: TextStyle(color: neonGreen, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            // بيانات المتصل والنبض النيون
            Column(
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0B0E14),
                        border: Border.all(color: neonGreen, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: neonGreen.withOpacity(0.2 + (_pulseController.value * 0.4)),
                            blurRadius: 20 + (_pulseController.value * 25),
                            spreadRadius: _pulseController.value * 8,
                          ),
                        ],
                      ),
                      child: Icon(Icons.person_pin, size: 70, color: neonGreen),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  widget.contactName,
                  style: TextStyle(
                    fontSize: 26,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    shadows: [Shadow(color: neonCyan, blurRadius: 10)],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.phoneNumber,
                  style: TextStyle(fontSize: 18, color: neonCyan, letterSpacing: 2),
                ),
                const SizedBox(height: 16),
                Text(
                  _isConnected
                      ? "[ ${_formatDuration(_secondsElapsed)} ]"
                      : (widget.isIncoming ? "INCOMING_SIGNAL..." : "DIALING_NODE..."),
                  style: TextStyle(
                    fontSize: 16,
                    color: neonGreen,
                    shadows: [Shadow(color: neonGreen, blurRadius: 8)],
                  ),
                ),
              ],
            ),

            // أزرار التحكم في المكالمة
            Padding(
              padding: const EdgeInsets.only(bottom: 40, left: 24, right: 24),
              child: Column(
                children: [
                  if (_isConnected || !widget.isIncoming)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildControlBtn(
                          icon: _isMuted ? Icons.mic_off : Icons.mic,
                          label: "MUTE",
                          isActive: _isMuted,
                          onTap: () => setState(() => _isMuted = !_isMuted),
                        ),
                        _buildControlBtn(
                          icon: Icons.dialpad,
                          label: "KEYPAD",
                          isActive: false,
                          onTap: () {},
                        ),
                        _buildControlBtn(
                          icon: _isSpeaker ? Icons.volume_up : Icons.volume_down,
                          label: "SPEAKER",
                          isActive: _isSpeaker,
                          onTap: () => setState(() => _isSpeaker = !_isSpeaker),
                        ),
                      ],
                    ),
                  const SizedBox(height: 40),
                  // أزرار الرد أو القفل
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (widget.isIncoming && !_isConnected)
                        _buildActionCircle(
                          icon: Icons.call,
                          color: neonGreen,
                          onTap: _startCallTimer,
                        ),
                      _buildActionCircle(
                        icon: Icons.call_end,
                        color: neonRed,
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlBtn({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final activeColor = isActive ? neonGreen : neonCyan.withOpacity(0.5);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? neonGreen.withOpacity(0.15) : const Color(0xFF0E1218),
              border: Border.all(color: activeColor, width: 1.5),
            ),
            child: Icon(icon, color: isActive ? neonGreen : Colors.white, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: activeColor, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildActionCircle({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 75,
        height: 75,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.15),
          border: Border.all(color: color, width: 2),
          boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 20)],
        ),
        child: Icon(icon, color: color, size: 34),
      ),
    );
  }
}
