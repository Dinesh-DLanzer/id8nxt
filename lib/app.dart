import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'controllers/visits_controller.dart';
import 'data/sync_service.dart';
import 'data/visit_repository.dart';
import 'screens/todays_visits_screen.dart';
import 'theme.dart';

class FieldnoteApp extends StatelessWidget {
  const FieldnoteApp({
    required this.repository,
    required this.remoteService,
    super.key,
  });

  final VisitRepository repository;
  final VisitRemoteService remoteService;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Fieldnote',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [DefaultMaterialLocalizations.delegate],
      // GetX still hosts the navigator in the SDK's Material app.
      builder: (context, child) => Theme(
        data: fieldnoteTheme,
        child: ScaffoldMessenger(child: child!),
      ),
      initialBinding: BindingsBuilder(() {
        Get.lazyPut<VisitsController>(
          () => VisitsController(
            repository,
            SyncService(repository, remoteService),
          ),
        );
      }),
      home: const TodaysVisitsScreen(),
    );
  }
}
