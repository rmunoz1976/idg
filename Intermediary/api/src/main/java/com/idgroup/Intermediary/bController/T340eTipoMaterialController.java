package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T340eTipoMaterialDTO;
import com.idgroup.Intermediary.aEntity.T340eTipoMaterialEntity;
import com.idgroup.Intermediary.eRepository.T340eTipoMaterialRepository;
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
@RequestMapping("/api/t340eTipoMaterial")
public class T340eTipoMaterialController extends AbstractCrudController<T340eTipoMaterialDTO, T340eTipoMaterialEntity, Long> {

    @Autowired
    T340eTipoMaterialRepository t340eTipoMaterialRepository;

    @Autowired
    @SuppressWarnings("unused")
    public T340eTipoMaterialController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T340eTipoMaterialEntity createEntityInstance() {
        return new T340eTipoMaterialEntity();
    }

    @Override
    protected T340eTipoMaterialDTO createDtoInstance() {
        return new T340eTipoMaterialDTO();
    }

    @Override
    protected String getTableName() {

        return T340eTipoMaterialEntity.TABLE_NAME;
    }

    @GetMapping("/List/{idEmpresa}/{id}")
    public List<T340eTipoMaterialDTO> listByEmpresa(HttpServletRequest httpRequest,
                                                    @PathVariable Long idEmpresa,
                                                    @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T340eTipoMaterialEntity> entities = t340eTipoMaterialRepository.findByEmpresaAndTipoMaterial(idEmpresa, id);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @GetMapping("/List")
    public List<T340eTipoMaterialEntity> list(HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T340eTipoMaterialDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T340eTipoMaterialDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
