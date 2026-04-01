package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T333eEmpresaDocumentoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T333eEmpresaDocumentoRepository;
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
public class T333eEmpresaDocumentoService
        extends BaseEntityServiceImpl<T333eEmpresaDocumentoEntity, Long, T333eEmpresaDocumentoRepository> {

    @Override
    public List<T333eEmpresaDocumentoEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T333eEmpresaDocumentoEntity convertToUpperCase(T333eEmpresaDocumentoEntity t) {

        return t;
    }

    @Override
    protected void setIdToZero(T333eEmpresaDocumentoEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T333eEmpresaDocumentoEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T333eEmpresaDocumentoEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T333eEmpresaDocumentoEntity t) {

    }

    @Override
    public void validateEntitySpecific(T333eEmpresaDocumentoEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        String hash = EntityUtils.generateSha256HashFromContent(t.getBase64());
        t.setHash(hash);
        if (t.getId() > 0) {
            T333eEmpresaDocumentoEntity entidadDb = repository.findById(t.getId())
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
        if (repository.existsByHashAndIdEmpresaAndIdNot(
                hash,
                t.getIdEmpresa(),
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