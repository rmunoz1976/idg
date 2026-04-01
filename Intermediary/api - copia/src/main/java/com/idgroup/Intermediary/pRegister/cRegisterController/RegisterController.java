package com.idgroup.Intermediary.pRegister.cRegisterController;

import com.idgroup.Intermediary.aEntity.T214tTipoPersonaEntity;
import com.idgroup.Intermediary.aEntity.T216tTipoIdentificacionEntity;
import com.idgroup.Intermediary.dServiceImplement.T214tTipoPersonaService;
import com.idgroup.Intermediary.dServiceImplement.T216tTipoIdentificacionService;
import com.idgroup.Intermediary.pRegister.aRegisterDTO.RegisterJwtRolDTO;
import com.idgroup.Intermediary.pRegister.aRegisterDTO.RegisterTipoIdentificacionDTO;
import com.idgroup.Intermediary.pRegister.dRegisterService.RegisterJwtRolService;
import com.idgroup.Intermediary.pRegister.dRegisterService.RegisterRolesService;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/register")
public class RegisterController {
    private static final Logger logger = LoggerFactory.getLogger(RegisterController.class);

    @Autowired
    private RegisterRolesService registerRolesService;

    @Autowired
    private RegisterJwtRolService t320eJwtRolService;

    @Autowired
    private T216tTipoIdentificacionService t216tTipoIdentificacionService;

    @Autowired
    private T214tTipoPersonaService t214tTipoPersonaService;

    @GetMapping("/ValidateRoles")
    public Long validateRoles() {
        return registerRolesService.countAllRoles();
    }

    @GetMapping("/t320eRolesRegister/List")
    public List<RegisterJwtRolDTO> listarRolesEspecificos(HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);
        return t320eJwtRolService.getRolesEspecificos();
    }

    @GetMapping("/t216tTipoIdentificacionRegister/List")
    public List<T216tTipoIdentificacionEntity> listTipoIdentificacion(HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);
        return t216tTipoIdentificacionService.findAll();
    }

    @GetMapping("/t214tTipoPersonaRegister/List")
    public List<T214tTipoPersonaEntity> listTipoPersona(HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);
        return t214tTipoPersonaService.findAll();
    }

    @GetMapping("/t216tTipoIdentificacionRegisterById/Param")
    public List<RegisterTipoIdentificacionDTO> listTipoIdentificacionRegisterByIdParam(
            @RequestParam(name = "searchTerm", required = false, defaultValue = "") int searchTerm,
            HttpServletRequest httpRequest) {
        LogsHttp.logRequest(httpRequest, null, this, true);
        return t216tTipoIdentificacionService.findAllTipoIdentificacionRegisterByIdParam(searchTerm);
    }

    @GetMapping("/t216tTipoIdentificacionRegisterByIdTipoPersona/Param")
    public List<RegisterTipoIdentificacionDTO> listTipoIdentificacionRegisterByIdTipoPersonaParam(
            @RequestParam(name = "searchTerm", required = false, defaultValue = "") int searchTerm,
            HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);
        return t216tTipoIdentificacionService.findAllTipoIdentificacionByIdTipoPersonaParam(searchTerm);
    }
}
