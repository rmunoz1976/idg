package com.idgroup.Intermediary.zSeguridadJwt.rSecurity.sJwt;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserDetailsImpl;
import com.idgroup.Intermediary.zValidation.FileUtils;
import com.idgroup.Intermediary.zValidation.Log;
import io.jsonwebtoken.*;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import lombok.Getter;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Component;

import java.security.Key;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Date;
import java.util.UUID;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Component
public class JwtUtils {
    private static final org.slf4j.Logger logger = LoggerFactory.getLogger(JwtUtils.class);

    @Value("${Jwt.app.TokenVersionApp}")
    private String version;

    @Value("${Jwt.app.TokenSecret}")
    private String jwtTokenSecret;

    @Value("${Jwt.app.TokenExpirationMs}")
    private int jwtTokenExpirationMs;

    @Value("${path.resources}")
    private String pathResources;

    public String generateJwtToken(Authentication authentication, String versionApl) {

        UserDetailsImpl userPrincipal = (UserDetailsImpl) authentication.getPrincipal();
        Log.debug(K_5203, this, " * VA A GENERAR EL TOKEN CON: SignatureAlgorithm.HS512");
        String jwtTokenSecret = generateNewKey(versionApl);
        if (FileUtils.updatePropertiesFile(pathResources, "Jwt.app.TokenSecret", jwtTokenSecret)) {
            Log.debug(K_5203, this, " * GENERAR TOKEN ENCRIPTADO JWT con los CLAIMS");
            return Jwts.builder()
                    .setSubject(userPrincipal.getUsername()) // claim 'sub'
                    .setIssuedAt(new Date()) // claim 'iat'
                    .setExpiration(new Date((new Date()).getTime() + jwtTokenExpirationMs)) // claim 'exp'
                    .claim("role", userPrincipal.getEmail()) // claim personalizado 'email'
                    .claim("jti", UUID.randomUUID().toString()) // claim personalizado 'jti'
                    .claim("aud", "myAppAudience") // claim 'aud' (audiencia)
                    .claim("created", new Date()) // claim personalizado 'created' (fecha de creación)
                    .signWith(key(), SignatureAlgorithm.HS512) // Firma con el algoritmo HS512
                    .compact();
/*
Declaración aud
¿Qué es el claim aud?
El claim aud se refiere a la audiencia del token. En un JSON Web Token (JWT), la audiencia indica quién está destinado a recibir y procesar el token. Básicamente, define a qué service, aplicación o grupo de usuarios está destinado el token.
Ejemplo práctico:
Supón que tienes un service de autenticación y un service de pago. El service de autenticación emite un JWT cuando un usuario inicia sesión y luego ese token se pasa al service de pago para que el usuario pueda realizar compras. El claim aud podría usarse para indicar que el token está destinado al service de pago.
¿Cómo se valida el claim aud?
Cuando el service que recibe el token lo procesa, puede verificar que el claim aud sea el esperado. Si el token tiene un valor de aud diferente al esperado, entonces el service podría rechazar el token como inválido. Esto ayuda a prevenir ataques en los que un token emitido para un service podría ser usado indebidamente en otro.
Por ejemplo, si el service de pago espera que el claim aud sea "paymentService", entonces cualquier token con un valor diferente en ese claim será rechazado.
*/
        }
        return null;
    }

    private Key key() {
        Log.debug(K_5206, this, " * GENERAR SECRET KEY BASE64  " + jwtTokenSecret);
        return Keys.hmacShaKeyFor(Decoders.BASE64.decode(jwtTokenSecret));
    }

    public String generateNewKey(String versionApl) {

        try {
            Log.debug(K_5209, this, " * Versionamiento:  " + version);
            Log.debug(K_5209, this, " * versionApl: " + versionApl);
            String input = version + versionApl;
            // Crear una instancia del algoritmo SHA-512
            MessageDigest digest = MessageDigest.getInstance("SHA-512");
            // Realizar el hash de la entrada
            byte[] hashBytes = digest.digest(input.getBytes());
            // Convertir el hash a una representación hexadecimal
            StringBuilder hexString = new StringBuilder();
            for (byte b : hashBytes) {
                hexString.append(String.format("%02x", b));
            }
            // Mostrar el resultado
            Log.debug(K_5209, this, "Clave secreta (SHA-512): " + hexString);
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            Log.debug(K_5209, this, "Algoritmo SHA-512 no está disponible." + e);
            return "";
        }
    }

    public JwtValidationResult validateJwtToken(String authToken) {

        try {
            Log.debug(K_5213, this, "* authToken : " + authToken);
            Claims claims = Jwts.parserBuilder()
                    .setSigningKey(key())
                    .build()
                    .parseClaimsJws(authToken)
                    .getBody();

            return new JwtValidationResult(true, claims, null);
        } catch (ExpiredJwtException e) {
            return new JwtValidationResult(false, null, MsgCode.ERR5605.getCode());
        } catch (MalformedJwtException e) {
            return new JwtValidationResult(false, null, MsgCode.ERR5606.getCode());
        } catch (UnsupportedJwtException e) {
            return new JwtValidationResult(false, null, MsgCode.ERR5607.getCode());
        } catch (IllegalArgumentException e) {
            return new JwtValidationResult(false, null, MsgCode.ERR5608.getCode());
        } catch (Exception e) {
            Log.debug(K_5213, this, e);
            return new JwtValidationResult(false, null, MsgCode.ERR5631.getCode());
        }
    }

    @Getter
    public static class JwtValidationResult {
        private final boolean isValid;
        private final Claims claims;
        private final String errorCode;

        public JwtValidationResult(boolean isValid, Claims claims, String errorCode) {
            this.isValid = isValid;
            this.claims = claims;
            this.errorCode = errorCode;
        }
    }
}

