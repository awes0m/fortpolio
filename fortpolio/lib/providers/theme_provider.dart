import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the active [ThemeMode] across the entire application.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
