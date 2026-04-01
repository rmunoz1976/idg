package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T132tMagnitudMedidaDTO;
import com.idgroup.Intermediary.aEntity.T132tMagnitudMedidaEntity;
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
@RequestMapping("/api/t132tMagnitudMedida")
public class T132tMagnitudMedidaController extends AbstractCrudController<T132tMagnitudMedidaDTO, T132tMagnitudMedidaEntity, Long> {

    @Autowired
    @SuppressWarnings("unused")
    public T132tMagnitudMedidaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T132tMagnitudMedidaEntity createEntityInstance() {

        return new T132tMagnitudMedidaEntity();
    }

    @Override
    protected T132tMagnitudMedidaDTO createDtoInstance() {
        return new T132tMagnitudMedidaDTO();
    }

    @Override
    protected String getTableName() {

        return T132tMagnitudMedidaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T132tMagnitudMedidaEntity> list() {

        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T132tMagnitudMedidaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T132tMagnitudMedidaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
