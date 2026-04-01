package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T384eParametroListaDTO;
import com.idgroup.Intermediary.aEntity.T384eParametroListaEntity;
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
@RequestMapping("/api/t384eParametroLista")
public class T384eParametroListaController extends AbstractCrudController<T384eParametroListaDTO, T384eParametroListaEntity, Long> {

    public T384eParametroListaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T384eParametroListaEntity createEntityInstance() {

        return new T384eParametroListaEntity();
    }

    @Override
    protected T384eParametroListaDTO createDtoInstance() {
        return new T384eParametroListaDTO();
    }

    @Override
    protected String getTableName() {

        return T384eParametroListaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T384eParametroListaEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T384eParametroListaDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T384eParametroListaEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T384eParametroListaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T384eParametroListaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
