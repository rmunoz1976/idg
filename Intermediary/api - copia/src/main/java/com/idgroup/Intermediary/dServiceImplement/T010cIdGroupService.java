package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T010cIdGroupEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T010cIdGroupRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.stereotype.Service;

import java.util.List;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;

@Service
public class T010cIdGroupService extends BaseEntityServiceImpl<T010cIdGroupEntity, Long, T010cIdGroupRepository> {

    @Override
    public List<T010cIdGroupEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T010cIdGroupEntity convertToUpperCase(T010cIdGroupEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getNombreCorto() != null) t.setNombreCorto(t.getNombreCorto().trim().toUpperCase());
        if (t.getNombreLargo() != null) t.setNombreLargo(t.getNombreLargo().trim().toUpperCase());
        if (t.getSigla() != null) t.setSigla(t.getSigla().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T010cIdGroupEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T010cIdGroupEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T010cIdGroupEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T010cIdGroupEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T010cIdGroupEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        if (repository.existsByIdNotAndCodigo(t.getId(), t.getCodigo())) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.existsByIdNotAndNit(t.getId(), t.getNit())) {
            throw new Exception(MsgCode.ERR1102.getCode());
        }
        if (repository.existsByIdNotAndNombreCorto(t.getId(), t.getNombreCorto())) {
            throw new Exception(MsgCode.ERR1103.getCode());
        }
        if (repository.existsByIdNotAndNombreLargo(t.getId(), t.getNombreLargo())) {
            throw new Exception(MsgCode.ERR1104.getCode());
        }
        if (repository.existsByIdNotAndSigla(t.getId(), t.getSigla())) {
            throw new Exception(MsgCode.ERR1105.getCode());
        }
    }
}
