package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T216tTipoIdentificacionDTO;
import com.idgroup.Intermediary.aEntity.T216tTipoIdentificacionEntity;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/t216tTipoIdentificacion")
public class T216tTipoIdentificacionController extends AbstractCrudController<T216tTipoIdentificacionDTO, T216tTipoIdentificacionEntity, Long> {

    public T216tTipoIdentificacionController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T216tTipoIdentificacionEntity createEntityInstance() {

        return new T216tTipoIdentificacionEntity();
    }

    @Override
    protected T216tTipoIdentificacionDTO createDtoInstance() {
        return new T216tTipoIdentificacionDTO();
    }

    @Override
    protected String getTableName() {

        return T216tTipoIdentificacionEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T216tTipoIdentificacionEntity> list(HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);
        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T216tTipoIdentificacionDTO dto) throws Exception {
            LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T216tTipoIdentificacionDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
