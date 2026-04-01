package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T338eCargoDTO;
import com.idgroup.Intermediary.aEntity.T338eCargoEntity;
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
@RequestMapping("/api/t338eCargo")
public class T338eCargoController extends AbstractCrudController<T338eCargoDTO, T338eCargoEntity, Long> {

    public T338eCargoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T338eCargoEntity createEntityInstance() {

        return new T338eCargoEntity();
    }

    @Override
    protected T338eCargoDTO createDtoInstance() {
        return new T338eCargoDTO();
    }

    @Override
    protected String getTableName() {

        return T338eCargoEntity.TABLE_NAME;
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T338eCargoDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T338eCargoEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @GetMapping("/List")
    public List<T338eCargoEntity> list() {

        return super.list();
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T338eCargoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T338eCargoDTO dto, @PathVariable Long id)  {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
