package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T522eGrupoProductoDTO;
import com.idgroup.Intermediary.aEntity.T522eGrupoProductoEntity;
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
@RequestMapping("/api/t522eGrupoProducto")
public class T522eGrupoProductoController extends AbstractCrudController<T522eGrupoProductoDTO, T522eGrupoProductoEntity, Long> {

    public T522eGrupoProductoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T522eGrupoProductoEntity createEntityInstance() {

        return new T522eGrupoProductoEntity();
    }

    @Override
    protected T522eGrupoProductoDTO createDtoInstance() {
        return new T522eGrupoProductoDTO();
    }

    @Override
    protected String getTableName() {

        return T522eGrupoProductoEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T522eGrupoProductoEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T522eGrupoProductoDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T522eGrupoProductoEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T522eGrupoProductoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T522eGrupoProductoDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
