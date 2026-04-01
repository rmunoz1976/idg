package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T216tTipoIdentificacionEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T216tTipoIdentificacionRepository;
import com.idgroup.Intermediary.pRegister.aRegisterDTO.RegisterTipoIdentificacionDTO;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

import static com.idgroup.Intermediary.zConstants.Constants.K_2090;

@Service
public class T216tTipoIdentificacionService extends BaseEntityServiceImpl<T216tTipoIdentificacionEntity, Long, T216tTipoIdentificacionRepository> {

    @Autowired
    private T216tTipoIdentificacionRepository t216tTipoIdentificacionRepository;

    @Override
    public List<T216tTipoIdentificacionEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    public List<RegisterTipoIdentificacionDTO> findAllTipoIdentificacionRegisterByIdParam(int searchTerm) {
        List<Object[]> results = t216tTipoIdentificacionRepository.findAllTipoIdentificacionRegisterByIdParam(searchTerm);

        System.out.println("Datos del repositorio:" + searchTerm);
        results.forEach(arr -> System.out.println(Arrays.toString(arr)));

        return results.stream()
                .map(this::mapToRegisterTipoIdentificacionDTO)
                .collect(Collectors.toList());
    }

    public List<RegisterTipoIdentificacionDTO> findAllTipoIdentificacionByIdTipoPersonaParam(int searchTerm) {
        List<Object[]> results = t216tTipoIdentificacionRepository.findAllTipoIdentificacionByIdTipoPersonaParam(searchTerm);
        return results.stream()
                .map(this::mapToRegisterTipoIdentificacionDTO)
                .collect(Collectors.toList());
    }

    private RegisterTipoIdentificacionDTO mapToRegisterTipoIdentificacionDTO(Object[] row) {
        return new RegisterTipoIdentificacionDTO(
                row[0] != null ? ((Number) row[0]).longValue() : 0L,
                row[1] != null ? (String) row[1] : null,
                row[2] != null ? (String) row[2] : null,
                row[3] != null ? ((Number) row[3]).intValue() : 0
        );
    }


    @Override
    public T216tTipoIdentificacionEntity convertToUpperCase(T216tTipoIdentificacionEntity t) {

        if (t.getCodigo() != null) t.setCodigo(t.getCodigo().trim().toUpperCase());
        if (t.getDescripcion() != null) t.setDescripcion(t.getDescripcion().trim().toUpperCase());
        return t;
    }

    @Override
    protected void setIdToZero(T216tTipoIdentificacionEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T216tTipoIdentificacionEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T216tTipoIdentificacionEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T216tTipoIdentificacionEntity t) {

    }

    @Override
    protected void validateEntitySpecific(T216tTipoIdentificacionEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        if (repository.existsByIdNotAndCodigo(t.getId(), t.getCodigo())) {
            throw new Exception(MsgCode.ERR1101.getCode());
        }
        if (repository.existsByIdNotAndDescripcion(t.getId(), t.getDescripcion())) {
            throw new Exception(MsgCode.ERR1106.getCode());
        }
    }
}
