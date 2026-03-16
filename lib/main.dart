import 'package:Flutter_AI_Feature/src/Employee_Ai_Assistant/hr_assistant_screen.dart';
import 'package:Flutter_AI_Feature/src/Image_PDF_analysis/image_pdf_main.dart';
import 'package:Flutter_AI_Feature/src/Ai_Predictive_Search/predictive_search_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Projects',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontStyle: FontStyle.italic,
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _homeTile(
              context,
              title: 'Smart Analysis',
              subtitle: 'Image/PDF classification and Q&A',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ImagePdfAnalysisScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _homeTile(
              context,
              title: 'Employee Ai Assistant',
              subtitle: 'Employee / Internal AI Assistant (answers HR policy)',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HRAssistantScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _homeTile(
              context,
              title: 'Ai Predictive Search',
              subtitle: 'AI predicts and suggests relevant search results',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PredictiveSearchScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
