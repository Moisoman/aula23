
import 'package:aula23/ConsultaCep.dart';
import 'package:aula23/Endereco.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main(){
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget{
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      title: "Consulta CEP",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)
      ),
      home: const MinhaHomePage(title: "Consultando ceps"),
      );
  }
}

class FormatadorCep extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits =
        newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.length > 8) {
      digits = digits.substring(0, 8);
    }

    if (digits.length > 5) {
      digits =
          '${digits.substring(0, 5)}-${digits.substring(5)}';
    }

    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(
        offset: digits.length,
      ),
    );
  }
}

class MinhaHomePage extends StatefulWidget {

  const MinhaHomePage({
    super.key,
    required this.title,
  });

  final String title;

  @override
  State<MinhaHomePage> createState() =>
      _MinhaHomePageState();
}

class _MinhaHomePageState
    extends State<MinhaHomePage> {

  final TextEditingController cepController =
      TextEditingController();

  Endereco? endereco;
  bool loading = false;
  String erro = '';
  Future<void> consultarCep() async {

    setState(() {
      loading = true;
      erro = '';
    });

    try {

      final resultado =
          await ConsultaCep.fetchCep(
        cepController.text,
      );

      if (!mounted) return;

      setState(() {
        endereco = resultado;
      });

    } catch (e) {

      setState(() {
        erro = e.toString();
      });

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    String mascararCep(String cep) {
    String digits = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.length != 8) {
      return cep;
    }
    String valorDecorado = 'XXXXXXXX';

    return valorDecorado;
  }

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.title),
      ),

      body: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          children: [

            TextField(
              controller: cepController,
              keyboardType: TextInputType.number,
              inputFormatters: [FormatadorCep()],
              decoration: const InputDecoration(
                labelText: 'Digite o CEP',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: consultarCep,
              child: const Text('Buscar CEP'),
            ),

            const SizedBox(height: 20),

            if (loading)
              const CircularProgressIndicator(),

            if (erro.isNotEmpty)
              Text(
                erro,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),

            if (endereco != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text (mascararCep(endereco!.cep)),
                        subtitle: const Text("CEP"),
                      ),
                      
                      ListTile(
                        title: Text (endereco!.logradouro),
                        subtitle: const Text("Logradouro"),
                      ),

                      ListTile(
                        title: Text (endereco!.bairro),
                        subtitle: const Text("Bairro"),
                      ),

                      ListTile(
                        title: Text (endereco!.localidade),
                        subtitle: const Text("Localidade"),
                      ),

                      ListTile(
                        title: Text (endereco!.uf),
                        subtitle: const Text("UF"),
                      ),

                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}