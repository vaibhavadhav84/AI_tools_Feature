import 'dart:developer';

import 'package:Flutter_AI_Feature/global/context_ai_service.dart';
import 'package:Flutter_AI_Feature/src/Employee_Ai_Assistant/chat_bubble.dart';
import 'package:Flutter_AI_Feature/src/Employee_Ai_Assistant/policy_service.dart';

import 'package:Flutter_AI_Feature/src/Image_PDF_analysis/chatmessagemodel.dart';
import 'package:flutter/material.dart';

class HRAssistantScreen extends StatefulWidget {
  const HRAssistantScreen({super.key});

  @override
  State<HRAssistantScreen> createState() => _HRAssistantScreenState();
}

class _HRAssistantScreenState extends State<HRAssistantScreen> {
  final PolicyService policyService = PolicyService();
  final ContextAIService aiService = ContextAIService();

  final TextEditingController controller = TextEditingController();

  List<ChatMessage> chatHistory = [];

  bool loading = false;

  String userRole = "Employee";
  bool policiesLoaded = false;

  @override
  void initState() {
    super.initState();
    initPolicies();
  }

  Future<void> initPolicies() async {
    await policyService.loadPolicies();

    setState(() {
      policiesLoaded = true;
    });
  }

  Future<void> askQuestion() async {
    if (!policiesLoaded) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Policies still loading")));
      return;
    }

    final question = controller.text.trim();

    log("User Question: $question");

    if (question.isEmpty) return;

    controller.clear();

    setState(() {
      loading = true;
    });

    String policyContext = policyService.searchPolicy(question, userRole);

    String answer = await aiService.explainPolicy(policyContext, question);

    log("AI Answer: $answer");

    setState(() {
      chatHistory.add(ChatMessage(question: question, answer: answer));

      loading = false;
    });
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
          "HR AI Assistant",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.lightBlue,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chatHistory.length,
              itemBuilder: (context, index) {
                final chat = chatHistory[index];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ChatBubble(text: chat.question, isQuestion: true),

                    ChatBubble(text: chat.answer, isQuestion: false),
                  ],
                );
              },
            ),
          ),

          if (loading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: "Ask HR policy question...",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                    ),
                    onPressed: askQuestion,
                    child: const Text(
                      "Ask",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
