import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../domain/repository.dart';
import 'controller.dart';
import 'responsive_table.dart';

class Listing extends StatefulWidget {
  const Listing(
    this.c,
    this.kind,
    this.query,
    this.builder, {
    this.patient,
    this.start,
    this.end,
    super.key,
  });
  final RegistryController c;
  final String kind, query;
  final int? patient;
  final DateTime? start, end;
  final ({Widget child, int total}) Function(
    DirectoryPage? page,
    int pageNumber,
  )
  builder;
  @override
  State<Listing> createState() => _ListingState();
}

class _ListingState extends State<Listing> {
  Timer? debounce;
  late final Worker updates;
  int page = 1;
  Future<DirectoryPage>? request;
  @override
  void initState() {
    super.initState();
    updates = ever(widget.c.revision, (_) => go(1));
    load();
  }

  @override
  void dispose() {
    updates.dispose();
    debounce?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(Listing old) {
    super.didUpdateWidget(old);
    if ((old.query, old.start, old.end, old.kind, old.patient) !=
        (widget.query, widget.start, widget.end, widget.kind, widget.patient)) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 300), () => go(1));
    }
  }

  void go(int next) {
    debounce?.cancel();
    if (!mounted) return;
    setState(() {
      page = next < 1 ? 1 : next;
      load();
    });
  }

  void load() {
    final c = widget.c;
    if (!c.authorized || c.session == null) return;
    final safeStart = (page - 1) * kTablePageSize;
    final next = c.session!.directory((
      widget.kind,
      widget.query,
      safeStart,
      widget.patient,
      null,
      widget.start,
      widget.end?.add(const Duration(days: 1)),
    ));
    request = next;
    next.then((result) {
      if (!mounted || !c.authorized || !identical(request, next)) return;
      if (widget.kind == 'patients') {
        c.count.value = result.total;
      }
      final clamped = clampTablePage(page, result.total);
      if (clamped != page) {
        go(clamped);
      }
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    if (request == null) {
      return Obx(() {
        final built = widget.builder(null, page);
        final safePage = clampTablePage(page, built.total);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: built.child),
            PaginationFooter(
              totalRecords: built.total,
              currentPage: safePage,
              onPageChanged: (next) => setState(() => page = next),
            ),
          ],
        );
      });
    }
    return FutureBuilder<DirectoryPage>(
      future: request,
      builder: (_, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () => go(page),
            child: const Text('Unable to load records. Retry'),
          );
        }
        final result = snapshot.requireData;
        final safePage = clampTablePage(page, result.total);
        final built = widget.builder(result, safePage);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: built.child),
            PaginationFooter(
              totalRecords: built.total,
              currentPage: safePage,
              onPageChanged: go,
            ),
          ],
        );
      },
    );
  }
}
