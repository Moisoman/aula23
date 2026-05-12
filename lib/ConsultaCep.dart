import 'dart:io';

import 'package:aula23/Endereco.dart';
import 'dart:convert';

class ConsultaCep {
  static Future<Endereco> fetchCep(String cep) async{
    print("Processando");
    await Future.delayed(const Duration(seconds: 5));

    final client = HttpClient();
    final req = await client.getUrl(
      Uri.parse('https://viacep.com.br/ws/$cep/json/'),
    );

    final response = await req.close();

    final body = await response.transform(utf8.decoder).join();
    client.close();

    final data = jsonDecode(body) as Map<String, dynamic>;
      if(data.containsKey('erro')) throw Exception('CEP NAO ENCONTRADO');
      return _paraResponse(body);
  }

  static Endereco _paraResponse(String body){
    final data = jsonDecode(body) as Map<String, dynamic>;

    return Endereco.fromJson(data);
  }
}

// Future<Endereco> buscarCep(String cep) async{

//   try {
//     final url = Uri.parse('https://viacep.com.br/ws/$cep/json/');

//     final response = await http.get(url);

//     if (response.statusCode == 200) {
//       final Map<String, dynamic> json =
//           jsonDecode(response.body);

//       if (json.containsKey('erro')) {
//         return null;
//       }

//       return Endereco.fromJson(json);
//     }
//   } catch (e) {
//     print('Erro: $e');
//   }

//   return null;
// }