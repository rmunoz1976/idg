package com.idgroup.Intermediary.pRegister.dRegisterService;

import com.idgroup.Intermediary.aEntity.T338eCargoEntity;
import com.idgroup.Intermediary.dServiceImplement.T338eCargoService;
import com.idgroup.Intermediary.eRepository.T330eEmpresaRepository;
import com.idgroup.Intermediary.eRepository.T338eCargoRepository;
import com.idgroup.Intermediary.eRepository.T372eContactoRepository;
import com.idgroup.Intermediary.pRegister.eRegisterRepository.UpdateProfileRepository;
import com.idgroup.Intermediary.pUserProfile.UserProfileDTO;
import com.idgroup.Intermediary.pUserProfile.UserProfileService;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.UserEntity;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.UserRepository;
import com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse.ProfileRequest;
import com.idgroup.Intermediary.zValidation.CustomException;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.K_3113;
import static com.idgroup.Intermediary.zConstants.Constants.K_ESTADO_REGISTRO_ACTIVO;

@Service
public class UpdateProfileService {

    @Autowired
    UpdateProfileRepository updateProfileRepository;

    @Autowired
    UserRepository userRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    T372eContactoRepository t372eContactoRepository;

    @Autowired
    T338eCargoRepository t338eCargoRepository;

    @Autowired
    T330eEmpresaRepository t330eEmpresaRepository;

    @Autowired
    T338eCargoService t338eCargoService;

    @Autowired
    private UserProfileService userProfileService;

    public ResponseEntity<GeneralValidation> updateProfile(
            ProfileRequest profileRequest) throws Exception {

        // Paso 1. Validar entradas básicas
        validateUpdateProfile(profileRequest.getUserId(), profileRequest.getUsername(),
                profileRequest.getEmail(), profileRequest.getRolId(),
                profileRequest.getContactIdentificationTypeId(), profileRequest.getContactIdentificationNumber(),
                profileRequest.getContactFirstName(), profileRequest.getContactSecondName());

        // Paso 2. Buscar los datos para luego comparar y validar cambios
        List<UserProfileDTO> profiles = userProfileService.findUserProfileById(profileRequest.getUserId());
        UserProfileDTO profile = profiles.get(0);

        if (!hasChanges(profile, profileRequest.getUsername(), profileRequest.getPassword(),
                profileRequest.getEmail(),
                profileRequest.getContactIdentificationTypeId(), profileRequest.getContactIdentificationNumber(),
                profileRequest.getContactFirstName(), profileRequest.getContactSecondName(),
                profileRequest.getContactFirstLastName(), profileRequest.getContactSecondLastName(),
                profileRequest.getCompanyPersonTypeId(), profileRequest.getCompanyIdentificationTypeId(),
                profileRequest.getCompanyIdentificationNumber(), profileRequest.getCompanyVerificationDigit(),
                profileRequest.getCompanyFullName(), profileRequest.getCompanyAcronym(),
                profileRequest.getContactThirdAdministrativeDivisionId(), profileRequest.getContactAddress(),
                profileRequest.getContactPhone(), profileRequest.getContactMobile(),
                profileRequest.getContactPositionDescription() )) {
            // No hay cambios, puedes devolver una respuesta indicando que no se necesita actualizar
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0570.getCode());
        }

        // Crear respuesta exitosa
        GeneralValidation successResponse = new GeneralValidation();
        successResponse.setSuccess(true);  // Indicar que fue exitoso
        successResponse.setCode(MsgCode.MSG1555.getCode());
        successResponse.setMessage("Registration successful");
        successResponse.setDetail(MsgCode.MSG1555.getDetail());
        successResponse.setAction("'S");

        return ResponseEntity.ok(successResponse);
    }

    private void validateUpdateProfile(Long idUser, String username, String email, Long idUsuarioRol,
                                       Long idTipoIdentificacion, String identificacion,
                                       String primerNombre, String primerApellido) {

        Log.debug(K_3113, this);

        // Convertir valores String a mayúsculas
        username = username != null ? username.toUpperCase() : null;
        email = email != null ? email.toUpperCase() : null;
        identificacion = identificacion != null ? identificacion.toUpperCase() : null;
        primerNombre = primerNombre != null ? primerNombre.toUpperCase() : null;
        primerApellido = primerApellido != null ? primerApellido.toUpperCase() : null;

        if (username == null || username.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0502.getCode());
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

    private boolean hasChanges(UserProfileDTO profile,
                               String username, String password, String email,
                               Long idTipoIdentificacion, String identificacion,
                               String primerNombre, String segundoNombre,
                               String primerApellido, String segundoApellido,
                               Long idTipoPersonaEmpresa, Long idTipoIdentificacionEmpresa, String identificacionEmpresa,
                               String dvEmpresa, String nombreCompletoEmpresa, String siglaEmpresa,
                               Long idMunicipioContacto, String direccionContacto,
                               String telefonoContacto, String celularContacto,
                               String descripcionCargo) throws Exception {

        // USUARIO
        if (username == null || username.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0502.getCode());
        }
        if (password == null || password.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0504.getCode());
        }
        if (email == null || email.trim().isEmpty()) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0506.getCode());
        }

        // CONTACTO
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

        // EMPRESA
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

        direccionContacto = (direccionContacto == null || direccionContacto.trim().isEmpty()) ? "NO REGISTRA" : direccionContacto;
        telefonoContacto = (telefonoContacto == null || telefonoContacto.trim().isEmpty()) ? "NO REGISTRA" : telefonoContacto;
        celularContacto = (celularContacto == null || celularContacto.trim().isEmpty()) ? "NO REGISTRA" : celularContacto;
        descripcionCargo = (descripcionCargo == null || descripcionCargo.trim().isEmpty()) ? "NO REGISTRA" : descripcionCargo;
        if (idMunicipioContacto == null || idMunicipioContacto <= 0) {
            Log.debug(K_3113, this);
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0510.getCode());
        }

        // USUARIO
        boolean usernameChanged = !Objects.equals(profile.getUsername(), username);
        boolean emailChanged = !Objects.equals(profile.getEmail(), email);

        if (usernameChanged && userRepository.existsByUsername(username)) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0542.getCode());
        }

        if (emailChanged && userRepository.existsByEmail(email)) {
            throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0544.getCode());
        }

        //INICIO DE UPDATE
        LocalDateTime fechaModificacion = LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2)));

        if (usernameChanged || emailChanged) {

            UserEntity user = new UserEntity(username, email, passwordEncoder.encode(password));

            updateProfileRepository.updateProfileJwtUsuario(
                    profile.getUserId(),
                    usernameChanged ? username : null,
                    emailChanged ? email : null,
                    profile.getUserId(),
                    fechaModificacion
            );

            updateProfileRepository.updateProfileUsuario(
                    profile.getUserId(),
                    usernameChanged ? username : null,
                    emailChanged ? email : null
            );
        }

        // CONTACTO
        if (!Objects.equals(profile.getContactIdentificationTypeId(), idTipoIdentificacion) ||
                !Objects.equals(profile.getContactIdentificationNumber(), identificacion)) {
            if (t372eContactoRepository.existsByIdTipoIdentificacionAndIdentificacion(idTipoIdentificacion, identificacion)) {
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0518.getCode());
            }
        }

        boolean identificacionChanged = !Objects.equals(profile.getContactIdentificationTypeId(), idTipoIdentificacion) ||
                !Objects.equals(profile.getContactIdentificationNumber(), identificacion);

        boolean nombresChanged = !Objects.equals(profile.getContactFirstName(), primerNombre) ||
                !Objects.equals(profile.getContactSecondName(), segundoNombre) ||
                !Objects.equals(profile.getContactFirstLastName(), primerApellido) ||
                !Objects.equals(profile.getContactSecondLastName(), segundoApellido);

        if (identificacionChanged) {
            if (t372eContactoRepository.existsByIdTipoIdentificacionAndIdentificacion(
                    idTipoIdentificacion, identificacion)) {
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0518.getCode());
            }
        }

        if (identificacionChanged || nombresChanged) {
            updateProfileRepository.updateProfileContacto(
                    profile.getUserId(),
                    identificacionChanged ? idTipoIdentificacion : null,
                    identificacionChanged ? identificacion : null,
                    nombresChanged ? primerNombre : null,
                    nombresChanged ? segundoNombre : null,
                    nombresChanged ? primerApellido : null,
                    nombresChanged ? segundoApellido : null,
                    profile.getUserId(),
                    fechaModificacion
            );
        }

        // EMPRESA
        boolean datosEmpresaChanged = !Objects.equals(profile.getCompanyIdentificationTypeId(), idTipoIdentificacionEmpresa) ||
                !Objects.equals(profile.getCompanyIdentificationNumber(), identificacionEmpresa) ||
                !Objects.equals(profile.getCompanyVerificationDigit(), dvEmpresa) ||
                !Objects.equals(profile.getCompanyFullName(), nombreCompletoEmpresa) ||
                !Objects.equals(profile.getCompanyAcronym(), siglaEmpresa);

        if (datosEmpresaChanged && (!Objects.equals(profile.getCompanyIdentificationTypeId(), idTipoIdentificacionEmpresa) ||
                !Objects.equals(profile.getCompanyIdentificationNumber(), identificacionEmpresa))) {
            if (t330eEmpresaRepository.existsByIdTipoIdentificacionAndIdentificacion(

                    idTipoIdentificacionEmpresa, identificacionEmpresa)) {
                throw new CustomException(null, false, MsgType.ERR.getRegister(), MsgCode.ERR0518.getCode());
            }
        }

        if (datosEmpresaChanged) {
            updateProfileRepository.updateProfileEmpresa(
                    profile.getCompanyId(),
                    idTipoIdentificacionEmpresa,
                    identificacionEmpresa,
                    dvEmpresa,
                    nombreCompletoEmpresa,
                    siglaEmpresa,
                    profile.getUserId(),
                    fechaModificacion
            );
        }

        boolean cargoChanged = !Objects.equals(profile.getContactPositionDescription(), descripcionCargo);

        Object[] cargoData = validarCargoId(profile.getCompanyId(), descripcionCargo);
        Long idCargoContacto = ((Number) cargoData[0]).longValue();
        boolean existeCargo = (boolean) cargoData[1];

        if (!existeCargo) {
            insertCargo(profile.getUserId(), descripcionCargo, profile.getCompanyId(), idCargoContacto,
                    fechaModificacion);
        }

        boolean contactoChanged = !Objects.equals(profile.getContactThirdAdministrativeDivisionId(), idMunicipioContacto) ||
                !Objects.equals(profile.getContactAddress(), direccionContacto) ||
                !Objects.equals(profile.getContactPhone(), telefonoContacto) ||
                !Objects.equals(profile.getContactMobile(), celularContacto);

        if (contactoChanged) {
            updateProfileRepository.updateProfileContactoDatos(
                    profile.getUserId(),
                    idMunicipioContacto,
                    direccionContacto,
                    telefonoContacto,
                    celularContacto,
                    cargoChanged ? idCargoContacto : null,
                    profile.getUserId(),
                    fechaModificacion
            );
        }

        // Si llegamos aquí, no hay cambios
        return true;
    }

    private Object[] validarCargoId(Long idEmpresa, String descripcionCargo) {
        Log.debug(K_3113, this);
        Long idCargoContacto = t338eCargoRepository.findByDescripcion(idEmpresa, descripcionCargo.toUpperCase());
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

    private void insertCargo(Long userId, String descripcionCargo,
                             Long idEmpresa, Long idCargo, LocalDateTime fechaCreacion)  {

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
}