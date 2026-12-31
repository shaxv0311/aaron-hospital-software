import 'package:aaron_hospital_client/aaron_hospital_client.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show SystemNavigator;
// GetX 4 uses the Flutter SDK Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'config.dart';
import 'branding.dart';
import 'features/registry/presentation/controller.dart';
import 'features/registry/presentation/forms.dart';
import 'features/registry/presentation/workspace.dart';
import 'features/registry/domain/repository.dart';

class HospitalApp extends StatefulWidget {
  final Registry repository;
  const HospitalApp(this.repository, {super.key});
  @override
  State<HospitalApp> createState() => _HospitalAppState();
}

class _HospitalAppState extends State<HospitalApp> with WidgetsBindingObserver {
  @override
  Future<bool> didPushRouteInformation(RouteInformation info) async {
    final location = destination(info.uri.toString());
    if (details.currentLocation == location) return true;
    details.browserLocation = location;
    controller.query.value = '';
    final top = details.currentRoute;
    final prev = details.previousRoute;
    if (top is PopupRoute &&
        top.settings is DetailSettings &&
        prev != null &&
        prev.settings.name == location &&
        (Get.key.currentState?.canPop() ?? false)) {
      Get.key.currentState!.pop();
    } else if (Get.currentRoute != location ||
        details.currentLocation != location) {
      Get.offAllNamed(location);
    }
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.refreshBrand(fresh: true);
    }
  }

  late final controller = RegistryController(widget.repository);
  late final String requested;

  @override
  void initState() {
    super.initState();
    // Selecting a history mode can reset the engine's default route.
    requested = destination(
      kIsWeb
          ? Uri.base.fragment
          : WidgetsBinding.instance.platformDispatcher.defaultRouteName,
    );
    WidgetsBinding.instance.addObserver(this);
    if (kIsWeb) {
      SystemNavigator.selectMultiEntryHistory();
    }
    active.value = baseRoute(requested);
    controller.initialize();
  }

  final details = _DetailObserver();
  final active = ValueNotifier<String?>(null);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    details.title.dispose();
    details.topRoute.dispose();
    active.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    late final GetMaterialApp app;
    app = GetMaterialApp(
      title: defaultWindowTitle,
      debugShowCheckedModeBanner: false,
      theme: theme,
      initialRoute: requested,
      initialBinding: RegistryBinding(controller),
      navigatorObservers: [details],
      defaultTransition: Transition.noTransition,
      transitionDuration: Duration.zero,
      routingCallback: (event) {
        final name = baseRoute(event?.current ?? '');
        if (!menu.containsKey(name)) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          active.value = name;
        });
      },
      builder: (_, navigator) => BrandTitle(
        controller,
        ValueListenableBuilder<String?>(
          valueListenable: active,
          // The standard WidgetsApp navigator selects single-entry history.
          // Keep GetX route generation and let the observer publish web history once.
          child: kIsWeb
              ? Navigator(
                  key: Get.key,
                  initialRoute: app.initialRoute,
                  onGenerateRoute: app.generator,
                  onGenerateInitialRoutes: (_, name) =>
                      app.initialRoutesGenerate(name),
                  observers: [
                    GetObserver(app.routingCallback, Get.routing),
                    details,
                  ],
                )
              : navigator,
          builder: (_, route, child) => route == null
              ? child!
              : _ShellOverlay(child: Workspace(route, child!, details.title)),
        ),
      ),
      getPages: [
        for (final route in [
          ...menu.keys,
          '/patients/:id',
          '/patients/:id/edit',
          '/reports/:id',
          '/discharges/:id',
          '/discharges/:id/edit',
        ])
          GetPage(
            name: route,
            page: () => Builder(
              builder: (ctx) {
                final current =
                    ModalRoute.of(ctx)?.settings.name ?? Get.currentRoute;
                final location = destination(current);
                final base = baseRoute(route);
                if (route.contains(':')) {
                  return _OpenDetail(location, controller, details);
                }
                return WorkspaceContent(base);
              },
            ),
          ),
      ],
    );
    return app;
  }
}

String baseRoute(String value) =>
    '/${Uri.tryParse(value)?.pathSegments.firstOrNull ?? ''}';
String destination(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      !menu.containsKey(baseRoute(value))) {
    return '/patients';
  }
  final parts = uri.pathSegments;
  if (parts.length == 1) return value;
  final editable =
      parts.first == 'patients' ||
      parts.first == 'discharges' ||
      (parts.first == 'reports' && menu.containsKey('/requests'));
  if (parts.length == 2 &&
      parts.last == 'new' &&
      (parts.first == 'patients' || parts.first == 'discharges')) {
    return value;
  }
  if ((parts.length == 2 ||
          (parts.length == 3 && editable && parts.last == 'edit')) &&
      (editable || parts.first == 'reports') &&
      int.tryParse(parts[1]) != null) {
    return value;
  }
  return baseRoute(value);
}

class _OpenDetail extends StatefulWidget {
  const _OpenDetail(this.location, this.c, this.details);
  final String location;
  final RegistryController c;
  final _DetailObserver details;
  @override
  State<_OpenDetail> createState() => _OpenDetailState();
}

class _OpenDetailState extends State<_OpenDetail> {
  bool failed = false;
  bool loading = true;
  bool completed = false;
  ModalRoute<dynamic>? ownRoute;

  @override
  void initState() {
    super.initState();
    widget.details.topRoute.addListener(_checkReturn);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ownRoute = ModalRoute.of(context);
        open();
      }
    });
  }

  @override
  void dispose() {
    widget.details.topRoute.removeListener(_checkReturn);
    super.dispose();
  }

  void _checkReturn() {
    if (!completed || !mounted) return;
    if (identical(widget.details.topRoute.value, ownRoute) &&
        (ownRoute?.isCurrent ?? false)) {
      Get.offNamed(baseRoute(widget.location));
    }
  }

  Future<void> open() async {
    final c = widget.c;
    final parts = Uri.parse(widget.location).pathSegments;
    final base = baseRoute(widget.location);
    final id = parts.length > 1 ? int.tryParse(parts[1]) : null;
    try {
      if (base == '/discharges') {
        Get.offNamed(
          '/discharges?compose=${parts.length > 1 ? parts[1] : 'new'}',
        );
        return;
      }
      if (base == '/patients' && parts.length > 1 && parts[1] == 'new') {
        await editPatient(context, c);
      } else {
        if (id == null) throw const FormatException();
        final people = base == '/patients';
        final Patient p;
        final LabReport? r;
        if (c.session != null) {
          final page = await c.session!.directory((
            people ? 'patients' : 'reports',
            '',
            0,
            people ? id : null,
            people ? null : id,
            null,
            null,
          ));
          p = page.patients.single;
          r = people ? null : page.reports.single;
        } else {
          if (c.patients.isEmpty) await c.loadPatients();
          if (people) {
            p = c.patients.firstWhere((item) => item.id == id);
            r = null;
          } else {
            final reports = c.reports.isEmpty
                ? await c.repo.reports()
                : c.reports;
            r = reports.firstWhere((item) => item.id == id);
            p = c.patients.firstWhere((item) => item.id == r!.patientId);
          }
        }
        if (!mounted) return;
        if (ownRoute != null && !ownRoute!.isCurrent) return;
        if (mounted) setState(() => loading = false);
        if (people) {
          if (parts.length == 3) {
            await editPatient(context, c, p);
          } else {
            await profile(context, c, p);
          }
        } else {
          await showReport(context, c, p, r!);
        }
      }
      completed = true;
      if (mounted && (ownRoute?.isCurrent ?? true)) {
        Get.offNamed(base);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Material(
    color: surface,
    child: Center(
      child: failed
          ? TextButton(
              onPressed: () {
                setState(() {
                  failed = false;
                  loading = true;
                });
                open();
              },
              child: const Text('Record unavailable. Retry'),
            )
          : loading
          ? const CircularProgressIndicator()
          : const SizedBox.shrink(),
    ),
  );
}

// The fixed toolbar lives above the page Navigator and needs an overlay
// for tooltips and text selection controls.
class _ShellOverlay extends StatefulWidget {
  const _ShellOverlay({required this.child});
  final Widget child;

  @override
  State<_ShellOverlay> createState() => _ShellOverlayState();
}

class _ShellOverlayState extends State<_ShellOverlay> {
  late final entry = OverlayEntry(builder: (_) => widget.child);

  @override
  void didUpdateWidget(_ShellOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    entry.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [entry]);
}

class _DetailObserver extends NavigatorObserver {
  String? browserLocation;
  String? currentLocation;
  Route<dynamic>? currentRoute;
  Route<dynamic>? previousRoute;
  final title = ValueNotifier<String?>(null);
  final topRoute = ValueNotifier<Route<dynamic>?>(null);
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    final settings = topRoute.settings;
    if (settings is! DetailSettings && topRoute is PopupRoute) return;
    currentRoute = topRoute;
    previousRoute = previousTopRoute;
    final location = settings.name;
    currentLocation = location;
    if (kIsWeb && location != null && location != browserLocation) {
      final replace =
          browserLocation == null || browserLocation!.contains('?compose=');
      browserLocation = location;
      SystemNavigator.routeInformationUpdated(
        uri: Uri.parse(location),
        replace: replace,
      );
    }
    final next = settings is DetailSettings ? settings.title : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigator != null) {
        title.value = next;
        this.topRoute.value = topRoute;
      }
    });
  }
}

class BrandTitle extends StatelessWidget {
  const BrandTitle(this.controller, this.child, {super.key});
  final RegistryController controller;
  final Widget child;
  @override
  Widget build(BuildContext context) => Obx(
    () => Title(
      title: controller.brand.value.windowTitle,
      color: teal,
      child: child,
    ),
  );
}
