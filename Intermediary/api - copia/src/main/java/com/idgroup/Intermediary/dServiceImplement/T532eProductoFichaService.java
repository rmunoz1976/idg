package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T532eProductoFichaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T532eProductoFichaRepository;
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
public class T532eProductoFichaService extends BaseEntityServiceImpl<T532eProductoFichaEntity, Long, T532eProductoFichaRepository> {

    @Override
    public List<T532eProductoFichaEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T532eProductoFichaEntity convertToUpperCase(T532eProductoFichaEntity t) {
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T532eProductoFichaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T532eProductoFichaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T532eProductoFichaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T532eProductoFichaEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T532eProductoFichaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T532eProductoFichaEntity entidadDb = repository.findById(t.getId())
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

        if (repository.existsByIdNotAndIdEmpresaAndDescripcion(t.getId(), t.getIdEmpresa(), t.getDescripcion())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
        if (repository.existsByIdNotAndIdEmpresaAndIdProductoAndIdTipoEmpaqueAndIdUmDimension(t.getId(), t.getIdEmpresa(), t.getIdProducto(),
                t.getIdTipoEmpaque(), t.getIdUmDimension())) {
            throw new Exception(MsgCode.ERR1126.getCode());
        }
    }
}
