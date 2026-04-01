// 1. Importaciones
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'brands_model.dart';

// 2. CONSTANTES
final _textStrings = const BrandsStrings();

// 5. Widget Principal (No aplicable en este caso, ya que es un servicio sin UI)
// 6. Estado del Widget (No hay estado, ya que este es un servicio)
/// El servicio `BrandsService` maneja la lógica para realizar las operaciones CRUD
/// (crear, leer, actualizar, eliminar) de las marcas, realizando las solicitudes HTTP
/// correspondientes y gestionando posibles errores.
class BrandsService {
  // 3. Modelos (En este caso, se utiliza el modelo `BrandsModel` para estructurar los datos)

  // 4. Servicios/API Calls (Este servicio maneja las solicitudes HTTP para las marcas)

  // 8. Controladores (No se utilizan controladores explícitos en este servicio)

  // 8. Variables
  /// Método para construir los headers que serán usados en todas las peticiones HTTP
  /// Incluye Content-Type y Authorization con token JWT
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  // 9. Métodos de ciclo de vida (No se aplican en este contexto)

  // 10. Métodos de carga de datos (Métodos que se encargan de obtener, crear, actualizar y eliminar datos)

  /// Este método obtiene la lista de marcas desde el servidor.
  /// Realiza una solicitud GET con el ID de la empresa para obtener las marcas correspondientes.
  Future<List<BrandsModel>> fetchBrands() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t362eMarcaUrl}${AppConst.listUrl}/$companyId';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Convierte la respuesta JSON en una lista de objetos `BrandsModel`
        return data.map((item) => BrandsModel.fromJson(item)).toList();
      } else {
        throw Exception('${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // Registra el error en el log
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  // 11. Manejo de eventos (No hay manejo de eventos explícito en este servicio)

  // 12. Métodos de validación (No se requiere validación explícita en estos métodos)

  // 13. Métodos auxiliares
  /// Método para registrar las respuestas del servidor en formato legible.
  /// Utiliza el código de log para identificar las respuestas y facilitar la depuración.
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  // 14. Métodos de construcción de UI (Este servicio no tiene UI)

  // 10. Métodos de carga de datos - Crea una nueva marca en el servidor
  /// Crea una nueva marca en el servidor, enviando los datos de la marca
  /// junto con el ID de la empresa.
  Future<http.Response> createBrand(BrandsModel brand) async {
    final url = '${AppConst.t362eMarcaUrl}${AppConst.saveUrl}';
    final body = jsonEncode(brand.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor
    _logResponse(response, '20031');
    return response;
  }

  // 10. Métodos de carga de datos - Actualiza una marca existente
  /// Actualiza una marca en el servidor, enviando los datos actualizados junto con el ID de la empresa.
  Future<http.Response> updateBrand(BrandsModel brand) async {
    final url = '${AppConst.t362eMarcaUrl}${AppConst.updateUrl}${brand.id}';
    final body = jsonEncode(brand.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor
    _logResponse(response, '20041');
    return response;
  }

  // 10. Métodos de carga de datos - Elimina una marca en el servidor
  /// Elimina una marca en el servidor a través de su ID.
  Future<http.Response> deleteBrand(int id) async {
    final url = '${AppConst.t362eMarcaUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
