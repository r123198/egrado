import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/links/results_publisher.dart';
import 'package:egrado/data/repositories/attendance_repository.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/exam_repository.dart';
import 'package:egrado/data/repositories/graded_task_repository.dart';
import 'package:egrado/data/repositories/result_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/data/sync/sync_engine.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/data/sync/sync_store.dart';
import 'package:egrado/services/class_record_engine.dart';
import 'package:egrado/services/class_record_file_service.dart';
import 'package:egrado/services/link_share_service.dart';
import 'package:egrado/services/name_list_reader.dart';
import 'package:egrado/services/photo_service.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/services/sheet_camera.dart';
import 'package:egrado/services/results_export_service.dart';
import 'package:egrado/services/roster_file_service.dart';
import 'package:egrado/services/sheet_print_service.dart';
import 'package:egrado/services/sheet_reader.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/ui/core/plan_access.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Composition root: every repository and service the ViewModels use.
/// Tests pass their own [database] and fakes for device features.
///
/// With a [syncRemote], every change is also uploaded to the cloud (and
/// changes from other devices downloaded); without one, the data stays on
/// this device only.
List<SingleChildWidget> appProviders({
  required AppDatabase database,
  SyncRemote? syncRemote,
  ResultsLinkRepository? links,
  LinkShareService? linkSharer,
  PhotoService? photos,
  SheetCameras? cameras,
  SheetReader? reader,
  NameListReader? nameReader,
  SheetPrintService? printer,
  ResultsExportService? exporter,
  ClassRecordFileService? recordFiles,
  ClassRecordEngine? recordEngine,
  RosterFileService? rosterFiles,
  bool? onWeb,
  PurchaseService? purchases,
}) => [
  Provider<AppDatabase>(
    create: (_) => database,
    dispose: (_, db) => db.close(),
  ),
  // Started at once (not lazily) so uploads begin as soon as the teacher
  // signs in. Null when this session doesn't sync.
  Provider<SyncEngine?>(
    lazy: false,
    create: (c) {
      if (syncRemote == null) return null;
      final db = c.read<AppDatabase>();
      return SyncEngine(
        store: SyncStore(db),
        remote: syncRemote,
        localChanges: db.tableUpdates().map((_) {}),
      )..start();
    },
    dispose: (_, engine) => engine?.dispose(),
  ),
  Provider<ClassRepository>(
    create: (c) => DriftClassRepository(c.read<AppDatabase>()),
  ),
  Provider<ExamRepository>(
    create: (c) => DriftExamRepository(c.read<AppDatabase>()),
  ),
  Provider<ResultRepository>(
    create: (c) => DriftResultRepository(c.read<AppDatabase>()),
  ),
  Provider<ClassRecordRepository>(
    create: (c) => DriftClassRecordRepository(c.read<AppDatabase>()),
  ),
  Provider<GradedTaskRepository>(
    create: (c) => DriftGradedTaskRepository(c.read<AppDatabase>()),
  ),
  Provider<AttendanceRepository>(
    create: (c) => DriftAttendanceRepository(c.read<AppDatabase>()),
  ),
  Provider<WorkspaceRepository>(
    create: (c) => DriftWorkspaceRepository(c.read<AppDatabase>()),
  ),
  // Follows the account's Pro (provided above these, by the root) and the
  // classes, for every screen.
  ChangeNotifierProxyProvider<AccountProfile?, PlanAccess>(
    create: (c) => PlanAccess(
      classes: c.read<ClassRepository>(),
      workspace: c.read<WorkspaceRepository>(),
      onWeb: onWeb ?? kIsWeb,
    ),
    update: (_, profile, access) => access!..setProfile(profile),
  ),
  Provider<PurchaseService>(create: (_) => purchases ?? const NoPurchases()),
  Provider<ResultsLinkRepository>(
    create: (_) => links ?? const NoResultsLinks(),
  ),
  Provider<ResultsPublisher>(
    create: (c) => ResultsPublisher(
      links: c.read<ResultsLinkRepository>(),
      classes: c.read<ClassRepository>(),
      exams: c.read<ExamRepository>(),
      records: c.read<ClassRecordRepository>(),
      tasks: c.read<GradedTaskRepository>(),
      attendance: c.read<AttendanceRepository>(),
    ),
  ),
  Provider<LinkShareService>(
    create: (_) => linkSharer ?? const DeviceLinkShareService(),
  ),
  Provider<PhotoService>(create: (_) => photos ?? ImagePickerPhotoService()),
  Provider<SheetCameras>(create: (_) => cameras ?? const DeviceSheetCameras()),
  Provider<SheetReader>(create: (_) => reader ?? const BackgroundSheetReader()),
  Provider<NameListReader>(
    create: (_) => nameReader ?? const OnDeviceNameListReader(),
  ),
  Provider<SheetPrintService>(
    create: (_) => printer ?? const PdfSheetPrintService(),
  ),
  Provider<ResultsExportService>(
    create: (_) => exporter ?? const CsvShareExportService(),
  ),
  Provider<ClassRecordFileService>(
    create: (_) => recordFiles ?? const DeviceClassRecordFileService(),
  ),
  Provider<ClassRecordEngine>(
    create: (_) => recordEngine ?? const IsolateClassRecordEngine(),
  ),
  Provider<RosterFileService>(
    create: (_) => rosterFiles ?? const DeviceRosterFileService(),
  ),
];

/// Wraps [child] with [appProviders].
class AppProviders extends StatelessWidget {
  const AppProviders({
    super.key,
    required this.database,
    required this.child,
    this.syncRemote,
    this.links,
    this.purchases,
  });

  final AppDatabase database;
  final SyncRemote? syncRemote;
  final ResultsLinkRepository? links;
  final PurchaseService? purchases;
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: appProviders(
      database: database,
      syncRemote: syncRemote,
      links: links,
      purchases: purchases,
    ),
    child: child,
  );
}
