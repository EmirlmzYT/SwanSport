import 'package:flutter/widgets.dart';

/// Optional actions supplied only by a test entrypoint.
class TestCenterActions extends InheritedWidget {
  const TestCenterActions(
      {required this.open, required super.child, super.key});
  final void Function(BuildContext context) open;
  static TestCenterActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TestCenterActions>();
  @override
  bool updateShouldNotify(TestCenterActions oldWidget) =>
      open != oldWidget.open;
}
