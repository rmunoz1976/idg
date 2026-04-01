package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T010cIdGroupDTO;
import com.idgroup.Intermediary.aEntity.T010cIdGroupEntity;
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
@RequestMapping("/api/t010cIdGroup")
public class T010cIdGroupController extends AbstractCrudController<T010cIdGroupDTO, T010cIdGroupEntity, Long> {

    @Autowired
    @SuppressWarnings("unused")
    public T010cIdGroupController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T010cIdGroupEntity createEntityInstance() {
        return new T010cIdGroupEntity();
    }

    @Override
    protected T010cIdGroupDTO createDtoInstance() {
        return new T010cIdGroupDTO();
    }

    @Override
    protected String getTableName() {

        return T010cIdGroupEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T010cIdGroupEntity> list() {

        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T010cIdGroupDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T010cIdGroupDTO dto, @PathVariable Long id)  {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {
        return super.deleteEntity(null, id);
    }
}
