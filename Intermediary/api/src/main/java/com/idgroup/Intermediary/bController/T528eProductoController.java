package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T528eProductoDTO;
import com.idgroup.Intermediary.aEntity.T528eProductoEntity;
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
@RequestMapping("/api/t528eProducto")
public class T528eProductoController extends AbstractCrudController<T528eProductoDTO, T528eProductoEntity, Long> {

    public T528eProductoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T528eProductoEntity createEntityInstance() {

        return new T528eProductoEntity();
    }

    @Override
    protected T528eProductoDTO createDtoInstance() {
        return new T528eProductoDTO();
    }

    @Override
    protected String getTableName() {

        return T528eProductoEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T528eProductoEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T528eProductoDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T528eProductoEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T528eProductoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T528eProductoDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
