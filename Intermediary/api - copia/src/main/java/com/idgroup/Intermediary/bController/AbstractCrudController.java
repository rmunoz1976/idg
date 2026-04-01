package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.cServiceInterface.BaseEntityService;
import com.idgroup.Intermediary.zEncryptDecryptData.AESCryptoDataUtils;
import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zValidation.ExceptionHandlers;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;

import java.lang.reflect.Field;
import java.util.List;

import static com.idgroup.Intermediary.zConstants.Constants.*;

public abstract class AbstractCrudController<DTO, ENTITY, ID> {

    private final GeneralValidationUtils validationUtils;

    @Autowired
    protected BaseEntityService<ENTITY, ID> service;
    @Autowired
    ExceptionHandlers exceptionHandlers;

    @Autowired
    public AbstractCrudController(GeneralValidationUtils validationUtils) {
        this.validationUtils = validationUtils;
    }

    protected abstract ENTITY createEntityInstance();

    protected abstract String getTableName();

    protected List<ENTITY> list() {

        return service.findAll();
    }

    protected List<ENTITY> listByEmpresa(ID idEmpresa) {
        if (idEmpresa.equals(0)) {
                Log.debug(K_0000, this, "message 5555 ");
            return service.findAll();
        } else {
            Log.debug(K_0000, this, "message 6666 ");
            return service.findByIdEmpresa(idEmpresa);
        }
    }

    protected ResponseEntity<GeneralValidation> saveEntity(@Validated DTO dto) throws Exception {

        Log.debug(K_2011, this);
        ResponseEntity<GeneralValidation> validationResponse = validateDto(dto, MsgType.ERR.getSaveAction());
        if (validationResponse != null) return validationResponse;
        try {
            ENTITY entity = convertDtoToEntity(dto);
            return handleEntityOperation(entity, null, MsgType.ERR.getSaveAction());
        } catch (Exception e) {
            Log.debug(K_2011, this, e);
            return GeneralValidation.builder()
                    .success(false)
                    .action(MsgType.ERR.getSaveAction())
                    .code(MsgCode.ERR5620.getCode())
                    .key(MsgCode.ERR5620.getKey())
                    .description(MsgCode.ERR5620.getDescription())
                    .message(MsgCode.ERR5620.getMessage())
                    .detail(e.getMessage())
                    .build()
                    .buildResponse(validationUtils, false, MsgType.ERR.getSaveAction(), MsgCode.ERR5620.getCode());
        }
    }

    protected ResponseEntity<GeneralValidation> updateEntity(@Validated DTO dto, ID id)  {

        Log.debug(K_2011, this);
        try {
            ENTITY entity = convertDtoToEntity(dto);
            return handleEntityOperation(entity, id, MsgType.ERR.getUpdateAction());
        } catch (Exception e) {
            Log.debug(K_2011, this, e);
            return GeneralValidation.builder()
                    .success(false)
                    .action(MsgType.ERR.getSaveAction())
                    .code(MsgCode.ERR5620.getCode())
                    .key(MsgCode.ERR5620.getKey())
                    .description(MsgCode.ERR5620.getDescription())
                    .message(MsgCode.ERR5620.getMessage())
                    .detail(e.getMessage())
                    .build()
                    .buildResponse(validationUtils, false, MsgType.ERR.getSaveAction(), MsgCode.ERR5620.getCode());
        }
    }

    protected ResponseEntity<GeneralValidation> deleteEntity(ENTITY entity, ID id) {

        Log.debug(K_2011, this);
        return handleEntityOperation(entity, id, MsgType.ERR.getDeleteAction());
    }

    private ResponseEntity<GeneralValidation> validateDto(DTO dto, String action)  {

        Log.debug(K_2011, this);
        for (Field field : dto.getClass().getDeclaredFields()) {
            if (field.isAnnotationPresent(EncryptedField.class)) {
                try {
                    field.setAccessible(true);
                    Object value = field.get(dto);
                    String stringData = String.valueOf(value);
                    if (stringData != null && K_ENCRIPTADO) {
                        AESCryptoDataUtils.decrypt(stringData, true);
                    }
                } catch (Exception e) {
                    GeneralValidation generalValidation = GeneralValidation.builder()
                            .success(false)
                            .action(action)
                            .code(MsgCode.ERR5602.getCode())
                            .key(MsgCode.ERR5602.getKey())
                            .description(MsgCode.ERR5602.getDescription())
                            .message(MsgCode.ERR5602.getMessage())
                            .detail(e.getMessage())
                            .build();
                    Log.debug(K_2011, this, e);
                    return generalValidation.buildResponse(validationUtils, false, action, MsgCode.ERR5602.getCode());
                }
            }
        }
        return null;
    }

    private ENTITY convertDtoToEntity(DTO dto) throws Exception {

        Log.debug(K_2011, this);
        ENTITY entity = createEntityInstance();

        for (Field dtoField : dto.getClass().getDeclaredFields()) {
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
                            if (entityField.getType() != dtoField.getType()) {
                                value = convertType(value, entityField.getType());
                            }
                            entityField.set(entity, value);
                        }
                    } catch (NoSuchFieldException ignored) {
                        // Si el campo no existe en la entidad, se ignora
                    }
                }
            } catch (IllegalAccessException e) {
                Log.debug(K_2011, this, e);
                throw new Exception("Error al convertir campo " + dtoField.getName() + ": " + e);
            }
        }

        return entity;
    }


    private Object convertType(Object value, Class<?> targetType) {

        Log.debug(K_2011, this);
        if (value == null) return null;
        if (targetType == Integer.class || targetType == int.class) return Integer.valueOf(value.toString());
        if (targetType == Long.class || targetType == long.class) return Long.valueOf(value.toString());
        if (targetType == Boolean.class || targetType == boolean.class) return Boolean.valueOf(value.toString());
        if (targetType == Double.class || targetType == double.class) return Double.valueOf(value.toString());
        if (targetType == Float.class || targetType == float.class) return Float.valueOf(value.toString());
        return value;
    }

    private ResponseEntity<GeneralValidation> handleEntityOperation(ENTITY entity, ID id, String action) {

        Log.debug(K_2011, this);
        try {
            Object result = switch (action) {
                case "crud.save.action" -> service.create(entity);
                case "crud.update.action" -> service.update(entity, id);
                case "crud.delete.action" -> service.deleteById(id);
                default -> null;
            };

            GeneralValidation generalValidation = GeneralValidation.builder()
                    .message(action)
                    .detail(action)
                    .build();

            return generalValidation.buildResponse(validationUtils, result != null || "delete".equals(action), action, null);
        } catch (Exception e) {
            Log.debug(K_2011, this, e);
            return exceptionHandlers.handleException(e, getTableName(), action);
        }
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<GeneralValidation> handleValidation(MethodArgumentNotValidException ex) {
        Log.debug(K_2011, this);
        return exceptionHandlers.handleMethodArgumentNotValidException(ex);
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<GeneralValidation> handleNotReadable(HttpMessageNotReadableException ex) {
        Log.debug(K_2011, this);
        return exceptionHandlers.handleHttpMessageNotReadableException(ex);
    }

    protected abstract DTO createDtoInstance();

    protected DTO convertEntityToDto(ENTITY entity) {
        if (entity == null) return null;

        try {
            DTO dto = createDtoInstance();

            for (Field entityField : entity.getClass().getDeclaredFields()) {
                try {
                    entityField.setAccessible(true);
                    Object value = entityField.get(entity);

                    if (value != null) {
                        try {
                            Field dtoField = dto.getClass().getDeclaredField(entityField.getName());
                            dtoField.setAccessible(true);

                            if (dtoField.getType() != entityField.getType()) {
                                value = convertType(value, dtoField.getType());
                            }
                            dtoField.set(dto, value);
                        } catch (NoSuchFieldException ignored) {
                            // Si el campo no existe en el DTO, se ignora
                        }
                    }
                } catch (IllegalAccessException e) {
                    Log.debug(K_2011, this, e);
                }
            }

            return dto;
        } catch (Exception e) {
            Log.debug(K_2011, this, e);
            return null;
        }
    }
}
