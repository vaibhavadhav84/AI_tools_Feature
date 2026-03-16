import 'dart:developer';
import 'dart:io';

import 'package:Flutter_AI_Feature/src/Image_PDF_analysis/ai_service.dart';
import 'package:Flutter_AI_Feature/src/Image_PDF_analysis/chatmessagemodel.dart';
import 'package:Flutter_AI_Feature/global/context_ai_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:image_picker/image_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class ImagePdfAnalysisScreen extends StatefulWidget {
  const ImagePdfAnalysisScreen({super.key});

  @override
  State<ImagePdfAnalysisScreen> createState() => _ImagePdfAnalysisScreenState();
}

class _ImagePdfAnalysisScreenState extends State<ImagePdfAnalysisScreen> {
  File? _image;
  File? _pdf;
  String _result = "";
  final AIService _aiService = AIService();
  bool _isModelLoaded = false;
  final ContextAIService _contextAI = ContextAIService();
  final TextEditingController _questionController = TextEditingController();
  bool _isAsking = false;
  // ignore: unused_field
  String _pdfContext = "";
  // ignore: unused_field
  String _aiAnswer = "";

  final List<ChatMessage> _chatHistory = [];

  @override
  void initState() {
    super.initState();
    loadModel();
  }

  Future<void> loadModel() async {
    await _aiService.loadModel();
    setState(() {
      _isModelLoaded = true;
    });
  }

  @override
  void dispose() {
    _aiService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          "Smart Analysis",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// IMAGE PREVIEW
            if (_image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_image!, height: 200, fit: BoxFit.cover),
              ),

            // PDF PREVIEW
            if (_pdf != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 200,
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Icon(
                      Icons.picture_as_pdf,
                      size: 80,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            /// BUTTON ROW
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isModelLoaded ? pickImage : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Pick Image",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: pickPDF,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Pick PDF",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// RESULT CARD
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: _result.isEmpty
                        ? const Center(
                            child: Text(
                              "Result will appear here",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(top: 32),
                            child: Scrollbar(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    /// Extracted Text Preview
                                    Text(
                                      _result,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),

                  /// COPY BUTTON (Top Left)
                  if (_result.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: _result));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Copied to clipboard"),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 4,
                                color: Colors.black.withValues(alpha: 0.1),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.copy,
                            size: 18,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: _chatHistory.length,
                itemBuilder: (context, index) {
                  final chat = _chatHistory[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        const SizedBox(height: 10),

                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "Q: ${chat.question}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),

                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text("A: ${chat.answer}"),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _questionController,
                  decoration: InputDecoration(
                    hintText: "Ask question about this document...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _isAsking ? null : askAI,
                child: _isAsking
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Ask"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    File imageFile = File(picked.path);

    setState(() {
      _image = imageFile;
      _result = "Processing...";
    });

    final result = await _aiService.classifyImage(imageFile);

    setState(() {
      _result =
          "${result['label']} \nConfidence: ${(result['confidence'] * 100).toStringAsFixed(2)}%";
    });
  }

  Future<void> pickPDF() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null) return;

    final file = File(result.files.single.path!);

    setState(() {
      _pdf = file;
      _result = "Reading PDF...";
      _aiAnswer = "";
    });

    final bytes = await file.readAsBytes();
    final PdfDocument document = PdfDocument(inputBytes: bytes);

    String extractedText = '';

    for (int i = 0; i < document.pages.count; i++) {
      extractedText += PdfTextExtractor(
        document,
      ).extractText(startPageIndex: i);
    }

    document.dispose();

    setState(() {
      _pdfContext = extractedText; //  store full document AFTER extraction

      _result = extractedText.isNotEmpty
          ? extractedText.substring(0, 1000)
          : "No text found in PDF";
    });
  }

  Future<void> askAI() async {
    if (_result.isEmpty) return;
    if (_questionController.text.isEmpty) return;

    final question = _questionController.text;

    setState(() {
      _isAsking = true;
    });

    final answer = await _contextAI.askQuestion(
      context: _result,
      question: question,
    );
    log("response: $answer");

    setState(() {
      _chatHistory.add(ChatMessage(question: question, answer: answer));
      _isAsking = false;
    });

    _questionController.clear();
  }
}
