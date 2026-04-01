import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/options/register/register_model.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';

// 2. CONSTANTES
final _textStrings = const RegisterContactStrings();

Future<List<IdentificationType>> fetchIdentificationTypesContact(bool all, int searchTerm) async {
  final url = all ? '${AppConst.fetchIdentificationTypesAllUrl}$searchTerm' : '${AppConst.fetchIdentificationTypesFilteredUrl}$searchTerm';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((item) => IdentificationType.fromJson(item)).toList();
  } else {
    throw Exception('${_textStrings.failedToLoadIdentificationTypes}: ${response.statusCode} - ${response.body}');
  }
}

Future<List<PersonType>> fetchTypes() async {
  final url = AppConst.fetchTypesUrl;

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((item) => PersonType.fromJson(item)).toList();
  } else {
    throw Exception('${_textStrings.failedToLoadTypes}: ${response.statusCode} - ${response.body}');
  }
}

Future<List<IdentificationType>> fetchIdentificationCompanyTypes(int searchTerm) async {
  final url = '${AppConst.fetchIdentificationTypesAllUrl}$searchTerm';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((item) => IdentificationType.fromJson(item)).toList();
  } else {
    throw Exception('${_textStrings.failedToLoadIdentificationTypes}: ${response.statusCode} - ${response.body}');
  }
}
