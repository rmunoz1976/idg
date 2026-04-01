package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T352eColorEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T352eColorRepository;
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
public class T352eColorService extends BaseEntityServiceImpl<T352eColorEntity, Long, T352eColorRepository> {

    @Override
    public List<T352eColorEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T352eColorEntity convertToUpperCase(T352eColorEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T352eColorEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T352eColorEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T352eColorEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T352eColorEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T352eColorEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T352eColorEntity entidadDb = repository.findById(t.getId())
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
        if (repository.existsByIdNotAndIdEmpresaAndCodigo(t.getId(), t.getIdEmpresa(), t.getCodigo())) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.existsByIdNotAndIdEmpresaAndDescripcion(t.getId(), t.getIdEmpresa(), t.getDescripcion())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }

        //if (repository.exis0tsByIdEmpresaAndRojoAndVerdeAndAzul(t.getIdEmpresa(), t.getRojo(), t.getVerde(), t.getAzul())) {
        //    throw new Exception(MsgCode.ERR1116.getCode());
        //}

        if (repository.existsByIdNotAndIdEmpresaAndRojoAndVerdeAndAzul(
                t.getId(),
                t.getIdEmpresa(),
                t.getRojo(),
                t.getVerde(),
                t.getAzul())) {
            throw new Exception(MsgCode.ERR1116.getCode());
        }

    }
}
