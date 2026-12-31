import '../../../branding.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'listing.dart';
import 'responsive_table.dart';
import 'search_toolbar.dart';

// GetX 4 uses the Flutter SDK Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config.dart';
import '../domain/repository.dart';
import 'controller.dart';
import 'forms.dart';
import '../../operations/presentation/operations.dart';

const menu = {
  '/patients': ('Patients', Icons.people_outline),
  '/doctors': ('Doctors', Icons.medical_services_outlined),
  '/reports': ('Laboratory Reports', Icons.biotech),
  '/discharges': ('Discharge Summary', Icons.assignment_turned_in_outlined),
  '/templates': ('Discharge Templates', Icons.description_outlined),
  '/settings': ('Settings', Icons.settings_outlined),
};

class Workspace extends GetView<RegistryController> {
  final String route;
  final Widget navigator;
  final ValueNotifier<String?> detailTitle;
  const Workspace(this.route, this.navigator, this.detailTitle, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    Widget menuTile(
      BuildContext context,
      MapEntry<String, (String, IconData)> item,
    ) => ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      selected: item.key == route,
      selectedColor: Colors.white,
      selectedTileColor: teal,
      leading: Icon(item.value.$2),
      title: Text(item.value.$1, style: const TextStyle(fontSize: 14)),
      onTap: () {
        if (!wide) Scaffold.of(context).closeDrawer();
        if (item.key == route && detailTitle.value != null) {
          Get.key.currentState!.popUntil(
            (r) => r.settings.name == route || r.isFirst,
          );
          return;
        }
        if (item.key == route && Get.arguments == null) {
          return;
        }
        c.query.value = '';
        if (kIsWeb) {
          Get.offAllNamed(item.key);
          return;
        }
        if (detailTitle.value != null) {
          Get.key.currentState!.popUntil(
            (r) => r.settings.name == route || r.isFirst,
          );
        }
        Get.toNamed(item.key, preventDuplicates: false);
      },
    );
    final side = Material(
      shape: const Border(right: BorderSide(color: Color(0xffbcc9c7))),
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Obx(() {
              final brand = c.brand.value;
              return ListTile(
                leading: HospitalLogo(brand.logo),
                title: Text(
                  brand.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  moduleName,
                  style: TextStyle(fontSize: 12),
                ),
              );
            }),
            const Divider(),
            Expanded(
              child: Builder(
                builder: (context) => ListView(
                  key: const PageStorageKey('sidebar'),
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final item in menu.entries)
                      if (item.key != '/settings') menuTile(context, item),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Builder(
                builder: (context) => menuTile(
                  context,
                  MapEntry('/settings', menu['/settings']!),
                ),
              ),
            ),
            ListTile(
              iconColor: Theme.of(context).colorScheme.error,
              textColor: Theme.of(context).colorScheme.error,
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: c.logout,
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      drawer: wide ? null : Drawer(width: 256, child: side),
      body: Row(
        children: [
          if (wide) SizedBox(width: 256, child: side),
          Expanded(
            child: Column(
              children: [
                ValueListenableBuilder<String?>(
                  valueListenable: detailTitle,
                  builder: (_, detail, _) => AppBar(
                    toolbarHeight: 64,
                    centerTitle: false,
                    titleSpacing: wide ? 16 : 8,
                    titleTextStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff171d1c),
                    ),
                    shape: const Border(
                      bottom: BorderSide(color: Color(0xffbcc9c7)),
                    ),
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.transparent,
                    scrolledUnderElevation: 0,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    leading: detail == null
                        ? null
                        : BackButton(
                            onPressed: () => Get.key.currentState!.maybePop(),
                          ),
                    title: Text(detail ?? menu[route]!.$1),
                    actions: detail != null
                        ? const <Widget>[]
                        : [
                            if (route == '/discharges' &&
                                MediaQuery.sizeOf(context).width >= 600)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.sizeOf(context).width < 1200
                                        ? 220
                                        : 400,
                                  ),
                                  child: TextField(
                                    onChanged: (v) => c.query.value = v,
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.white,
                                      prefixIcon: Icon(Icons.search),
                                      hintText: 'Search by OP.No, Patient Name, or Summary Number',
                                    ),
                                  ),
                                ),
                              ),
                            IconButton(
                              tooltip: 'Refresh',
                              onPressed: () async {
                                if (await c.execute(c.refreshPage) &&
                                    context.mounted &&
                                    Get.currentRoute == route &&
                                    ![
                                      '/patients',
                                      '/reports',
                                      '/requests',
                                      '/bills',
                                    ].contains(route)) {
                                  Get.offNamed(
                                    route,
                                    preventDuplicates: false,
                                    arguments: Get.arguments,
                                  );
                                }
                              },
                              icon: const Icon(Icons.refresh),
                            ),
                            if (route == '/patients')
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: MediaQuery.sizeOf(context).width < 1200
                                    ? IconButton(
                                        tooltip: 'Add Patient',
                                        onPressed: () =>
                                            editPatient(Get.overlayContext!, c),
                                        icon: const Icon(Icons.person_add_alt),
                                      )
                                    : FilledButton.icon(
                                        onPressed: () =>
                                            editPatient(Get.overlayContext!, c),
                                        icon: const Icon(Icons.person_add_alt),
                                        label: const Text('Add Patient'),
                                      ),
                              ),
                            const SizedBox(width: 16),
                          ],
                  ),
                ),
                Obx(
                  () => c.busy.value
                      ? const LinearProgressIndicator()
                      : const SizedBox(height: 4),
                ),
                Obx(
                  () => c.error.value.isEmpty
                      ? const SizedBox.shrink()
                      : Text(
                          c.error.value,
                          style: const TextStyle(color: Colors.red),
                        ),
                ),
                Expanded(child: navigator),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

EdgeInsets outletPadding(double width) {
  if (width < 600) {
    return const EdgeInsets.symmetric(horizontal: 10, vertical: 10);
  }
  if (width < 1024) {
    return const EdgeInsets.symmetric(horizontal: 12, vertical: 12);
  }
  return const EdgeInsets.symmetric(horizontal: 16, vertical: 14);
}

class WorkspaceContent extends GetView<RegistryController> {
  final String route;
  const WorkspaceContent(this.route, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Material(
      color: surface,
      child: Column(
        children: [
          if (route == '/discharges' && MediaQuery.sizeOf(context).width < 600)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: TextField(
                onChanged: (v) => c.query.value = v,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search by OP.No, Patient Name, or Summary Number',
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: outletPadding(MediaQuery.sizeOf(context).width),
              child: route == '/settings'
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 976),
                        child: Operations(route, c),
                      ),
                    )
                  : switch (route) {
                      '/patients' => directory(context, c),
                      '/reports' => ReportDirectory(c),
                      _ => Operations(route, c),
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget directory(BuildContext context, RegistryController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchToolbar(
          searchField: TextField(
            onChanged: (v) => c.query.value = v.trim().toLowerCase(),
            decoration: const InputDecoration(
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.search),
              hintText: 'Search by OP.No, patient name or mobile number',
            ),
          ),
          trailing: Obx(
            () => Text(
              '${c.session == null ? c.patients.length : c.count.value} patients',
              style: const TextStyle(color: Color(0xff3d4948)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Flexible(
          child: Obx(() {
            final term = c.query.value;
            return Listing(c, 'patients', term, (page, pageNumber) {
              final offlineFiltered = page != null
                  ? null
                  : c.patients
                        .where(
                          (p) => '${number(p)} ${p.name} ${p.mobile}'
                              .toLowerCase()
                              .contains(term),
                        )
                        .toList();
              final total = page?.total ?? offlineFiltered!.length;
              final list = page != null
                  ? page.patients.take(kTablePageSize).toList()
                  : sliceTablePage(offlineFiltered!, pageNumber);
              final rows = <List<Widget>>[
                for (final p in list)
                  [
                    Text(
                      number(p),
                      style: const TextStyle(
                        fontFamily: 'SourceCodePro',
                        color: teal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(
                      '${p.age} ${p.unit} / ${p.sex}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      p.mobile.trim().isEmpty ? '-' : p.mobile,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: () => profile(context, c, p),
                          child: const Text(
                            'View Patient',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Edit Patient',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => editPatient(context, c, p),
                        ),
                        IconButton(
                          tooltip: 'Delete Patient',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            if (!await ask(
                              context,
                              'Delete patient?',
                              'Remove ${p.name} (${number(p)})? Patients with linked records will be archived. Unlinked patients will be permanently deleted.',
                            )) {
                              return;
                            }
                            await c.execute(() async {
                              await c.repo.deletePatient(p);
                              c.patients.removeWhere((v) => v.id == p.id);
                              await c.refreshPage();
                            });
                          },
                        ),
                      ],
                    ),
                  ],
              ];
              return (
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: ResponsiveDataTable(
                    columns: const [
                      ResponsiveTableColumn(label: 'OP.No', minWidth: 92),
                      ResponsiveTableColumn(
                        label: 'Patient Name',
                        minWidth: 168,
                        flex: 3,
                      ),
                      ResponsiveTableColumn(
                        label: 'Age / Gender',
                        minWidth: 110,
                        flex: 1,
                      ),
                      ResponsiveTableColumn(
                        label: 'Mobile Number',
                        minWidth: 124,
                        flex: 1,
                      ),
                      ResponsiveTableColumn(
                        label: 'Actions',
                        minWidth: 238,
                        alignment: Alignment.centerRight,
                      ),
                    ],
                    rows: rows,
                  ),
                ),
                total: total,
              );
            });
          }),
        ),
      ],
    );
  }
}
