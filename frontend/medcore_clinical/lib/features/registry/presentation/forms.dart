import 'package:medcore_clinical/core/widgets/labeled_field.dart';

import '../../../core/widgets/date_picker_field.dart';
import 'listing.dart';
import 'responsive_table.dart';

import 'package:aaron_hospital_client/aaron_hospital_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config.dart';
import '../domain/repository.dart';
import 'controller.dart';

import 'package:flutter/services.dart';

import '../data/document_generator.dart' show reportValue;
import 'documents.dart';
export 'documents.dart' show displayDate;

Widget pair(Widget first, Widget second) => LayoutBuilder(
  builder: (_, box) => box.maxWidth < 500
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, second],
        )
      : Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 18),
            Expanded(child: second),
          ],
        ),
);
Widget field(
  String label,
  String value,
  ValueChanged<String> change, {
  int lines = 1,
  Key? key,
  bool readOnly = false,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: LabeledField(
    label,
    TextFormField(
      key: key,
      readOnly: readOnly,
      initialValue: value,
      onChanged: change,
      maxLines: lines,
      decoration: const InputDecoration(),
    ),
  ),
);
Widget choice(
  String label,
  List<String> options,
  String? value,
  ValueChanged<String> change,
) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 9),
  child: LabeledField(
    label,
    DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: value,
      decoration: const InputDecoration(),
      items: [
        for (final v in options) DropdownMenuItem(value: v, child: Text(v)),
      ],
      onChanged: (v) => change(v!),
    ),
  ),
);
Widget errors(RegistryController c) =>
    Obx(() => Text(c.error.value, style: const TextStyle(color: Colors.red)));
Widget panel(String heading, List<Widget> items, {Widget? action}) => Card(
  margin: EdgeInsets.zero,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (action == null)
          Text(
            heading,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          )
        else
          Row(
            children: [
              Expanded(
                child: Text(
                  heading,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              action,
            ],
          ),
        const Divider(height: 20),
        ...items,
      ],
    ),
  ),
);
Future<bool> ask(BuildContext context, String title, String message) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;
Widget patientSearch(
  RegistryController c,
  int? id,
  ValueChanged<int?> select,
) => LayoutBuilder(
  builder: (_, constraints) => Autocomplete<Patient>(
    initialValue: TextEditingValue(
      text: id == null
          ? ''
          : c.patients
                .where((p) => p.id == id)
                .map((p) => '${number(p)}  ${p.name}')
                .join(),
    ),
    displayStringForOption: (p) => '${number(p)}  ${p.name}',
    optionsBuilder: (q) => c.patients.where(
      (p) => '${number(p)} ${p.name} ${p.mobile}'.toLowerCase().contains(
        q.text.toLowerCase().trim(),
      ),
    ),
    optionsViewBuilder: (ctx, onSelected, options) => Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: 240,
            maxWidth: constraints.hasBoundedWidth ? constraints.maxWidth : 480,
          ),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (_, index) {
              final p = options.elementAt(index);
              return ListTile(
                dense: true,
                title: Text(
                  '${number(p)}  ${p.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  reportValue(p.mobile),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => onSelected(p),
              );
            },
          ),
        ),
      ),
    ),
    onSelected: (p) => select(p.id),
    fieldViewBuilder: (ctx, t, f, done) => TextField(
      controller: t,
      focusNode: f,
      onChanged: (_) => select(null),
      onSubmitted: (_) => done(),
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Search by OP.No, patient name or mobile number',
      ),
    ),
  ),
);

class DetailSettings extends RouteSettings {
  const DetailSettings(this.title, {super.name});
  final String title;
}

class DetailPage extends StatelessWidget {
  const DetailPage({required this.content, required this.actions, super.key});
  final Widget content;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Material(
      color: surface,
      child: Padding(
        padding: EdgeInsets.all(width < 600 ? 10 : 16),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1060),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(width < 600 ? 12 : 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(child: content),
                    const Divider(height: 32),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 8,
                      children: actions,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<Patient?> editPatient(
  BuildContext context,
  RegistryController c, [
  Patient? current,
]) async {
  final year = DateTime.now().year;
  final p =
      current?.copyWith() ??
      Patient(
        name: '',
        age: -1,
        unit: 'Years',
        sex: 'Female',
        mobile: '',
        address: '',
        year: year,
      );
  final serial = TextEditingController();
  String issue = '';
  bool loading = false;
  if (current == null) {
    try {
      p.serial = await c.repo.nextNumber(year);
    } catch (_) {
      issue = 'Enter a registration number or retry.';
    }
  }
  serial.text = p.serial == 0 ? '' : p.serial.toString().padLeft(2, '0');
  if (!context.mounted) return null;
  return showDialog<Patient>(
    context: context,
    routeSettings: DetailSettings(
      current == null ? 'Patient Registration' : 'Edit Patient',
      name: current == null ? '/patients/new' : '/patients/${current.id}/edit',
    ),
    barrierColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => DetailPage(
        content: SizedBox(
          width: 848,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Patient Information',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 14),
                pair(
                  LabeledField(
                    'OP.No *',
                    InputDecorator(
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(minHeight: 50),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextField(
                              key: const ValueKey('op-serial'),
                              controller: serial,
                              enabled: !loading,
                              textAlignVertical: TextAlignVertical.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              keyboardType: TextInputType.number,
                              decoration: null,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('/', style: TextStyle(fontSize: 17)),
                          ),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                key: const ValueKey('op-year'),
                                isDense: true,
                                isExpanded: true,
                                value: p.year,
                                items: [
                                  for (final y in {
                                    for (int n = year + 1; n >= 1900; n--) n,
                                    p.year,
                                  })
                                    DropdownMenuItem(
                                      value: y,
                                      child: Text('$y'),
                                    ),
                                ],
                                onChanged: (v) async {
                                  if (v == null) return;
                                  set(() {
                                    p.year = v;
                                    loading = true;
                                    issue = '';
                                  });
                                  try {
                                    final n = current?.year == v
                                        ? current!.serial
                                        : await c.repo.nextNumber(v);
                                    if (ctx.mounted && p.year == v) {
                                      serial.text = n.toString().padLeft(
                                        2,
                                        '0',
                                      );
                                    }
                                  } catch (_) {
                                    if (ctx.mounted && p.year == v) {
                                      set(() {
                                        issue = 'Could not suggest OP.No';
                                      });
                                    }
                                  } finally {
                                    if (ctx.mounted && p.year == v) {
                                      set(() => loading = false);
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  field('Patient Name *', p.name, (v) => p.name = v.trim()),
                ),
                pair(
                  Row(
                    children: [
                      Expanded(
                        child: field(
                          'Age *',
                          current == null ? '' : p.age.toString(),
                          (v) => p.age = int.tryParse(v) ?? -1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: choice(
                          'Age Unit *',
                          ['Days', 'Months', 'Years'],
                          p.unit,
                          (v) => p.unit = v,
                        ),
                      ),
                    ],
                  ),
                  choice(
                    'Gender *',
                    ['Female', 'Male', 'Other'],
                    p.sex,
                    (v) => p.sex = v,
                  ),
                ),
                pair(
                  field('Mobile Number', p.mobile, (v) => p.mobile = v.trim()),
                  const SizedBox.shrink(),
                ),
                field('Address', p.address, (v) => p.address = v, lines: 2),
                Text(issue, style: const TextStyle(color: Colors.red)),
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
            onPressed: loading
                ? null
                : () async {
                    p.serial = int.tryParse(serial.text) ?? 0;
                    if (p.serial < 1 || p.name.isEmpty || p.age < 0) {
                      set(() => issue = 'Check the required fields and OP.No.');
                      return;
                    }
                    if (c.patients.any(
                      (a) =>
                          a.id != p.id &&
                          a.year == p.year &&
                          a.serial == p.serial,
                    )) {
                      set(() => issue = 'OP.No already registered');
                      return;
                    }
                    Patient? saved;
                    if (await c.execute(() async {
                          final epoch = c.epoch;
                          saved = await c.repo.save(p);
                          if (epoch != c.epoch) return;
                          final index = c.patients.indexWhere(
                            (a) => a.id == saved!.id,
                          );
                          if (index < 0) {
                            c.patients.add(saved!);
                          } else {
                            c.patients[index] = saved!;
                          }
                          await c.refreshPage();
                        }) &&
                        ctx.mounted) {
                      Navigator.pop(ctx, saved);
                    }
                  },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

Future<void> profile(BuildContext context, RegistryController c, Patient p) {
  return showDialog<void>(
    context: context,
    routeSettings: DetailSettings(
      '${p.name}   ${number(p)}',
      name: '/patients/${p.id}',
    ),
    barrierColor: Colors.transparent,
    builder: (ctx) => DetailPage(
      content: SizedBox(
        width: 980,
        height: 700,
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                color: surface,
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xffd8e5e3),
                      child: Text(
                        p.name.isEmpty ? '?' : p.name[0].toUpperCase(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${p.name}    ${number(p)}\n${p.age} ${p.unit} / ${p.sex}    |    ${reportValue(p.mobile)}',
                      ),
                    ),
                  ],
                ),
              ),
              TabBar(
                isScrollable: MediaQuery.sizeOf(context).width < 600,
                tabs: const [
                  Tab(text: 'Patient Details'),
                  Tab(text: 'Laboratory Reports'),
                  Tab(text: 'Discharge Summary'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView(
                      children: [
                        panel('Patient Identification & Contact', [
                          for (final e in {
                            'OP.No': number(p),
                            'Patient Name': p.name,
                            'Age / Gender': '${p.age} ${p.unit} / ${p.sex}',
                            'Mobile Number': p.mobile,
                            'Address': p.address,
                          }.entries)
                            ListTile(
                              title: Text(e.key),
                              subtitle: Text(reportValue(e.value)),
                            ),
                        ]),
                      ],
                    ),
                    ReportDirectory(c, patient: p.id),
                    _PatientDischargesTab(
                      c: c,
                      patientId: p.id!,
                      onOpenAll: () {
                        c.query.value = '';
                        Navigator.pop(ctx);
                        Get.offAllNamed(
                          '/discharges?patient=${p.id}',
                          arguments: p.id,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(ctx);
            editPatient(context, c, p);
          },
          child: const Text('Edit Patient'),
        ),
      ],
    ),
  );
}

class _PatientDischargesTab extends StatefulWidget {
  const _PatientDischargesTab({
    required this.c,
    required this.patientId,
    required this.onOpenAll,
  });

  final RegistryController c;
  final int patientId;
  final VoidCallback onOpenAll;

  @override
  State<_PatientDischargesTab> createState() => _PatientDischargesTabState();
}

class _PatientDischargesTabState extends State<_PatientDischargesTab> {
  late final Future<List<HospitalEntry>> _future = widget.c.repo.list(
    'discharges',
  );
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HospitalEntry>>(
      future: _future,
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done && !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = (snap.data ?? <HospitalEntry>[])
            .where((item) => item.patientId == widget.patientId)
            .toList();
        final safePage = clampTablePage(_page, all.length);
        final pageItems = sliceTablePage(all, safePage);
        final tableRows = <List<Widget>>[
          for (final item in pageItems)
            () {
              final info = decodeMap(item.content);
              final fromDate = DateTime.tryParse('${info['from'] ?? ''}');
              final toDate = DateTime.tryParse('${info['to'] ?? ''}');
              final dateSpan = fromDate != null && toDate != null
                  ? '${displayDate(fromDate)} - ${displayDate(toDate)}'
                  : '-';
              return [
                Text(
                  'DS-${item.id}',
                  style: const TextStyle(
                    fontFamily: 'SourceCodePro',
                    color: teal,
                  ),
                ),
                Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(dateSpan, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(item.locked ? 'Finalized' : 'Draft'),
                TextButton(
                  onPressed: widget.onOpenAll,
                  child: const Text('Open', style: TextStyle(fontSize: 12)),
                ),
              ];
            }(),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Flexible(
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ResponsiveDataTable(
                  emptyMessage: 'No discharge summaries recorded.',
                  columns: const [
                    ResponsiveTableColumn(label: 'Summary No', minWidth: 100),
                    ResponsiveTableColumn(
                      label: 'Title',
                      minWidth: 130,
                      flex: 2,
                    ),
                    ResponsiveTableColumn(
                      label: 'Stay Dates',
                      minWidth: 170,
                      flex: 2,
                    ),
                    ResponsiveTableColumn(
                      label: 'Status',
                      minWidth: 90,
                      flex: 1,
                    ),
                    ResponsiveTableColumn(
                      label: 'Action',
                      minWidth: 88,
                      alignment: Alignment.centerRight,
                    ),
                  ],
                  rows: tableRows,
                ),
              ),
            ),
            PaginationFooter(
              totalRecords: all.length,
              currentPage: safePage,
              onPageChanged: (p) => setState(() => _page = p),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: widget.onOpenAll,
                child: const Text('View Discharge Summaries'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ReportDirectory extends StatefulWidget {
  final RegistryController c;
  final int? patient;
  final bool bills;
  const ReportDirectory(this.c, {super.key, this.patient, this.bills = false});
  @override
  State<ReportDirectory> createState() => _DirectoryState();
}

class _DirectoryState extends State<ReportDirectory> {
  int reset = 0;
  String query = '';
  DateTime? fromDate, toDate;

  @override
  Widget build(BuildContext context) {
    final c = widget.c, b = widget.bills;
    final dateError =
        fromDate != null && toDate != null && toDate!.isBefore(fromDate!)
        ? 'To Date cannot be earlier than From Date.'
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: LayoutBuilder(
              builder: (_, bounds) => Wrap(
                key: ValueKey(reset),
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  SizedBox(
                    width: bounds.maxWidth >= 760
                        ? bounds.maxWidth - 486
                        : bounds.maxWidth,
                    child: field(
                      'Search by OP.No, name, mobile or test',
                      query,
                      (v) => setState(() => query = v.trim().toLowerCase()),
                    ),
                  ),
                  SizedBox(
                    width: bounds.maxWidth < 400 ? bounds.maxWidth : 185,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: AppDatePickerField(
                        label: 'From Date',
                        value: fromDate,
                        allowClear: true,
                        firstDate: DateTime(1900),
                        lastDate: DateTime(2100, 12, 31),
                        onChanged: (d) => setState(() => fromDate = d),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: bounds.maxWidth < 400 ? bounds.maxWidth : 185,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: AppDatePickerField(
                        label: 'To Date',
                        value: toDate,
                        allowClear: true,
                        firstDate: fromDate ?? DateTime(1900),
                        lastDate: DateTime(2100, 12, 31),
                        initialDate: fromDate,
                        errorText: dateError,
                        onChanged: (d) => setState(() => toDate = d),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      fromDate = null;
                      toDate = null;
                      query = '';
                      reset++;
                    }),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Flexible(
          child: Listing(
            c,
            b ? 'bills' : 'reports',
            query,
            (page, pageNumber) {
              if (dateError != null) {
                return (
                  child: Center(
                    child: Text(
                      dateError,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  total: 0,
                );
              }
              final byId = {
                for (final p in page?.patients ?? c.patients) p.id: p,
              };
              final List<LabReport> visibleReports;
              final int totalRecords;
              if (page != null) {
                visibleReports = page.reports.take(kTablePageSize).toList();
                totalRecords = page.total;
              } else {
                final filtered = c.reports.where((r) {
                  final p = byId[r.patientId];
                  if (p == null ||
                      widget.patient != null && p.id != widget.patient ||
                      b && r.invoice == null) {
                    return false;
                  }
                  if (!'${p.name} ${p.mobile} ${number(p)} ${r.test} LAB-${r.id} BILL-${r.id}'
                      .toLowerCase()
                      .contains(query)) {
                    return false;
                  }
                  if (fromDate != null && r.date.isBefore(fromDate!) ||
                      toDate != null &&
                          !r.date.isBefore(
                            toDate!.add(const Duration(days: 1)),
                          )) {
                    return false;
                  }
                  return true;
                }).toList()..sort((a, b2) => b2.date.compareTo(a.date));
                totalRecords = filtered.length;
                visibleReports = sliceTablePage(filtered, pageNumber);
              }
              final list = <List<Widget>>[];
              for (final r in visibleReports) {
                final p = byId[r.patientId];
                if (p == null) continue;
                final invoice = decodeMap(r.invoice);
                void open(String action) =>
                    reportPdf(context, c, p, r, b, action);
                list.add([
                  Text(
                    b ? 'BILL-${r.id}' : 'LAB-${r.id}',
                    style: const TextStyle(
                      fontFamily: 'SourceCodePro',
                      color: teal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    displayDate(r.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    number(p),
                    style: const TextStyle(fontFamily: 'SourceCodePro'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(
                    b ? 'Rs. ${money(invoice['total'])}' : r.test,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () =>
                            b ? open('preview') : showReport(context, c, p, r),
                        child: Text(
                          b ? 'View Bill' : 'View Report',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Download PDF',
                        onPressed: () => open('download'),
                        icon: const Icon(Icons.download),
                      ),
                      IconButton(
                        tooltip: 'Print',
                        onPressed: () => open('print'),
                        icon: const Icon(Icons.print_outlined),
                      ),
                    ],
                  ),
                ]);
              }
              return (
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: ResponsiveDataTable(
                    cellPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    columns: [
                      ResponsiveTableColumn(
                        label: b ? 'Bill Number' : 'Lab Request No.',
                        minWidth: 120,
                      ),
                      const ResponsiveTableColumn(
                        label: 'Date',
                        minWidth: 104,
                        flex: 0.8,
                      ),
                      const ResponsiveTableColumn(label: 'OP.No', minWidth: 76),
                      const ResponsiveTableColumn(
                        label: 'Patient Name',
                        minWidth: 126,
                        flex: 2.5,
                      ),
                      ResponsiveTableColumn(
                        label: b ? 'Total Amount' : 'Tests',
                        minWidth: 106,
                        flex: b ? 1 : 2,
                      ),
                      const ResponsiveTableColumn(
                        label: 'Actions',
                        minWidth: 220,
                        alignment: Alignment.centerRight,
                      ),
                    ],
                    rows: list,
                  ),
                ),
                total: totalRecords,
              );
            },
            patient: widget.patient,
            start: fromDate,
            end: toDate,
          ),
        ),
      ],
    );
  }
}

void reportPdf(
  BuildContext context,
  RegistryController c,
  Patient p,
  LabReport r,
  bool bill,
  String action,
) {
  final inv = decodeMap(r.invoice);
  document(
    context,
    c,
    bill
        ? 'Laboratory Bill BILL-${r.id}'
        : '${r.released ? "" : "Draft "}Laboratory Report LAB-${r.id}',
    '${inv["patient"] ?? p.name}   OP.No ${inv["op"] ?? number(p)}   ${displayDate(r.date)}   ${p.age} ${p.unit}   Gender: ${p.sex}   ${r.referrer ?? ""}',
    (bill ? inv['lines'] as List : rows(r.result)).cast<Map>(),
    note: bill ? 'Total Rs. ${money(inv["total"])}' : r.remarks,
    bill: bill,
    action: action,
  );
}

Future<void> showReport(
  BuildContext context,
  RegistryController c,
  Patient p,
  LabReport r,
) {
  return showDialog<void>(
    context: context,
    routeSettings: DetailSettings(
      'Laboratory Report Details',
      name: '/reports/${r.id}',
    ),
    barrierColor: Colors.transparent,
    builder: (ctx) => DetailPage(
      content: SizedBox(
        width: 940,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xffbcc9c7)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runSpacing: 8,
                        spacing: 8,
                        children: [
                          Text(
                            'LAB-${r.id.toString().padLeft(4, '0')}  -  ${displayDate(r.date)}',
                            style: const TextStyle(
                              fontFamily: 'SourceCodePro',
                              color: teal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffdcfce7),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              r.released ? 'Finalized (Read-Only)' : 'Draft',
                              style: const TextStyle(
                                color: Color(0xff14532d),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 28,
                      runSpacing: 12,
                      children: [
                        _reportMeta('OP.No', number(p), mono: true),
                        _reportMeta('Patient Name', p.name),
                        _reportMeta('Age', '${p.age} ${p.unit}'),
                        _reportMeta('Gender', p.sex),
                        _reportMeta(
                          'Report Date',
                          displayDate(r.date),
                          mono: true,
                        ),
                        _reportMeta(
                          'Lab Request No.',
                          'LAB-${r.id}',
                          mono: true,
                          primary: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final group in rows(
                r.result,
              ).map((v) => v['category'].toString()).toSet())
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    title: Text(
                      group,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.expand_less),
                    children: [
                      ResponsiveDataTable(
                        headingColor: const Color(0xfff0f5f3),
                        columns: const [
                          ResponsiveTableColumn(
                            label: 'Test Name',
                            minWidth: 160,
                            flex: 2,
                          ),
                          ResponsiveTableColumn(
                            label: 'Result',
                            minWidth: 110,
                            flex: 1,
                          ),
                          ResponsiveTableColumn(
                            label: 'Unit',
                            minWidth: 96,
                            flex: 0.8,
                          ),
                          ResponsiveTableColumn(
                            label: 'Reference Range',
                            minWidth: 180,
                            flex: 2,
                          ),
                        ],
                        rows: [
                          for (final line in rows(
                            r.result,
                          ).where((v) => v['category'].toString() == group))
                            [
                              Text('${line['name']}'),
                              Text(
                                reportValue(line['value']),
                                style: const TextStyle(
                                  fontFamily: 'SourceCodePro',
                                ),
                              ),
                              Text(reportValue(line['unit'])),
                              Text(reportValue(line['range'])),
                            ],
                        ],
                      ),
                    ],
                  ),
                ),
              if (r.remarks.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Remarks: ${r.remarks}'),
                ),
              for (final old in rows(r.history))
                ExpansionTile(
                  title: Text(
                    'Previous release - ${displayDate(DateTime.parse(old["replaced"]))}',
                  ),
                  children: [
                    for (final v in rows(old['result']))
                      ListTile(
                        title: Text(v['name']),
                        subtitle: Text('${v["value"]} ${v["unit"]}'),
                      ),
                    Text(old['remarks']),
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Back'),
        ),
        OutlinedButton(
          onPressed: () => reportPdf(ctx, c, p, r, false, 'preview'),
          child: const Text('Preview PDF'),
        ),
        OutlinedButton(
          onPressed: () => reportPdf(ctx, c, p, r, false, 'download'),
          child: const Text('Download PDF'),
        ),
        FilledButton(
          onPressed: () => reportPdf(ctx, c, p, r, false, 'print'),
          child: const Text('Print'),
        ),
      ],
    ),
  );
}

Widget _reportMeta(
  String label,
  String value, {
  bool mono = false,
  bool primary = false,
}) {
  return SizedBox(
    width: 120,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xff3d4948)),
        ),
        const SizedBox(height: 2),
        Text(
          reportValue(value),
          style: TextStyle(
            fontFamily: mono ? 'SourceCodePro' : null,
            color: primary ? teal : const Color(0xff171d1c),
            fontWeight: primary ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

// Retain the intrinsic width for controls and headings, then share surplus
// space by weight. Narrow viewports scroll at the intrinsic table width.
DataColumn listingColumn(String label, {double weight = 1}) =>
    DataColumn(label: Text(label), columnWidth: _ListingWidth(weight));

class _ListingWidth extends IntrinsicColumnWidth {
  const _ListingWidth(double weight) : super(flex: weight);

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      maxIntrinsicWidth(cells, containerWidth);
}

class TableViewport extends StatelessWidget {
  const TableViewport({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, bounds) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: bounds.hasBoundedWidth ? bounds.maxWidth : 0,
        ),
        // A finite target keeps flex shares from exceeding the viewport
        // when other columns need more than their assigned share.
        child: child is DataTable ? IntrinsicWidth(child: child) : child,
      ),
    ),
  );
}
