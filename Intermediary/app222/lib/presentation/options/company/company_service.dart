import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/options/company/company_model.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';

final _textStrings = const CompanyStrings();

class CompanyService {
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  Future<List<CompanyModel>> fetchCompany() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t330eEmpresaUrl}${AppConst.listUrl}/$companyId';
      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => CompanyModel.fromJson(item)).toList();
      } else {
        throw Exception(
          '${_textStrings.failedToLoad}: '
          '${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  Future<List<IdentificationType>> fetchIdentificationTypes() async {
    try {
      final url = '${AppConst.registerUrl}${AppConst.idTypesUrl}';
      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => IdentificationType.fromJson(item)).toList();
      } else {
        throw Exception(
          '${_textStrings.failedToLoadIdentificationTypes}: '
          '${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /*
  Future<http.Response> createCompany(CompanyModel company) async {
    final url = '${AppConst.t330eEmpresaUrl}${AppConst.saveUrl}';
    final body = jsonEncode(company.toJson());
    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);
    _logResponse(response, '20031');
    return response;
  }
*/

  Future<http.Response> updateCompany(CompanyModel company) async {
    final url = '${AppConst.t330eEmpresaUrl}${AppConst.updateUrl}${company.id}';
    final body = jsonEncode(company.toJson());
    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);
    _logResponse(response, '20041');
    return response;
  }

  /*
  Future<http.Response> deleteCompany(int id) async {
    final url = '${AppConst.t330eEmpresaUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
*/
}
