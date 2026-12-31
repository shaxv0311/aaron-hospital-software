import 'dart:io';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
// Printing exposes its platform seam only through this file.
// ignore: implementation_imports
import 'package:printing/src/interface.dart';
import 'package:medcore_clinical/features/registry/presentation/controller.dart';
import 'package:medcore_clinical/features/registry/presentation/documents.dart';

import 'workflow_test.dart' show Fixtures, line;

class OutputRecorder extends PrintingPlatform {
  final downloads = <String>[];
  final printed = <String>[];
  @override
  dynamic noSuchMethod(Invocation invocation) {
    final args = invocation.positionalArguments;
    if (invocation.memberName == #sharePdf) {
      expect(String.fromCharCodes((args.first as List<int>).take(4)), '%PDF');
      downloads.add(args[1] as String);
      return Future<bool>.value(true);
    }
    if (invocation.memberName == #layoutPdf) {
      return printBytes(args);
    }
    return super.noSuchMethod(invocation);
  }

  Future<bool> printBytes(List<dynamic> args) async {
    final bytes = await args[1](PdfPageFormat.a4) as List<int>;
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    printed.add(args[2] as String);
    return true;
  }
}

class TestDestination extends FileSelectorPlatform {
  String? path;
  String? suggested;
  @override
  Future<FileSaveLocation?> getSaveLocation({
    List<XTypeGroup>? acceptedTypeGroups,
    SaveDialogOptions options = const SaveDialogOptions(),
  }) async {
    suggested = options.suggestedName;
    return path == null ? null : FileSaveLocation(path!);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Windows PDF writes, cancellation, invalid extension and unavailable destination', () async {
    final previous = FileSelectorPlatform.instance;
    final destination = TestDestination();
    FileSelectorPlatform.instance = destination;
    final folder = Directory.systemTemp.createTempSync('aaron export ');
    addTearDown(() {
      FileSelectorPlatform.instance = previous;
      folder.deleteSync(recursive: true);
    });
    for (final name in ['Laboratory Report', 'Discharge Summary']) {
      final file = '${name.replaceAll(" ", "_")}.pdf';
      final bytes = await generateDocument(
        name,
        'Synthetic',
        [line],
        bill: name.endsWith('Bill'),
        sections: name.startsWith('Discharge')
            ? {'Diagnosis': 'Test', 'Investigations': ''}
            : null,
      );
      destination.path = null;
      expect(await saveWindowsPdf(bytes, file), isNull);
      expect(destination.suggested, file);
      destination.path = '${folder.path}/wrong.txt';
      await expectLater(saveWindowsPdf(bytes, file), throwsFormatException);
      expect(File(destination.path!).existsSync(), isFalse);
      destination.path = '${folder.path}/missing/$file';
      await expectLater(
        saveWindowsPdf(bytes, file),
        throwsA(isA<FileSystemException>()),
      );
      final output = File('${folder.path}/Test \u03a9 $file');
      destination.path = output.path;
      expect(await saveWindowsPdf(bytes, file), output.path);
      expect(output.readAsBytesSync(), orderedEquals(bytes));
    }
  });
  testWidgets('Export and print dispatch for each document type', (
    tester,
  ) async {
    final old = PrintingPlatform.instance;
    final recorder = OutputRecorder();
    PrintingPlatform.instance = recorder;
    addTearDown(() => PrintingPlatform.instance = old);
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: SizedBox()),
    );
    final context = tester.element(find.byType(SizedBox));
    final controller = RegistryController(Fixtures());
    for (final name in ['Laboratory Report', 'Discharge Summary']) {
      for (final action in ['download', 'print']) {
        await tester.runAsync(() async {
          if (!context.mounted) return;
          await document(
            context,
            controller,
            name,
            'Synthetic Patient',
            [line],
            action: action,
            bill: name.endsWith('Bill'),
            sections: name.startsWith('Discharge')
                ? {'Diagnosis': 'Test', 'Investigations': ''}
                : null,
          );
        });
      }
      expect(recorder.downloads, contains('${name.replaceAll(" ", "_")}.pdf'));
      expect(recorder.printed, contains('${name.replaceAll(" ", "_")}.pdf'));
    }
  });
}
