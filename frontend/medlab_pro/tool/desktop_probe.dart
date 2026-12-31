import 'dart:io';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:medlab_pro/features/registry/presentation/documents.dart';

void main(){
 WidgetsFlutterBinding.ensureInitialized();
 runApp(const MaterialApp(home:Probe()));
}
class Probe extends StatefulWidget{const Probe({super.key});@override State<Probe> createState()=>_ProbeState();}
class _ProbeState extends State<Probe>{
 Widget? preview;
 void log(String line)=>File('probe.log').writeAsStringSync('$line\n',mode:FileMode.append,flush:true);
 @override void initState(){super.initState();WidgetsBinding.instance.addPostFrameCallback((_)=>run());}
 Future<void> run()async{
 try{
 final bytes=await generateDocument('Laboratory Report','Synthetic Patient   OP.No 01/2026     06 may 2026',[{'name':'Example','category':'Laboratory','unit':'unit','range':'manual','value':'0'}]);
 final page=await Printing.raster(bytes,pages:[0]).first;
 log('raster ${page.width} x ${page.height}');
 setState(()=>preview=PdfPreview(useActions:false,build:(_)=>bytes));
 await Future<void>.delayed(const Duration(seconds:2));
 log('save cancel');
 final cancelled=await saveWindowsPdf(bytes,'cancel.pdf');
 log('cancelled ${cancelled==null}');
 log('save file');
 final path=await saveWindowsPdf(bytes,'test.pdf');
 if(path!=null){log('saved ${File(path).lengthSync()}');log('open ${await openWindowsPdf(path)}');}
 log('print cancel');
 log('print result ${await printDocument(bytes,'Synthetic.pdf')}');
 log('done');
 }catch(e){log('failed ${e.runtimeType}');}
 }
 @override Widget build(BuildContext context)=>Scaffold(body:preview??const CircularProgressIndicator());
}