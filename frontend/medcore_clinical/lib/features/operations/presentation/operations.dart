import 'package:medcore_clinical/core/widgets/labeled_field.dart';

import '../../../branding.dart';
import 'developer_info.dart';

import 'package:file_selector/file_selector.dart';

import 'dart:convert';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config.dart';
import '../../../core/widgets/date_picker_field.dart';
import '../../registry/domain/repository.dart';
import '../../registry/presentation/controller.dart';
import '../../registry/presentation/forms.dart';
import '../../registry/presentation/documents.dart';
import '../../registry/presentation/responsive_table.dart';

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
  late final filter =
      int.tryParse(Get.parameters['patient'] ?? '') ?? Get.arguments as int?;
  final Map<String, int> _templatePages = {};
  int _summaryPage = 1;
  String _lastQuery = '';
  DateTime? fromDate, toDate;
  late final Worker _revisionWorker = ever(widget.c.revision, (_) => reload());
  @override
  void initState() {
    super.initState();
    _lastQuery = c.query.value;
    final id = Get.parameters['compose'];
    if (kind == 'discharges' && id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final entries = await data;
          if (mounted) {
            await compose(
              id == 'new'
                  ? null
                  : entries.firstWhere((e) => e.id == int.tryParse(id)),
            );
          }
        } catch (_) {
          if (mounted) c.error.value = 'Summary unavailable. Refresh to retry.';
        }
      });
    }
  }

  @override
  void dispose() {
    _revisionWorker.dispose();
    super.dispose();
  }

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Unable to load records from the server. Check your connection and retry.',
                  style: TextStyle(color: Color(0xffba1a1a)),
                ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: reload, child: const Text('Retry')),
              ],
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

  String status = 'All';
  Future<void> templateEditor(String section, [HospitalEntry? original]) async {
    final e =
        original?.copyWith() ??
        HospitalEntry(kind: kind, title: '', content: '');
    final editor = TextEditingController(
      text: decodeMap(e.content)['text'] ?? '',
    );
    final focus = FocusNode();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(original == null ? 'Add Template' : 'Edit Template'),
        content: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(section),
                field('Template Title *', e.title, (v) => e.title = v.trim()),
                LabeledField(
                  'Template Content *',
                  TextField(
                    controller: editor,
                    focusNode: focus,
                    maxLines: 7,
                    decoration: const InputDecoration(),
                  ),
                ),
                Wrap(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.add_box_outlined),
                      label: const Text('Insert Input Field'),
                      onPressed: () async {
                        final pos = editor.selection;
                        String name = '';
                        final yes = await showDialog<bool>(
                          context: ctx,
                          builder: (dialog) => AlertDialog(
                            title: const Text('Insert Input Field'),
                            content: field(
                              'Input Field Name *',
                              '',
                              (v) => name = v.trim(),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialog),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(dialog, true),
                                child: const Text('Insert at Cursor'),
                              ),
                            ],
                          ),
                        );
                        if (yes != true ||
                            name.isEmpty ||
                            name.contains(RegExp('[{}]'))) {
                          return;
                        }
                        editor.value = insertToken(editor.text, pos, name);
                        focus.requestFocus();
                      },
                    ),
                    TextButton(
                      onPressed: () => viewTemplate(ctx, e.title, editor.text),
                      child: const Text('Preview'),
                    ),
                  ],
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
              if (e.title.isEmpty ||
                  editor.text.trim().isEmpty ||
                  editor.text.replaceAll(token, '').contains(RegExp('[{}]'))) {
                c.error.value = 'Enter title and complete input fields';
                return;
              }
              e.content = jsonEncode({
                'section': section,
                'text': editor.text,
                'fields': token
                    .allMatches(editor.text)
                    .map((m) => m[1])
                    .toList(),
              });
              if (await store(e) && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void viewTemplate(BuildContext ctx, String title, String text) {
    showDialog<void>(
      context: ctx,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 580,
          child: SingleChildScrollView(
            child: inlineFields(text, 'preview', {}),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> doctorDialog([HospitalEntry? source, bool view = false]) async {
    final e =
        source?.copyWith() ??
        HospitalEntry(kind: 'doctors', title: '', content: '');
    final form = GlobalKey<FormState>();
    Widget doctorPair(Widget left, Widget right) =>
        MediaQuery.sizeOf(context).width < 660
        ? Column(mainAxisSize: MainAxisSize.min, children: [left, right])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 16),
              Expanded(child: right),
            ],
          );
    Widget input(String label, String? value, ValueChanged<String> update) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: LabeledField(
            !view && (label == 'Doctor Name' || label == 'Qualification')
                ? '$label *'
                : label,
            TextFormField(
              initialValue: value,
              readOnly: view,
              onChanged: (v) => update(v.trim()),
              maxLines: label == 'Address' ? 2 : 1,
              decoration: const InputDecoration(),
              validator: (v) {
                if (label != 'Doctor Name' &&
                    label != 'Qualification' &&
                    (v == null || v.trim().isEmpty)) {
                  return null;
                }
                if (v == null || v.trim().isEmpty) {
                  return 'Enter ${label.toLowerCase()}';
                }
                if (label == 'Mobile Number' &&
                    !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(v.trim())) {
                  return 'Use 7 to 15 digits, optionally starting with +';
                }
                return null;
              },
            ),
          ),
        );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(
          source == null
              ? 'Add Doctor'
              : '${view ? "View" : "Edit"} Doctor #${e.id}',
        ),
        content: SizedBox(
          width: 550,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                input('Doctor Name', e.title, (v) => e.title = v),
                doctorPair(
                  input(
                    'Qualification',
                    e.qualification,
                    (v) => e.qualification = v,
                  ),
                  input(
                    'Specialization',
                    e.specialization,
                    (v) => e.specialization = v,
                  ),
                ),
                doctorPair(
                  input(
                    'Registration Number',
                    e.registrationNumber,
                    (v) => e.registrationNumber = v,
                  ),
                  input('Mobile Number', e.mobile, (v) => e.mobile = v),
                ),
                input('Address', e.address, (v) => e.address = v),
                errors(c),
              ],
            ),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(view ? 'Close' : 'Cancel'),
          ),
          if (!view)
            FilledButton(
              onPressed: () async {
                if (form.currentState!.validate() &&
                    await store(e) &&
                    ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
        ],
      ),
    );
  }

  Widget doctors(List<HospitalEntry> items) {
    final matches = items
        .where(
          (e) => [
            e.title,
            e.qualification,
            e.specialization,
            e.registrationNumber,
            e.mobile,
            e.id,
          ].join(' ').toLowerCase().contains(search.trim().toLowerCase()),
        )
        .toList();
    final page = clampTablePage(_summaryPage, matches.length);
    return ListView(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 360,
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search doctors',
                ),
                onChanged: (v) => setState(() {
                  search = v;
                  _summaryPage = 1;
                }),
              ),
            ),
            FilledButton.icon(
              onPressed: () => doctorDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Doctor'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ResponsiveDataTable(
            emptyMessage: items.isEmpty
                ? 'Add a doctor to start creating signed summaries.'
                : 'No matching doctors.',
            columns: [
              for (final label in [
                'Doctor Name',
                'Qualification',
                'Specialization',
                'Registration Number',
                'Mobile Number',
                'Actions',
              ])
                ResponsiveTableColumn(
                  label: label,
                  minWidth: label == 'Registration Number' ? 180 : 150,
                  flex: 1,
                ),
            ],
            rows: [
              for (final e in sliceTablePage(matches, page))
                [
                  for (final v in [
                    e.title,
                    e.qualification,
                    e.specialization,
                    e.registrationNumber,
                    e.mobile,
                  ])
                    Text(v ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'View Doctor',
                        onPressed: () => doctorDialog(e, true),
                        icon: const Icon(Icons.visibility_outlined),
                      ),
                      IconButton(
                        tooltip: 'Edit Doctor',
                        onPressed: () => doctorDialog(e),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Delete Doctor',
                        onPressed: () => remove(e),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
        PaginationFooter(
          totalRecords: matches.length,
          currentPage: page,
          onPageChanged: (p) => setState(() => _summaryPage = p),
        ),
      ],
    );
  }

  Widget content(List<HospitalEntry> items) {
    if (kind == 'doctors') return doctors(items);
    if (kind == 'discharges') return summaries(items);
    final narrow = MediaQuery.sizeOf(context).width < 560;
    return ListView(
      children: [
        for (final section in sections)
          () {
            final sectionTemplates = items
                .where((e) => decodeMap(e.content)['section'] == section)
                .toList();
            final safePage = clampTablePage(
              _templatePages[section] ?? 1,
              sectionTemplates.length,
            );
            final pagedTemplates = sliceTablePage(sectionTemplates, safePage);
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 5),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                tilePadding: EdgeInsets.symmetric(
                  horizontal: narrow ? 8 : 16,
                  vertical: 4,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  section,
                  style: const TextStyle(
                    fontSize: 15,
                    color: teal,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${sectionTemplates.length} ${sectionTemplates.length == 1 ? 'template' : 'templates'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff486260),
                  ),
                ),
                trailing: FilledButton.icon(
                  style: narrow
                      ? FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        )
                      : null,
                  onPressed: () => templateEditor(section),
                  icon: Icon(Icons.add, size: narrow ? 16 : 18),
                  label: const Text('Add Template'),
                ),
                children: [
                  if (pagedTemplates.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No templates in this category yet.',
                        style: TextStyle(color: Color(0xff3d4948)),
                      ),
                    ),
                  for (final e in pagedTemplates)
                    ListTile(
                      shape: const Border(
                        top: BorderSide(color: Color(0xffe1ebe9)),
                      ),
                      contentPadding: EdgeInsets.fromLTRB(
                        narrow ? 12 : 24,
                        7,
                        8,
                        7,
                      ),
                      title: Text(
                        e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: LayoutBuilder(
                          builder: (ctx, bounds) {
                            final content =
                                decodeMap(e.content)['text'] as String;
                            final preview = content.replaceAll(
                              token,
                              '________',
                            );
                            final style = DefaultTextStyle.of(ctx).style.merge(
                              const TextStyle(
                                height: 1.4,
                                fontSize: 13,
                                color: Color(0xff486260),
                              ),
                            );
                            final painter = TextPainter(
                              text: TextSpan(text: preview, style: style),
                              textDirection: Directionality.of(ctx),
                              textScaler: MediaQuery.textScalerOf(ctx),
                              maxLines: 3,
                              ellipsis: '\u2026',
                            )..layout(maxWidth: bounds.maxWidth);
                            final overflow = painter.didExceedMaxLines;
                            painter.dispose();
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  preview,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: style,
                                ),
                                if (overflow)
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(48, 30),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () =>
                                        viewTemplate(context, e.title, content),
                                    child: const Text('More'),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      onTap: () => viewTemplate(
                        context,
                        e.title,
                        decodeMap(e.content)['text'],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'View Template',
                            onPressed: () => viewTemplate(
                              context,
                              e.title,
                              decodeMap(e.content)['text'],
                            ),
                            icon: const Icon(Icons.visibility_outlined),
                          ),
                          IconButton(
                            tooltip: 'Edit Template',
                            onPressed: () => templateEditor(section, e),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Delete Template',
                            onPressed: () async {
                              await remove(e);
                              if (mounted) {
                                setState(() {
                                  _templatePages[section] = clampTablePage(
                                    safePage,
                                    (sectionTemplates.length - 1).clamp(
                                      0,
                                      sectionTemplates.length,
                                    ),
                                  );
                                });
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  PaginationFooter(
                    totalRecords: sectionTemplates.length,
                    currentPage: safePage,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    onPageChanged: (p) =>
                        setState(() => _templatePages[section] = p),
                  ),
                ],
              ),
            );
          }(),
      ],
    );
  }

  Future<void> compose([HospitalEntry? item]) async {
    if (c.session != null &&
        (!await c.execute(c.refreshData) || !mounted || !c.authorized)) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: DetailSettings(
          item == null ? "Create Discharge Summary" : "Edit Discharge Summary",
          name: item == null
              ? '/discharges/new'
              : '/discharges/${item.id}/edit',
        ),
        builder: (_) => Composer(c, filter, item),
      ),
    );
    reload();
  }

  Widget summaries(List<HospitalEntry> entries) {
    final dateError =
        fromDate != null && toDate != null && toDate!.isBefore(fromDate!)
        ? 'To Date cannot be earlier than From Date.'
        : null;
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        LayoutBuilder(
          builder: (_, box) => Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SizedBox(
                width: box.maxWidth < 650 ? box.maxWidth : box.maxWidth - 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discharge Summaries',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'View, edit, print, and create discharge summaries linked to patient records and finalized laboratory reports.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => compose(),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Create Discharge Summary'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: LayoutBuilder(
              builder: (_, bounds) {
                final width = bounds.maxWidth < 368 ? bounds.maxWidth : 180.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final v in ['All', 'Draft', 'Finalized'])
                              SizedBox(
                                height: 40,
                                child: ChoiceChip(
                                  showCheckmark: false,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 9,
                                  ),
                                  label: Text(v),
                                  selected: v == status,
                                  onSelected: (_) => setState(() {
                                    status = v;
                                    _summaryPage = 1;
                                  }),
                                ),
                              ),
                          ],
                        ),
                        for (final start in [true, false])
                          SizedBox(
                            width: width,
                            child: AppDatePickerField(
                              label: start ? 'From Date' : 'To Date',
                              value: start ? fromDate : toDate,
                              allowClear: true,
                              compact: true,
                              firstDate: start
                                  ? DateTime(1900)
                                  : fromDate ?? DateTime(1900),
                              lastDate: DateTime(2100, 12, 31),
                              initialDate: start ? null : fromDate,
                              onChanged: (d) => setState(() {
                                if (start) {
                                  fromDate = d;
                                } else {
                                  toDate = d;
                                }
                                _summaryPage = 1;
                              }),
                            ),
                          ),
                        SizedBox(
                          height: 40,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            onPressed: () => setState(() {
                              fromDate = null;
                              toDate = null;
                              _summaryPage = 1;
                            }),
                            child: const Text('Clear Dates'),
                          ),
                        ),
                      ],
                    ),
                    if (dateError != null)
                      Text(
                        dateError,
                        style: const TextStyle(color: Color(0xffba1a1a)),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Obx(() {
          final currentQuery = c.query.value;
          if (currentQuery != _lastQuery) {
            _lastQuery = currentQuery;
            _summaryPage = 1;
          }
          final allRows = dateError != null
              ? const <List<Widget>>[]
              : summaryRows(entries);
          final safePage = clampTablePage(_summaryPage, allRows.length);
          final pagedRows = sliceTablePage(allRows, safePage);
          final emptyMsg =
              dateError ??
              (entries.isEmpty
                  ? 'No discharge summaries recorded yet.'
                  : 'No discharge summaries match the filters.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ResponsiveDataTable(
                  cellPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  emptyMessage: emptyMsg,
                  columns: const [
                    ResponsiveTableColumn(
                      label: 'Summary Number',
                      minWidth: 118,
                    ),
                    ResponsiveTableColumn(label: 'OP.No', minWidth: 84),
                    ResponsiveTableColumn(
                      label: 'Patient Name',
                      minWidth: 148,
                      flex: 3,
                    ),
                    ResponsiveTableColumn(
                      label: 'D.O.A',
                      minWidth: 104,
                      flex: 0.8,
                    ),
                    ResponsiveTableColumn(
                      label: 'D.O.D',
                      minWidth: 104,
                      flex: 0.8,
                    ),
                    ResponsiveTableColumn(
                      label: 'Status',
                      minWidth: 86,
                      flex: 0.7,
                    ),
                    ResponsiveTableColumn(
                      label: 'Actions',
                      minWidth: 256,
                      alignment: Alignment.centerRight,
                    ),
                  ],
                  rows: pagedRows,
                ),
              ),
              PaginationFooter(
                totalRecords: allRows.length,
                currentPage: safePage,
                onPageChanged: (p) => setState(() => _summaryPage = p),
              ),
            ],
          );
        }),
      ],
    );
  }

  List<List<Widget>> summaryRows(List<HospitalEntry> entries) {
    final sorted = List<HospitalEntry>.of(entries)
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    final rows = <List<Widget>>[];
    for (final e in sorted) {
      if ((filter == null || filter == e.patientId) &&
          (status == 'All' || e.locked == (status == 'Finalized'))) {
        final row = summaryRow(e);
        if (row != null) rows.add(row);
      }
    }
    return rows;
  }

  List<Widget>? summaryRow(HospitalEntry e) {
    final d = decodeMap(e.content);
    if (d.isEmpty) {
      return null;
    }
    final identity = '${d['identity'] ?? ''}'.trim();
    final opMarker = 'OP.No';
    final opIndex = identity.indexOf(opMarker);
    final patientName =
        (opIndex >= 0 ? identity.substring(0, opIndex) : identity).trim();
    final opNo = opIndex >= 0
        ? identity
              .substring(opIndex + opMarker.length)
              .trim()
              .split(RegExp(r'\s+'))
              .first
        : '';
    final parsedFrom = DateTime.tryParse('${d['from'] ?? ''}');
    final parsedTo = DateTime.tryParse('${d['to'] ?? ''}');
    final fromDay = parsedFrom == null
        ? null
        : DateTime.utc(parsedFrom.year, parsedFrom.month, parsedFrom.day);
    final toDay = parsedTo == null
        ? null
        : DateTime.utc(parsedTo.year, parsedTo.month, parsedTo.day);
    final query = c.query.value.trim().toLowerCase();
    if (!'$identity DS-${e.id}'.toLowerCase().contains(query)) {
      return null;
    }
    if (fromDate != null && (fromDay == null || fromDay.isBefore(fromDate!))) {
      return null;
    }
    if (toDate != null && (toDay == null || toDay.isAfter(toDate!))) {
      return null;
    }
    void open(String action) => summaryPdf(context, c, d, e.locked, action);
    final actionStyle = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return [
      Text(
        'DS-${e.id}',
        style: const TextStyle(fontFamily: 'SourceCodePro', color: teal),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        opNo.isEmpty ? '-' : opNo,
        style: const TextStyle(fontFamily: 'SourceCodePro'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        patientName.isEmpty ? e.title : patientName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        parsedFrom == null ? '-' : displayDate(parsedFrom),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        parsedTo == null ? '-' : displayDate(parsedTo),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        e.locked ? 'Finalized' : 'Draft',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            style: actionStyle,
            onPressed: () => open('preview'),
            child: const Text('View'),
          ),
          if (!e.locked) ...[
            const SizedBox(width: 4),
            TextButton(
              style: actionStyle,
              onPressed: () => compose(e),
              child: const Text('Edit Draft'),
            ),
          ],
          const SizedBox(width: 4),
          TextButton(
            style: actionStyle,
            onPressed: () => open('download'),
            child: const Text('PDF'),
          ),
          const SizedBox(width: 4),
          TextButton(
            style: actionStyle,
            onPressed: () => open('print'),
            child: const Text('Print'),
          ),
        ],
      ),
    ];
  }
}

const sections = [
  'Diagnosis',
  'Presenting Complaints',
  'On Examination',
  'Treatment Given',
  'Course of the Hospital',
  'Discharge Advice',
  'Diet Advice',
  'Instruction',
  'Others',
];
final token = RegExp(r'\{\{([^{}]+)\}\}');
TextEditingValue insertToken(
  String text,
  TextSelection selection,
  String name,
) {
  final start = selection.isValid ? selection.start : text.length;
  final mark = '{{$name}}';
  return TextEditingValue(
    text: text.replaceRange(
      start,
      selection.isValid ? selection.end : start,
      mark,
    ),
    selection: TextSelection.collapsed(offset: start + mark.length),
  );
}

const _clinicalText = TextStyle(
  fontSize: 14,
  height: 1.4,
  color: Color(0xff203532),
);

Widget inlineFields(
  String text,
  String section,
  Map values, {
  VoidCallback? changed,
}) {
  final spans = <InlineSpan>[];
  var start = 0;
  for (final match in token.allMatches(text)) {
    spans.add(TextSpan(text: text.substring(start, match.start)));
    if (changed != null) {
      spans.add(
        const TextSpan(
          text: ' * ',
          style: TextStyle(color: Color(0xffba1a1a)),
        ),
      );
    }
    final key = '$section:${match[1]}';
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: IntrinsicWidth(
          child: Container(
            constraints: const BoxConstraints(minWidth: 64),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: teal)),
            ),
            child: TextFormField(
              key: ValueKey('$key:${match.start}'),
              initialValue: values[key] ?? '',
              style: _clinicalText,
              decoration: const InputDecoration(
                isCollapsed: true,
                isDense: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
              onChanged: (v) {
                values[key] = v;
                changed?.call();
              },
            ),
          ),
        ),
      ),
    );
    start = match.end;
  }
  spans.add(TextSpan(text: text.substring(start)));
  return Text.rich(TextSpan(children: spans), style: _clinicalText);
}

final _summaryOrder = [
  ...sections.take(3),
  'Investigations',
  ...sections.skip(3),
];

String _summaryIdentity(String identity) => identity
    .replaceFirst(RegExp(r'\bSex(?=\s*:)', caseSensitive: false), 'Gender')
    .replaceFirstMapped(
      RegExp(r'\s+/\s+(Male|Female|Other)$', caseSensitive: false),
      (m) => '    Gender: ${m[1]}',
    );

String _signatureLines(String value) {
  final lines = value.replaceAll(r'\n', '\n').split('\n');
  if (lines.first.trim().isNotEmpty) {
    lines[0] = _doctorName(lines.first);
  }
  return lines.join('\n');
}

String _doctorName(String name) {
  final plain = name.trim().replaceFirst(
    RegExp(r'^(?:dr(?:\.\s*|\s+))+', caseSensitive: false),
    '',
  );
  return 'Dr. $plain';
}

String _consultant(String name, String? qualification) => [
  _doctorName(name),
  if (qualification != null && qualification.trim().isNotEmpty)
    qualification.trim(),
].join(', ');

List<String> consultantLines(Map data) {
  final snapshots = data['consultants'] as List?;
  if (snapshots != null) {
    return [
      for (final d in snapshots) _consultant(d['name'], d['qualification']),
    ];
  }
  final parts = _signatureLines(data['signature'] ?? '').split('\n');
  return [
    if (parts.first.trim().isNotEmpty)
      _consultant(parts.first, parts.elementAtOrNull(1)),
  ];
}

Map<String, String> _visibleSections(Map rendered, bool hasResults) {
  return {
    for (final s in _summaryOrder)
      if (s == 'Investigations'
          ? hasResults
          : (rendered[s] ?? '').trim().isNotEmpty)
        s: rendered[s] ?? '',
  };
}

String merge(String text, String section, Map values) =>
    text.replaceAllMapped(token, (m) => values['$section:${m[1]}'] ?? '');

String summaryStamp(DateTime date) =>
    'Date & Time: ${displayDate(date).toLowerCase()}, ${(date.hour % 12 == 0 ? 12 : date.hour % 12).toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} ${date.hour < 12 ? 'AM' : 'PM'}';

Widget searchMenu(
  TextEditingController controller,
  String label,
  int? id,
  Map<int, String> choices,
  ValueChanged<int?> select,
) => DropdownMenu<int>(
  controller: controller,
  expandedInsets: EdgeInsets.zero,
  menuHeight: 260,
  requestFocusOnTap: true,
  enableFilter: true,
  hintText: label == 'Patient'
      ? 'Search OP.No or patient name'
      : 'Search doctor name or registration',
  initialSelection: id,
  dropdownMenuEntries: [
    for (final e in choices.entries)
      DropdownMenuEntry(value: e.key, label: e.value),
  ],
  onSelected: select,
);

void summaryPdf(
  BuildContext context,
  RegistryController c,
  Map d,
  bool locked,
  String action,
) {
  final rendered = d['rendered'];
  final stamp = DateTime.tryParse(d['summaryLocal'] ?? '');
  final signature = _signatureLines(d['signature'] ?? '');
  final details = [
    if (stamp != null) summaryStamp(stamp),
    _summaryIdentity(d['identity'] as String),
    if ((d['ipNumber'] ?? '').isNotEmpty) 'IP.No ${d["ipNumber"]}',
    if (d['patientDetails'] != null) d['patientDetails'],
    'D.O.A ${displayDate(DateTime.parse(d["from"]))}    D.O.D ${displayDate(DateTime.parse(d["to"]))}',
  ].join('\n');
  document(
    context,
    c,
    locked ? 'Discharge Summary' : 'Draft Discharge Summary',
    details,
    signature: signature,
    consultants: consultantLines(d),
    (d['investigations'] as List).cast<Map>(),
    sections: _visibleSections(
      rendered,
      (d['investigations'] as List).isNotEmpty,
    ),
    action: action,
  );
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
  int get laboratoryPasswordMinimum => kReleaseMode ? 12 : 6;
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
  final TextEditingController _labUsernameController = TextEditingController();
  final TextEditingController _labPasswordController = TextEditingController();
  final TextEditingController _labDefaultPasswordController =
      TextEditingController();
  final FocusNode _labPasswordFocus = FocusNode();
  final FocusNode _eyeFocus = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _editingLab = false;
  bool _obscureLabPassword = true;
  bool _loadingLabStatus = false;
  bool _savingLab = false;
  bool _hasExistingLabAccount = false;
  String _savedLabUsername = '';
  String _initialPassword = '';
  String _labError = '';
  String _labSuccess = '';

  @override
  void initState() {
    super.initState();
    _loadLabStatus();
  }

  @override
  void dispose() {
    _labUsernameController.dispose();
    _labPasswordController.dispose();
    _labDefaultPasswordController.dispose();
    _labPasswordFocus.dispose();
    _eyeFocus.dispose();
    super.dispose();
  }

  void _syncDefaultPasswordDisplay() {
    if (_initialPassword.isNotEmpty) {
      _labDefaultPasswordController.text = _initialPassword;
    } else if (_hasExistingLabAccount) {
      _labDefaultPasswordController.text = 'Password configured';
    } else {
      _labDefaultPasswordController.text = '';
    }
  }

  Future<void> _loadLabStatus() async {
    final repo = widget.c.repo;
    if (repo is! LabAccountRegistry) return;
    setState(() {
      _loadingLabStatus = true;
      _labError = '';
    });
    try {
      final status = await (repo as LabAccountRegistry).labLoginStatus();
      if (!mounted) return;
      final existingUser = (status['username'] ?? '').trim();
      final initialPass = status['initialPassword'] ?? '';
      setState(() {
        _loadingLabStatus = false;
        _savedLabUsername = existingUser;
        _hasExistingLabAccount = existingUser.isNotEmpty;
        _initialPassword = initialPass;
        if (!_editingLab) {
          _labUsernameController.text = existingUser;
          _syncDefaultPasswordDisplay();
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLabStatus = false;
        _labError = 'Could not load laboratory login status. Refresh to retry.';
      });
    }
  }

  void _enterLabEditMode() {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    setState(() {
      _editingLab = true;
      _labUsernameController.text = _savedLabUsername;
      _labPasswordController.clear();
      _obscureLabPassword = true;
      _labError = '';
      _labSuccess = '';
    });
  }

  void _cancelLabEdit() {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    setState(() {
      _editingLab = false;
      _labUsernameController.text = _savedLabUsername;
      _labPasswordController.clear();
      _obscureLabPassword = true;
      _labError = '';
      _labSuccess = '';
      _syncDefaultPasswordDisplay();
    });
  }

  Future<void> _saveLabLogin() async {
    if (!_editingLab || _savingLab || widget.c.busy.value) return;
    final username = _labUsernameController.text.trim();
    final password = _labPasswordController.text;
    final minLen = laboratoryPasswordMinimum;

    if (username.isEmpty) {
      setState(() {
        _labError = 'Enter a laboratory username.';
        _labSuccess = '';
      });
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9._-]{2,64}$').hasMatch(username)) {
      setState(() {
        _labError = 'Username must be 2-64 characters using letters, numbers, ".", "_" or "-".';
        _labSuccess = '';
      });
      return;
    }
    if (password.isNotEmpty) {
      if (password.trim() != password) {
        setState(() {
          _labError = 'Password cannot start or end with spaces.';
          _labSuccess = '';
        });
        return;
      }
      if (password.length < minLen) {
        setState(() {
          _labError = 'Password must be at least $minLen characters.';
          _labSuccess = '';
        });
        return;
      }
    } else if (widget.c.repo is LabAccountRegistry && !_hasExistingLabAccount) {
      setState(() {
        _labError =
            'Enter a password (at least $minLen characters) to create the laboratory login.';
        _labSuccess = '';
      });
      return;
    }

    final confirmMessage = password.isEmpty
        ? 'Update laboratory username to "${username.toLowerCase()}" while keeping the existing password? Active laboratory sessions will need to sign in again.'
        : 'The current laboratory login will lose access.';
    if (!await ask(context, 'Change laboratory login?', confirmMessage)) {
      return;
    }
    if (!mounted) return;

    setState(() {
      _savingLab = true;
      _labError = '';
      _labSuccess = '';
    });
    try {
      final ok = await widget.c.execute(
        () => widget.c.repo.configureLab(username, password),
      );
      if (!mounted) return;
      if (ok) {
        final normalizedUser = username.toLowerCase();
        setState(() {
          _hasExistingLabAccount = true;
          _editingLab = false;
          _savedLabUsername = normalizedUser;
          _labUsernameController.text = normalizedUser;
          _labPasswordController.clear();
          if (password.isNotEmpty) {
            _initialPassword = '';
          }
          _syncDefaultPasswordDisplay();
          _obscureLabPassword = true;
          _labError = '';
          _labSuccess = 'Laboratory login credentials updated successfully.';
        });
        final messenger = ScaffoldMessenger.maybeOf(context);
        messenger?.hideCurrentSnackBar();
        messenger?.showSnackBar(
          const SnackBar(
            content: Text('Laboratory login credentials updated successfully.'),
          ),
        );
      } else {
        setState(() {
          _labError = widget.c.error.value.isNotEmpty
              ? widget.c.error.value
              : 'Could not update laboratory login credentials.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _savingLab = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: 72),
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
      const SizedBox(height: 14),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Laboratory Software Login',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (!_editingLab)
                    IconButton(
                      key: const ValueKey('edit-lab-login-button'),
                      tooltip: 'Edit Laboratory Login',
                      onPressed: _loadingLabStatus ? null : _enterLabEditMode,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                ],
              ),
              const Divider(height: 20),
              Text(
                _editingLab
                    ? 'Update the single shared MedLab Pro login. Leave New Password blank to retain the current password.'
                    : 'Manage the single shared login used to access MedLab Pro.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xff3d4948),
                ),
              ),
              const SizedBox(height: 10),
              if (_loadingLabStatus) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 10),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: LabeledField(
                  _editingLab ? 'Username *' : 'Username',
                  TextField(
                    key: const ValueKey('lab-username-field'),
                    controller: _labUsernameController,
                    readOnly: !_editingLab,
                    enabled: !_savingLab,
                    onChanged: !_editingLab
                        ? null
                        : (_) {
                            if (_labError.isNotEmpty ||
                                _labSuccess.isNotEmpty) {
                              ScaffoldMessenger.maybeOf(context)
                                  ?.hideCurrentSnackBar();
                              setState(() {
                                _labError = '';
                                _labSuccess = '';
                              });
                            }
                          },
                    decoration: InputDecoration(
                      hintText: _editingLab
                          ? 'Enter laboratory username'
                          : 'Not configured',
                      filled: !_editingLab,
                      fillColor: !_editingLab ? surface : null,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: !_editingLab
                    ? LabeledField(
                        'Password',
                        TextField(
                          key: const ValueKey('lab-password-field'),
                          controller: _labDefaultPasswordController,
                          readOnly: true,
                          obscureText:
                              _initialPassword.isNotEmpty &&
                              _obscureLabPassword,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: InputDecoration(
                            hintText: 'Not configured',
                            filled: true,
                            fillColor: surface,
                            helperText: _initialPassword.isNotEmpty
                                ? 'Initial setup password. Click the Edit icon to update credentials.'
                                : null,
                            suffixIcon: _initialPassword.isNotEmpty
                                ? IconButton(
                                    key: const ValueKey(
                                      'lab-password-visibility-toggle',
                                    ),
                                    focusNode: _eyeFocus,
                                    tooltip: _obscureLabPassword
                                        ? 'Show Password'
                                        : 'Hide Password',
                                    onPressed: () {
                                      setState(
                                        () => _obscureLabPassword =
                                            !_obscureLabPassword,
                                      );
                                    },
                                    icon: Icon(
                                      _obscureLabPassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  )
                                : _hasExistingLabAccount
                                ? const Icon(
                                    Icons.lock_outline,
                                    color: Color(0xff3d4948),
                                  )
                                : null,
                          ),
                        ),
                      )
                    : LabeledField(
                        widget.c.repo is LabAccountRegistry &&
                                !_hasExistingLabAccount
                            ? 'New password *'
                            : 'New password',
                        TextField(
                          key: const ValueKey('lab-password-field'),
                          controller: _labPasswordController,
                          focusNode: _labPasswordFocus,
                          enabled: !_savingLab,
                          obscureText: _obscureLabPassword,
                          enableSuggestions: false,
                          autocorrect: false,
                          onChanged: (_) {
                            if (_labError.isNotEmpty ||
                                _labSuccess.isNotEmpty) {
                              ScaffoldMessenger.maybeOf(context)
                                  ?.hideCurrentSnackBar();
                              setState(() {
                                _labError = '';
                                _labSuccess = '';
                              });
                            }
                          },
                          decoration: InputDecoration(
                            hintText: _hasExistingLabAccount
                                ? 'Leave blank to keep existing password (min. $laboratoryPasswordMinimum chars)'
                                : 'Enter password (min. $laboratoryPasswordMinimum chars)',
                            suffixIcon: IconButton(
                              key: const ValueKey(
                                'lab-password-visibility-toggle',
                              ),
                              focusNode: _eyeFocus,
                              tooltip: _obscureLabPassword
                                  ? 'Show Password'
                                  : 'Hide Password',
                              onPressed: _savingLab
                                  ? null
                                  : () {
                                      final savedSelection =
                                          _labPasswordController.selection;
                                      setState(
                                        () => _obscureLabPassword =
                                            !_obscureLabPassword,
                                      );
                                      if (savedSelection.isValid) {
                                        _labPasswordController.selection =
                                            savedSelection;
                                      }
                                    },
                              icon: Icon(
                                _obscureLabPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              if (_labError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    _labError,
                    style: const TextStyle(
                      color: Color(0xffba1a1a),
                      fontSize: 13,
                    ),
                  ),
                ),
              if (_labSuccess.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4, bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffdcfce7),
                    border: Border.all(color: const Color(0xff15803d)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _labSuccess,
                    style: const TextStyle(
                      color: Color(0xff14532d),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (_editingLab) ...[
                const SizedBox(height: 8),
                _editActions(
                  cancelKey: const ValueKey('cancel-lab-login-button'),
                  saveKey: const ValueKey('save-lab-login-button'),
                  cancel: _savingLab ? null : _cancelLabEdit,
                  save: _savingLab ? null : _saveLabLogin,
                  label: _savingLab
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Flexible(child: Text('Saving...')),
                          ],
                        )
                      : const Text('Save Login'),
                ),
              ],
            ],
          ),
        ),
      ),
      errors(widget.c),
      const DeveloperInfo(),
    ],
  );
}

class _ResultCell extends StatelessWidget {
  const _ResultCell(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(5),
    child: Text(
      text.trim().isEmpty ? '-' : text,
      style: const TextStyle(
        fontSize: 11.5,
        height: 1.35,
        color: Color(0xff203532),
      ),
    ),
  );
}

class Composer extends StatefulWidget {
  final RegistryController c;
  final int? patient;
  final HospitalEntry? item;
  const Composer(this.c, this.patient, this.item, {super.key});
  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  late final entry =
      widget.item?.copyWith() ??
      HospitalEntry(
        kind: 'discharges',
        title: 'Draft',
        content: '',
        patientId: widget.patient,
      );
  late final data = decodeMap(entry.content);
  late final texts = <String, String>{
    for (final s in sections) s: data['texts']?[s] ?? '',
  };
  late final values = Map<String, dynamic>.from(data['values'] ?? {});
  late final selected = Set<String>.from(data['selected'] ?? []);
  Patient? historicalPatient;
  late final templates =
      Future.wait([
        widget.c.repo.list('templates'),
        widget.c.repo.list('doctors'),
        widget.c.repo.list('settings').catchError((_) => <HospitalEntry>[]),
      ]).then((lists) async {
        final id = widget.item?.patientId;
        final session = widget.c.session;
        if (id != null &&
            session != null &&
            !widget.c.patients.any((p) => p.id == id)) {
          historicalPatient = (await session.directory((
            'patients',
            '',
            0,
            id,
            null,
            null,
            null,
          ))).patients.firstOrNull;
        }
        return lists.expand((items) => items).toList();
      });
  late final DateTime stamp =
      DateTime.tryParse(entry.summaryLocal ?? data['summaryLocal'] ?? '') ??
      DateTime.now();
  final patientInput = TextEditingController(),
      doctorInput = TextEditingController();
  @override
  void dispose() {
    patientInput.dispose();
    doctorInput.dispose();
    super.dispose();
  }

  final selectedDoctors = <int, HospitalEntry>{};
  bool initialized = false;
  HospitalEntry? get signer => selectedDoctors.values.firstOrNull;
  String get signature => signer == null
      ? ''
      : '${_doctorName(signer!.title)}\n${signer!.qualification}\n${signer!.registrationNumber ?? ''}';

  String doctorLabel(HospitalEntry d) => [
    _consultant(d.title, d.qualification),
    if ((d.registrationNumber ?? '').isNotEmpty) d.registrationNumber,
  ].join(' - ');

  Widget _doctorPicker(Iterable<HospitalEntry> doctors) => searchMenu(
    doctorInput,
    'Doctor',
    signer?.id,
    {for (final d in doctors) d.id!: doctorLabel(d)},
    (id) => setState(() {
      selectedDoctors.clear();
      if (id != null) {
        selectedDoctors[id] = doctors.firstWhere((e) => e.id == id);
      }
    }),
  );

  // Preserve the selected calendar day in the existing UTC payload.
  DateTime _day(DateTime date) => DateTime.utc(date.year, date.month, date.day);
  DateTime? _saved(String key) {
    final date = DateTime.tryParse(data[key] ?? '');
    return date == null ? null : _day(date);
  }

  late DateTime? from = _saved('from');
  late DateTime? to = _saved('to');

  Widget dateField(bool admission) {
    final date = admission ? from : to;
    final label = admission ? 'D.O.A' : 'D.O.D';
    return AppDatePickerField(
      fieldKey: ValueKey((label, date)),
      label: '$label *',
      value: date,
      hintText: 'Select Date',
      helpText: admission ? 'Admission' : 'Discharge',
      initialDate: date ?? (admission ? null : from),
      firstDate: admission ? DateTime(1000) : from ?? DateTime(1000),
      lastDate: DateTime(9999, 12, 31),
      onChanged: (day) {
        if (day == null) return;
        error = '';
        if (admission) {
          from = day;
          if (to?.isBefore(day) ?? false) {
            to = null;
            error = 'D.O.D cannot be earlier than D.O.A.';
          }
        } else {
          if (from != null && day.isBefore(from!)) {
            error = 'D.O.D cannot be earlier than D.O.A.';
            return;
          }
          to = day;
        }
        changed();
      },
    );
  }

  String error = '';
  final mode = <String, int>{};
  final versions = <String, int>{};
  List<Map> get eligible {
    if (entry.patientId == null) return [];
    final list =
        widget.c.reports
            .where((r) => r.patientId == entry.patientId && r.released)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return [
      for (final r in list)
        for (final line in rows(r.result))
          {
            ...line as Map,
            'date': r.date.toIso8601String(),
            'report': r.id,
            'selection': '${r.id}:${r.revision}:${line["key"]}',
          },
    ];
  }

  void changed() {
    setState(() => selected.retainAll(eligible.map((e) => e['selection'])));
  }

  Map? collect(bool lock) {
    final a = from, b = to;
    if (a == null || b == null || b.isBefore(a) || entry.patientId == null) {
      setState(
        () => error = 'Select a patient and both dates. Discharge cannot precede admission.',
      );
      return null;
    }
    if (doctorInput.text != (signer == null ? '' : doctorLabel(signer!))) {
      setState(
        () => error = 'Select a doctor from the results or clear your search.',
      );
      return null;
    }
    if (lock && texts['Diagnosis']!.trim().isEmpty) {
      setState(() => error = 'Enter a diagnosis before finalizing.');
      return null;
    }
    if (lock && selectedDoctors.isEmpty) {
      setState(() => error = 'Select a doctor before finalizing.');
      return null;
    }
    entry.doctorIds = selectedDoctors.keys.toList();
    entry.doctorId = signer?.id;
    entry.summaryLocal = stamp.toIso8601String();
    final p =
        historicalPatient ??
        widget.c.patients.firstWhereOrNull((p) => p.id == entry.patientId);
    if (p == null) {
      setState(() => error = 'Patient unavailable. Refresh and try again.');
      return null;
    }
    if (widget.item == null && patientInput.text != '${number(p)}  ${p.name}') {
      setState(() => error = 'Select the matching patient from the dropdown.');
      return null;
    }
    if (lock &&
        sections.any(
          (s) => token
              .allMatches(texts[s]!)
              .any((m) => (values['$s:${m[1]}'] ?? '').trim().isEmpty),
        )) {
      setState(() => error = 'Fill all inline fields before finalizing.');
      return null;
    }
    return {
      'texts': texts,
      'values': values,
      'selected': selected.toList(),
      'from': a.toIso8601String(),
      'to': b.toIso8601String(),
      'identity':
          '${p.name}    OP.No ${number(p)}    ${p.age} ${p.unit} / ${p.sex}',
      'patientDetails': 'Mobile ${p.mobile}    Address ${p.address}',
      'summaryLocal': entry.summaryLocal,
      'ipNumber': entry.ipNumber,
      'doctorRevision': signer?.revision,
      'doctorRevisions': {
        for (final d in selectedDoctors.values) '${d.id}': d.revision,
      },
      'consultants': [
        for (final d in selectedDoctors.values)
          {
            'id': d.id,
            'name': d.title,
            'qualification': d.qualification,
            'registrationNumber': d.registrationNumber,
          },
      ],
      'signature': signature,
      'investigations': eligible
          .where((v) => selected.contains(v['selection']))
          .toList(),
      'rendered': {for (final s in sections) s: merge(texts[s]!, s, values)},
    };
  }

  Future<void> save(bool lock) async {
    final record = collect(lock);
    if (record == null) return;
    if (lock &&
        !await ask(
          context,
          'Finalize Summary',
          'The final summary cannot be edited.',
        )) {
      return;
    }
    final c = widget.c;
    if (await c.execute(() async {
          await c.repo.store(
            entry.copyWith(locked: lock, content: jsonEncode(record)),
          );
          await c.refreshPage();
        }) &&
        mounted) {
      Navigator.pop(context);
    }
  }

  Widget _stepCard({
    required Widget title,
    Widget? trailing,
    required List<Widget> children,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: title),
              ?trailing,
            ],
          ),
          const Divider(height: 18),
          ...children,
        ],
      ),
    ),
  );

  Widget _clinicalCard(Widget child) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xffd8e5e3)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
  Widget investigation(Patient? patient) {
    final reports = <int, List<Map>>{};
    for (final line in eligible) {
      reports.putIfAbsent(line['report'] as int, () => []).add(line);
    }
    String day(int id) =>
        displayDate(DateTime.parse(reports[id]!.first['date']));
    String description(int id) =>
        '${day(id)}  |  LAB-$id  |  ${reports[id]!.map((r) => r['category'] ?? 'Laboratory').toSet().join(', ')}';
    bool included(int id) =>
        reports[id]!.any((r) => selected.contains(r['selection']));
    void toggle(int id) {
      final keys = reports[id]!.map((line) => line['selection'] as String);
      setState(() {
        if (included(id)) {
          selected.removeAll(keys);
        } else {
          selected.addAll(keys);
        }
      });
    }

    final days = <String, List<int>>{};
    for (final id in reports.keys) {
      days.putIfAbsent(day(id), () => []).add(id);
    }
    return _clinicalCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            'Investigations',
            DropdownMenu<int>(
              key: ValueKey((entry.patientId, selected.join(','))),
              expandedInsets: EdgeInsets.zero,
              enableFilter: true,
              requestFocusOnTap: true,
              menuHeight: 320,
              enabled: reports.isNotEmpty,
              hintText: reports.isNotEmpty
                  ? 'Search by date, report number or category'
                  : entry.patientId == null
                  ? 'Select a patient'
                  : 'No finalized reports for this patient',
              dropdownMenuEntries: [
                for (final group in days.entries) ...[
                  DropdownMenuEntry(
                    value: -group.value.first,
                    enabled: false,
                    label: group.key,
                    labelWidget: Text(
                      group.key,
                      style: const TextStyle(
                        color: teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (final id in group.value)
                    DropdownMenuEntry(
                      value: id,
                      label: description(id),
                      leadingIcon: Icon(
                        included(id)
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: teal,
                      ),
                    ),
                ],
              ],
              onSelected: (id) {
                if (id != null && reports.containsKey(id)) {
                  toggle(id);
                }
              },
            ),
          ),
          for (final id in reports.keys)
            if (included(id))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(description(id)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'View LAB-$id',
                      icon: const Icon(Icons.visibility_outlined),
                      onPressed: patient == null
                          ? null
                          : () {
                              final report = widget.c.reports.firstWhereOrNull(
                                (r) =>
                                    r.id == id &&
                                    r.patientId == patient.id &&
                                    r.released,
                              );
                              if (report != null) {
                                showReport(context, widget.c, patient, report);
                              }
                            },
                    ),
                    IconButton(
                      tooltip: 'Remove LAB-$id',
                      icon: const Icon(Icons.close),
                      onPressed: () => toggle(id),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget section(String s, List<HospitalEntry> items) {
    final available = items.where(
      (e) => e.kind == 'templates' && decodeMap(e.content)['section'] == s,
    );
    final savedText = data['texts']?[s] ?? '';
    final templateId =
        mode[s] ??
        (savedText.isNotEmpty
            ? available
                  .where((e) => decodeMap(e.content)['text'] == savedText)
                  .firstOrNull
                  ?.id
            : null) ??
        0;
    final i = sections.indexOf(s);
    return _clinicalCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (_, box) => Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text.rich(
                  TextSpan(
                    text: '${i < 3 ? i + 1 : i + 2}. $s',
                    children: [
                      if (s == 'Diagnosis')
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(color: Color(0xffba1a1a)),
                        ),
                    ],
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                SizedBox(
                  width: box.maxWidth < 460 ? box.maxWidth : 230,
                  child: LabeledField(
                    'Select Template',
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue: templateId,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 0,
                          child: Text('Enter Manually'),
                        ),
                        for (final e in available)
                          DropdownMenuItem(
                            value: e.id,
                            child: Text(
                              e.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        setState(() {
                          mode[s] = v!;
                          texts[s] = '';
                          if (v != 0) {
                            texts[s] = decodeMap(
                              available.firstWhere((e) => e.id == v).content,
                            )['text'];
                          }
                          values.removeWhere((k, _) => k.startsWith('$s:'));
                          versions[s] = (versions[s] ?? 0) + 1;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (templateId == 0)
            LabeledField(
              'Edit content for this patient',
              TextFormField(
                key: ValueKey('$s-${versions[s]}'),
                initialValue: texts[s],
                style: _clinicalText,
                minLines: 2,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                    borderSide: BorderSide(color: Color(0xffd8e5e3)),
                  ),
                ),
                onChanged: (v) => setState(() => texts[s] = v),
              ),
            ),
          if (templateId != 0 || token.hasMatch(texts[s]!))
            KeyedSubtree(
              key: ValueKey(versions[s]),
              child: inlineFields(
                texts[s]!,
                s,
                values,
                changed: () => setState(() {}),
              ),
            ),
        ],
      ),
    );
  }

  Widget _patientMetaBox(String label, String value, {bool mono = false}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xfff0f5f3),
          border: Border.all(color: const Color(0xffd8e5e3)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xff3d4948)),
            ),
            const SizedBox(height: 2),
            Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(
                fontFamily: mono ? 'SourceCodePro' : null,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: mono ? teal : const Color(0xff171d1c),
              ),
            ),
          ],
        ),
      );

  Widget _livePreviewCard(
    List<HospitalEntry> entries,
    Patient? selectedPatient,
    String summaryCode,
    String statusBadge,
  ) {
    final settingsEntry = entries.firstWhereOrNull((e) => e.kind == 'settings');
    final settingsMap = decodeMap(settingsEntry?.content);

    final selectedInvestigations = eligible
        .where((v) => selected.contains(v['selection']))
        .toList();
    final groupedReports = <int, List<Map>>{};
    for (final inv in selectedInvestigations) {
      groupedReports.putIfAbsent(inv['report'] as int, () => []).add(inv);
    }

    Widget detail(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 94,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.trim().isEmpty ? '-' : value,
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
    Widget detailPair(Widget left, Widget right) => LayoutBuilder(
      builder: (_, box) => box.maxWidth < 380
          ? Column(children: [left, right])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 8),
                Expanded(child: right),
              ],
            ),
    );
    final patient = selectedPatient;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xffeaefed),
        border: Border.all(color: const Color(0xffbcc9c7)),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xffd8e5e3)),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => HospitalLogo(widget.c.brand.value.logo)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(
                        () => Text(
                          widget.c.brand.value.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      for (final key in ['header', 'address', 'contact'])
                        if ((settingsMap[key] ?? '')
                            .toString()
                            .trim()
                            .isNotEmpty)
                          Text(
                            '${settingsMap[key]}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black87,
                            ),
                          ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'DISCHARGE SUMMARY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '$summaryCode - $statusBadge',
                      style: const TextStyle(
                        fontFamily: 'SourceCodePro',
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(thickness: 1.5, color: Colors.black, height: 20),
            Text(
              summaryStamp(stamp),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            detail('Patient Name', patient?.name ?? ''),
            detailPair(
              detail('OP.No', patient == null ? '' : number(patient)),
              detail('IP.No', entry.ipNumber ?? ''),
            ),
            detailPair(
              detail(
                'Age',
                patient == null ? '' : '${patient.age} ${patient.unit}',
              ),
              detail('Gender', patient?.sex ?? ''),
            ),
            detail('Mobile', patient?.mobile ?? ''),
            detail('Address', patient?.address ?? ''),
            detailPair(
              detail('D.O.A', from == null ? '' : displayDate(from!)),
              detail('D.O.D', to == null ? '' : displayDate(to!)),
            ),
            detail(
              'Consultant',
              selectedDoctors.values
                  .map((d) => _consultant(d.title, d.qualification))
                  .join('\n'),
            ),
            const Divider(height: 18),
            for (final section in _summaryOrder) ...[
              const SizedBox(height: 10),
              Text(
                section.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  letterSpacing: 0.4,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              if (section == 'Investigations')
                for (final report in groupedReports.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      '${displayDate(DateTime.parse(report.value.first['date']))} | LAB-${report.key}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: teal,
                      ),
                    ),
                  ),
                  Table(
                    border: TableBorder.all(color: const Color(0xffd8e5e3)),
                    columnWidths: const {
                      0: FlexColumnWidth(3),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(3),
                    },
                    children: [
                      const TableRow(
                        decoration: BoxDecoration(color: Color(0xfff0f5f3)),
                        children: [
                          _ResultCell('Test Name'),
                          _ResultCell('Result'),
                          _ResultCell('Unit'),
                          _ResultCell('Reference Range'),
                        ],
                      ),
                      for (final line in report.value)
                        TableRow(
                          children: [
                            _ResultCell(
                              [line['category'], line['name']]
                                  .whereType<String>()
                                  .where((v) => v.isNotEmpty)
                                  .join('\n'),
                            ),
                            for (final key in ['value', 'unit', 'range'])
                              _ResultCell('${line[key] ?? ''}'),
                          ],
                        ),
                    ],
                  ),
                ]
              else if (texts[section]!.trim().isNotEmpty)
                Text(
                  merge(texts[section]!, section, values),
                  style: const TextStyle(fontSize: 12.5, color: Colors.black87),
                ),
            ],
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(width: 140, child: Divider(color: Colors.black)),
                  Text(
                    "Doctor's Signature\n${_signatureLines(signature)}",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Material(
    color: surface,
    child: FutureBuilder<List<HospitalEntry>>(
      future: templates,
      builder: (ctx, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Could not load templates'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final width = MediaQuery.sizeOf(context).width;
        final pad = width < 600 ? 10.0 : (width < 1024 ? 12.0 : 16.0);
        final doctors = snap.data!.where((e) => e.kind == 'doctors');
        if (!initialized) {
          final byId = {for (final d in doctors) d.id!: d};
          for (final id in entry.doctorIds ?? [?entry.doctorId]) {
            final d = byId[id];
            if (d != null) {
              selectedDoctors[id] = d;
            } else {
              error = 'A previously selected doctor is unavailable. Review the selection.';
            }
          }
          initialized = true;
        }
        final selectedPatient =
            historicalPatient ??
            widget.c.patients.firstWhereOrNull((p) => p.id == entry.patientId);
        final summaryCode = widget.item?.id == null
            ? 'New Draft'
            : 'DS-${widget.item!.id}';
        final statusBadge = entry.locked ? 'Finalized' : 'Draft';

        final headerBar = Padding(
          padding: EdgeInsets.fromLTRB(pad, pad, pad, 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item == null
                        ? 'Create Discharge Summary'
                        : 'Edit Discharge Summary',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Select a patient, enter D.O.A and D.O.D, and choose reports, categories, or tests.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xff3d4948)),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xffbcc9c7)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      summaryCode,
                      style: const TextStyle(
                        fontFamily: 'SourceCodePro',
                        fontSize: 12,
                        color: teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: entry.locked
                          ? const Color(0xffdcfce7)
                          : const Color(0xfffff3c7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusBadge,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final formSections = [
          _stepCard(
            title: const Text(
              'Step 1: Select Patient and Doctor',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            children: [
              pair(
                LabeledField(
                  'Patient *',
                  widget.item == null
                      ? searchMenu(
                          patientInput,
                          'Patient',
                          entry.patientId,
                          {
                            for (final p in widget.c.patients)
                              if (!p.archived) p.id!: '${number(p)}  ${p.name}',
                          },
                          (v) {
                            entry.patientId = v;
                            selected.clear();
                            changed();
                          },
                        )
                      : InputDecorator(
                          decoration: const InputDecoration(),
                          child: Text(
                            _summaryIdentity(data['identity'] ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                ),
                LabeledField('Doctor *', _doctorPicker(doctors)),
              ),
              if (selectedDoctors.length > 1)
                const Text(
                  'This draft retains its original consultants until you select a replacement.',
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 160,
                  child: field(
                    'IP.No',
                    entry.ipNumber ?? '',
                    (v) => setState(() => entry.ipNumber = v.trim()),
                  ),
                ),
              ),
              if (selectedPatient != null) ...[
                const SizedBox(height: 4),
                LayoutBuilder(
                  builder: (_, box) {
                    final columns = box.maxWidth >= 470 ? 2 : 1;
                    final width = (box.maxWidth - 8 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in [
                          ('Patient Name', selectedPatient.name),
                          ('OP.No', number(selectedPatient)),
                          (
                            'Age / Gender',
                            '${selectedPatient.age} ${selectedPatient.unit} / ${selectedPatient.sex}',
                          ),
                          ('Mobile', selectedPatient.mobile),
                          ('Address', selectedPatient.address),
                        ])
                          SizedBox(
                            width: item.$1 == 'Address' ? box.maxWidth : width,
                            child: _patientMetaBox(
                              item.$1,
                              item.$2,
                              mono: item.$1 == 'OP.No',
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
          _stepCard(
            title: const Text(
              'Step 2: Admission & Discharge Dates',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            trailing: const Text(
              'Filters laboratory reports',
              style: TextStyle(fontSize: 12, color: Color(0xff3d4948)),
            ),
            children: [
              LayoutBuilder(
                builder: (_, bounds) => bounds.maxWidth < 420
                    ? Column(
                        children: [
                          dateField(true),
                          const SizedBox(height: 12),
                          dateField(false),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: dateField(true)),
                          const SizedBox(width: 12),
                          Expanded(child: dateField(false)),
                        ],
                      ),
              ),
            ],
          ),
          _stepCard(
            title: const Text(
              'Step 3: Clinical Summary & Investigations',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            children: [
              for (final s in sections) ...[
                if (s == 'Treatment Given') investigation(selectedPatient),
                section(s, snap.data!),
              ],
              if (error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(error, style: const TextStyle(color: Colors.red)),
                ),
              errors(widget.c),
              const Divider(height: 20),
              SizedBox(
                height: 44,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final label in ['Download', 'Print']) ...[
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: Size.zero,
                          ),
                          onPressed: () {
                            final d = collect(false);
                            if (d != null) {
                              summaryPdf(
                                context,
                                widget.c,
                                d,
                                false,
                                label.toLowerCase(),
                              );
                            }
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(label),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: Size.zero,
                        ),
                        onPressed: () => save(true),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];

        final previewWidget = _livePreviewCard(
          snap.data!,
          selectedPatient,
          summaryCode,
          statusBadge,
        );

        if (width < 1100) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headerBar,
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(pad, 4, pad, pad),
                  children: [
                    ...formSections,
                    const SizedBox(height: 8),
                    previewWidget,
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            headerBar,
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 4, pad, pad),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: ListView(
                        padding: const EdgeInsets.only(right: 8),
                        children: formSections,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(child: previewWidget),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
