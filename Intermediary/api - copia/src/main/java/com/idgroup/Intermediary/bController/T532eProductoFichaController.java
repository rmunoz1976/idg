package com.idgroup.Intermediary.bController;

import com.idgroup.Intermediary.aDto.T532eProductoFichaDTO;
import com.idgroup.Intermediary.aEntity.T532eProductoFichaEntity;
import com.idgroup.Intermediary.eRepository.T532eProductoFichaRepository;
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
@RequestMapping("/api/t532eProductoFicha")
public class T532eProductoFichaController extends AbstractCrudController<T532eProductoFichaDTO, T532eProductoFichaEntity, Long> {

    @Autowired
    T532eProductoFichaRepository t532eProductoFichaRepository;

    public T532eProductoFichaController(GeneralValidationUtils validationUtils) {
        super(validationUtils);
    }

    @Override
    protected T532eProductoFichaEntity createEntityInstance() {

        return new T532eProductoFichaEntity();
    }

    @Override
    protected T532eProductoFichaDTO createDtoInstance() {
        return new T532eProductoFichaDTO();
    }

    @Override
    protected String getTableName() {

        return T532eProductoFichaEntity.TABLE_NAME;
    }

    @GetMapping("/List")
    public List<T532eProductoFichaEntity> list(HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        return super.list();
    }

    @GetMapping("/List/{idEmpresa}")
    public List<T532eProductoFichaDTO> listByEmpresa(HttpServletRequest httpRequest, @PathVariable Long idEmpresa) {
        LogsHttp.logRequest(httpRequest, null, this, true);

        List<T532eProductoFichaEntity> entities = super.listByEmpresa(idEmpresa);
        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @GetMapping("/List/{idEmpresa}/{idProducto}")
    public List<T532eProductoFichaDTO> listByIdEmpresaIdProducto(HttpServletRequest httpRequest,
                                                                 @PathVariable Long idEmpresa,
                                                                 @PathVariable Long idProducto) {
        LogsHttp.logRequest(httpRequest, null, this, true);
        System.out.println("Empresa: " + idEmpresa + ", Producto: " + idProducto);
        List<T532eProductoFichaEntity> entities = t532eProductoFichaRepository.listByIdEmpresaIdProducto(idEmpresa, idProducto);

        return entities.stream()
                .map(super::convertEntityToDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/Save")
    public ResponseEntity<GeneralValidation> save(HttpServletRequest httpRequest, @Validated @RequestBody
    T532eProductoFichaDTO dto) throws Exception {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.saveEntity(dto);
    }

    @PutMapping("/Update/{id}")
    public ResponseEntity<GeneralValidation> update(HttpServletRequest httpRequest, @Validated @RequestBody
    T532eProductoFichaDTO dto, @PathVariable Long id) {
        LogsHttp.logRequest(httpRequest, dto, this, true);
        return super.updateEntity(dto, id);
    }

    @DeleteMapping("/Delete/{id}")
    public ResponseEntity<GeneralValidation> delete(@PathVariable Long id) {

        return super.deleteEntity(null, id);
    }
}
