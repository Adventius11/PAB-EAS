import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class QuizProvider with ChangeNotifier {
  List<dynamic> _questions = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<dynamic> get questions => _questions;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchQuestions() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(
          'https://opentdb.com/api.php?amount=5&category=18&type=multiple',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _questions = data['results'];
      } else {
        _errorMessage = 'Gagal memuat data dari server.';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan jaringan atau offline.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
