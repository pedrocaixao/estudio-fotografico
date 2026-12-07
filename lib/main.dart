import 'package:flutter/material.dart';
import 'sessoes_page.dart';

void main() => runApp(const EstudioApp());

class EstudioApp extends StatelessWidget {
  const EstudioApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Estúdio Fotográfico',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const SessoesPage(),
      );
}
