package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T376eContactoDatosDTO;
import com.idgroup.Intermediary.aEntity.T376eContactoDatosEntity;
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
@RequestMapping("/api/t376eContactoDatos")
public class T376eContactoDatosController extends AbstractCrudController<T376eContactoDatosDTO, T376eContactoDatosEntity, Long> {

    public T376eContactoDatosController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T376eContactoDatosEntity createEntityInstance() {

        return new T376eContactoDatosEntity();
    }

    @Override
    protected T376eContactoDatosDTO createDtoInstance() {
        return new T376eContactoDatosDTO();
    }

    @Override
    protected String getTableName() {

        return T376eContactoDatosEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T376eContactoDatosEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T376eContactoDatosDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T376eContactoDatosEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T376eContactoDatosDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T376eContactoDatosDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
