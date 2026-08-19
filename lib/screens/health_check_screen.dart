import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart'
    if (dart.library.html) ''; // Ασφαλής εισαγωγή
import 'main_dashboard_screen.dart';

class HealthCheckScreen extends StatefulWidget {
  const HealthCheckScreen({super.key});

  @override
  State<HealthCheckScreen> createState() => _HealthCheckScreenState();
}

class _HealthCheckScreenState extends State<HealthCheckScreen>
    with SingleTickerProviderStateMixin {
  bool? _internetOk;
  bool? _databaseOk;
  bool _isChecking = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startSystemChecks();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startSystemChecks() async {
    if (!mounted) return;
    setState(() {
      _isChecking = true;
      _internetOk = null;
      _databaseOk = null;
    });

    await Future.delayed(const Duration(milliseconds: 600));

    bool internet = await _checkInternetConnection();
    if (!mounted) return;
    setState(() => _internetOk = internet);

    await Future.delayed(const Duration(milliseconds: 400));

    if (internet) {
      bool db = await _checkDatabaseConnection();
      if (!mounted) return;
      setState(() => _databaseOk = db);
    } else {
      if (!mounted) return;
      setState(() => _databaseOk = false);
    }

    if (!mounted) return;
    setState(() => _isChecking = false);
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final List<ConnectivityResult> connectivityResult =
          await Connectivity().checkConnectivity();

      if (connectivityResult.contains(ConnectivityResult.none)) {
        return false;
      }

      if (kIsWeb) {
        return !connectivityResult.contains(ConnectivityResult.none);
      }

      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _checkDatabaseConnection() async {
    try {
      await FirebaseFirestore.instance
          .collection('chapters')
          .limit(1)
          .get(const GetOptions(source: Source.server));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool allSystemGo = (_internetOk == true) && (_databaseOk == true);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade700,
              Colors.blueGrey.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueAccent.withValues(alpha: 0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      size: 72,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Πληροφορική Πανελλαδικών',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Έλεγχος συστήματος & συνδεσιμότητας',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const Spacer(),
                Card(
                  elevation: 8,
                  shadowColor: Colors.black38,
                  color: Colors.white.withValues(alpha: 0.95),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        _buildCheckRow(
                          title: 'Σύνδεση στο Διαδίκτυο',
                          subtitle: 'Έλεγχος πρόσβασης δικτύου',
                          status: _internetOk,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.0),
                          child: Divider(height: 1),
                        ),
                        _buildCheckRow(
                          title: 'Βάση Δεδομένων',
                          subtitle: 'Επικοινωνία με Cloud Firestore',
                          status: _databaseOk,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 56,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: _isChecking
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : allSystemGo
                            ? ElevatedButton.icon(
                                key: const ValueKey('start_btn'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade600,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 56),
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MainDashboardScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.play_arrow_rounded,
                                    size: 28),
                                label: const Text(
                                  'Έναρξη Εφαρμογής',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : ElevatedButton.icon(
                                key: const ValueKey('retry_btn'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orangeAccent.shade700,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 56),
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: _startSystemChecks,
                                icon:
                                    const Icon(Icons.refresh_rounded, size: 24),
                                label: const Text(
                                  'Επανάληψη Ελέγχου',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckRow({
    required String title,
    required String subtitle,
    required bool? status,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: child,
            ),
            child: _getStatusIcon(status),
          ),
        ],
      ),
    );
  }

  Widget _getStatusIcon(bool? status) {
    if (status == null) {
      return const SizedBox(
        key: ValueKey('loading'),
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    } else if (status == true) {
      return Container(
        key: const ValueKey('success'),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, color: Colors.green, size: 20),
      );
    } else {
      return Container(
        key: const ValueKey('error'),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.close_rounded, color: Colors.red, size: 20),
      );
    }
  }
}
