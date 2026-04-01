package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T372eContactoDTO;
import com.idgroup.Intermediary.aEntity.T372eContactoEntity;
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
@RequestMapping("/api/t372eContacto")
public class T372eContactoController extends AbstractCrudController<T372eContactoDTO, T372eContactoEntity, Long> {

    public T372eContactoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T372eContactoEntity createEntityInstance() {

        return new T372eContactoEntity();
    }

    @Override
    protected T372eContactoDTO createDtoInstance() {
        return new T372eContactoDTO();
    }

    @Override
    protected String getTableName() {

        return T372eContactoEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T372eContactoEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T372eContactoDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T372eContactoEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T372eContactoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T372eContactoDTO dto, @PathVariable Long id)  {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
