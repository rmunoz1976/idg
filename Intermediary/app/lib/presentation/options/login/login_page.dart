import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/custom_button.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/constans/app_routes.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/presentation/options/register/register_user_page.dart';

import 'login_model.dart';
import 'login_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final LoginModel _model = LoginModel();
  final LoginServices _services = LoginServices();
  final _textStrings = const LoginStrings();

  @override
  void initState() {
    super.initState();
    _model.initControllers();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: Stack(
        children: [
          _buildBackground(),
          Column(children: [Expanded(child: _buildLoginForm()), _buildBottomLinks()]),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(color: Colors.black, image: DecorationImage(image: AssetImage(AppConst.backgroundImagePath), fit: BoxFit.cover)),
    );
  }

  Widget _buildLoginForm() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(color: const Color.fromRGBO(0, 0, 0, 0.5), borderRadius: BorderRadius.circular(15.0)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_textStrings.login, style: TextStyle(color: AppConst.textLight, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppConst.spaceSizedBox10),
              _buildTestAccountsDropdown(),
              const SizedBox(height: AppConst.spaceSizedBox10),
              _buildPasswordField(),
              const SizedBox(height: AppConst.spaceSizedBox10),
              _buildLoginButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestAccountsDropdown() {
    return DropdownButtonFormField<String>(
      value: _model.emailController.text,
      dropdownColor: Colors.grey[900],
      decoration: InputDecoration(
        labelText: _textStrings.email,
        labelStyle: const TextStyle(color: AppConst.textLight),
        prefixIcon: Icon(Icons.email, color: AppConst.primaryLightGreen),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppConst.primaryLightGreen), borderRadius: BorderRadius.circular(10.0)),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppConst.primaryLightGreen, width: 2.0),
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      items:
          LoginModel.testAccounts.map((value) {
            return DropdownMenuItem<String>(value: value, child: Text(value, style: const TextStyle(color: Colors.white)));
          }).toList(),
      onChanged: (String? newValue) {
        if (newValue != null) {
          setState(() => _model.emailController.text = newValue);
        }
      },
    );
  }

  Widget _buildPasswordField() {
    return ValueListenableBuilder<bool>(
      valueListenable: _model.isPasswordVisible,
      builder: (context, isVisible, _) {
        return ValueListenableBuilder<String?>(
          valueListenable: _model.passwordError,
          builder: (context, error, __) {
            return CustomTextField(
              controller: _model.passwordController,
              label: _textStrings.password,
              icon: Icons.lock,
              errorText: error,
              onChanged: _model.validatePassword,
              obscureText: !isVisible,
              showVisibilityToggle: true,
              isPasswordVisible: _model.isPasswordVisible,
            );
          },
        );
      },
    );
  }

  Widget _buildLoginButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: _model.isLoadingNotifier,
      builder: (context, isLoading, _) {
        return CustomButton(
          text: _textStrings.login,
          isLoading: isLoading,
          onPressed: () async {
            _model.setLoading(true);
            _model.handleTestAccountAutoFill(_model.emailController.text);

            await _services.handleLogin(context, _model.emailController.text, _model.passwordController.text, _model);

            _model.setLoading(false);
          },
        );
      },
    );
  }

  Widget _buildBottomLinks() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40.0, left: 20.0, right: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => Get.toNamed(AppRoutes.splash),
            child: Text(_textStrings.forgotPassword, style: TextStyle(color: AppConst.textLight, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () async {
              await StorageService().clearAuthData();
              Get.to(() => const UserRegisterPage(call: 'login'));
            },
            child: Text(_textStrings.newHereSignUp, style: TextStyle(color: AppConst.textLight, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
