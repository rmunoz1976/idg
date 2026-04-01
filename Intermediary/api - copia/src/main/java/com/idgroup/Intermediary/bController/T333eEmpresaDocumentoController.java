package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T333eEmpresaDocumentoDTO;
import com.idgroup.Intermediary.aDto.T333eEmpresaDocumentoFullDTO;
import com.idgroup.Intermediary.aDto.T333eEmpresaDocumentoFullProjection;
import com.idgroup.Intermediary.aEntity.T333eEmpresaDocumentoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityService;
import com.idgroup.Intermediary.eRepository.T333eEmpresaDocumentoRepository;
import com.idgroup.Intermediary.zEncryptDecryptData.AESCryptoDataUtils;
import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserSecurityUtils;
import com.idgroup.Intermediary.zValidation.*;
import jakarta.persistence.EntityNotFoundException;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.lang.reflect.Field;
import java.time.LocalDateTime;
import java.util.Base64;
import java.util.Collections;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

import static com.idgroup.Intermediary.aEntity.T333eEmpresaDocumentoEntity.TABLE_NAME;
import static com.idgroup.Intermediary.zConstants.Constants.*;
import static com.idgroup.Intermediary.zValidation.LogsHttp.logMultipartRequest;

@RestController
@RequestMapping("/api/t333eEmpresaDocumento")
public class T333eEmpresaDocumentoController {
    private final GeneralValidationUtils validationUtils;
    @Autowired
    GeneralValidation generalValidation;
    @Autowired
    ExceptionHandlers exceptionHandlers;
    @Autowired
    T333eEmpresaDocumentoRepository T333eEmpresaDocumentoRepository;
    @Autowired
    private BaseEntityService<T333eEmpresaDocumentoEntity, Long> service;

    @Autowired
    public T333eEmpresaDocumentoController(GeneralValidationUtils validationUtils) {
        this.validationUtils = validationUtils;
    }

    private static String getString(T333eEmpresaDocumentoDTO dto, Field field) throws IllegalAccessException {
        Object value = field.get(dto);
        String stringData = "";
        if (value instanceof String) {
            stringData = (String) value;
        } else if (value instanceof Long) {
            stringData = String.valueOf(value);
        } else if (value instanceof Integer) {
            stringData = String.valueOf(value);
        } else if (value instanceof Boolean) {
            stringData = String.valueOf(value);
        } else if (value instanceof LocalDateTime) {
            stringData = ((LocalDateTime) value).toString();
        }
        return stringData;
    }

    @GetMapping("/List")
    public ResponseEntity<List<T333eEmpresaDocumentoDTO>> list() {
        List<T333eEmpresaDocumentoEntity> entities = T333eEmpresaDocumentoRepository.findAllWithFile();
        List<T333eEmpresaDocumentoDTO> dtos = entities.stream()
                .map(entity -> {
                    T333eEmpresaDocumentoDTO dto = new T333eEmpresaDocumentoDTO();
                    dto.setId(entity.getId());
                    dto.setIdTipoArchivo(entity.getIdTipoArchivo());
                    dto.setBase64(Base64.getEncoder().encodeToString(entity.getBase64()));
                    dto.setHash(entity.getHash());
                    dto.setNombre(entity.getNombre());
                    dto.setExtension(entity.getExtension());
                    dto.setIdUbicacion(entity.getIdUbicacion());
                    dto.setIdEmpresa(entity.getIdEmpresa());
                    dto.setIdEstadoRegistro(entity.getIdEstadoRegistro());
                    dto.setIdUsuarioCreacion(entity.getIdUsuarioCreacion());
                    dto.setFechaCreacion(entity.getFechaCreacion());
                    dto.setIdUsuarioModificacion(entity.getIdUsuarioModificacion());
                    dto.setFechaModificacion(entity.getFechaModificacion());
                    return dto;
                })
                .collect(Collectors.toList());
        return ResponseEntity.ok(dtos);
    }

    @GetMapping("/List/{idEmpresa}")
    public ResponseEntity<List<T333eEmpresaDocumentoFullDTO>> listDocumentoByEmpresaProjection(
            @PathVariable Long idEmpresa
    ) {
        try {
            List<T333eEmpresaDocumentoFullProjection> projections =
                    T333eEmpresaDocumentoRepository.findDocumentoByEmpresaProjection(
                            idEmpresa);

            if (projections == null || projections.isEmpty()) {
                return ResponseEntity.ok(Collections.emptyList());
            }

            List<T333eEmpresaDocumentoFullDTO> dtos = projections.stream()
                    .map(proj -> T333eEmpresaDocumentoFullDTO.builder()
                            .id(proj.getId())
                            .identificacion(proj.getIdentificacion())
                            .nombreCompleto(proj.getNombreCompleto())
                            .sigla(proj.getSigla())
                            .idTipoArchivo(proj.getIdTipoArchivo())
                            .base64(proj.getBase64() != null
                                    ? Base64.getEncoder().encodeToString(proj.getBase64())
                                    : null)
                            .hash(proj.getHash())
                            .nombre(proj.getNombre())
                            .extension(proj.getExtension())
                            .idUbicacion(proj.getIdUbicacion())
                            .idEmpresa(proj.getIdEmpresa())
                            .idEstadoRegistro(proj.getIdEstadoRegistro())
                            .idUsuarioCreacion(proj.getIdUsuarioCreacion())
                            .fechaCreacion(proj.getFechaCreacion())
                            .idUsuarioModificacion(proj.getIdUsuarioModificacion())
                            .fechaModificacion(proj.getFechaModificacion())
                            .build())
                    .collect(Collectors.toList());

            return ResponseEntity.ok(dtos);
        } catch (Exception e) {
            return ResponseEntity.internalServerError().build();
        }
    }

    @PostMapping("/SaveWithFile")
    public ResponseEntity<GeneralValidation> saveWithFile(
            HttpServletRequest httpRequest,
            @Validated
            @RequestParam(value = "idEmpresa", required = false) Long idEmpresa,
            @RequestParam(value = "archivo", required = false) MultipartFile archivo,
            @RequestParam(value = "idUbicacion", required = false) Long idUbicacion
    ) throws Exception {

        // ===== IMPRIMIR EN CONSOLA LOS DATOS RECIBIDOS =====
        System.out.println("\n===== INICIO DE PETICIÓN /SaveWithFile =====");
        System.out.println("Parámetros recibidos:");
        System.out.println("- idEmpresa: " + idEmpresa);
        System.out.println("- idUbicacion: " + idUbicacion);

        if (archivo != null && !archivo.isEmpty()) {
            System.out.println("- Archivo:");
            System.out.println("  * Nombre original: " + archivo.getOriginalFilename());
            System.out.println("  * Tamaño: " + archivo.getSize() + " bytes");
            System.out.println("  * Tipo MIME: " + archivo.getContentType());
        } else {
            System.out.println("- Archivo: NO RECIBIDO O VACÍO");
        }

        // Llamada al debug automático (original)
        Log.debug(K_2011, this);

        List<T333eEmpresaDocumentoFullProjection> projections = T333eEmpresaDocumentoRepository.findDocumentoByEmpresaProjection(idEmpresa);

        // Aquí puedes hacer lo que necesites con el resultado de la consulta
        if (projections.size() >= K_TOTAL_DOCUMENTO_POR_EMPRESA) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1237.getCode());
        }

        // 1. Crear el DTO a partir de los parámetros
        T333eEmpresaDocumentoDTO dto = T333eEmpresaDocumentoDTO.builder()
                .idEmpresa(idEmpresa)
                .nombre(archivo != null ? Objects.requireNonNull(archivo.getOriginalFilename())
                        .substring(0, archivo.getOriginalFilename().lastIndexOf(".")) : "")
                .extension(archivo != null ? archivo.getOriginalFilename()
                        .substring(archivo.getOriginalFilename().lastIndexOf(".") + 1) : "")
                .idUbicacion(idUbicacion)
                .build();

        // Imprimir detalles del DTO generado
        System.out.println("\nDTO generado:");
        System.out.println("- idEmpresa: " + dto.getIdEmpresa());
        System.out.println("- nombre: " + dto.getNombre());
        System.out.println("- extensión: " + dto.getExtension());
        System.out.println("- idUbicacion: " + dto.getIdUbicacion());

        // Log original de la petición multipart (si es necesario)
        logMultipartRequest(httpRequest, dto, archivo, this, true);

        // 2. Validar el DTO
        ResponseEntity<GeneralValidation> validationResponse = validateDto(dto, MsgType.ERR.getSaveAction());
        if (validationResponse != null) {
            System.out.println("===== VALIDACIÓN FALLIDA =====\n");
            return validationResponse;
        }

        // 3. Convertir DTO a Entity
        T333eEmpresaDocumentoEntity entity = convertDtoToEntity(dto);

        // 4. Asignar el archivo (bytes)
        byte[] archivoBytes = (archivo != null && !archivo.isEmpty()) ? archivo.getBytes() : new byte[0];
        entity.setBase64(archivoBytes);

        // 5. Generar hash del archivo (si existe)
        if (archivo != null && !archivo.isEmpty()) {
            String hash = EntityUtils.generateSha256HashFromContent(archivo.getBytes());
            entity.setHash(hash);
            System.out.println("\nHash generado para el archivo: " + hash);
        }

        System.out.println("===== FIN DE PETICIÓN /SaveWithFile =====\n");

        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");
        System.out.println("===== RMUNOZ RMUNOZ /SaveWithFile =====\n");


        // 6. Procesar la operación
        return handleEntityOperation(entity, null, MsgType.ERR.getSaveAction(), true);
    }

    @PutMapping("/UpdateWithFile/{id}")
    public ResponseEntity<GeneralValidation> updateWithFile(
            @PathVariable("id") Long id,
            @RequestParam(value = "idEmpresa", required = false) Long idEmpresa,
            @RequestParam(value = "archivo", required = false) MultipartFile archivo,
            @RequestParam(value = "idUbicacion", required = false) Long idUbicacion,
            @RequestParam(value = "actualizarArchivo", defaultValue = "true") boolean actualizarArchivo,
            HttpServletRequest httpRequest) throws Exception {

        // ===== IMPRIMIR EN CONSOLA LOS DATOS RECIBIDOS =====
        System.out.println("\n===== INICIO DE PETICIÓN /UpdateWithFile/" + id + " =====");
        System.out.println("Parámetros recibidos:");
        System.out.println("- ID de registro a actualizar: " + id);
        System.out.println("- idEmpresa: " + idEmpresa);
        System.out.println("- idUbicacion: " + idUbicacion);
        System.out.println("- actualizarArchivo: " + actualizarArchivo);

        if (archivo != null && !archivo.isEmpty()) {
            System.out.println("- Archivo:");
            System.out.println("  * Nombre original: " + archivo.getOriginalFilename());
            System.out.println("  * Tamaño: " + archivo.getSize() + " bytes");
            System.out.println("  * Tipo MIME: " + archivo.getContentType());
        } else {
            System.out.println("- Archivo: NO RECIBIDO O VACÍO");
        }

        // Llamada al debug automático (original)
        Log.debug(K_2011, this);

        // 1. Construir DTO a partir de los parámetros del request
        T333eEmpresaDocumentoDTO dto = T333eEmpresaDocumentoDTO.builder()
                .id(id)
                .idEmpresa(idEmpresa)
                .nombre(archivo != null && actualizarArchivo ?
                        Objects.requireNonNull(archivo.getOriginalFilename())
                                .substring(0, archivo.getOriginalFilename().lastIndexOf(".")) : null)
                .extension(archivo != null && actualizarArchivo ?
                        archivo.getOriginalFilename()
                                .substring(archivo.getOriginalFilename().lastIndexOf(".") + 1) : null)
                .idUbicacion(idUbicacion)
                .build();

        // Imprimir detalles del DTO generado
        System.out.println("\nDTO generado:");
        System.out.println("- ID: " + dto.getId());
        System.out.println("- idEmpresa: " + dto.getIdEmpresa());
        System.out.println("- nombre: " + dto.getNombre());
        System.out.println("- extensión: " + dto.getExtension());
        System.out.println("- idUbicacion: " + dto.getIdUbicacion());

        // Log original de la petición multipart
        logMultipartRequest(httpRequest, dto, archivo, this, true);

        // 2. Validar el DTO
        ResponseEntity<GeneralValidation> validationResponse = validateDto(dto, MsgType.ERR.getUpdateAction());
        if (validationResponse != null) {
            System.out.println("===== VALIDACIÓN FALLIDA =====\n");
            return validationResponse;
        }

        // 3. Convertir DTO a Entity
        T333eEmpresaDocumentoEntity entity = convertDtoToEntity(dto);

        // 4. Asignar el archivo binario solo si se debe actualizar
        if (actualizarArchivo) {
            byte[] archivoBytes = (archivo != null && !archivo.isEmpty()) ? archivo.getBytes() : new byte[0];
            entity.setBase64(archivoBytes);

            // 5. Generar hash del archivo si existe y se debe actualizar
            if (archivo != null && !archivo.isEmpty()) {
                String hash = EntityUtils.generateSha256HashFromContent(archivo.getBytes());
                entity.setHash(hash);
                System.out.println("\nHash generado para el archivo: " + hash);
            }
        } else {
            System.out.println("\nActualización de archivo desactivada (actualizarArchivo=false)");
            // Mantener los valores existentes del archivo y hash
            entity.setBase64(null); // O mantener el valor existente si es necesario
            entity.setHash(null); // O mantener el valor existente si es necesario
        }

        System.out.println("===== FIN DE PETICIÓN /UpdateWithFile/" + id + " =====\n");

        // 6. Procesar la operación de actualización
        return handleEntityOperation(entity, id, MsgType.ERR.getUpdateAction(), actualizarArchivo);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable("id") Long id) throws Exception {

        Log.debug(K_2011, this);
        return handleEntityOperation(null, id, MsgType.ERR.getDeleteAction(), false);
    }

    private ResponseEntity<GeneralValidation> validateDto(T333eEmpresaDocumentoDTO dto, String action) {

        Log.debug(K_2011, this);
        Field[] dtoFields = dto.getClass().getDeclaredFields();
        for (Field field : dtoFields) {
            if (field.isAnnotationPresent(EncryptedField.class)) {
                try {
                    field.setAccessible(true);
                    String stringData = getString(dto, field);
                    if (stringData != null && K_ENCRIPTADO) {
                        AESCryptoDataUtils.decrypt(stringData, true);
                    }
                } catch (Exception e) {
                    Log.debug(K_2011, this, e);
                    return generalValidation.buildResponse(validationUtils, false, action, MsgCode.ERR5602.getCode());
                }
            }
        }
        return null;
    }

    private T333eEmpresaDocumentoEntity convertDtoToEntity(T333eEmpresaDocumentoDTO dto)  {

        Log.debug(K_2011, this);
        T333eEmpresaDocumentoEntity entity = new T333eEmpresaDocumentoEntity();
        Field[] dtoFields = dto.getClass().getDeclaredFields();
        for (Field dtoField : dtoFields) {
            try {
                dtoField.setAccessible(true);
                Object value = dtoField.get(dto);
                if (value != null) {
                    try {
                        Field entityField = entity.getClass().getDeclaredField(dtoField.getName());
                        entityField.setAccessible(true);
                        if (dtoField.isAnnotationPresent(EncryptedField.class) && K_ENCRIPTADO) {
                            entityField.set(entity, AESCryptoDataUtils.decrypt((String) value));
                        } else {
                            // Conversión de tipos básica si es necesario
                            if (entityField.getType() != dtoField.getType()) {
                                value = convertType(value, entityField.getType());
                            }
                            entityField.set(entity, value);
                        }
                    } catch (NoSuchFieldException e) {
                        // Ignorar campos que no existen en la entidad
                    }
                }
            } catch (IllegalAccessException e) {
                Log.debug(K_2011, this, e);
                System.err.println("Error al convertir campo " + dtoField.getName() + ": " + e);
            }
        }
        return entity;
    }

    private Object convertType(Object value, Class<?> targetType) {

        if (value == null) {
            return null;
        }
        if (targetType == Integer.class || targetType == int.class) {
            return Integer.valueOf(value.toString());
        } else if (targetType == Long.class || targetType == long.class) {
            return Long.valueOf(value.toString());
        } else if (targetType == Boolean.class || targetType == boolean.class) {
            return Boolean.valueOf(value.toString());
        }
        return value;
    }

    private ResponseEntity<GeneralValidation> handleEntityOperation(T333eEmpresaDocumentoEntity t, Long id,
                                                                    String action, Boolean actualizarArchivo)
            throws Exception {

        Log.debug(K_2011, this);
        ResponseEntity<GeneralValidation> validationResponse = validarDatosEnpPoint(t, id, action, actualizarArchivo);
        if (validationResponse != null) {
            return validationResponse;
        }
        try {
            Object entityResult = null;
            if (MsgType.ERR.getSaveAction().equals(action)) {
                entityResult = service.create(t);
            } else if (MsgType.ERR.getUpdateAction().equals(action)) {
                if (actualizarArchivo) {
                    entityResult = service.update(t, id);
                } else {

                    Long userId = UserSecurityUtils.validateAuthenticatedUser().userId();

                    T333eEmpresaDocumentoEntity entidadDb = T333eEmpresaDocumentoRepository.findById(t.getId())
                            .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
                    if (EntityUtils.areEntitiesEqual(t, entidadDb)) {
                        throw new Exception(MsgCode.ERR1141.getCode());
                    }
                    t.setIdEstadoRegistro(entidadDb.getIdEstadoRegistro());
                    t.setIdUsuarioCreacion(entidadDb.getIdUsuarioCreacion());
                    t.setFechaCreacion(entidadDb.getFechaCreacion());
                    t.setIdUsuarioModificacion(userId);
                    t.setFechaModificacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));

                    T333eEmpresaDocumentoRepository.updatePartialFieldsEmpresaDocumento(
                            id,
                            t.getIdUbicacion(),
                            t.getIdEstadoRegistro(),
                            t.getIdUsuarioModificacion(),
                            t.getFechaModificacion()
                    );

                    // Si necesitas devolver la entidad actualizada
                    entityResult = T333eEmpresaDocumentoRepository.findById(id).orElse(null);
                }
            } else if (MsgType.ERR.getDeleteAction().equals(action)) {
                entityResult = service.deleteById(id);
            }
            if (entityResult != null) {
                return generalValidation.buildResponse(validationUtils, true, action, null);
            } else {
                if (MsgType.ERR.getDeleteAction().equals(action)) {
                    return generalValidation.buildResponse(validationUtils, true, action, null);
                } else {
                    return generalValidation.buildResponse(validationUtils, false, action, null);
                }
            }
        } catch (Exception e) {
            Log.debug(K_2011, this, e);
            return exceptionHandlers.handleException(e, TABLE_NAME, action);
        }
    }

    private <T extends T333eEmpresaDocumentoEntity>
    ResponseEntity<GeneralValidation> validarDatosEnpPoint(T t, Long id, String action, Boolean actualizarArchivo)
            throws Exception {

        Log.debug(K_2011, this);
        System.out.println(id);
        if (MsgType.ERR.getSaveAction().equals(action) || MsgType.ERR.getUpdateAction().equals(action)) {
            if (t.getIdEmpresa() == null) {
                throw new Exception(MsgCode.ERR1234.getCode());
            }
            if (actualizarArchivo) {
                if (t.getBase64() == null || t.getBase64().length == 0) {
                    throw new Exception(MsgCode.ERR1233.getCode());
                }
            }
        }
        return null;
    }
}