package com.idgroup.Intermediary.zImportFileCsv;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import static com.idgroup.Intermediary.zConstants.Constants.K_4853;

@RestController
@RequestMapping("/api")
public class ImportFileCsvController {

    @Autowired
    private RolesImportService rolesImportService;

    @Autowired
    private ParametroTipoListaImportService parametroTipoListaImportService;

    @GetMapping("/zImportFileCsv/roles")
    public ResponseEntity<?> importarRoles() throws Exception {

        Log.debug(K_4853, this);
        ResponseEntity<?> response = rolesImportService.importRoles();
        if (response.getStatusCode().is2xxSuccessful()) {
            throw new Exception(MsgCode.ERR1470.getCode());
        } else {
            throw new Exception(MsgCode.ERR1468.getCode());
        }
    }

    @GetMapping("/zImportFileCsv/parametroTipoLista")
    public ResponseEntity<?> importarParametrosTipoLista() throws Exception {

        Log.debug(K_4853, this);
        ResponseEntity<?> response = parametroTipoListaImportService.importParameterTypeAndList();
        if (response.getStatusCode().is2xxSuccessful()) {
            throw new Exception(MsgCode.ERR1470.getCode());
        } else {
            throw new Exception(MsgCode.ERR1468.getCode());
        }
    }
}
