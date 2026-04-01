package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T190tTipoArchivoDTO;
import com.idgroup.Intermediary.aEntity.T190tTipoArchivoEntity;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/t190tTipoArchivo")
public class T190tTipoArchivoController extends AbstractCrudController<T190tTipoArchivoDTO, T190tTipoArchivoEntity, Long> {

    @Autowired
    @SuppressWarnings("unused")
    public T190tTipoArchivoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T190tTipoArchivoEntity createEntityInstance() {

        return new T190tTipoArchivoEntity();
    }

    @Override
    protected T190tTipoArchivoDTO createDtoInstance() {
        return new T190tTipoArchivoDTO();
    }

    @Override
    protected String getTableName() {

        return T190tTipoArchivoEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T190tTipoArchivoEntity> list() {

        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T190tTipoArchivoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T190tTipoArchivoDTO dto, @PathVariable Long id)  {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
