// 1. Importaciones
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/options/register/register_model.dart';
import 'package:app/presentation/options/register/register_user_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_action_buttons.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/constans/app_routes.dart';

// 2. Constantes
final _textStrings = const RegisterUserStrings();

// 5. Widget Principal
/// Página de registro de usuario que permite crear o editar un perfil de usuario
class UserRegisterPage extends StatefulWidget {
  final String call;

  const UserRegisterPage({super.key, required this.call});

  @override
  State<UserRegisterPage> createState() => _UserRegisterPageState();
}

// 6. Estado del Widget
class _UserRegisterPageState extends State<UserRegisterPage> {
  // 8. Controladores
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _idIdentificactionNumberController =
      TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _secondNameController = TextEditingController();
  final TextEditingController _firstLastNameController =
      TextEditingController();
  final TextEditingController _secondLastNameController =
      TextEditingController();

  // 8. Variables
  int? _selectedRoleId;
  String? _selectedRole;
  int? _selectedIdentificationTypeId;
  String? _selectedIdentificationType;
  int? _selectedIdTipoPersona;

  List<String> _roles = [];
  List<Role> _rolesList = [];
  List<String> _identificationType = [];
  List<IdentificationType> _identificationTypeList = [];

  bool _isLoadingRoles = true;
  bool _isLoadingIdentificationTypes = true;

  String? _emailError;
  String? _usernameError;
  String? _passwordError;
  String? _identificationNumberError;
  String? _firstNameError;
  String? _firstLastNameError;
  String? _roleError;
  String? _idTypeError;

  // Variables de instancia
  late final int getUserId;

  final ValueNotifier<bool> _isPasswordVisible = ValueNotifier<bool>(false);

  // 9. Métodos de ciclo de vida
  @override
  void initState() {
    super.initState();

    // Inicializar después de que el widget está montado
    getUserId = StorageService().getUserId();

    _loadRoles();
    _loadIdentificationTypes();

    if (getUserId == 0) {
      _initializeDefaultValues();
    } else {
      _loadUserProfile(getUserId);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _idIdentificactionNumberController.dispose();
    _firstNameController.dispose();
    _secondNameController.dispose();
    _firstLastNameController.dispose();
    _secondLastNameController.dispose();
    _isPasswordVisible.dispose();
    super.dispose();
  }

  // 14. Métodos de construcción de UI
  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: BaseFormPage(
        title: _textStrings.pageName,
        form: FormContainer(
          children: [
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildEmailField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildUsernameField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            if (getUserId == 0) ...[
              _buildPasswordField(),
              const SizedBox(height: AppConst.spaceSizedBox10),
            ],
            _buildRoleDropdown(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildIdentificationTypeDropdown(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildIdentificationNumberField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildFirstNameField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildSecondNameField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildFirstLastNameField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildSecondLastNameField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return CustomTextField(
      controller: _emailController,
      label: _textStrings.email,
      icon: Icons.email,
      errorText: _emailError,
      onChanged: _validateEmail,
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _buildUsernameField() {
    return CustomTextField(
      controller: _usernameController,
      label: _textStrings.username,
      icon: Icons.person_4_rounded,
      errorText: _usernameError,
      onChanged: _validateUsername,
    );
  }

  Widget _buildPasswordField() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isPasswordVisible,
      builder: (context, isVisible, child) {
        return CustomTextField(
          controller: _passwordController,
          label: _textStrings.password,
          icon: Icons.lock,
          errorText: _passwordError,
          onChanged: _validatePassword,
          obscureText: !isVisible,
          showVisibilityToggle: true,
          isPasswordVisible: _isPasswordVisible,
          readOnly: (getUserId == 0) ? false : true,
        );
      },
    );
  }

  Widget _buildRoleDropdown() {
    if (_isLoadingRoles) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_roles.isEmpty) {
      _selectedRole = _textStrings.noRolesAvailable;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
              color: !(getUserId == 0) ? Colors.red[100] : null,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.assignment_ind,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noRolesAvailable,
                    style: TextStyle(
                      color: !(getUserId == 0) ? Colors.red : Colors.grey,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.role,
      items: (getUserId == 0) ? _roles : [_selectedRole ?? ''],
      value: _selectedRole,
      errorText: _roleError,
      onChanged:
          (getUserId == 0)
              ? (value) {
                setState(() {
                  _selectedRole = value;
                  final selectedType = _rolesList.firstWhere(
                    (type) => type.alias == value,
                  );
                  _selectedRoleId = selectedType.id;
                });
                _validateRole(value);
              }
              : (_) {}, // Función vacía para usuarios existentes
      prefixIcon: Icons.assignment_ind,
      iconSize: 24,
      enabled: (getUserId == 0),
    );
  }

  Widget _buildIdentificationTypeDropdown() {
    if (_isLoadingIdentificationTypes) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_identificationType.isEmpty) {
      _selectedIdentificationType = _textStrings.noIdentificationTypesAvailable;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.credit_card,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noIdentificationTypesAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idIdentificationType,
      items: _identificationType,
      value: _selectedIdentificationType,
      errorText: _idTypeError,
      onChanged: (value) {
        setState(() {
          _selectedIdentificationType = value;
          final selectedType = _identificationTypeList.firstWhere(
            (type) => type.description == value,
          );
          _selectedIdentificationTypeId = selectedType.id;
          _selectedIdTipoPersona = selectedType.idPersonType;
        });
        _validateIdType(value);
      },
      prefixIcon: Icons.credit_card,
      iconSize: 24,
    );
  }

  Widget _buildIdentificationNumberField() {
    return CustomTextField(
      controller: _idIdentificactionNumberController,
      label: _textStrings.idIdentificationNumber,
      icon: Icons.numbers,
      errorText: _identificationNumberError,
      onChanged: _validateIdentificationNumber,
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildFirstNameField() {
    return CustomTextField(
      controller: _firstNameController,
      label: _textStrings.firstName,
      icon: Icons.person,
      errorText: _firstNameError,
      onChanged: _validateFirstName,
    );
  }

  Widget _buildSecondNameField() {
    return CustomTextField(
      controller: _secondNameController,
      label: _textStrings.secondName,
      icon: Icons.person_add,
      onChanged: _validateSecondName,
    );
  }

  Widget _buildFirstLastNameField() {
    return CustomTextField(
      controller: _firstLastNameController,
      label: _textStrings.firstLastName,
      icon: Icons.person_2_outlined,
      errorText: _firstLastNameError,
      onChanged: _validateFirstLastName,
    );
  }

  Widget _buildSecondLastNameField() {
    return CustomTextField(
      controller: _secondLastNameController,
      label: _textStrings.secondLastName,
      icon: Icons.person_add_alt,
      onChanged: _validateSecondLastName,
    );
  }

  Widget _buildActionButtons() {
    return FormActionButtons(
      primaryText: _textStrings.next,
      onBackPressed: () => Get.back(),
      onPrimaryPressed: _onNextPressed,
      isFormValid: _isFormValid,
    );
  }

  // 12. Métodos de validación
  void _validateEmail(String value) {
    setState(() {
      _emailError = FormValidators.validateEmail(value);
    });
  }

  void _validateUsername(String value) {
    setState(() {
      _usernameError = FormValidators.validateUsername(value);
    });
  }

  void _validatePassword(String value) {
    if (value == _textStrings.noPasswordHiddenForSafety) {
      setState(() {
        _passwordError = null;
      });
      return;
    }
    setState(() {
      _passwordError = FormValidators.validatePassword(value);
    });
  }

  void _validateIdentificationNumber(String value) {
    setState(() {
      _identificationNumberError = FormValidators.validateOkRequired(
        value,
        _textStrings.fieldRequired,
        minLength: 5,
        maxLength: 20,
      );
    });
  }

  void _validateFirstName(String value) {
    setState(() {
      _firstNameError = FormValidators.validateName(value, isRequired: true);
    });
  }

  void _validateSecondName(String value) {
    // No validation needed as field is optional
  }

  void _validateFirstLastName(String value) {
    setState(() {
      _firstLastNameError = FormValidators.validateName(
        value,
        isRequired: true,
      );
    });
  }

  void _validateSecondLastName(String value) {
    // No validation needed as field is optional
  }

  void _validateRole(String? value) {
    setState(() {
      _roleError = FormValidators.validateOkRequired(
        value,
        _textStrings.fieldRequired,
      );
    });
  }

  void _validateIdType(String? value) {
    setState(() {
      _idTypeError = FormValidators.validateOkRequired(
        value,
        _textStrings.fieldRequired,
      );
    });
  }

  void _validateAllFields() {
    _validateEmail(_emailController.text);
    _validateUsername(_usernameController.text);
    _validatePassword(_passwordController.text);
    _validateIdentificationNumber(_idIdentificactionNumberController.text);
    _validateFirstName(_firstNameController.text);
    _validateFirstLastName(_firstLastNameController.text);
    _validateRole(_selectedRole);
    _validateIdType(_selectedIdentificationType);
  }

  bool get _isFormValid {
    final isRoleValid =
        _selectedRole != null &&
        _selectedRole != _textStrings.noRolesAvailable &&
        _roles.isNotEmpty;

    return _emailError == null &&
        _usernameError == null &&
        _passwordError == null &&
        _identificationNumberError == null &&
        _firstNameError == null &&
        _firstLastNameError == null &&
        _roleError == null &&
        _idTypeError == null &&
        _emailController.text.isNotEmpty &&
        _usernameController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _idIdentificactionNumberController.text.isNotEmpty &&
        _firstNameController.text.isNotEmpty &&
        _firstLastNameController.text.isNotEmpty &&
        isRoleValid;
  }

  // 13. Métodos auxiliares
  void _initializeDefaultValues() {
    _emailController.clear();
    _usernameController.clear();
    _passwordController.clear();
    _idIdentificactionNumberController.clear();
    _firstNameController.clear();
    _secondNameController.clear();
    _firstLastNameController.clear();
    _secondLastNameController.clear();
  }

  // 10. Métodos de carga de datos
  void _loadRoles() async {
    if (!mounted) return;
    setState(() => _isLoadingRoles = true);

    try {
      List<Role> roles = await fetchRoles();
      if (!mounted) return;
      setState(() {
        _rolesList = roles;
        _roles = roles.map((r) => r.alias).toList();
        if (_selectedRole == null && _roles.isNotEmpty) {
          _selectedRole = _roles.first;
          final selectedType = _rolesList.firstWhere(
            (type) => type.alias == _roles.first,
          );
          _selectedRoleId = selectedType.id;
        }
        _isLoadingRoles = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_textStrings.errorLoadingRoles}: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingRoles = false);
      }
    }
  }

  void _loadIdentificationTypes() async {
    if (!mounted) return;
    setState(() => _isLoadingIdentificationTypes = true);

    try {
      List<IdentificationType> tipos = await fetchIdentificationTypes();
      if (!mounted) return;

      setState(() {
        _identificationTypeList = tipos;
        _identificationType = tipos.map((t) => t.description).toList();

        if (_selectedIdentificationType == null &&
            _identificationType.isNotEmpty) {
          _selectedIdentificationType = _identificationType.first;
          _selectedIdentificationTypeId = tipos.first.id;
          _selectedIdTipoPersona = tipos.first.idPersonType;
        }
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_textStrings.errorLoadingIdentificationTypes}: ${e.toString()}',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingIdentificationTypes = false);
      }
    }
  }

  void _loadUserProfile(int userId) async {
    if (!mounted) return;

    try {
      setState(() {});

      final UserProfile profile = await fetchUserProfile(userId);

      if (!mounted) return;

      setState(() {
        _emailController.text = profile.email;
        _usernameController.text = profile.username;
        _passwordController.text =
            (getUserId == 0) ? '' : _textStrings.noPasswordHiddenForSafety;
        _idIdentificactionNumberController.text =
            profile.contactIdentificationNumber;
        _selectedIdentificationTypeId = profile.contactIdentificationTypeId;

        final type = _identificationTypeList.firstWhere(
          (t) => t.id == profile.contactIdentificationTypeId,
          orElse:
              () =>
                  throw Exception(
                    _textStrings.errorIdentificationTypesNotFound,
                  ),
        );

        _selectedIdentificationType = type.description;
        _firstNameController.text = profile.contactFirstName;
        _secondNameController.text = profile.contactSecondName;
        _firstLastNameController.text = profile.contactFirstLastName;
        _secondLastNameController.text = profile.contactSecondLastName;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_textStrings.errorLoadingProfile}: ${e.toString()}',
            ),
          ),
        );
      }
    }
  }

  // 11. Manejo de eventos
  void _onNextPressed() {
    _validateAllFields();

    if (_isFormValid) {
      final passwordToSend =
          _passwordController.text == _textStrings.noPasswordHiddenForSafety
              ? StorageService().getUserCryptoPassword()
              : _passwordController.text;

      Get.toNamed(
        AppRoutes.userRegisterContact,
        arguments: {
          '_email': _emailController.text,
          '_username': _usernameController.text,
          '_password': passwordToSend,
          '_roleId': _selectedRoleId,
          '_identificationTypeId': _selectedIdentificationTypeId,
          '_selectedIdTipoPersona': _selectedIdTipoPersona,
          '_idNumber': _idIdentificactionNumberController.text,
          '_firstName': _firstNameController.text,
          '_secondName': _secondNameController.text,
          '_firstLastName': _firstLastNameController.text,
          '_secondLastName': _secondLastNameController.text,
        },
      );
    }
  }
}
