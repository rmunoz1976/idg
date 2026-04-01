package com.idgroup.Intermediary.zSeguridadJwt.bSeguridadControllers;

import com.idgroup.Intermediary.pRegister.dRegisterService.RegisterTransactionalService;
import com.idgroup.Intermediary.pRegister.dRegisterService.RegisterUserService;
import com.idgroup.Intermediary.zEncryptDecryptData.AESCryptoDataUtils;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.UserRepository;
import com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.nRequest.LoginRequest;
import com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse.ProfileRequest;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@CrossOrigin(origins = "*", maxAge = 3600)
@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private static final org.slf4j.Logger logger = LoggerFactory.getLogger(AuthController.class);

    @Autowired
    RegisterUserService registerUserService;
    @Autowired
    RegisterTransactionalService registerTransactionalService;
    @Autowired
    UserRepository userRepository;
    @Autowired
    private AuthTokenService authTokenService;

    // Registrarse
    @PostMapping("/registerProfile")
    public ResponseEntity<?> registerProfile(@Valid @RequestBody ProfileRequest profileRequest, HttpServletRequest httpRequest) throws Exception {

        Log.debug(K_5302, this);
        LogsHttp.logRequest(httpRequest, profileRequest, this, true);

        // 1. Registrar usuario
        ResponseEntity<?> registrationResponse = registerTransactionalService.registerProfile(
                profileRequest
        );

        Log.debug(K_5302, this, profileRequest.getPassword());

        // 2. Si el registro fue exitoso, actualizar token y permisos
        if (registrationResponse.getStatusCode().is2xxSuccessful()) {
            return authTokenService.updateTokenAndPermissions(
                    profileRequest.getUsername(),
                    profileRequest.getPassword(),
                    profileRequest.getEmail()
            );
        }

        return registrationResponse;
    }

    // Actualizar Profile
    @PostMapping("/updateProfile")
    public ResponseEntity<?> updateProfile(@Valid @RequestBody ProfileRequest profileRequest, HttpServletRequest httpRequest) throws Exception {

        Log.debug(K_5303, this);
        LogsHttp.logRequest(httpRequest, profileRequest, this, true);

        // 1. Actualizar perfil
        ResponseEntity<?> updateResponse = registerTransactionalService.updateProfile(
                profileRequest
        );

        Log.debug(K_5303, this, profileRequest.getPassword());

        // 2. Si la actualización fue exitosa, actualizar token y permisos
        if (updateResponse.getStatusCode().is2xxSuccessful()) {
            return authTokenService.updateTokenAndPermissions(
                    profileRequest.getUsername(),
                    profileRequest.getPassword(),
                    profileRequest.getEmail()
            );
        }

        return updateResponse;
    }

    // Iniciar Sesion
    @PostMapping("/signin")
    public ResponseEntity<?> signin(@Valid @RequestBody LoginRequest loginRequest,
                                    HttpServletRequest httpRequest,
                                    HttpServletResponse response) {

        Log.debug(K_5306, this);
        LogsHttp.logRequest(httpRequest, loginRequest, this, true);

        // Desencriptar credenciales si es necesario
        String inputEmail = loginRequest.getEmail();
        String inputPassword = loginRequest.getPassword();

        Log.debug(K_5309, this, "K_ENCRIPTADO: " + K_ENCRIPTADO);
        inputEmail = AESCryptoDataUtils.decrypt(inputEmail);
        inputPassword = AESCryptoDataUtils.decrypt(inputPassword);

        // Obtener username desde la base de datos
        String username = userRepository.findByEmailPassword(inputEmail,
                userRepository.findByEmail(inputEmail));

        // Usar el servicio centralizado
        return authTokenService.updateTokenAndPermissions(
                username,
                inputPassword,
                inputEmail
        );
    }

}