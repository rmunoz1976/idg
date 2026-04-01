package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T525eSubgrupoProductoDTO;
import com.idgroup.Intermediary.aEntity.T525eSubgrupoProductoEntity;
import com.idgroup.Intermediary.eRepository.T525eSubgrupoProductoRepository;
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
@RequestMapping("/api/t525eSubgrupoProducto")
public class T525eSubgrupoProductoController extends AbstractCrudController<T525eSubgrupoProductoDTO, T525eSubgrupoProductoEntity, Long> {

    @Autowired
    T525eSubgrupoProductoRepository t525eSubgrupoProductoRepository;

    public T525eSubgrupoProductoController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T525eSubgrupoProductoEntity createEntityInstance() {

        return new T525eSubgrupoProductoEntity();
    }

    @Override
    protected T525eSubgrupoProductoDTO createDtoInstance() {
        return new T525eSubgrupoProductoDTO();
    }

    @Override
    protected String getTableName() {

        return T525eSubgrupoProductoEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T525eSubgrupoProductoEntity> list() {

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}/{idGrupoProducto}")
    public List<T525eSubgrupoProductoDTO> listByEmpresa(HttpServletRequest httpRequest,
                                                        @PathVariable Long idEmpresa,
                                                        @PathVariable Long idGrupoProducto) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T525eSubgrupoProductoEntity> entities = t525eSubgrupoProductoRepository.listByIdEmpresaIdGrupoProducto(idEmpresa, idGrupoProducto);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T525eSubgrupoProductoDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T525eSubgrupoProductoDTO dto, @PathVariable Long id)  {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
