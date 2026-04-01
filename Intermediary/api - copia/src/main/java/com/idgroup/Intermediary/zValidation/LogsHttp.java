package com.idgroup.Intermediary.zValidation;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

public class LogsHttp {
    private static final ObjectMapper objectMapper = new ObjectMapper();
    private static final String LOG_CODE = "K_HTTP";

    // Cambio 1: Haz la variable volatile para thread-safety
    private static volatile String CONTEXT_PATH;

    // Cambio 2: Clase interna para inicialización
    @Component
    private static class LogsHttpInitializer {
        @Autowired
        private Environment env;

        @PostConstruct
        public void init() {
            CONTEXT_PATH = env.getProperty("server.servlet.context-path");
            System.out.println("CONTEXT_PATH inicializado: " + CONTEXT_PATH); // Debug
        }
    }

    // Versión básica (mantiene compatibility con código existente)
    public static void logRequest(HttpServletRequest request, Object requestBody, Object context) {
        logRequest(request, requestBody, context, false);
    }

    public static void logRequest(
            HttpServletRequest request,
            Object requestBody,
            Object context,
            boolean logSensitiveFields
    ) {
        try {
            String requestURL = request.getRequestURL().toString();
            String basePath = CONTEXT_PATH + "/api/";  // "/ws/intermediary/api/"
            String[] parts = requestURL.split(basePath);

            String formattedURL = parts[0] + basePath + "\n" +
                    parts[1].replace("/", "\n/");

            Log.debug(LOG_CODE, context, "Petición recibida en: \n" + formattedURL);
            Log.debug(LOG_CODE, context, "Método HTTP: " + request.getMethod());

            Map<String, Object> requestMap = requestBody != null
                    ? objectMapper.convertValue(requestBody, new TypeReference<>() {})
                    : Map.of();

            if (logSensitiveFields) {
                requestMap.forEach((key, value) -> logSensitiveFieldEntry(key, value, context));
            }

            requestMap.entrySet().stream()
                    .filter(entry -> isNotSensitiveField(entry.getKey()))
                    .forEach(entry -> logGeneralFieldEntry(entry, context));

        } catch (Exception e) {
            Log.debug(LOG_CODE, context, "Error al loguear la petición: " + e.getMessage());
        }
    }

    // ========== Métodos auxiliares (privados) ========== //

    private static void logSensitiveFieldEntry(String key, Object value, Object context) {
        String keyLower = key.toLowerCase();
        if (keyLower.matches(".*(password|token|secret|clave|credencial).*")) {
            Log.debug(LOG_CODE, context,
                    String.format("Campo sensible [%s]: %s", key, maskSensitiveData(String.valueOf(value))));
        } else if (keyLower.matches(".*(user(name)?|login|mail|email|correo|account|id).*")) {
            Log.debug(LOG_CODE, context,
                    String.format("[%s]: %s", key, value));
        }
    }

    private static void logGeneralFieldEntry(Map.Entry<String, Object> entry, Object context) {
        Log.debug(LOG_CODE, context,
                String.format("[%s]: %s", entry.getKey(), entry.getValue()));
    }

    private static boolean isNotSensitiveField(String fieldName) {
        String lowerField = fieldName.toLowerCase();
        return !lowerField.matches(".*(password|token|secret|clave|credencial|user(name)?|login|mail|email|correo|account|id).*");
    }

    private static String maskSensitiveData(String data) {
        if (data == null || data.isEmpty()) return "****";
        if (data.length() <= 3) return data.charAt(0) + "****";
        return data.substring(0, 2) + "****" + data.substring(data.length() - 2);
    }

    public static void logMultipartRequest(
            HttpServletRequest request,
            Object dto,
            MultipartFile file,
            Object context,
            boolean logSensitiveFields) {

        try {

            String requestURL = request.getRequestURL().toString();
            String basePath = CONTEXT_PATH  + "/api/";  // "/ws/intermediary/api/"
            String[] parts = requestURL.split(basePath);

            String formattedURL = parts[0] + basePath + "\n" +
                    parts[1].replace("/", "\n/");

            Log.debug(LOG_CODE, context, "Petición Multipart recibida en: \n" + formattedURL);
            Log.debug(LOG_CODE, context, "Método HTTP: " + request.getMethod());

            Map<String, Object> requestMap = dto != null
                    ? objectMapper.convertValue(dto, new TypeReference<>() {
            })
                    : Map.of();

            if (logSensitiveFields) {
                requestMap.forEach((key, value) -> logSensitiveFieldEntry(key, value, context));
            }

            requestMap.entrySet().stream()
                    .filter(entry -> isNotSensitiveField(entry.getKey()))
                    .forEach(entry -> logGeneralFieldEntry(entry, context));

            if (file != null) {
                Log.debug(LOG_CODE, context, "Detalles del archivo:");
                Log.debug(LOG_CODE, context, "- Nombre original: " + file.getOriginalFilename());
                Log.debug(LOG_CODE, context, "- Tipo contenido: " + file.getContentType());
                Log.debug(LOG_CODE, context, "- Tamaño: " + file.getSize() + " bytes");
            }
        } catch (Exception e) {
            Log.debug(LOG_CODE, context, "Error al loguear petición multipart: " + e.getMessage());
        }
    }
}


