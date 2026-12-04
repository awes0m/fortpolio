import 'package:flutter/material.dart';

class MainMenuController extends ChangeNotifier {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int get selectedIndex => _selectedIndex;
  GlobalKey<ScaffoldState> get scaffoldkey => _scaffoldKey;

  final List<String> menuItems = [
    "Advisories",
    "Threat Intel",
    "Zero-Day",
    "Cloud Sec",
    "CVE Database",
    "Admin Portal",
  ];

  void openOrCloseDrawer() {
    if (_scaffoldKey.currentState != null) {
      if (_scaffoldKey.currentState!.isDrawerOpen) {
        _scaffoldKey.currentState!.closeDrawer();
      } else {
        _scaffoldKey.currentState!.openDrawer();
      }
    }
  }

  void setMenuIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}
