package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T352eColorDTO;
import com.idgroup.Intermediary.aEntity.T352eColorEntity;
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
@RequestMapping("/api/t352eColor")
public class T352eColorController extends AbstractCrudController<T352eColorDTO, T352eColorEntity, Long> {

    public T352eColorController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T352eColorEntity createEntityInstance() {

        return new T352eColorEntity();
    }

    @Override
    protected T352eColorDTO createDtoInstance() {
        return new T352eColorDTO();
    }

    @Override
    protected String getTableName() {

        return T352eColorEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T352eColorEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T352eColorDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T352eColorEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T352eColorDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T352eColorDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
