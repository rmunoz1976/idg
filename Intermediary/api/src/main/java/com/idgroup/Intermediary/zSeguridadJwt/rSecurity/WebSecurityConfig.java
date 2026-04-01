package com.idgroup.Intermediary.zSeguridadJwt.rSecurity;

import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserDetailsServiceImpl;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.sJwt.JwtAuthEntryPoint;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.sJwt.JwtAuthTokenFilter;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Configuration
@EnableMethodSecurity

public class WebSecurityConfig {

    @Autowired
    UserDetailsServiceImpl userDetailsServiceImpl;

    @Autowired
    private JwtAuthEntryPoint jwtAuthEntryPoint;

    @Bean
    public JwtAuthTokenFilter authenticationJwtTokenFilter() {
        Log.debug(K_5241, this);
        return new JwtAuthTokenFilter();
    }

    @Bean
    public DaoAuthenticationProvider authenticationProvider() {

        Log.debug(K_5242, this);
        DaoAuthenticationProvider authProvider = new DaoAuthenticationProvider();
        Log.debug(K_5243, this);
        authProvider.setUserDetailsService(userDetailsServiceImpl);
        Log.debug(K_5244, this);
        authProvider.setPasswordEncoder(passwordEncoder());
        Log.debug(K_5245, this);
        return authProvider;
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration authConfig) throws Exception {
        Log.debug(K_5246, this);
        return authConfig.getAuthenticationManager();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        Log.debug(K_5247, this);
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {

        Log.debug(K_5251, this, " * PERMISOS RUTAS");
        // sikn lamda: http.csrf(csrf -> csrf.disable())
        http.csrf(AbstractHttpConfigurer::disable)
                .exceptionHandling(exception -> exception.authenticationEntryPoint(jwtAuthEntryPoint))
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/api/auth/**").permitAll()  // Allow signup without auth
                        .requestMatchers("/api/test/**").permitAll()  // Allow test without auth
                        .requestMatchers("/api/redis/**").permitAll()  // Allow redis without auth
                        .requestMatchers("/api/trmVercelUrl/**").permitAll()  // Allow trmVercelUrl without auth
                        .requestMatchers("/api/trmSFC/ **").permitAll()  // Allow trmSFC without auth
                        .requestMatchers("/api/decrypt/**").permitAll()  // Allow decrypt without auth
                        .requestMatchers("/api/forgotpassword/**").permitAll()  // Allow forgotpassword without auth
                        .requestMatchers("/api/register/**").permitAll()  // Allow forgotpassword without auth
                        .requestMatchers("/api/geonames/**").permitAll()  // Allow geonames without auth
                        .requestMatchers("/api/AdministrativeDivisions/**").permitAll()  // Allow forgotpassword without auth
                        .requestMatchers("/api/CurrenciesCountries/**").permitAll()  // Allow forgotpassword without auth
                        .anyRequest().authenticated()                          // Other requests require auth
                );
        Log.debug(K_5252, this);
        http.authenticationProvider(authenticationProvider());
        Log.debug(K_5253, this);
        http.addFilterBefore(authenticationJwtTokenFilter(), UsernamePasswordAuthenticationFilter.class);
        Log.debug(K_5254, this);
        return http.build();
    }
}
