import 'package:flutter/material.dart';
import 'ai_pre_verification_screen.dart';
import 'm3_0_template_library.dart';

/// Connects the FR-02 template list to the rest of the app.
class TemplateFlow extends StatelessWidget {
  const TemplateFlow({super.key});

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return M30TemplateLibraryScreen(
      onUseTemplate: (t) => _open(context, _OpeningScreen(template: t)),
      onUploadDraft: (t) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draft upload is not connected yet')),
      ),
      onNavTap: (i) {
        if (i == 0) Navigator.maybePop(context);
        if (i == 2) _open(context, const AiPreVerificationScreen());
        if (i == 3) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Open the queue from the home page')),
          );
        }
      },
    );
  }
}

class _OpeningScreen extends StatelessWidget {
  const _OpeningScreen({required this.template});
  final DocTemplate template;

  @override
  Widget build(BuildContext context) {
    final excel = template.format == 'XLSX';
    final color = excel ? const Color(0xFF00BFA5) : const Color(0xFF90CAF9);

    return Scaffold(
      appBar: AppBar(title: Text(template.title)),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(excel ? Icons.table_chart : Icons.description, size: 96),
              const SizedBox(height: 16),
              Text('${template.format} template preview',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(template.version),
              const SizedBox(height: 8),
              const Text('Opening the real file is not connected yet'),
            ],
          ),
        ),
      ),
    );
  }
}