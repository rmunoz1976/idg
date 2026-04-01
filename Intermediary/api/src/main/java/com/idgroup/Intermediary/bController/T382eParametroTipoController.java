package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T382eParametroTipoDTO;
import com.idgroup.Intermediary.aEntity.T382eParametroTipoEntity;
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
@RequestMapping("/api/t382eParametroTipo")
public class T382eParametroTipoController extends AbstractCrudController<T382eParametroTipoDTO, T382eParametroTipoEntity, Long> {

    public T382eParametroTipoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T382eParametroTipoEntity createEntityInstance() {

        return new T382eParametroTipoEntity();
    }

    @Override
    protected T382eParametroTipoDTO createDtoInstance() {
        return new T382eParametroTipoDTO();
    }

    @Override
    protected String getTableName() {

        return T382eParametroTipoEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T382eParametroTipoEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T382eParametroTipoDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T382eParametroTipoEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T382eParametroTipoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T382eParametroTipoDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {
        return super.deleteEntity(null, id);
    }
}
