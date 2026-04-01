package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T190tTipoArchivoEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T190tTipoArchivoRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.stereotype.Service;

import java.util.List;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;

@Service
public class T190tTipoArchivoService extends BaseEntityServiceImpl<T190tTipoArchivoEntity, Long, T190tTipoArchivoRepository> {

    @Override
    public List<T190tTipoArchivoEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T190tTipoArchivoEntity convertToUpperCase(T190tTipoArchivoEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T190tTipoArchivoEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T190tTipoArchivoEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T190tTipoArchivoEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T190tTipoArchivoEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T190tTipoArchivoEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        if (repository.existsByIdNotAndCodigo(t.getId(), t.getCodigo())) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.existsByIdNotAndDescripcion(t.getId(), t.getDescripcion())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
        if (repository.existsByIdNotAndExtension(t.getId(), t.getExtension())) {
            throw new Exception(MsgCode.ERR1115.getCode());
        }
    }
}
