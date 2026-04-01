package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T536eProductoDocumentoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T536eProductoDocumentoRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserSecurityUtils;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.EntityUtils;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;
import static com.idgroup.Intermediary.zConstants.Constants.K_ESTADO_REGISTRO_ACTIVO;

@Service
public class T536eProductoDocumentoService
        extends BaseEntityServiceImpl<T536eProductoDocumentoEntity, Long, T536eProductoDocumentoRepository> {

    @Override
    public List<T536eProductoDocumentoEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T536eProductoDocumentoEntity convertToUpperCase(T536eProductoDocumentoEntity t) {

        return t;
    }

    @Override
    protected void setIdToZero(T536eProductoDocumentoEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T536eProductoDocumentoEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T536eProductoDocumentoEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T536eProductoDocumentoEntity t)  {

    }

    @Override
    public void validateEntitySpecific(T536eProductoDocumentoEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        String hash = EntityUtils.generateSha256HashFromContent(t.getBase64());
        t.setHash(hash);
        if (t.getId() > 0) {
            T536eProductoDocumentoEntity entidadDb = repository.findById(t.getId())
                    .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
            if (EntityUtils.areEntitiesEqual(t, entidadDb)) {
                throw new Exception(MsgCode.ERR1141.getCode());
            }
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
        if (repository.existsByHashAndIdEmpresaAndIdProductoFichaAndIdNot(
                hash,
                t.getIdEmpresa(),
                t.getIdProductoFicha(),
                t.getId())) {
            throw new Exception(MsgCode.ERR1230.getCode());
        }
        if (t.getNombre() == null) {
            throw new Exception(MsgCode.ERR1238.getCode());
        }
        Long tipoArchivoId = repository.findByExtension(t.getExtension().toUpperCase());
        if (tipoArchivoId == null || tipoArchivoId == 0L) {
            throw new Exception(MsgCode.ERR1239.getCode());
        }
        t.setIdTipoArchivo(tipoArchivoId);
    }
}
