package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T372eContactoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T372eContactoRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserSecurityUtils;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Service
public class T372eContactoService extends BaseEntityServiceImpl<T372eContactoEntity, Long, T372eContactoRepository> {

    @Override
    public List<T372eContactoEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T372eContactoEntity convertToUpperCase(T372eContactoEntity t) {

        if (t.getPrimerNombre() != null) t.setPrimerNombre(t.getPrimerNombre().trim().toUpperCase());
        if (t.getSegundoNombre() != null) t.setSegundoNombre(t.getSegundoNombre().trim().toUpperCase());
        if (t.getPrimerApellido() != null) t.setPrimerApellido(t.getPrimerApellido().trim().toUpperCase());
        if (t.getSegundoApellido() != null) t.setSegundoApellido(t.getSegundoApellido().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T372eContactoEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T372eContactoEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T372eContactoEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T372eContactoEntity t)  {

    }

    @Override
    protected void validateEntitySpecific(T372eContactoEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T372eContactoEntity entidadDb = repository.findById(t.getId())
                    .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
            t.setIdEstadoRegistro(entidadDb.getIdEstadoRegistro());
            t.setIdUsuarioCreacion(entidadDb.getIdUsuarioCreacion());
            t.setFechaCreacion(entidadDb.getFechaCreacion());
            t.setIdUsuarioModificacion(userId);
            t.setFechaModificacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
        } else {
            t.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
            t.setIdUsuarioCreacion(userId);
            t.setFechaCreacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
        }
        // Obtener los tipos NATURALES permitidos
        List<Long> tiposPermitidosNaturales = repository.findByTipoIdentificacionContacto(K_PNATURAL);
        // Verificar si el idTipoIdentificacion NO está en la lista de tipos NATURALES permitidos
        if (!tiposPermitidosNaturales.contains(t.getIdTipoIdentificacion())) {
            // Obtener los tipos JURIDICOS permitidos
            List<Long> tiposPermitidosJuridicos = repository.findByTipoIdentificacionContacto(K_PJURIDICO);
            // Verificar si el idTipoIdentificacion NO está en la lista de tipos JURIDICOS permitidos
            if (!tiposPermitidosJuridicos.contains(t.getIdTipoIdentificacion())) {
                throw new Exception(MsgCode.ERR1142.getCode());
            }
        }
        if (repository.existsByIdNotAndIdTipoIdentificacionAndIdentificacion(t.getId(), t.getIdTipoIdentificacion(), t.getIdentificacion())) {
            throw new Exception(MsgCode.ERR1117.getCode());
        }
        if (t.getPrimerNombre() == null || t.getPrimerNombre().trim().isEmpty() || t.getPrimerApellido() == null || t.getPrimerApellido().trim().isEmpty()) {
            throw new Exception(MsgCode.ERR1130.getCode());
        }
    }
}
