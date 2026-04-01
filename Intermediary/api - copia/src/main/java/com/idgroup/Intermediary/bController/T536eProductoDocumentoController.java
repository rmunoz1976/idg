package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T536eProductoDocumentoDTO;
import com.idgroup.Intermediary.aDto.T536eProductoDocumentoFullDTO;
import com.idgroup.Intermediary.aDto.T536eProductoDocumentoFullProjection;
import com.idgroup.Intermediary.aEntity.T536eProductoDocumentoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityService;
import com.idgroup.Intermediary.eRepository.T536eProductoDocumentoRepository;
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

import static com.idgroup.Intermediary.aEntity.T536eProductoDocumentoEntity.TABLE_NAME;
import static com.idgroup.Intermediary.zConstants.Constants.*;
import static com.idgroup.Intermediary.zValidation.LogsHttp.logMultipartRequest;

@RestController
@RequestMapping("/api/t536eProductoDocumento")
public class T536eProductoDocumentoController {
    private final GeneralValidationUtils validationUtils;
    @Autowired
    GeneralValidation generalValidation;
    @Autowired
    ExceptionHandlers exceptionHandlers;
    @Autowired
    T536eProductoDocumentoRepository t536eProductoDocumentoRepository;
    @Autowired
    private BaseEntityService<T536eProductoDocumentoEntity, Long> service;

    @Autowired
    public T536eProductoDocumentoController(GeneralValidationUtils validationUtils) {
        this.validationUtils = validationUtils;
    }

    private static String getString(T536eProductoDocumentoDTO dto, Field field) throws IllegalAccessException {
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
    public ResponseEntity<List<T536eProductoDocumentoDTO>> list() {
        List<T536eProductoDocumentoEntity> entities = t536eProductoDocumentoRepository.findAllWithFile();
        List<T536eProductoDocumentoDTO> dtos = entities.stream()
                .map(entity -> {
                    T536eProductoDocumentoDTO dto = new T536eProductoDocumentoDTO();
                    dto.setId(entity.getId());
                    dto.setIdProductoFicha(entity.getIdProductoFicha());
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

    @GetMapping("/List/{idEmpresa}/{idProductoFicha}")
    public ResponseEntity<List<T536eProductoDocumentoFullDTO>> listDocumentoByEmpresaProductoFichaProjection(
            @PathVariable Long idEmpresa,
            @PathVariable Long idProductoFicha) {
        try {
            List<T536eProductoDocumentoFullProjection> projections =
                    t536eProductoDocumentoRepository.findDocumentoByEmpresaProductoFichaProjection(
                            idEmpresa, idProductoFicha);

            if (projections == null || projections.isEmpty()) {
                //return ResponseEntity.noContent().build();
                return ResponseEntity.ok(Collections.emptyList());
            }

            List<T536eProductoDocumentoFullDTO> dtos = projections.stream()
                    .map(proj -> T536eProductoDocumentoFullDTO.builder()
                            .id(proj.getId())
                            .idProducto(proj.getIdProducto())
                            .codigo(proj.getCodigo())
                            .nombreCorto(proj.getNombreCorto())
                            .descripcion(proj.getDescripcion())
                            .idProductoFicha(proj.getIdProductoFicha())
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
            @RequestParam(value = "idProductoFicha", required = false) Long idProductoFicha,
            @RequestParam(value = "idEmpresa", required = false) Long idEmpresa,
            @RequestParam(value = "archivo", required = false) MultipartFile archivo,
            @RequestParam(value = "idUbicacion", required = false) Long idUbicacion
    ) throws Exception {

        // ===== IMPRIMIR EN CONSOLA LOS DATOS RECIBIDOS =====
        System.out.println("\n===== INICIO DE PETICIÓN /SaveWithFile =====");
        System.out.println("Parámetros recibidos:");
        System.out.println("- idProductoFicha: " + idProductoFicha);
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

        List<T536eProductoDocumentoFullProjection> projections = t536eProductoDocumentoRepository.findDocumentoByEmpresaProductoFichaProjection(idEmpresa, idProductoFicha);

        // Aquí puedes hacer lo que necesites con el resultado de la consulta
        if (projections.size() >= K_TOTAL_DOCUMENTO_POR_PRODUCTO) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1236.getCode());
        }

        // 1. Crear el DTO a partir de los parámetros
        T536eProductoDocumentoDTO dto = T536eProductoDocumentoDTO.builder()
                .idProductoFicha(idProductoFicha)
                .idEmpresa(idEmpresa)
                .nombre(archivo != null ? Objects.requireNonNull(archivo.getOriginalFilename())
                        .substring(0, archivo.getOriginalFilename().lastIndexOf(".")) : "")
                .extension(archivo != null ? archivo.getOriginalFilename()
                        .substring(archivo.getOriginalFilename().lastIndexOf(".") + 1) : "")
                .idUbicacion(idUbicacion)
                .build();

        // Imprimir detalles del DTO generado
        System.out.println("\nDTO generado:");
        System.out.println("- idProductoFicha: " + dto.getIdProductoFicha());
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
        T536eProductoDocumentoEntity entity = convertDtoToEntity(dto);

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

        // 6. Procesar la operación
        return handleEntityOperation(entity, idProductoFicha, MsgType.ERR.getSaveAction(), true);
    }

    @PutMapping("/UpdateWithFile/{id}")
    public ResponseEntity<GeneralValidation> updateWithFile(
            @PathVariable("id") Long id,
            @RequestParam(value = "idProductoFicha", required = false) Long idProductoFicha,
            @RequestParam(value = "idEmpresa", required = false) Long idEmpresa,
            @RequestParam(value = "archivo", required = false) MultipartFile archivo,
            @RequestParam(value = "idUbicacion", required = false) Long idUbicacion,
            @RequestParam(value = "actualizarArchivo", defaultValue = "true") boolean actualizarArchivo,
            HttpServletRequest httpRequest) throws Exception {

        // ===== IMPRIMIR EN CONSOLA LOS DATOS RECIBIDOS =====
        System.out.println("\n===== INICIO DE PETICIÓN /UpdateWithFile/" + id + " =====");
        System.out.println("Parámetros recibidos:");
        System.out.println("- ID de registro a actualizar: " + id);
        System.out.println("- idProductoFicha: " + idProductoFicha);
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
        T536eProductoDocumentoDTO dto = T536eProductoDocumentoDTO.builder()
                .id(id)
                .idProductoFicha(idProductoFicha)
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
        System.out.println("- idProductoFicha: " + dto.getIdProductoFicha());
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
        T536eProductoDocumentoEntity entity = convertDtoToEntity(dto);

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

    private ResponseEntity<GeneralValidation> validateDto(T536eProductoDocumentoDTO dto, String action) {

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

    private T536eProductoDocumentoEntity convertDtoToEntity(T536eProductoDocumentoDTO dto)  {

        Log.debug(K_2011, this);
        T536eProductoDocumentoEntity entity = new T536eProductoDocumentoEntity();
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

    private ResponseEntity<GeneralValidation> handleEntityOperation(T536eProductoDocumentoEntity t, Long id,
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

                    T536eProductoDocumentoEntity entidadDb = t536eProductoDocumentoRepository.findById(t.getId())
                            .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
                    if (EntityUtils.areEntitiesEqual(t, entidadDb)) {
                        throw new Exception(MsgCode.ERR1141.getCode());
                    }
                    t.setIdEstadoRegistro(entidadDb.getIdEstadoRegistro());
                    t.setIdUsuarioCreacion(entidadDb.getIdUsuarioCreacion());
                    t.setFechaCreacion(entidadDb.getFechaCreacion());
                    t.setIdUsuarioModificacion(userId);
                    t.setFechaModificacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));

                    t536eProductoDocumentoRepository.updatePartialFieldsProductoDocumento(
                            id,
                            t.getIdUbicacion(),
                            t.getIdEstadoRegistro(),
                            t.getIdUsuarioModificacion(),
                            t.getFechaModificacion()
                    );

                    // Si necesitas devolver la entidad actualizada
                    entityResult = t536eProductoDocumentoRepository.findById(id).orElse(null);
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

    private <T extends T536eProductoDocumentoEntity>
    ResponseEntity<GeneralValidation> validarDatosEnpPoint(T t, Long id, String action, Boolean actualizarArchivo)
            throws Exception {

        Log.debug(K_2011, this);
        System.out.println(id);
        if (MsgType.ERR.getSaveAction().equals(action) || MsgType.ERR.getUpdateAction().equals(action)) {
            if (t.getIdProductoFicha() == null) {
                throw new Exception(MsgCode.ERR1251.getCode());
            }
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
