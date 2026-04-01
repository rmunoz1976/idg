package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T330eEmpresaDTO;
import com.idgroup.Intermediary.aEntity.T330eEmpresaEntity;
import com.idgroup.Intermediary.dServiceImplement.T330eEmpresaService;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/t330eEmpresa")
public class T330eEmpresaController extends AbstractCrudController<T330eEmpresaDTO, T330eEmpresaEntity, Long> {

    @Autowired
    T330eEmpresaService t330eEmpresaService;

    public T330eEmpresaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T330eEmpresaEntity createEntityInstance() {
        return new T330eEmpresaEntity();
    }

    @Override
    protected T330eEmpresaDTO createDtoInstance() {
        return new T330eEmpresaDTO();
    }

    @Override
    protected String getTableName() {
        return T330eEmpresaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T330eEmpresaEntity> list() {
        return super.list();
    }

    @GetMapping("/List/{id}")
    public List<T330eEmpresaDTO> listById(HttpServletRequest httpRequest, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        Optional<T330eEmpresaEntity> entities = t330eEmpresaService.listById(id);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T330eEmpresaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T330eEmpresaDTO dto, @PathVariable Long id)  {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}

