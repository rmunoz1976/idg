package com.idgroup.Intermediary.zSeguridadJwt.rSecurity.sJwt;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserDetailsServiceImpl;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.Log;
import io.jsonwebtoken.Claims;
import io.micrometer.common.lang.NonNull;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

import static com.idgroup.Intermediary.zConstants.Constants.*;

public class JwtAuthTokenFilter extends OncePerRequestFilter {

    @Autowired
    GeneralValidationUtils generalValidationUtils;

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private UserDetailsServiceImpl userDetailsServiceImpl;

    @Override
    protected void doFilterInternal(@NonNull HttpServletRequest request,
                                    @NonNull HttpServletResponse response,
                                    @NonNull FilterChain filterChain)
            throws ServletException, IOException {

        Log.debug(K_5221, this);
        String jwt = parseJwt(request);

        Log.debug(K_5222, this);

        if (jwt == null) {
            filterChain.doFilter(request, response);
            return;
        }

        Log.debug(K_5223, this);
        JwtUtils.JwtValidationResult validationResult = jwtUtils.validateJwtToken(jwt);

        Log.debug(K_5224, this);

        if (!validationResult.isValid()) {
            ResponseEntity<GeneralValidation> responseEntity = generalValidationUtils.buildFinalResponse(
                    false,
                    MsgType.ERR.getOther(),
                    validationResult.getErrorCode(),
                    MsgCode.valueOf(validationResult.getErrorCode()).getDescription(),
                    MsgCode.valueOf(validationResult.getErrorCode()).getMessage(),
                    MsgCode.valueOf(validationResult.getErrorCode()).getDetail()
            );

            response.setStatus(responseEntity.getStatusCode().value());
            response.setContentType("application/json");
            response.getWriter().write(new ObjectMapper().writeValueAsString(responseEntity.getBody()));
            return;
        }

        Log.debug(K_5225, this, " Se debe cambiar el token por el usuario que hizo login");

        Claims claims = validationResult.getClaims();
        String username = claims.getSubject();

        Log.debug(K_5226, this);

        UserDetails userDetails = userDetailsServiceImpl.loadUserByUsername(username);

        Log.debug(K_5227, this);

        if (userDetails == null) {
            ResponseEntity<GeneralValidation> responseEntity = generalValidationUtils.buildFinalResponse(
                    false,
                    MsgType.ERR.getOther(),
                    MsgCode.ERR5603.getCode(),
                    MsgCode.ERR5603.getDescription(),
                    MsgCode.ERR5603.getMessage(),
                    MsgCode.ERR5603.getDetail()
            );

            response.setStatus(responseEntity.getStatusCode().value());
            response.setContentType("application/json");
            response.getWriter().write(new ObjectMapper().writeValueAsString(responseEntity.getBody()));
            return;
        }

        Log.debug(K_5228, this);

        UsernamePasswordAuthenticationToken authentication =
                new UsernamePasswordAuthenticationToken(userDetails, null, userDetails.getAuthorities());
        authentication.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
        SecurityContextHolder.getContext().setAuthentication(authentication);

        Log.debug(K_5229, this);

        filterChain.doFilter(request, response);
    }

    private String parseJwt(HttpServletRequest request) {
        String headerAuth = request.getHeader("Authorization");
        Log.debug(K_5231, this, " TOMA EL TOKEN DEL Authorization: " + headerAuth);
        if (StringUtils.hasText(headerAuth) && headerAuth.startsWith("Bearer ")) {
            Log.debug(K_5231, this, " Bearer: " + headerAuth.substring(7));
            return headerAuth.substring(7);
        }
        return null;
    }
}