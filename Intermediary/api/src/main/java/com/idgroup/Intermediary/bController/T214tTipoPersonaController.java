package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T214tTipoPersonaDTO;
import com.idgroup.Intermediary.aEntity.T214tTipoPersonaEntity;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/t214tTipoPersona")
public class T214tTipoPersonaController extends AbstractCrudController<T214tTipoPersonaDTO, T214tTipoPersonaEntity, Long> {

    public T214tTipoPersonaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T214tTipoPersonaEntity createEntityInstance() {

        return new T214tTipoPersonaEntity();
    }

    @Override
    protected T214tTipoPersonaDTO createDtoInstance() {
        return new T214tTipoPersonaDTO();
    }

    @Override
    protected String getTableName() {

        return T214tTipoPersonaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T214tTipoPersonaEntity> list() {

        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T214tTipoPersonaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T214tTipoPersonaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
