import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../models/qa_model.dart';

class QAProvider with ChangeNotifier {
  static const String _storageKey = 'qa_data_list';
  static const String _indexKey = 'qa_current_index';

  int currentIndex = 0;
  List<QA> _qaList = [];
  bool _isLoading = false;
  
  String _currentAnnotatorName = "Guest";
  String _currentAnnotatorId = "GUEST_001";

  List<QA> get items => _qaList;
  bool get isLoading => _isLoading;
  bool get hasData => _qaList.isNotEmpty;
  
  String get currentAnnotatorName => _currentAnnotatorName;
  String get currentAnnotatorId => _currentAnnotatorId;
  
  QA get currentQA => _qaList.isNotEmpty ? _qaList[currentIndex] : QA(id: '', question: '', context: '');

  QAProvider() {
    _loadFromLocalStorage();
  }

  Future<void> _saveToLocalStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(_qaList.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encodedData);
    await prefs.setInt(_indexKey, currentIndex);
  }

  Future<void> _loadFromLocalStorage() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? encodedData = prefs.getString(_storageKey);
      currentIndex = prefs.getInt(_indexKey) ?? 0;

      if (encodedData != null) {
        final List<dynamic> decodedData = jsonDecode(encodedData);
        _qaList = decodedData.map((item) => QA.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint("Error loading from local storage: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void next() {
    if (_qaList.isNotEmpty) {
      _qaList[currentIndex].annotatorName = _currentAnnotatorName;
      _qaList[currentIndex].annotatorId = _currentAnnotatorId;
    }

    if (currentIndex < _qaList.length - 1) {
      currentIndex++;
      _saveToLocalStorage();
      notifyListeners();
    }
  }

  void previous() {
    if (currentIndex > 0) {
      currentIndex--;
      _saveToLocalStorage();
      notifyListeners();
    }
  }

  bool get isFinished => _qaList.isEmpty || currentIndex == _qaList.length - 1;

  void reset() {
    _qaList = [];
    currentIndex = 0;
    _saveToLocalStorage();
    notifyListeners();
  }

  /// Loads data from a JSON file selected by the user
  Future<String?> pickAndLoadJsonFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null) return null; // User cancelled

      _isLoading = true;
      notifyListeners();

      final file = File(result.files.single.path!);
      final String jsonContent = await file.readAsString();
      
      if (loadFromJson(jsonContent)) {
        _isLoading = false;
        notifyListeners();
        return null; // Success
      } else {
        _isLoading = false;
        notifyListeners();
        return "Invalid JSON format. Please ensure it is a list of QA objects.";
      }
    } catch (e) {
      debugPrint("JSON Load Error: $e");
      _isLoading = false;
      notifyListeners();
      return "Error reading file: ${e.toString()}";
    }
  }

  bool loadFromJson(String jsonString) {
    if (jsonString.trim().isEmpty) return false;
    try {
      final List<dynamic> data = jsonDecode(jsonString);
      _qaList = data.map((item) => QA.fromJson(item)).toList();
      currentIndex = 0;
      _saveToLocalStorage();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error parsing JSON: $e");
      return false;
    }
  }

  void loadSampleData() {
    _qaList = [
      QA(id: '1', question: 'Sample Question 1?', context: 'This is context 1.'),
      QA(id: '2', question: 'Sample Question 2?', context: 'This is context 2.'),
    ];
    currentIndex = 0;
    _saveToLocalStorage();
    notifyListeners();
  }

  // Add a method to specifically save an annotation when changed
  void updateCurrentAnnotation() {
    _saveToLocalStorage();
    notifyListeners();
  }
}
