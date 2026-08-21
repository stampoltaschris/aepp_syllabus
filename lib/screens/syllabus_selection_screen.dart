// === FILE: lib/screens/syllabus_selection_screen.dart ===
import 'package:flutter/material.dart';
import 'school_books_screen.dart';
import '../widgets/glass_container.dart';

class SyllabusSelectionScreen extends StatelessWidget {
  const SyllabusSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Ύλη & Οδηγίες',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Επιλέξτε Κατηγορία',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ΚΟΥΜΠΙ 1: ΔΙΔΑΚΤΕΑ ΥΛΗ (ΑΝΟΙΓΕΙ ΤΟ ili_2026_27.pdf)
                    _buildSquareOptionCard(
                      context,
                      title: 'Διδακτέα Ύλη',
                      subtitle: 'Ύλη 2025-2026',
                      icon: Icons.school_rounded,
                      accentColor: const Color(0xFF38BDF8),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SchoolBooksScreen(
                              pdfPath: 'assets/pdfs/ili_2026_27.pdf',
                              title: 'Διδακτέα Ύλη',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 20),

                    // ΚΟΥΜΠΙ 2: ΟΔΗΓΙΕΣ ΔΙΔΑΣΚΑΛΙΑΣ (ΑΝΟΙΓΕΙ ΤΟ odigies_didaskalias.pdf)
                    _buildSquareOptionCard(
                      context,
                      title: 'Οδηγίες',
                      subtitle: 'Οδηγίες Διδασκαλίας',
                      icon: Icons.picture_as_pdf_rounded,
                      accentColor: const Color(0xFF2DD4BF),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SchoolBooksScreen(
                              pdfPath: 'assets/pdfs/odigies_didaskalias.pdf',
                              title: 'Οδηγίες Διδασκαλίας',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSquareOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GlassContainer(
      blur: 15,
      opacity: 0.12,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: 170,
        height: 170,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: accentColor.withOpacity(0.2),
                    child: Icon(
                      icon,
                      size: 30,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
