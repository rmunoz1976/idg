package com.idgroup.Intermediary.zSeguridadJwt.bSeguridadControllers;

import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.Log;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@CrossOrigin(origins = "*", maxAge = 3600)
@RestController
@RequestMapping("/api/test")
public class TestController {

    private static final org.slf4j.Logger logger = LoggerFactory.getLogger(TestController.class);
    @Autowired
    GeneralValidation generalValidation;

    @GetMapping("/all")
    public String allAccess() {

        Log.debug(K_5401, this);
        return "Public Content.";
    }

    @GetMapping("/roleMaster")
    @PreAuthorize("hasRole('ROLE_MASTER')")
    public String roleMasterAccess() {

        Log.debug(K_5402, this);
        return "Master Board.";
    }

    @GetMapping("/roleAdministrator")
    @PreAuthorize("hasRole('ROLE_ADMINISTRATOR')")
    public String roleAdministratorAccess() {

        Log.debug(K_5403, this);
        return "Administrator Board.";
    }

    @GetMapping("/roleTransactional")
    @PreAuthorize("hasRole('ROLE_TRANSACTIONAL')")
    public String roleTransactionalAccess() {

        Log.debug(K_5404, this);
        return "Transactional Board.";
    }

    @GetMapping("/roleExport")
    @PreAuthorize("hasRole('ROLE_EXPORT')")
    public String rolExportAccess() {

        Log.debug(K_5404, this);
        return "Export Board.";
    }

    @GetMapping("/roleImport")
    @PreAuthorize("hasRole('ROLE_IMPORT')")
    public String roleImportAccess() {

        Log.debug(K_5404, this);
        return "Import Board.";
    }

    @GetMapping("/roleExplorer")
    @PreAuthorize("hasRole('ROLE_EXPLORER')")
    public String roleExplorerAccess() {

        Log.debug(K_5404, this);
        return "Explorer Board.";
    }

    @GetMapping("/roleStandard")
    @PreAuthorize("hasRole('ROLE_STANDARD')")
    public String roleStandardAccess() {

        Log.debug(K_5405, this);
        return "Standard Board.";
    }
}
