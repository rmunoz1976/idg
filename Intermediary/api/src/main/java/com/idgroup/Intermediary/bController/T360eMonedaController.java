package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T360eMonedaDTO;
import com.idgroup.Intermediary.aEntity.T360eMonedaEntity;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/t360eMoneda")
public class T360eMonedaController extends AbstractCrudController<T360eMonedaDTO, T360eMonedaEntity, Long> {

    public T360eMonedaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T360eMonedaEntity createEntityInstance() {

        return new T360eMonedaEntity();
    }

    @Override
    protected T360eMonedaDTO createDtoInstance() {
        return new T360eMonedaDTO();
    }

    @Override
    protected String getTableName() {

        return T360eMonedaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T360eMonedaEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T360eMonedaDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T360eMonedaEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T360eMonedaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T360eMonedaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
