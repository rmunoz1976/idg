package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T382eParametroTipoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T382eParametroTipoRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserSecurityUtils;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;
import static com.idgroup.Intermediary.zConstants.Constants.K_ESTADO_REGISTRO_ACTIVO;

@Service
public class T382eParametroTipoService extends BaseEntityServiceImpl<T382eParametroTipoEntity, Long, T382eParametroTipoRepository> {

    @Override
    public List<T382eParametroTipoEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T382eParametroTipoEntity convertToUpperCase(T382eParametroTipoEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        if (t.getTipo() != null) t.setTipo(t.getTipo().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T382eParametroTipoEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T382eParametroTipoEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T382eParametroTipoEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T382eParametroTipoEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T382eParametroTipoEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T382eParametroTipoEntity entidadDb = repository.findById(t.getId())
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
        if (repository.countByCodigo(t.getId(), t.getIdEmpresa(), t.getCodigo()) != 0) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.countByDescripcion(t.getId(), t.getIdEmpresa(), t.getDescripcion()) != 0) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
    }
}
