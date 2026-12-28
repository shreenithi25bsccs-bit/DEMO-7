import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hobbies.dart';
import 'models.dart';

/// Offline-first state store. Everything stays on this device.
class HobbyHuntStore extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  HobbyHuntStore({SharedPreferences? prefs}) : _prefs = prefs;

  static const _storageKey = 'hobbyhunt_state_v1';
  static const _maxCreations = 12;

  final SharedPreferences? _prefs;

  String activeHobbyId = 'drawing';
  final Map<String, Set<int>> completedDays = {};
  final Set<String> ownedStarters = {};
  final List<MoodEntry> moods = [];
  final List<SavedCreation> creations = [];
  bool? darkModeOverride;
  int paperToneIndex = 0;

  Hobby get activeHobby => HobbyHuntData.byId(activeHobbyId);

  Future<SharedPreferences> get _preferences async => _prefs ?? SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _preferences;
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      activeHobbyId = json['activeHobbyId'] as String? ?? 'drawing';
      final days = json['completedDays'] as Map<String, dynamic>? ?? {};
      completedDays
        ..clear()
        ..addAll(days.map((key, value) => MapEntry(
              key,
              (value as List<dynamic>).cast<int>().toSet(),
            )));
      ownedStarters
        ..clear()
        ..addAll((json['ownedStarters'] as List<dynamic>? ?? []).cast<String>());
      moods
        ..clear()
        ..addAll((json['moods'] as List<dynamic>? ?? [])
            .map((e) => MoodEntry.fromJson(e as Map<String, dynamic>)));
      creations
        ..clear()
        ..addAll((json['creations'] as List<dynamic>? ?? [])
            .map((e) => SavedCreation.fromJson(e as Map<String, dynamic>)));
      darkModeOverride = json['darkModeOverride'] as bool?;
      paperToneIndex = json['paperToneIndex'] as int? ?? 0;
      notifyListeners();
    } catch (_) {
      // Ignore corrupted cache and start fresh.
    }
  }

  Future<void> _persist() async {
    final prefs = await _preferences;
    await prefs.setString(_storageKey, jsonEncode({
          'activeHobbyId': activeHobbyId,
          'completedDays': completedDays.map((key, value) => MapEntry(key, value.toList())),
          'ownedStarters': ownedStarters.toList(),
          'moods': moods.map((e) => e.toJson()).toList(),
          'creations': creations.map((e) => e.toJson()).toList(),
          'darkModeOverride': darkModeOverride,
          'paperToneIndex': paperToneIndex,
        }));
  }

  Future<void> selectHobby(String id) async {
    activeHobbyId = id;
    notifyListeners();
    await _persist();
  }

  Future<void> toggleDay(String hobbyId, int day) async {
    final set = completedDays.putIfAbsent(hobbyId, () => <int>{});
    if (!set.add(day)) set.remove(day);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleStarter(String itemKey) async {
    if (!ownedStarters.add(itemKey)) ownedStarters.remove(itemKey);
    notifyListeners();
    await _persist();
  }

  Future<void> addMood(MoodEntry entry) async {
    moods.insert(0, entry);
    notifyListeners();
    await _persist();
  }

  Future<void> addCreation(SavedCreation creation) async {
    creations.insert(0, creation);
    if (creations.length > _maxCreations) creations.removeRange(_maxCreations, creations.length);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteCreation(String id) async {
    creations.removeWhere((c) => c.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> setDarkMode(bool? value) async {
    darkModeOverride = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setPaperTone(int index) async {
    paperToneIndex = index % 3;
    notifyListeners();
    await _persist();
  }
}
