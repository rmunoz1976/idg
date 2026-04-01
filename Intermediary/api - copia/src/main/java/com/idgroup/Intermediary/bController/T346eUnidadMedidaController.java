package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T346eUnidadMedidaDTO;
import com.idgroup.Intermediary.aEntity.T346eUnidadMedidaEntity;
import com.idgroup.Intermediary.eRepository.T346eUnidadMedidaRepository;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/t346eUnidadMedida")
public class T346eUnidadMedidaController extends AbstractCrudController<T346eUnidadMedidaDTO, T346eUnidadMedidaEntity, Long> {

    @Autowired
    T346eUnidadMedidaRepository t346eUnidadMedidaRepository;

    public T346eUnidadMedidaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T346eUnidadMedidaEntity createEntityInstance() {

        return new T346eUnidadMedidaEntity();
    }

    @Override
    protected T346eUnidadMedidaDTO createDtoInstance() {
        return new T346eUnidadMedidaDTO();
    }

    @Override
    protected String getTableName() {

        return T346eUnidadMedidaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T346eUnidadMedidaEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}/{idMagnitudMedida}")
    public List<T346eUnidadMedidaDTO> listByEmpresa(HttpServletRequest httpRequest,
                                                    @PathVariable Long idEmpresa,
                                                    @PathVariable Long idMagnitudMedida) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T346eUnidadMedidaEntity> entities = t346eUnidadMedidaRepository.listByIdEmpresaidMagnitudMedida(idEmpresa, idMagnitudMedida);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T346eUnidadMedidaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T346eUnidadMedidaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
