package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T346eUnidadMedidaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T346eUnidadMedidaRepository;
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
public class T346eUnidadMedidaService extends BaseEntityServiceImpl<T346eUnidadMedidaEntity, Long, T346eUnidadMedidaRepository> {

    @Override
    public List<T346eUnidadMedidaEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T346eUnidadMedidaEntity convertToUpperCase(T346eUnidadMedidaEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T346eUnidadMedidaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T346eUnidadMedidaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T346eUnidadMedidaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T346eUnidadMedidaEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T346eUnidadMedidaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T346eUnidadMedidaEntity entidadDb = repository.findById(t.getId())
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
        if (repository.existsByIdNotAndIdEmpresaAndSimbolo(t.getId(), t.getIdEmpresa(), t.getSimbolo())) {
            throw new Exception(MsgCode.ERR1107.getCode());
        }
        if (t.getUnidadPrincipal() == 1) {
            if (repository.existsByIdNotAndIdEmpresaAndUnidadPrincipalAndIdMagnitudMedida(t.getId(), t.getIdEmpresa(), t.getUnidadPrincipal(), t.getIdMagnitudMedida())) {
                throw new Exception(MsgCode.ERR1108.getCode());
            }
        } else {
            if (t.getUnidadPrincipal() != 0) {
                throw new Exception(MsgCode.ERR1109.getCode());
            }
        }
    }
}
