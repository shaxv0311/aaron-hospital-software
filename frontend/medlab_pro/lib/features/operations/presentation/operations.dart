import 'package:medlab_pro/core/widgets/labeled_field.dart';

import '../../../branding.dart';
import 'developer_info.dart';

import 'package:file_selector/file_selector.dart';

import 'dart:convert';

import '../../registry/presentation/reference_range.dart';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../registry/presentation/controller.dart';
import '../../registry/presentation/forms.dart';
import '../../registry/presentation/documents.dart';
import '../../registry/presentation/responsive_table.dart';
import '../../registry/presentation/search_toolbar.dart';

class Operations extends StatefulWidget {
  final String route;
  final RegistryController c;
  const Operations(this.route, this.c, {super.key});
  @override
  State<Operations> createState() => _OperationsState();
}

class _OperationsState extends State<Operations> {
  RegistryController get c => widget.c;
  String get kind => widget.route.substring(1);
  late Future<List<HospitalEntry>> data = c.repo.list(kind);
  String search = '';
  final filter = Get.arguments as int?;
  final Map<int, int> _categoryPages = {};
  void reload() {
    if (mounted) {
      setState(() {
        data = c.repo.list(kind);
      });
    }
  }

  Future<void> remove(HospitalEntry item) async {
    if (await ask(
          context,
          'Delete ${item.title}?',
          'This removes the item from future selections. Existing reports remain unchanged.',
        ) &&
        await c.execute(() => c.repo.remove(item))) {
      reload();
    }
  }

  Future<bool> store(HospitalEntry item) async {
    final ok = await c.execute(() async {
      final saved = await c.repo.store(item);
      if (saved.kind == 'settings') c.applySettings(saved);
    });
    if (ok) reload();
    return ok;
  }

  Widget categoryActions(HospitalEntry item, List<HospitalEntry> items) => Wrap(
    children: [
      IconButton(
        tooltip: 'Edit Category',
        onPressed: () => category(item),
        icon: const Icon(Icons.edit_outlined),
      ),
      IconButton(
        tooltip: 'Delete Category',
        onPressed: () => remove(item),
        icon: const Icon(Icons.delete_outline),
      ),
      TextButton.icon(
        onPressed: () => testEditor(item, items),
        icon: const Icon(Icons.add),
        label: const Text('Add Test'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (kind == 'bills') {
      return ReportDirectory(c, bills: true, patient: filter);
    }
    return FutureBuilder<List<HospitalEntry>>(
      future: data,
      builder: (ctx, snap) {
        if (snap.hasError) {
          return Center(
            child: TextButton(
              onPressed: reload,
              child: const Text('Unable to load. Retry'),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data!;
        if (kind == 'settings') {
          return SettingsForm(
            key: ValueKey(items.firstOrNull?.revision),
            item: items.firstOrNull,
            c: c,
            save: store,
          );
        }
        return content(items);
      },
    );
  }

  Future<void> category([HospitalEntry? item]) async {
    final e =
        item?.copyWith() ?? HospitalEntry(kind: kind, title: '', content: '[]');
    String amount = money(e.total);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'Add Category' : 'Edit Category'),
        content: SizedBox(
          width: 470,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field('Category Name *', e.title, (v) => e.title = v.trim()),
              field('Category Price (Rs.) *', amount, (v) => amount = v),
              errors(c),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amount) ||
                  e.title.isEmpty) {
                c.error.value = 'Enter a category and valid price';
                return;
              }
              e.total = (double.parse(amount) * 100).round();
              if (await store(e) && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Category'),
          ),
        ],
      ),
    );
  }

  Future<void> testEditor(
    HospitalEntry item,
    List<HospitalEntry> items, [
    Map? original,
  ]) async {
    final t = original == null
        ? <String, dynamic>{
            'key': '${item.id}-${DateTime.now().microsecondsSinceEpoch}',
            'name': '',
            'unit': '',
            'range': '',
            'active': true,
          }
        : Map<String, dynamic>.from(original);
    var target = item;
    final range = ReferenceRange(t['range'] ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          original == null ? 'Add Laboratory Test' : 'Edit Laboratory Test',
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                field('Test Name *', t['name'], (v) => t['name'] = v.trim()),
                LabeledField(
                  'Category *',
                  DropdownButtonFormField<int>(
                    initialValue: item.id,
                    decoration: const InputDecoration(),
                    items: [
                      for (final e in items)
                        DropdownMenuItem(value: e.id, child: Text(e.title)),
                    ],
                    onChanged: (v) =>
                        target = items.firstWhere((e) => e.id == v),
                  ),
                ),
                field('Measurement Unit', t['unit'], (v) => t['unit'] = v),
                RangeFields(range),
                choice(
                  'Status *',
                  ['Active', 'Inactive'],
                  t['active'] ? 'Active' : 'Inactive',
                  (v) => t['active'] = v == 'Active',
                ),
                errors(c),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (t['name'].isEmpty) {
                c.error.value = 'Test name is required';
                return;
              }
              if (range.error != null) {
                c.error.value = range.error!;
                return;
              }
              t['range'] = range.value;
              final list = rows(target.content);
              final index = list.indexWhere((v) => v['key'] == t['key']);
              if (index < 0) {
                list.add(t);
              } else {
                list[index] = t;
              }
              if (original != null && target.id != item.id) {
                if (!await c.execute(() => c.repo.moveTest(item, target, t))) {
                  return;
                }
                reload();
              } else if (!await store(
                target.copyWith(content: jsonEncode(list)),
              )) {
                return;
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Test'),
          ),
        ],
      ),
    );
  }

  Widget content(List<HospitalEntry> items) {
    final narrow = MediaQuery.sizeOf(context).width < 640;
    final filtered = items
        .where((e) => '${e.title} ${e.content}'.toLowerCase().contains(search))
        .toList();
    return ListView(
      children: [
        SearchToolbar(
          searchField: TextField(
            onChanged: (v) => setState(() {
              search = v.toLowerCase();
              _categoryPages.clear();
            }),
            decoration: const InputDecoration(
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.search),
              hintText: 'Search by category or test',
            ),
          ),
          trailing: FilledButton.icon(
            onPressed: () => category(),
            icon: const Icon(Icons.add),
            label: const Text('Add Category'),
          ),
        ),
        const SizedBox(height: 14),
        for (final item in filtered)
          () {
            final catKey = item.id ?? item.title.hashCode;
            final allTests = rows(item.content).where((t) {
              if (search.isEmpty || item.title.toLowerCase().contains(search)) {
                return true;
              }
              return '${t['name'] ?? ''} ${t['unit'] ?? ''} ${t['range'] ?? ''}'
                  .toLowerCase()
                  .contains(search);
            }).toList();
            final safePage = clampTablePage(
              _categoryPages[catKey] ?? 1,
              allTests.length,
            );
            final pagedTests = sliceTablePage(allTests, safePage);
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: PageStorageKey(item.id),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  '${item.title}   (Rs. ${money(item.total)})',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text('${rows(item.content).length} tests'),
                trailing: narrow ? null : categoryActions(item, items),
                children: [
                  if (narrow)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: categoryActions(item, items),
                      ),
                    ),
                  ResponsiveDataTable(
                    headingColor: const Color(0xfff0f5f3),
                    emptyMessage: 'No tests in this category yet. Click Add Test to add one.',
                    columns: const [
                      ResponsiveTableColumn(
                        label: 'Test Name',
                        minWidth: 160,
                        flex: 2,
                      ),
                      ResponsiveTableColumn(
                        label: 'Measurement Unit',
                        minWidth: 130,
                        flex: 1,
                      ),
                      ResponsiveTableColumn(
                        label: 'Reference Range',
                        minWidth: 160,
                        flex: 2,
                      ),
                      ResponsiveTableColumn(
                        label: 'Status',
                        minWidth: 96,
                        flex: 0.6,
                      ),
                      ResponsiveTableColumn(
                        label: 'Actions',
                        minWidth: 124,
                        alignment: Alignment.centerRight,
                      ),
                    ],
                    rows: [
                      for (final t in pagedTests)
                        [
                          Text(
                            '${t['name'] ?? ''}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${t['unit'] ?? ''}'.isEmpty ? '-' : '${t['unit']}',
                            style: const TextStyle(fontFamily: 'SourceCodePro'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${t['range'] ?? ''}'.isEmpty
                                ? '-'
                                : '${t['range']}',
                            style: const TextStyle(fontFamily: 'SourceCodePro'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: t['active'] == true
                                  ? const Color(0xffdcfce7)
                                  : const Color(0xffeaeff0),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              t['active'] == true ? 'Active' : 'Inactive',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: t['active'] == true
                                    ? const Color(0xff14532d)
                                    : const Color(0xff3d4948),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit Test',
                                onPressed: () => testEditor(item, items, t),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete Test',
                                onPressed: () async {
                                  if (await ask(
                                    context,
                                    'Delete Test?',
                                    t['name'],
                                  )) {
                                    final tests = rows(
                                      item.content,
                                    )..removeWhere((v) => v['key'] == t['key']);
                                    if (await store(
                                      item.copyWith(content: jsonEncode(tests)),
                                    )) {
                                      setState(() {
                                        _categoryPages[catKey] = clampTablePage(
                                          safePage,
                                          tests.length,
                                        );
                                      });
                                    }
                                  }
                                },
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ],
                    ],
                  ),
                  PaginationFooter(
                    totalRecords: allTests.length,
                    currentPage: safePage,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    onPageChanged: (p) =>
                        setState(() => _categoryPages[catKey] = p),
                  ),
                ],
              ),
            );
          }(),
        if (filtered.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                items.isEmpty
                    ? 'Add a category to begin.'
                    : 'No matching categories or tests found.',
              ),
            ),
          ),
      ],
    );
  }
}

class SettingsForm extends StatefulWidget {
  final HospitalEntry? item;
  final RegistryController c;
  final Future<bool> Function(HospitalEntry) save;
  const SettingsForm({
    required this.item,
    required this.c,
    required this.save,
    super.key,
  });
  @override
  State<SettingsForm> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsForm> {
  Widget _editActions({
    required VoidCallback? cancel,
    required VoidCallback? save,
    required Widget label,
    Key? cancelKey,
    Key? saveKey,
  }) {
    const style = ButtonStyle(
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: OutlinedButton(
              key: cancelKey,
              style: style,
              onPressed: cancel,
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              key: saveKey,
              style: style,
              onPressed: save,
              child: label,
            ),
          ),
        ],
      ),
    );
  }

  bool _editing = false;
  bool _saving = false;
  late String _name = entry.title;

  void _cancel() => setState(() {
    _name = entry.title;
    data
      ..clear()
      ..addAll(decodeMap(entry.content));
    _editing = false;
  });

  Future<void> _saveHospital() async {
    final title = _name.trim();
    if (title.isEmpty) {
      Get.snackbar('Settings', 'Enter a hospital name');
      return;
    }
    final content = jsonEncode(data);
    setState(() => _saving = true);
    try {
      if (await widget.save(entry.copyWith(title: title, content: content))) {
        if (mounted) {
          entry.title = _name = title;
          entry.content = content;
          _editing = false;
        }
        Get.snackbar('Settings', 'Hospital settings saved');
      } else if (mounted) {
        Get.snackbar(
          'Settings',
          'Could not save hospital settings. Your changes are still here.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> chooseLogo() async {
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Hospital logo',
            extensions: ['png', 'jpg', 'jpeg'],
          ),
        ],
      );
      if (file == null) return;
      if (await file.length() > 262144) throw const FormatException();
      final bytes = await file.readAsBytes();
      if (logoBytes(base64Encode(bytes)) == null) {
        throw const FormatException();
      }
      if (mounted) setState(() => data['logo'] = base64Encode(bytes));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Choose a valid PNG or JPEG up to 256 KB and 1024 x 1024 pixels.',
            ),
          ),
        );
      }
    }
  }

  late final entry =
      widget.item?.copyWith(title: hospitalTitle(widget.item?.title)) ??
      HospitalEntry(kind: 'settings', title: defaultHospitalName, content: '');
  late final data = decodeMap(entry.content);

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      panel(
        'Hospital Details & Report Header / Footer',
        [
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HospitalLogo(logoBytes(data['logo']), size: 56),
              if (_editing) ...[
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => setState(() => data.remove('logo')),
                  child: const Text('Reset to Default Logo'),
                ),
                OutlinedButton.icon(
                  onPressed: _saving ? null : chooseLogo,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Upload Logo'),
                ),
              ],
            ],
          ),
          field(
            _editing ? 'Hospital Name *' : 'Hospital Name',
            _name,
            (v) => _name = v,
            key: ValueKey(('name', _editing)),
            readOnly: !_editing || _saving,
          ),
          for (final k in {
            'address': 'Hospital Address',
            'contact': 'Contact Number',
            'header': 'Report Header',
            'footer': 'Report Footer',
          }.entries)
            field(
              k.value,
              data[k.key] ?? '',
              (v) => data[k.key] = v,
              key: ValueKey((k.key, _editing)),
              readOnly: !_editing || _saving,
              lines: k.key == 'address' ? 2 : 1,
            ),
          if (_editing)
            _editActions(
              cancel: _saving ? null : _cancel,
              save: _saving ? null : _saveHospital,
              label: const Text(
                'Save Hospital Settings',
                textAlign: TextAlign.center,
              ),
            ),
        ],
        action: _editing
            ? null
            : IconButton(
                tooltip: 'Edit Hospital Details',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => setState(() => _editing = true),
              ),
      ),

      errors(widget.c),
      const DeveloperInfo(),
    ],
  );
}
