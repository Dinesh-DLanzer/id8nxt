import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app.dart';
import 'data/sync_service.dart';
import 'data/visit_repository.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var hiveInitialized = false;

  Future<FieldnoteApp> openApp() async {
    if (!hiveInitialized) {
      await Hive.initFlutter();
      hiveInitialized = true;
    }
    final box = await Hive.openBox<String>('visits');
    final repository = HiveVisitRepository(box);
    await repository.recoverInterrupted();
    return FieldnoteApp(
      repository: repository,
      remoteService: const FakeVisitRemoteService(),
    );
  }

  try {
    runApp(await openApp());
  } catch (_) {
    runApp(_StartupError(openApp: openApp));
  }
}

class _StartupError extends StatefulWidget {
  const _StartupError({required this.openApp});

  final Future<FieldnoteApp> Function() openApp;

  @override
  State<_StartupError> createState() => _StartupErrorState();
}

class _StartupErrorState extends State<_StartupError> {
  FieldnoteApp? _app;
  bool _isRetrying = false;

  Future<void> _retry() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    try {
      final app = await widget.openApp();
      if (mounted) setState(() => _app = app);
    } catch (_) {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_app case final app?) return app;
    return MaterialApp(
      title: 'Fieldnote',
      debugShowCheckedModeBanner: false,
      theme: fieldnoteTheme,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _isRetrying
                          ? 'Opening saved visits…'
                          : 'Fieldnote couldn’t open your saved visits.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _isRetrying ? null : _retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
