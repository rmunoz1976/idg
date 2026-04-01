import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/options/location_type/location_type_model.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';

final _textStrings = const LocationTypeStrings();

class LocationTypeService {
  /// Construye headers comunes para todas las peticiones HTTP
  /// Incluye: Content-Type y Authorization con token JWT
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Obtiene la lista de subcategorías de producto filtradas por categoría
  Future<List<LocationTypeModel>> fetchLocationType(int idProductCategories) async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t525eSubgrupoProductoUrl}${AppConst.listUrl}/$companyId/$idProductCategories';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => LocationTypeModel.fromJson(item)).toList();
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
}
