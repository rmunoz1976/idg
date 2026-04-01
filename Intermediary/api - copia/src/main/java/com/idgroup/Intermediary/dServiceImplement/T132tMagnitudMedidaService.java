package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T132tMagnitudMedidaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T132tMagnitudMedidaRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.stereotype.Service;

import java.util.List;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;

@Service
public class T132tMagnitudMedidaService extends BaseEntityServiceImpl<T132tMagnitudMedidaEntity, Long, T132tMagnitudMedidaRepository> {

    @Override
    public List<T132tMagnitudMedidaEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T132tMagnitudMedidaEntity convertToUpperCase(T132tMagnitudMedidaEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcionEs() != null) t.setDescripcionEs(t.getDescripcionEs().trim().toUpperCase());
        if (t.getDescripcionEn() != null) t.setDescripcionEn(t.getDescripcionEn().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T132tMagnitudMedidaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T132tMagnitudMedidaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T132tMagnitudMedidaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T132tMagnitudMedidaEntity t)  {

    }

    @Override
    protected void validateEntitySpecific(T132tMagnitudMedidaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        if (repository.existsByIdNotAndCodigo(t.getId(), t.getCodigo())) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.existsByIdNotAndDescripcionEs(t.getId(), t.getDescripcionEs())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
        if (repository.existsByIdNotAndDescripcionEn(t.getId(), t.getDescripcionEn())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
    }
}
