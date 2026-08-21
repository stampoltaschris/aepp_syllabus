// === FILE: lib/screens/syllabus_selection_screen.dart ===
import 'package:flutter/material.dart';
import 'school_books_screen.dart';

class SyllabusSelectionScreen extends StatelessWidget {
  const SyllabusSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Ύλη & Οδηγίες',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Επιλέξτε Κατηγορία',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ΚΟΥΜΠΙ 1: ΔΙΔΑΚΤΕΑ ΥΛΗ (ΑΝΟΙΓΕΙ ΤΟ ili_2026_26.pdf)
                  _buildSquareOptionCard(
                    context,
                    title: 'Διδακτέα Ύλη',
                    subtitle: 'Ύλη 2025-2026',
                    icon: Icons.school_rounded,
                    color: const Color(0xFF0284C7),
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
                    color: const Color(0xFF0D9488),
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
    );
  }

  Widget _buildSquareOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 170,
      height: 170,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(
                    icon,
                    size: 30,
                    color: color,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
