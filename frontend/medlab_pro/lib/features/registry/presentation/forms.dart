import 'package:medlab_pro/core/widgets/labeled_field.dart';

import '../../../core/widgets/date_picker_field.dart';
import 'listing.dart';
import 'reference_range.dart';
import 'responsive_table.dart';

import 'dart:math';
import 'dart:convert';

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
String _patientLabel(Patient p) => '${number(p)}  ${p.name}';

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
                  Tab(text: 'Billing History'),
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
                    ReportDirectory(c, patient: p.id, bills: true),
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
                  ),
                  Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(
                    b ? 'Rs. ${money(invoice['total'])}' : r.test,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!b)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: r.released
                              ? const Color(0xffdcfce7)
                              : const Color(0xffffedd5),
                          border: Border.all(
                            color: r.released
                                ? const Color(0xff16a34a)
                                : const Color(0xffea580c),
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          r.released ? 'Finalized' : 'Draft',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: r.released
                                ? const Color(0xff166534)
                                : const Color(0xff9a3412),
                          ),
                        ),
                      ),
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
                      if (!b)
                        IconButton(
                          tooltip: 'Edit Report',
                          onPressed: () => editReport(context, c, r),
                          icon: const Icon(Icons.edit_outlined),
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
                        minWidth: 118,
                      ),
                      const ResponsiveTableColumn(
                        label: 'Date',
                        minWidth: 102,
                        flex: 0.7,
                      ),
                      const ResponsiveTableColumn(
                        label: 'OP.No',
                        minWidth: 108,
                        flex: 0.3,
                      ),
                      const ResponsiveTableColumn(
                        label: 'Patient Name',
                        minWidth: 118,
                        flex: 2.2,
                      ),
                      ResponsiveTableColumn(
                        label: b ? 'Total Amount' : 'Tests',
                        minWidth: 102,
                        flex: b ? 1 : 2,
                      ),
                      if (!b)
                        const ResponsiveTableColumn(
                          label: 'Status',
                          minWidth: 104,
                        ),
                      ResponsiveTableColumn(
                        label: 'Actions',
                        minWidth: b ? 220 : 256,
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
                              color: r.released
                                  ? const Color(0xffdcfce7)
                                  : const Color(0xfffff3c7),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              r.released ? 'Finalized' : 'Draft',
                              style: const TextStyle(fontSize: 12),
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
                        labReportMeta('OP.No', number(p), mono: true),
                        labReportMeta('Patient Name', p.name),
                        labReportMeta('Age', '${p.age} ${p.unit}'),
                        labReportMeta('Gender', p.sex),
                        labReportMeta(
                          'Report Date',
                          displayDate(r.date),
                          mono: true,
                        ),
                        labReportMeta(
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
          onPressed: () {
            Navigator.pop(ctx);
            editReport(context, c, r);
          },
          child: const Text('Edit Report'),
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

Widget labReportMeta(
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

Future<void> editReport(
  BuildContext context,
  RegistryController c,
  LabReport r,
) {
  return showDialog<void>(
    context: context,
    routeSettings: DetailSettings(
      'Enter Results - LAB-${r.id}',
      name: '/reports/${r.id}/edit',
    ),
    barrierColor: Colors.transparent,
    builder: (ctx) => DetailPage(
      content: SizedBox(height: 900, child: ReportForm(c, existing: r)),
      actions: const [],
    ),
  );
}

class ReportForm extends StatefulWidget {
  final RegistryController c;
  final LabReport? existing;
  const ReportForm(this.c, {this.existing, super.key});
  @override
  State<ReportForm> createState() => _ReportState();
}

class _ReportState extends State<ReportForm> {
  late final old = widget.existing;
  late final request =
      old?.requestKey ??
      base64Url.encode(List.generate(24, (_) => Random.secure().nextInt(256)));
  late int? patient = old?.patientId;
  late String remarks = old?.remarks ?? '', referrer = old?.referrer ?? '';
  late DateTime? testDate = old?.date ?? DateTime.now();
  late final values = <String, String>{
    for (final line in rows(old?.result)) line['key']: line['value'],
  };
  final unitEdits = <String, String>{};
  final rangeEdits = <String, ReferenceRange>{};
  final Map<String, TextEditingController> _resultControllers = {};
  late final catalog = load();

  TextEditingController _resultControllerFor(String key) {
    return _resultControllers.putIfAbsent(
      key,
      () => TextEditingController(text: values[key] ?? ''),
    );
  }

  @override
  void dispose() {
    _patientInput.dispose();
    for (final controller in _resultControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  late final TextEditingController _patientInput = TextEditingController()
    ..addListener(() {
      if (patient == null || old != null) return;
      final current = widget.c.patients.firstWhereOrNull(
        (p) => p.id == patient,
      );
      if (current == null || _patientInput.text != _patientLabel(current)) {
        setState(() => patient = null);
      }
    });
  String _catalogSearch = '';
  final Set<int> _expandedCategories = {};

  Patient? historicalPatient;
  Future<List<Map>> load() async {
    if (widget.c.session != null) await widget.c.loadPatients();
    if (old != null) {
      final session = widget.c.session;
      if (session != null &&
          !widget.c.patients.any((p) => p.id == old!.patientId)) {
        historicalPatient = (await session.directory((
          'patients',
          '',
          0,
          old!.patientId,
          null,
          null,
          null,
        ))).patients.firstOrNull;
      }
      final existingLines = rows(old!.result).cast<Map>();
      for (final line in existingLines) {
        _expandedCategories.add(line['categoryId'] as int);
      }
      return existingLines;
    }
    final entries = await widget.c.repo.list('catalog');
    return [
      for (final cat in entries)
        for (final t in rows(cat.content))
          if (t['active'] == true)
            {
              ...t as Map,
              'category': cat.title,
              'categoryId': cat.id,
              'price': cat.total,
            },
    ];
  }

  Future<void> save(bool release) async {
    final c = widget.c;
    final lines = [
      for (final v in values.entries)
        if (v.value.trim().isNotEmpty)
          {
            'key': v.key,
            'value': v.value.trim(),
            if (unitEdits.containsKey(v.key)) 'unit': unitEdits[v.key],
            if (rangeEdits.containsKey(v.key))
              'range': rangeEdits[v.key]!.value,
          },
    ];
    for (final line in lines) {
      final issue = rangeEdits[line['key']]?.error;
      if (issue != null) {
        c.error.value = issue;
        return;
      }
    }
    if (patient == null ||
        testDate == null ||
        lines.isEmpty ||
        old != null && lines.length != values.length) {
      c.error.value =
          'Select a patient, check the date and complete the results.';
      return;
    }
    if (release &&
        !await ask(
          context,
          'Confirm Report Finalization',
          'Reviewed ${lines.length} results? The report will be available in the patient record.',
        )) {
      return;
    }
    if (!mounted) return;
    final input = LabReport(
      id: old?.id,
      requestKey: request,
      revision: old?.revision ?? 0,
      patientId: patient!,
      date: DateTime.utc(testDate!.year, testDate!.month, testDate!.day),
      test: '',
      result: jsonEncode(lines),
      remarks: remarks,
      referrer: referrer,
      released: release,
    );
    if (await c.execute(() async {
          final saved = await c.repo.submit(input);
          final idx = c.reports.indexWhere((x) => x.id == saved.id);
          if (idx >= 0) {
            c.reports[idx] = saved;
          } else {
            c.reports.insert(0, saved);
          }
          await c.refreshPage();
        }) &&
        mounted) {
      if (old != null) {
        Navigator.pop(context);
      } else {
        Get.offAllNamed('/reports');
      }
    }
  }

  Widget _infoTile(String label, String value, {bool mono = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 11.5, color: Color(0xff3d4948)),
      ),
      const SizedBox(height: 2),
      Text(
        value.isEmpty ? '-' : value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: mono ? 'SourceCodePro' : null,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: mono ? teal : const Color(0xff171d1c),
        ),
      ),
    ],
  );

  Widget _patientDropdown() => DropdownMenu<Patient>(
    controller: _patientInput,
    expandedInsets: EdgeInsets.zero,
    enableFilter: true,
    requestFocusOnTap: true,
    menuHeight: 280,
    hintText: 'Search by OP.No, name or mobile',
    filterCallback: (entries, query) {
      final q = query.trim().toLowerCase();
      return entries
          .where(
            (e) => '${e.label} ${e.value.mobile}'.toLowerCase().contains(q),
          )
          .toList();
    },
    dropdownMenuEntries: [
      for (final p in widget.c.patients)
        DropdownMenuEntry(
          value: p,
          label: _patientLabel(p),
          labelWidget: Text(
            [_patientLabel(p), if (p.mobile.isNotEmpty) p.mobile].join('  -  '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onSelected: (p) => setState(() => patient = p?.id),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map>>(
    future: catalog,
    builder: (ctx, snap) {
      if (snap.hasError) {
        return const Center(child: Text('Unable to load catalog'));
      }
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final tests = snap.data!;
      final groups = {for (final t in tests) t['categoryId'] as int: t};
      final q = _catalogSearch.trim().toLowerCase();
      final visibleCategories = [
        for (final g in groups.values)
          if (q.isEmpty ||
              '${g['category']}'.toLowerCase().contains(q) ||
              tests.any(
                (t) =>
                    t['categoryId'] == g['categoryId'] &&
                    '${t['name']}'.toLowerCase().contains(q),
              ))
            g,
      ];
      final billed = {
        for (final t in tests)
          if ((values[t['key']] ?? '').trim().isNotEmpty) t['categoryId']: t,
      };
      final total = billed.values.fold<int>(
        0,
        (sum, t) => sum + (t['price'] as int),
      );
      final enabledTestCount = tests
          .where((t) => (values[t['key']] ?? '').trim().isNotEmpty)
          .length;
      final selectedPatient =
          historicalPatient ??
          widget.c.patients.firstWhereOrNull((p) => p.id == patient);

      return ListView(
        padding: EdgeInsets.zero,
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (_, box) => Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '1. Patient Information',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Search by OP.No, Patient Name, or Mobile Number',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xff3d4948),
                              ),
                            ),
                          ],
                        ),
                        if (old == null)
                          OutlinedButton.icon(
                            onPressed: () async {
                              final p = await editPatient(context, widget.c);
                              if (p != null && mounted) {
                                setState(() {
                                  _patientInput.text = _patientLabel(p);
                                  patient = p.id;
                                });
                              }
                            },
                            icon: const Icon(Icons.person_add, size: 18),
                            label: const Text('Add Patient'),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 20),
                  if (old == null) ...[
                    LabeledField('Patient *', _patientDropdown()),
                    const SizedBox(height: 10),
                  ],
                  pair(
                    old == null || old!.released != true
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: AppDatePickerField(
                              label: 'Test Date *',
                              value: testDate,
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2100, 12, 31),
                              onChanged: (d) => setState(() => testDate = d),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              'Test Date: ${displayDate(testDate!)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                    field(
                      'Referring Doctor (Optional)',
                      referrer,
                      (v) => referrer = v,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xfff0f5f3),
                      border: Border.all(color: const Color(0xffd8e5e3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: LayoutBuilder(
                      builder: (_, box) => box.maxWidth < 520
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _infoTile(
                                  'OP.No',
                                  selectedPatient == null
                                      ? '-'
                                      : number(selectedPatient),
                                  mono: true,
                                ),
                                const SizedBox(height: 8),
                                _infoTile(
                                  'Patient Name',
                                  selectedPatient?.name ?? '-',
                                ),
                                const SizedBox(height: 8),
                                _infoTile(
                                  'Age / Gender',
                                  selectedPatient == null
                                      ? '-'
                                      : '${selectedPatient.age} ${selectedPatient.unit} / ${selectedPatient.sex}',
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: _infoTile(
                                    'OP.No',
                                    selectedPatient == null
                                        ? '-'
                                        : number(selectedPatient),
                                    mono: true,
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _infoTile(
                                    'Patient Name',
                                    selectedPatient?.name ?? '-',
                                  ),
                                ),
                                Expanded(
                                  child: _infoTile(
                                    'Age',
                                    selectedPatient == null
                                        ? '-'
                                        : '${selectedPatient.age} ${selectedPatient.unit}',
                                  ),
                                ),
                                Expanded(
                                  child: _infoTile(
                                    'Gender',
                                    selectedPatient?.sex ?? '-',
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '2. Laboratory Test Selection',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Expand one or more categories to enter test results inline. Categories are billed once when at least one result is entered.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xff3d4948)),
                  ),
                  const Divider(height: 20),
                  if (old == null) ...[
                    TextField(
                      onChanged: (v) => setState(() => _catalogSearch = v),
                      decoration: const InputDecoration(
                        fillColor: Colors.white,
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search by category name, test name, or reference range...',
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (groups.isEmpty)
                    const Text(
                      'No active tests. Add a category and tests in Test Master.',
                    )
                  else if (visibleCategories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text('No matching categories or tests found.'),
                      ),
                    )
                  else
                    for (final g in visibleCategories)
                      () {
                        final catId = g['categoryId'] as int;
                        final catName = '${g["category"]}';
                        final catMatches =
                            q.isEmpty || catName.toLowerCase().contains(q);
                        final catTests = tests.where((t) {
                          if (t['categoryId'] != catId) return false;
                          if (catMatches) return true;
                          return '${t['name']}'.toLowerCase().contains(q);
                        }).toList();
                        final expanded =
                            old != null || _expandedCategories.contains(catId);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: expanded ? teal : const Color(0xffd8e5e3),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              InkWell(
                                onTap: () => setState(() {
                                  if (expanded) {
                                    _expandedCategories.remove(catId);
                                  } else {
                                    _expandedCategories.add(catId);
                                  }
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  color: expanded
                                      ? teal.withValues(alpha: 0.06)
                                      : const Color(0xfff0f5f3),
                                  child: Row(
                                    children: [
                                      Icon(
                                        expanded
                                            ? Icons.expand_more
                                            : Icons.chevron_right,
                                        color: teal,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '$catName (Rs. ${money(g["price"])})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        '${catTests.length} test(s)',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xff3d4948),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (expanded)
                                ResponsiveDataTable(
                                  headingColor: const Color(0xfff0f5f3),
                                  cellPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                  rowPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  headerHeight: 36,
                                  minRowHeight: 60,
                                  columns: const [
                                    ResponsiveTableColumn(
                                      label: 'Test',
                                      minWidth: 150,
                                      flex: 2,
                                    ),
                                    ResponsiveTableColumn(
                                      label: 'Result',
                                      minWidth: 132,
                                      flex: 1.5,
                                    ),
                                    ResponsiveTableColumn(
                                      label: 'Unit',
                                      minWidth: 110,
                                      flex: 1,
                                    ),
                                    ResponsiveTableColumn(
                                      label: 'Reference Range',
                                      alignment: Alignment.center,
                                      minWidth: 226,
                                      flex: 2,
                                    ),
                                  ],
                                  rows: [
                                    for (final t in catTests)
                                      [
                                        Text(
                                          '${t['name']}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(
                                          height: 44,
                                          child: TextFormField(
                                            textAlignVertical:
                                                TextAlignVertical.center,
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                            key: ValueKey<String>(t['key']),
                                            controller: _resultControllerFor(
                                              t['key'].toString(),
                                            ),
                                            decoration: const InputDecoration(
                                              constraints:
                                                  BoxConstraints.tightFor(
                                                    height: 44,
                                                  ),
                                              fillColor: Colors.white,
                                              hintText: 'Enter result',
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 12,
                                                  ),
                                            ),
                                            onChanged: (v) => setState(
                                              () => values[t['key']] = v,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 44,
                                          child: TextFormField(
                                            textAlignVertical:
                                                TextAlignVertical.center,
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                            key: ValueKey<String>(
                                              'unit:${t['key']}',
                                            ),
                                            initialValue:
                                                unitEdits[t['key']] ??
                                                '${t['unit'] ?? ''}',
                                            decoration: const InputDecoration(
                                              constraints:
                                                  BoxConstraints.tightFor(
                                                    height: 44,
                                                  ),
                                              fillColor: Colors.white,
                                              hintText: 'Unit',
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 12,
                                                  ),
                                            ),
                                            onChanged: (v) =>
                                                unitEdits[t['key']] = v,
                                          ),
                                        ),
                                        CompactRangeFields(
                                          rangeEdits.putIfAbsent(
                                            t['key'],
                                            () => ReferenceRange(
                                              t['range'] ?? '',
                                            ),
                                          ),
                                          key: ValueKey('range:${t['key']}'),
                                        ),
                                      ],
                                  ],
                                ),
                            ],
                          ),
                        );
                      }(),
                ],
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: field(
                'Laboratory Remarks',
                remarks,
                (v) => remarks = v,
                lines: 2,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '3. Billing Summary',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Billing is calculated from enabled category prices only (each enabled category is charged once).',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xff3d4948),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (old == null && values.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => setState(() {
                            values.clear();
                            for (final ctrl in _resultControllers.values) {
                              ctrl.clear();
                            }
                          }),
                          icon: const Icon(Icons.delete_sweep, size: 16),
                          label: const Text('Clear All'),
                        ),
                    ],
                  ),
                  const Divider(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xffd8e5e3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ResponsiveDataTable(
                      headingColor: const Color(0xfff0f5f3),
                      emptyMessage: 'No results entered yet. Expand a laboratory category above and enter test results.',
                      columns: const [
                        ResponsiveTableColumn(label: 'S.No', minWidth: 56),
                        ResponsiveTableColumn(
                          label: 'Enabled Category',
                          minWidth: 160,
                          flex: 1.5,
                        ),
                        ResponsiveTableColumn(
                          label: 'Enabled Tests',
                          minWidth: 180,
                          flex: 2,
                        ),
                        ResponsiveTableColumn(
                          label: 'Category Price (Rs.)',
                          minWidth: 130,
                          flex: 1,
                          alignment: Alignment.centerRight,
                        ),
                        ResponsiveTableColumn(
                          label: 'Remove',
                          minWidth: 88,
                          alignment: Alignment.center,
                        ),
                      ],
                      rows: [
                        for (var idx = 0; idx < billed.values.length; idx++)
                          () {
                            final cat = billed.values.elementAt(idx);
                            final catTests = tests
                                .where(
                                  (t) =>
                                      t['categoryId'] == cat['categoryId'] &&
                                      (values[t['key']] ?? '')
                                          .trim()
                                          .isNotEmpty,
                                )
                                .map((t) => '${t['name']}')
                                .join(', ');
                            return [
                              Text('${idx + 1}'),
                              Text(
                                '${cat['category']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                catTests,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Rs. ${money(cat['price'])}',
                                style: const TextStyle(
                                  fontFamily: 'SourceCodePro',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              old == null
                                  ? Center(
                                      child: IconButton(
                                        key: ValueKey<String>(
                                          'remove-category-${cat['categoryId']}',
                                        ),
                                        tooltip: 'Remove',
                                        color: const Color(0xffba1a1a),
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => setState(() {
                                          for (final t in tests) {
                                            if (t['categoryId'] ==
                                                cat['categoryId']) {
                                              final k = t['key'].toString();
                                              values.remove(k);
                                              _resultControllers[k]?.clear();
                                            }
                                          }
                                        }),
                                      ),
                                    )
                                  : const Center(child: Text('-')),
                            ];
                          }(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (_, box) => Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 10,
                      children: [
                        Wrap(
                          spacing: 20,
                          runSpacing: 8,
                          children: [
                            _infoTile(
                              'Enabled Categories',
                              '${billed.length} ${billed.length == 1 ? 'category' : 'categories'}',
                              mono: true,
                            ),
                            _infoTile(
                              'Enabled Tests',
                              '$enabledTestCount ${enabledTestCount == 1 ? 'test' : 'tests'}',
                              mono: true,
                            ),
                            Text(
                              'Total Bill Amount   Rs. ${money(total)}',
                              style: const TextStyle(
                                color: teal,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                if (old != null) {
                                  Navigator.pop(context);
                                } else {
                                  Get.offAllNamed('/reports');
                                }
                              },
                              child: const Text('Cancel'),
                            ),
                            if (old?.released != true)
                              OutlinedButton(
                                onPressed: () => save(false),
                                child: const Text('Save Draft'),
                              ),
                            FilledButton(
                              onPressed: () => save(true),
                              child: Text(
                                old?.released == true
                                    ? 'Finalize Correction'
                                    : 'Finalize Report',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          errors(widget.c),
        ],
      );
    },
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
