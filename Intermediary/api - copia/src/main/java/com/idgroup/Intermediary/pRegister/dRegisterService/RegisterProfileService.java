package com.idgroup.Intermediary.pRegister.dRegisterService;

import com.idgroup.Intermediary.aEntity.T330eEmpresaEntity;
import com.idgroup.Intermediary.aEntity.T338eCargoEntity;
import com.idgroup.Intermediary.aEntity.T372eContactoEntity;
import com.idgroup.Intermediary.aEntity.T376eContactoDatosEntity;
import com.idgroup.Intermediary.dServiceImplement.T330eEmpresaService;
import com.idgroup.Intermediary.dServiceImplement.T338eCargoService;
import com.idgroup.Intermediary.dServiceImplement.T372eContactoService;
import com.idgroup.Intermediary.dServiceImplement.T376eContactoDatosService;
import com.idgroup.Intermediary.eRepository.T330eEmpresaRepository;
import com.idgroup.Intermediary.eRepository.T338eCargoRepository;
import com.idgroup.Intermediary.eRepository.T372eContactoRepository;
import com.idgroup.Intermediary.eRepository.T376eContactoDatosRepository;
import com.idgroup.Intermediary.pRegister.eRegisterRepository.RegisterJwtRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.UserRepository;
import com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse.ProfileRequest;
import com.idgroup.Intermediary.zValidation.CustomException;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Service
public class RegisterProfileService {

    @Autowired
    RegisterUserService registerUserService;
    @Autowired
    RegisterRolesService registerRolesService;
    @Autowired
    T372eContactoService t372eContactoService;
    @Autowired
    T330eEmpresaService t330eEmpresaService;
    @Autowired
    T338eCargoService t338eCargoService;
    @Autowired
    T376eContactoDatosService t376eContactoDatosService;
    @Autowired
    T372eContactoRepository t372eContactoRepository;
    @Autowired
    T330eEmpresaRepository t330eEmpresaRepository;
    @Autowired
    T376eContactoDatosRepository t376eContactoDatosRepository;
    @Autowired
    T338eCargoRepository t338eCargoRepository;
    @Autowired
    UserRepository userRepository;
    @Autowired
    RegisterJwtRepository registerJwtRepository;

    public ResponseEntity<GeneralValidation> registerProfile(
            ProfileRequest profileRequest) throws Exception {

        Log.debug(K_3113, this);
        profileRequest.setUserId(0L);

        LocalDateTime fechaCreacion = LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2)));
        // Paso 1: Validar entradas básicas
        validateUserInput(profileRequest.getUsername(), profileRequest.getPassword(),
                profileRequest.getEmail(), profileRequest.getRolId(),
                profileRequest.getContactIdentificationTypeId(), profileRequest.getContactIdentificationNumber(),
                profileRequest.getContactFirstName(), profileRequest.getContactFirstLastName());
        // Paso 2: Validaciones de duplicados y rol
        String role = validateRoleAndCheckDuplicates(profileRequest.getUsername(),profileRequest.getEmail(),
                profileRequest.getRolId(),
                profileRequest.getContactIdentificationTypeId(), profileRequest.getContactIdentificationNumber());
        if (role == null || role.isEmpty()) {
            Log.debug(K_3113, this);
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0508.getCode());
        }
        // Paso 3: Validación de datos de contacto
        profileRequest.setContactAddress((profileRequest.getContactAddress() == null || profileRequest.getContactAddress().trim().isEmpty()) ? "NO REGISTRA" : profileRequest.getContactAddress());
        profileRequest.setContactPhone((profileRequest.getContactPhone() == null || profileRequest.getContactPhone().trim().isEmpty()) ? "NO REGISTRA" : profileRequest.getContactPhone());
        profileRequest.setContactMobile((profileRequest.getContactMobile() == null || profileRequest.getContactMobile().trim().isEmpty()) ? "NO REGISTRA" : profileRequest.getContactMobile());
        profileRequest.setContactPositionDescription((profileRequest.getContactPositionDescription() == null || profileRequest.getContactPositionDescription().trim().isEmpty()) ? "NO REGISTRA" : profileRequest.getContactPositionDescription());

        if (profileRequest.getContactThirdAdministrativeDivisionId() == null || profileRequest.getContactThirdAdministrativeDivisionId() <= 0) {
            Log.debug(K_3113, this);
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0510.getCode());
        }
        // Paso 4: Validar Empresa
        Log.debug(K_3114, this, "validateEmpresaInfo");
        if (profileRequest.getCompanyIdentificationTypeId() != null) {
            validateEmpresaInfo(profileRequest.getCompanyIdentificationTypeId(), profileRequest.getCompanyIdentificationNumber(),
                    profileRequest.getCompanyVerificationDigit(), profileRequest.getCompanyFullName());
        }
        // Paso 5: Resolver datos empresa si no aplica
        Long resolvedTipoPersonaEmpresa = profileRequest.getCompanyPersonTypeId();
        String resolvedIdentificacionEmpresa = profileRequest.getCompanyIdentificationNumber();
        String resolvedDvEmpresa = profileRequest.getCompanyVerificationDigit();
        String resolvedSiglaEmpresa = profileRequest.getCompanyAcronym();
        String resolvedNombreEmpresa = profileRequest.getCompanyFullName();

        if (profileRequest.getCompanyPersonTypeId() == null || profileRequest.getCompanyPersonTypeId() != 2) {
            Long[] resolved = resolveEmpresaData(profileRequest.getContactIdentificationTypeId());
            resolvedTipoPersonaEmpresa = resolved[0];
            resolvedIdentificacionEmpresa = profileRequest.getContactIdentificationNumber();
            resolvedDvEmpresa = "0";
            resolvedSiglaEmpresa = "";
            resolvedNombreEmpresa =
                    Stream.of(profileRequest.getContactFirstName(),
                              profileRequest.getContactSecondName(),
                              profileRequest.getContactFirstLastName(),
                              profileRequest.getContactSecondLastName())
                    .filter(s -> s != null && !s.trim().isEmpty())
                    .collect(Collectors.joining(" "));
        }
        // Paso 6: Validar o crear cargo
        Log.debug(K_3114, this, "resolveCargoId");
        Log.debug(K_3114, this, "descripcionCargo: " + profileRequest.getContactPositionDescription());

        Object[] cargoData = resolveCargoId(profileRequest.getContactPositionDescription());
        Long idCargoContacto = ((Number) cargoData[0]).longValue();
        boolean existeCargo = (boolean) cargoData[1];

        // Paso 7: Registro del usuario y sus roles JWT
        Log.debug(K_3114, this, "registerUserAndRoles");
        Long userId = registerUserAndRoles(profileRequest.getUsername(), profileRequest.getEmail(),
                profileRequest.getPassword(), role, fechaCreacion);

        // Paso 8: Insertar empresa
        Log.debug(K_3114, this, "insertEmpresa");
        Long idEmpresaInsertado = insertEmpresa(userId, resolvedTipoPersonaEmpresa, resolvedIdentificacionEmpresa,
                resolvedDvEmpresa, resolvedSiglaEmpresa, resolvedNombreEmpresa, fechaCreacion);

        // Paso 9: Insertar contacto
        Log.debug(K_3114, this, "insertContacto");
        Long idContactoInsertado = insertContacto(userId, profileRequest.getContactIdentificationTypeId(),
                profileRequest.getContactIdentificationNumber(), profileRequest.getContactFirstName(),
                profileRequest.getContactSecondName(), profileRequest.getContactFirstLastName(),
                profileRequest.getContactSecondLastName(),
                fechaCreacion);

        // Paso 10: Relación empresa-contacto
        Log.debug(K_3114, this, "insertEmpresaContactoRelation");
        insertEmpresaContactoRelation(idContactoInsertado, idEmpresaInsertado);

        // Paso 11: Insertar cargo si no existe
        Log.debug(K_3114, this, "insertCargoIfNotExists");
        if (!existeCargo) {
            insertCargoIfNotExists(userId, profileRequest.getContactPositionDescription(), idEmpresaInsertado, idCargoContacto, fechaCreacion);
        }

        // Paso 12: Insertar contacto
        Log.debug(K_3114, this, "insertContactoDato");
        insertContactoDato(profileRequest.getContactThirdAdministrativeDivisionId(), profileRequest.getContactAddress(),
                profileRequest.getContactPhone(), profileRequest.getContactMobile(),
                idCargoContacto, idContactoInsertado, userId, fechaCreacion);

        // Crear respuesta exitosa
        GeneralValidation successResponse = new GeneralValidation();
        successResponse.setSuccess(true);  // Indicar que fue exitoso
        successResponse.setCode(MsgCode.MSG1555.getCode());
        successResponse.setMessage("Registration successful");
        successResponse.setDetail(MsgCode.MSG1555.getDetail());
        successResponse.setAction("'S");

        return ResponseEntity.ok(successResponse);
    }

    private void validateUserInput(String username, String password, String email,
                                   Long idUsuarioRol, Long idTipoIdentificacion,
                                   String identificacion, String primerNombre,
                                   String primerApellido) {

        Log.debug(K_3113, this);
        if (username == null || username.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0502.getCode());
        }
        if (password == null || password.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0504.getCode());
        }
        if (email == null || email.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0506.getCode());
        }
        if (idUsuarioRol == null || idUsuarioRol < 1 || idUsuarioRol > 999999) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0507.getCode());
        }
        if (idTipoIdentificacion == null || idTipoIdentificacion <= 0) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1142.getCode());
        }
        if (identificacion == null || identificacion.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1156.getCode());
        }
        if (primerNombre == null || primerNombre.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1130.getCode());
        }
        if (primerApellido == null || primerApellido.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1132.getCode());
        }
    }

    private String validateRoleAndCheckDuplicates(String username, String email, Long idUsuarioRol,
                                                  Long idTipoIdentificacion, String identificacion) {

        Log.debug(K_3113, this);

        if (userRepository.existsByUsername(username)) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0542.getCode());
        }
        if (userRepository.existsByEmail(email)) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0544.getCode());
        }
        if (t372eContactoRepository.existsByIdTipoIdentificacionAndIdentificacion(idTipoIdentificacion, identificacion)) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0518.getCode());
        }

        return registerJwtRepository.existNameRolById(idUsuarioRol);
    }

    private void validateEmpresaInfo(Long idTipoIdentificacionEmpresa,
                                     String identificacionEmpresa, String dvEmpresa,
                                     String nombreCompletoEmpresa) throws CustomException  {

        Log.debug(K_3113, this);
        if (idTipoIdentificacionEmpresa == null || idTipoIdentificacionEmpresa <= 0) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1142.getCode());
        }
        if (identificacionEmpresa == null || identificacionEmpresa.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1156.getCode());
        }
        if (dvEmpresa == null || dvEmpresa.trim().isEmpty() || !(dvEmpresa.matches("[0-9]+"))) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1131.getCode());
        }
        if (nombreCompletoEmpresa == null || nombreCompletoEmpresa.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR1129.getCode());
        }
        if (t330eEmpresaRepository.existsByIdTipoIdentificacionAndIdentificacion(idTipoIdentificacionEmpresa, identificacionEmpresa)) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0517.getCode());
        }
    }

    private Long[] resolveEmpresaData(Long idTipoIdentificacion) {

        Log.debug(K_3113, this);
        long tipoPersona = 1L;
        return new Long[]{tipoPersona, idTipoIdentificacion};
    }

    private Object[] resolveCargoId(String descripcionCargo) {
        Log.debug(K_3113, this);
        Long idCargoContacto = t338eCargoRepository.findByDescripcion(0L, descripcionCargo.toUpperCase());
        Log.debug(K_3113, this, "idCargoContacto " + idCargoContacto);

        if (idCargoContacto != null) {
            return new Object[]{idCargoContacto, true};
        } else {
            // Obtener el próximo ID disponible
            Long maxId = t338eCargoRepository.findMaxId();
            long newId = (maxId == null || maxId == 0) ? 1L : maxId + 1;
            return new Object[]{newId, false};
        }
    }

    private Long registerUserAndRoles(String username, String email, String password, String role, LocalDateTime fechaCreacion) throws Exception {

        Log.debug(K_3113, this);
        Long userId = registerUserService.registerUser(username, email, password, Collections.singleton(role));

        if (userId < 0) {
            if (userId == -542)
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0542.getCode());
            if (userId == -544)
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0544.getCode());
            if (userId == -546)
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0546.getCode());
            if (userId == -550)
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0550.getCode());
        }

        if (registerRolesService.countAllRoles() != 7L) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0520.getCode());
        }
        if (registerRolesService.countJwtRoles() != 7L) {
            if (registerRolesService.countJwtRoles() != 0L) {
                registerRolesService.deleteAllJwtRoles();
            }
            registerRolesService.migrateRolesToJwtSystem();
        }

        try {
            registerRolesService.migrateUserToJwtSystem(userId, fechaCreacion);
            registerRolesService.migrateUserRolesToJwtSystem(userId, fechaCreacion);
        } catch (Exception e) {
            Log.debug(K_3113, this, e);
            String messageCode;
            if (e.getMessage() != null && e.getMessage().contains("ERR")) {
                messageCode = e.getMessage();
            } else {
                messageCode = MsgCode.ERR0524.getCode();
            }
            throw new CustomException(e, false, MsgType.ERR.getRegister(), messageCode);
        }
        return userId;
    }

    private Long insertEmpresa(Long userId, Long idTipoIdentificacionEmpresa,
                               String identificacionEmpresa, String dvEmpresa, String siglaEmpresa,
                               String nombreCompletoEmpresa, LocalDateTime fechaCreacion) throws CustomException {

        Log.debug(K_3113, this);
        T330eEmpresaEntity tEmpresa = new T330eEmpresaEntity();
        tEmpresa.setId(0L);
        tEmpresa.setIdTipoIdentificacion(idTipoIdentificacionEmpresa);
        tEmpresa.setIdentificacion(identificacionEmpresa);
        tEmpresa.setDv(dvEmpresa);
        tEmpresa.setSigla(siglaEmpresa);
        tEmpresa.setNombreCompleto(nombreCompletoEmpresa);
        tEmpresa.setFechaCreacion(fechaCreacion);
        try {
            if (t330eEmpresaService.isValid(t330eEmpresaService.convertToUpperCase(tEmpresa), false)) {
                tEmpresa.setIdUsuarioCreacion(userId);
                T330eEmpresaEntity empresaGuardada = t330eEmpresaRepository.save(tEmpresa);
                return empresaGuardada.getId();
            }
        } catch (Exception e) {
            Log.debug(K_3113, this, e);
            String messageCode;
            if (e.getMessage() != null && e.getMessage().contains("ERR")) {
                messageCode = e.getMessage();
            } else {
                messageCode = MsgCode.ERR0527.getCode();
            }
            throw new CustomException(e, false, MsgType.ERR.getRegister(), messageCode);
        }
        return 0L;
    }

    private Long insertContacto(Long userId, Long idTipoIdentificacion, String identificacion,
                                String primerNombre, String segundoNombre, String primerApellido, String segundoApellido,
                                LocalDateTime fechaCreacion) throws CustomException {

        Log.debug(K_3113, this);
        T372eContactoEntity tContacto = new T372eContactoEntity();
        tContacto.setId(0L);
        tContacto.setIdTipoIdentificacion(idTipoIdentificacion);
        tContacto.setIdentificacion(identificacion);
        tContacto.setPrimerNombre(primerNombre);
        tContacto.setSegundoNombre(segundoNombre);
        tContacto.setPrimerApellido(primerApellido);
        tContacto.setSegundoApellido(segundoApellido);
        tContacto.setFechaCreacion(fechaCreacion);
        try {
            if (t372eContactoService.isValid(t372eContactoService.convertToUpperCase(tContacto), false)) {
                tContacto.setIdUsuarioCreacion(userId);
                tContacto.setId(userId);
                T372eContactoEntity contactoGuardado = t372eContactoRepository.save(tContacto);
                return contactoGuardado.getId();
            }
        } catch (Exception e) {
            Log.debug(K_3113, this, e);
            String messageCode;
            if (e.getMessage() != null && e.getMessage().contains("ERR")) {
                messageCode = e.getMessage();
            } else {
                messageCode = MsgCode.ERR0529.getCode();
            }
            throw new CustomException(e, false, MsgType.ERR.getRegister(), messageCode);
        }
        return 0L;
    }

    private void insertEmpresaContactoRelation(Long idContacto, Long idEmpresa) throws CustomException {

        Log.debug(K_3113, this);
        try {
            if (t330eEmpresaRepository.insertT374eEmpresaContacto(idContacto, idEmpresa) <= 0) {
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0531.getCode());
            }
        } catch (Exception e) {
            Log.debug(K_3113, this, e);
            String messageCode;
            if (e.getMessage() != null && e.getMessage().contains("ERR")) {
                messageCode = e.getMessage();
            } else {
                messageCode = MsgCode.ERR0531.getCode();
            }
            throw new CustomException(e, false, MsgType.ERR.getRegister(), messageCode);
        }
    }

    private void insertCargoIfNotExists(Long userId, String descripcionCargo,
                                        Long idEmpresa, Long idCargo, LocalDateTime fechaCreacion) throws CustomException {

        Log.debug(K_3113, this);
        T338eCargoEntity tCargo = new T338eCargoEntity();
        tCargo.setId(0L);
        tCargo.setCodigo(String.format("%04d", idCargo));
        tCargo.setDescripcion(descripcionCargo.trim().toUpperCase());
        tCargo.setIdEmpresa(idEmpresa);
        tCargo.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
        tCargo.setFechaCreacion(fechaCreacion);
        try {
            if (t338eCargoService.isValid(t338eCargoService.convertToUpperCase(tCargo), false)) {
                tCargo.setId(idCargo);
                tCargo.setIdUsuarioCreacion(userId);
                t338eCargoRepository.save(tCargo);
            }
        } catch (Exception e) {

            Log.debug(K_3113, this, e);
            String messageCode;
            if (e.getMessage() != null && e.getMessage().contains("ERR")) {
                messageCode = e.getMessage();
            } else {
                messageCode = MsgCode.ERR0533.getCode();
            }
            throw new CustomException(e, false, MsgType.ERR.getRegister(), messageCode);
        }
    }

    private void insertContactoDato(Long idMunicipio, String direccion, String telefono, String celular,
                                Long idCargo, Long idContacto, Long userId, LocalDateTime fechaCreacion) throws CustomException {

        Log.debug(K_3113, this);
        T376eContactoDatosEntity tContacto = new T376eContactoDatosEntity();
        tContacto.setId(0L);
        tContacto.setIdMunicipio(idMunicipio);
        tContacto.setDireccion(direccion);
        tContacto.setTelefono(telefono);
        tContacto.setCelular(celular);
        tContacto.setIdCargo(idCargo);
        tContacto.setIdContacto(idContacto);
        tContacto.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
        tContacto.setFechaCreacion(fechaCreacion);
        try {
            if (t376eContactoDatosService.isValid(t376eContactoDatosService.convertToUpperCase(tContacto), false)) {
                System.out.println(tContacto.getIdCargo());
                tContacto.setIdUsuarioCreacion(userId);
                tContacto.setIdCargo(idCargo);
                t376eContactoDatosRepository.save(tContacto);
            }
        } catch (Exception e) {

            Log.debug(K_3113, this, e);
            Log.debug(K_3113, this, e);
            throw new CustomException(e, false, MsgType.ERR.getRegister(),
                    e.getMessage() != null && e.getMessage().startsWith("ERR") ? e.getMessage() : MsgCode.ERR0532.getCode());
        }
    }
}