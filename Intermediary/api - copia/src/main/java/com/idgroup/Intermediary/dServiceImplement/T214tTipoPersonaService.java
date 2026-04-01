package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T214tTipoPersonaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T214tTipoPersonaRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.util.List;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;

@Service
public class T214tTipoPersonaService extends BaseEntityServiceImpl<T214tTipoPersonaEntity, Long, T214tTipoPersonaRepository> {

    @Override
    public List<T214tTipoPersonaEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public List<T214tTipoPersonaEntity> findAll() {
        return repository.findAll(Sort.by("descripcion").ascending());
    }

    @Override
    public T214tTipoPersonaEntity convertToUpperCase(T214tTipoPersonaEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T214tTipoPersonaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T214tTipoPersonaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T214tTipoPersonaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T214tTipoPersonaEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T214tTipoPersonaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        if (repository.existsByIdNotAndCodigo(t.getId(), t.getCodigo())) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.existsByIdNotAndDescripcion(t.getId(), t.getDescripcion())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
    }
}
