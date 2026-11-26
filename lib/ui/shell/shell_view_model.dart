import 'package:egrado/ui/core/view_model.dart';

enum AppTab { tests, classes, account }

class ShellViewModel extends ViewModel {
  AppTab _tab = AppTab.tests;

  AppTab get tab => _tab;

  /// Goes up by one each time the workspace is emptied; the shell then
  /// closes every open screen.
  int get resets => _resets;
  int _resets = 0;

  /// Closes every tab's open screens and shows the (now empty) Classes.
  void startOver() {
    _resets++;
    _tab = AppTab.classes;
    notifyListeners();
  }

  /// Returns true when the teacher tapped the tab they're already on, which
  /// takes them back to the top of that tab.
  bool select(AppTab tab) {
    if (tab == _tab) return true;
    _tab = tab;
    notifyListeners();
    return false;
  }
}
