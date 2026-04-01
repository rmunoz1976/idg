package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T384eParametroListaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T384eParametroListaRepository;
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
public class T384eParametroListaService extends BaseEntityServiceImpl<T384eParametroListaEntity, Long, T384eParametroListaRepository> {

    @Override
    public List<T384eParametroListaEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T384eParametroListaEntity convertToUpperCase(T384eParametroListaEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        if (t.getReferencia() != null) t.setReferencia(t.getReferencia().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T384eParametroListaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T384eParametroListaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T384eParametroListaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T384eParametroListaEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T384eParametroListaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T384eParametroListaEntity entidadDb = repository.findById(t.getId())
                    .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
            t.setIdEstadoRegistro(entidadDb.getIdEstadoRegistro());
            t.setIdUsuarioCreacion(entidadDb.getIdUsuarioCreacion());
            t.setFechaCreacion(entidadDb.getFechaCreacion());
            t.setIdUsuarioModificacion(userId);
            t.setFechaModificacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
            validacionFechaFinal(t);
        } else {
            t.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
            t.setIdUsuarioCreacion(userId);
            t.setFechaCreacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
        }
        if (repository.countByOrden(t.getId(), t.getIdEmpresa(), t.getIdParametroTipo(), t.getOrden()) != 0) {
            throw new Exception(MsgCode.ERR1120.getCode());
        }
        if (repository.countByCodigo(t.getId(), t.getIdEmpresa(), t.getIdParametroTipo(), t.getCodigo()) != 0) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.countByDescripcion(t.getId(), t.getIdEmpresa(), t.getIdParametroTipo(), t.getDescripcion()) != 0) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
        if (repository.countByReferencia(t.getId(), t.getIdEmpresa(), t.getIdParametroTipo(), t.getReferencia()) != 0) {
            throw new Exception(MsgCode.ERR1121.getCode());
        }
        if ((t.getValorAlfanumerico() + t.getValorBooleano() + t.getValorNumerico()) == 0) {
            throw new Exception(MsgCode.ERR1122.getCode());
        } else if (t.getValorAlfanumerico() + t.getValorBooleano() + t.getValorNumerico() != 1) {
            throw new Exception(MsgCode.ERR1123.getCode());
        }
    }

    public boolean validacionFechaFinal(T384eParametroListaEntity t) {

        T384eParametroListaEntity entidadDb = repository.findById(t.getId())
                .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
        entidadDb.setFechaFinal(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
        entidadDb.setIdEstadoRegistro(K_ESTADO_REGISTRO_INACTIVO);
        repository.save(entidadDb);
        return true;
    }
}
