import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:app/core/constans/app_constants.dart';
import 'register_model.dart';

final _textStrings = const RegisterUserStrings();

Future<List<IdentificationType>> fetchIdentificationTypes() async {
  final url = '${AppConst.registerUrl}${AppConst.idTypesUrl}';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    List<IdentificationType> tipos =
        data.map((item) => IdentificationType.fromJson(item)).toList();
    return tipos;
  } else {
    throw Exception(
      '${_textStrings.failedToLoadIdTypes}: ${response.statusCode} - ${response.body}',
    );
  }
}

Future<List<Role>> fetchRoles() async {
  final url = '${AppConst.registerUrl}${AppConst.rolesUrl}';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);

    final roles = data.map((item) => Role.fromJson(item)).toList();

    return roles;
  } else {
    throw Exception(
      '${_textStrings.failedToLoadRoles}: ${response.statusCode} - ${response.body}',
    );
  }
}

Future<UserProfile> fetchUserProfile(int userId) async {
  Map<String, String> buildHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${StorageService().getToken()}',
    };
    return headers;
  }

  final url =
      '${AppConst.userProfileUrl}${AppConst.idUserProfileUrl}id=$userId';

  final response = await http.get(Uri.parse(url), headers: buildHeaders());

  if (response.statusCode == 200) {
    Map<String, dynamic> userData = jsonDecode(response.body).first;

    UserProfile profile = UserProfile.fromJson(userData);

    return profile;
  } else {
    throw Exception(
      '${_textStrings.failedToLoadIdUserProfile}: ${response.statusCode} - ${response.body}',
    );
  }
}
