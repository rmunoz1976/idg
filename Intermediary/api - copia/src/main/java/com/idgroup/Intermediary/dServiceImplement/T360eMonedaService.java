package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T360eMonedaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T360eMonedaRepository;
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
public class T360eMonedaService extends BaseEntityServiceImpl<T360eMonedaEntity, Long, T360eMonedaRepository> {

    @Override
    public List<T360eMonedaEntity> findByIdEmpresa(Long idEmpresa) {
        if (idEmpresa == 0L) {
            return repository.findAll();
        } else {
            return repository.findByIdEmpresa(idEmpresa);
        }
    }

    @Override
    public T360eMonedaEntity convertToUpperCase(T360eMonedaEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getCodigoIso4217() != null) t.setCodigoIso4217(t.getCodigoIso4217().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        if (t.getPosicion() != null) t.setPosicion(t.getPosicion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T360eMonedaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T360eMonedaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T360eMonedaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T360eMonedaEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T360eMonedaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T360eMonedaEntity entidadDb = repository.findById(t.getId())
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
    }
}
