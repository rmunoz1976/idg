package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T528eProductoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T528eProductoRepository;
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
public class T528eProductoService extends BaseEntityServiceImpl<T528eProductoEntity, Long, T528eProductoRepository> {

    @Override
    public List<T528eProductoEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T528eProductoEntity convertToUpperCase(T528eProductoEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getNombreCorto() != null) t.setNombreCorto(t.getNombreCorto().trim().toUpperCase());
        if (t.getNombreLargo() != null) t.setNombreLargo(t.getNombreLargo().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T528eProductoEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T528eProductoEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T528eProductoEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T528eProductoEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T528eProductoEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T528eProductoEntity entidadDb = repository.findById(t.getId())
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
        if (repository.existsByIdNotAndIdEmpresaAndNombreCorto(t.getId(), t.getIdEmpresa(), t.getNombreCorto())) {
            throw new Exception(MsgCode.ERR1103.getCode());
        }
        if (repository.existsByIdNotAndIdEmpresaAndNombreLargo(t.getId(), t.getIdEmpresa(), t.getNombreLargo())) {
            throw new Exception(MsgCode.ERR1104.getCode());
        }
    }
}
