package com.idgroup.Intermediary.zSeguridadJwt.bSeguridadControllers;

import com.idgroup.Intermediary.pRegister.dRegisterService.RegisterUserService;
import com.idgroup.Intermediary.zEncryptDecryptData.AESCryptoDataUtils;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.ApplicationVersionRepository;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.UserRepository;
import com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse.JwtResponse;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserDetailsImpl;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.sJwt.JwtUtils;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Service
public class AuthTokenService {

    @Autowired
    AuthenticationManager authenticationManager;
    @Autowired
    PasswordEncoder passwordEncoder;
    @Autowired
    private JwtUtils jwtUtils;
    @Autowired
    private UserRepository userRepository;
    @Autowired
    private RegisterUserService registerUserService;
    @Autowired
    private ApplicationVersionRepository applicationVersionRepository;
    @Autowired
    private GeneralValidationUtils generalValidationUtils;

    public ResponseEntity<?> updateTokenAndPermissions(String username, String password, String email) {
        try {
            // 1. Autenticar al usuario
            Authentication authentication = authenticateUser(username, password);
            if (authentication == null) {
                return generalValidationUtils.createErrorResponse(
                        MsgCode.ERR7980,
                        null,
                        null,
                        MsgCode.ERR7980.getDetail(),
                        MsgType.ERR.getOther()
                );
            }

            // 2. Generar token JWT
            String appVersion = applicationVersionRepository.getCurrentApplicationVersion().replaceAll("[.-]", "");
            String jwtToken = jwtUtils.generateJwtToken(authentication, appVersion);

            // 3. Actualizar token en base de datos
            Log.debug(K_5309, this, "email: " + email);
            Log.debug(K_5309, this, "password: " + password);

            String storedEncodedPassword = userRepository.findByEmail(email);
            Log.debug(K_5312, this, "Stored Encoded Password: " + storedEncodedPassword);

            if (storedEncodedPassword == null || storedEncodedPassword.isEmpty()) {

                generalValidationUtils.createErrorResponse(
                        MsgCode.ERR7982,
                        null,
                        null,
                        MsgCode.ERR7982.getDetail(),
                        MsgType.ERR.getOther()
                );
                return null;
            }

            Log.debug(K_5312, this, "password: " + password);
            Log.debug(K_5312, this, "storedEncodedPassword: " + storedEncodedPassword);

            if (!passwordEncoder.matches(password, storedEncodedPassword)) {
                ResponseEntity<GeneralValidation> errorResponse = generalValidationUtils.createErrorResponse(
                        MsgCode.ERR7980,
                        null,
                        null,
                        MsgCode.ERR7980.getDetail(),
                        MsgType.ERR.getOther()
                );
                return null;
            }

            String usernameFound = userRepository.findByEmailPassword(email, storedEncodedPassword);
            Log.debug(K_5313, this, "usernameFound: " + usernameFound);

            registerUserService.updateTokenJWT(jwtToken, username, storedEncodedPassword, email);

            // 4. Obtener detalles del usuario
            UserDetailsImpl userDetails = (UserDetailsImpl) authentication.getPrincipal();
            List<String> userRoles = userDetails.getAuthorities().stream()
                    .map(GrantedAuthority::getAuthority)
                    .collect(Collectors.toList());

            // Se envía le password Encriptado
            String cryptoPassword = AESCryptoDataUtils.encrypt(password);
            Log.debug(K_5313, this, "cryptoPassword: " + cryptoPassword);
            // 5. Retornar respuesta
            return ResponseEntity.ok(new JwtResponse(
                    userDetails.getId(),
                    userDetails.getUsername(),
                    userDetails.getEmail(),
                    userRoles,
                    jwtToken,
                    userRepository.findByIdUser(userDetails.getId()),
                    cryptoPassword,
                    true)
            );
        } catch (Exception e) {
            Log.debug(K_5323, this, "Error al actualizar token: " + e);
            return generalValidationUtils.createErrorResponse(
                    MsgCode.ERR1755,
                    MsgCode.ERR1755.getDescription(),
                    MsgCode.ERR1755.getMessage(),
                    MsgCode.ERR1755.getDetail(),
                    MsgType.ERR.getOther()
            );
        }
    }


    private Authentication authenticateUser(String username, String password) {
        try {
            Log.debug(K_5316, this, "Intentando autenticar usuario: " + username);
            Authentication auth = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(username, password));
            Log.debug(K_5316, this, "Autenticación exitosa: " + auth);
            return auth;
        } catch (AuthenticationException e) {
            Log.debug(K_5316, this, "Error de autenticación: " + e.getMessage());
            return null;
        }
    }

}