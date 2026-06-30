import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/auth_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QuizProvider>(context, listen: false).fetchQuestions();
    });
  }

  void _answerQuestion(String selectedAnswer, String correctAnswer) {
    if (selectedAnswer == correctAnswer) {
      _score += 20;
    }

    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    if (_currentIndex < quizProvider.questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      Provider.of<AuthProvider>(context, listen: false).saveScore(_score);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Kuis Selesai!'),
          content: Text('Skor kamu: $_score'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Kembali ke Dashboard'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);

    if (quizProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (quizProvider.errorMessage.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(quizProvider.errorMessage)),
      );
    }

    if (quizProvider.questions.isEmpty) {
      return const Scaffold(body: Center(child: Text('Tidak ada soal.')));
    }

    final currentQuestion = quizProvider.questions[_currentIndex];
    List<String> options = List<String>.from(
      currentQuestion['incorrect_answers'],
    );
    options.add(currentQuestion['correct_answer']);
    options.shuffle();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Soal ${_currentIndex + 1}/${quizProvider.questions.length}',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              currentQuestion['question']
                  .toString()
                  .replaceAll('&quot;', '"')
                  .replaceAll('&#039;', "'"),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...options
                .map(
                  (option) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: ElevatedButton(
                      onPressed: () => _answerQuestion(
                        option,
                        currentQuestion['correct_answer'],
                      ),
                      child: Text(
                        option
                            .replaceAll('&quot;', '"')
                            .replaceAll('&#039;', "'"),
                      ),
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }
}
