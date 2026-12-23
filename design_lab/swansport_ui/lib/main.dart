import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'demo_data/demo_controller.dart';
import 'design_system/themes/swan_themes.dart';
import 'preview/preview_hub.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SwanSportUiLabApp());
}

class SwanSportUiLabApp extends StatefulWidget {
  const SwanSportUiLabApp({super.key, this.initialSurface, this.initialThemeMode});

  final PreviewSurface? initialSurface;
  final ThemeMode? initialThemeMode;

  @override
  State<SwanSportUiLabApp> createState() => _SwanSportUiLabAppState();
}

class _SwanSportUiLabAppState extends State<SwanSportUiLabApp> {
  late final DemoController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DemoController();
    if (widget.initialSurface != null) _controller.switchSurface(widget.initialSurface!);
    if (widget.initialThemeMode != null) _controller.setThemeMode(widget.initialThemeMode!);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => MaterialApp(
        title: 'SwanSport UI — Tasarım Laboratuvarı',
        debugShowCheckedModeBanner: false,
        theme: SwanThemes.light(),
        darkTheme: SwanThemes.dark(),
        themeMode: _controller.themeMode,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: PreviewHub(controller: _controller),
      ),
    );
  }
}
