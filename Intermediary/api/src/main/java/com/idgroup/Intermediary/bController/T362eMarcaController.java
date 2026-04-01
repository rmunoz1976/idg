package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T362eMarcaDTO;
import com.idgroup.Intermediary.aEntity.T362eMarcaEntity;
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
@RequestMapping("/api/t362eMarca")
public class T362eMarcaController extends AbstractCrudController<T362eMarcaDTO, T362eMarcaEntity, Long> {

    public T362eMarcaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T362eMarcaEntity createEntityInstance() {
        return new T362eMarcaEntity();
    }

    @Override
    protected T362eMarcaDTO createDtoInstance() {
        return new T362eMarcaDTO();
    }

    @Override
    protected String getTableName() {
        return T362eMarcaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T362eMarcaEntity> list() {
        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T362eMarcaDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T362eMarcaEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T362eMarcaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T362eMarcaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
