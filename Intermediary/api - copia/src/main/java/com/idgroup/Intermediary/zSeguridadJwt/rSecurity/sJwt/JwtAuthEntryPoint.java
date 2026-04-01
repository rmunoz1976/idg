package com.idgroup.Intermediary.zSeguridadJwt.rSecurity.sJwt;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.LoggerFactory;
import org.springframework.http.MediaType;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

import static com.idgroup.Intermediary.zConstants.Constants.K_5273;
import static com.idgroup.Intermediary.zConstants.Constants.K_5274;

@Component
public class JwtAuthEntryPoint implements AuthenticationEntryPoint {
    private static final org.slf4j.Logger logger = LoggerFactory.getLogger(JwtAuthEntryPoint.class);

    @Override
    public void commence(HttpServletRequest request, HttpServletResponse response, AuthenticationException authException)
            throws IOException  {

        Log.debug(K_5273, this, "Unauthorized: " + authException.getMessage());
        Log.debug(K_5274, this, "Unauthorized: " + authException);

        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        final Map<String, Object> body = new HashMap<>();
        body.put("status", HttpServletResponse.SC_UNAUTHORIZED);
        body.put("error", "Unauthorized");
        body.put("message", authException.getMessage());
        body.put("path", request.getServletPath());
        final ObjectMapper mapper = new ObjectMapper();
        mapper.writeValue(response.getOutputStream(), body);
    }
}
