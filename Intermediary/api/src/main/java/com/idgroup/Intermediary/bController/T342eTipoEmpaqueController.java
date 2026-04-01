package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T342eTipoEmpaqueDTO;
import com.idgroup.Intermediary.aEntity.T342eTipoEmpaqueEntity;
import com.idgroup.Intermediary.eRepository.T342eTipoEmpaqueRepository;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/t342eTipoEmpaque")
public class T342eTipoEmpaqueController extends AbstractCrudController<T342eTipoEmpaqueDTO, T342eTipoEmpaqueEntity, Long> {

    @Autowired
    T342eTipoEmpaqueRepository t342eTipoEmpaqueRepository;

    @Autowired
    @SuppressWarnings("unused")
    public T342eTipoEmpaqueController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T342eTipoEmpaqueEntity createEntityInstance() {

        return new T342eTipoEmpaqueEntity();
    }

    @Override
    protected T342eTipoEmpaqueDTO createDtoInstance() {
        return new T342eTipoEmpaqueDTO();
    }

    @Override
    protected String getTableName() {

        return T342eTipoEmpaqueEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T342eTipoEmpaqueEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}/{idTipoMaterial}")
    public List<T342eTipoEmpaqueDTO> listByEmpresa(HttpServletRequest httpRequest,
                                                   @PathVariable Long idEmpresa,
                                                   @PathVariable Long idTipoMaterial) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T342eTipoEmpaqueEntity> entities = t342eTipoEmpaqueRepository.listByIdEmpresaIdTipoMaterial(idEmpresa, idTipoMaterial);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T342eTipoEmpaqueDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T342eTipoEmpaqueDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
