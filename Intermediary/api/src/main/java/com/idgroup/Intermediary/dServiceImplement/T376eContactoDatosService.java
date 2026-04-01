package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T376eContactoDatosEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T376eContactoDatosRepository;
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
public class T376eContactoDatosService extends BaseEntityServiceImpl<T376eContactoDatosEntity, Long, T376eContactoDatosRepository> {

    @Override
    public List<T376eContactoDatosEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T376eContactoDatosEntity convertToUpperCase(T376eContactoDatosEntity t) {

        if (t.getDireccion() != null) t.setDireccion(t.getDireccion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T376eContactoDatosEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T376eContactoDatosEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T376eContactoDatosEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T376eContactoDatosEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T376eContactoDatosEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (!isNewEntity(t.getId())) {
            T376eContactoDatosEntity entidadDb = repository.findById(t.getId())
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
        if (!Objects.equals(t.getCelular(), "NO REGISTRA")) {
            if (repository.existsByIdNotAndCelular(t.getId(), t.getCelular())) {
                throw new Exception(MsgCode.ERR1144.getCode());
            }
        }
        if (repository.existsByIdNotAndIdContactoAndIdCargo(t.getId(), t.getIdContacto(), t.getIdCargo())) {
            throw new Exception(MsgCode.ERR1145.getCode());
        }
    }
}
