import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme.dart';
import 'dart:async';

class CrisisCoordinationScreen extends StatefulWidget {
  final String incidentType;
  const CrisisCoordinationScreen({super.key, required this.incidentType});

  @override
  State<CrisisCoordinationScreen> createState() => _CrisisCoordinationScreenState();
}

class _CrisisCoordinationScreenState extends State<CrisisCoordinationScreen> {
  int _currentStage = 0;
  late Timer _timer;
  
  final List<Map<String, dynamic>> _stages = [
    {"title": "Telemetry Transmitted", "subtitle": "Stateless ingestion backend has received the pitch sensors data.", "icon": Icons.cloud_done_outlined},
    {"title": "Match Incident Triaged", "subtitle": "MatchInsightEngine classified intensity as HIGH. Activating premium notification hooks.", "icon": Icons.sports_cricket},
    {"title": "Gemini Insights Synthesized", "subtitle": "Gemini 2.5 Flash completed tactical setup analysis and opinion poll generation.", "icon": Icons.auto_awesome},
    {"title": "Firestore Synced Globally", "subtitle": "Insights are active across stadium displays and all fan client dashboards.", "icon": Icons.sync_lock_outlined},
  ];

  @override
  void initState() {
    super.initState();
    // Simulate real-time coordination updates
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_currentStage < _stages.length - 1) {
        setState(() => _currentStage++);
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF020617) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildCriticalHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIncidentBadge(),
                    const SizedBox(height: 32),
                    Text(
                      "Live Cloud Pipeline Status",
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    ...List.generate(_stages.length, (index) => _buildTimelineStep(index)),
                  ],
                ),
              ),
            ),
            _buildActionFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildCriticalHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        border: const Border(bottom: BorderSide(color: Colors.green, width: 2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.flash_on, color: Colors.green, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("CRICKETPULSE ACTIVE", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.green)),
                Text("Syncing with Google Cloud Run Engine...", style: GoogleFonts.outfit(color: Colors.grey)),
              ],
            ),
          ),
          const _PulseBeacon(),
        ],
      ),
    );
  }

  Widget _buildIncidentBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.blueAccent),
          const SizedBox(width: 12),
          Text("Triggering Event: ", style: GoogleFonts.outfit(color: Colors.grey)),
          Text(widget.incidentType.toUpperCase(), style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(int index) {
    final bool isCompleted = index <= _currentStage;
    final bool isCurrent = index == _currentStage;
    final color = isCompleted ? Colors.green : Colors.grey.withOpacity(0.3);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? Colors.green : Colors.transparent,
                  border: Border.all(color: color, width: 2),
                ),
                child: isCompleted 
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
              ),
              if (index != _stages.length - 1)
                Expanded(
                  child: Container(
                    width: 2,
                    color: color,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stages[index]["title"],
                    style: GoogleFonts.outfit(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? null : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _stages[index]["subtitle"],
                    style: GoogleFonts.outfit(fontSize: 13, color: Colors.grey),
                  ),
                  if (isCurrent)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text("IN PROGRESS", style: GoogleFonts.outfit(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text("BACK TO STADIUM FEED", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseBeacon extends StatefulWidget {
  const _PulseBeacon();

  @override
  State<_PulseBeacon> createState() => _PulseBeaconState();
}

class _PulseBeaconState extends State<_PulseBeacon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green.withOpacity(0.3 + (_controller.value * 0.7)),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.5),
                blurRadius: 10 * _controller.value,
                spreadRadius: 5 * _controller.value,
              ),
            ],
          ),
        );
      },
    );
  }
}
