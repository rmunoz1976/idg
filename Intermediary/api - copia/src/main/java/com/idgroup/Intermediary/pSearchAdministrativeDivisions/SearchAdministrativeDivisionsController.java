package com.idgroup.Intermediary.pSearchAdministrativeDivisions;

import com.idgroup.Intermediary.pRegister.aRegisterDTO.SearchAdministrativeDivisionsDTO;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/AdministrativeDivisions")
public class SearchAdministrativeDivisionsController {

    @Autowired
    private SearchAdministrativeDivisionsService searchAdministrativeDivisionsService;

    @GetMapping("/SearchAdministrativeDivisions/Param")
    public List<SearchAdministrativeDivisionsDTO> searchAdministrativeDivisions(
            @RequestParam(name = "searchTerm", required = false, defaultValue = "") String searchTerm,
            HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);

        return searchAdministrativeDivisionsService.searchAdministrativeDivisionsBySearchTerm(searchTerm.trim());
    }

    @GetMapping("/SearchAdministrativeDivisionsByIdMunicipio/{idMunicipio}")
    public List<SearchAdministrativeDivisionsDTO> searchAdministrativeDivisionsByIdMunicipio(
            @PathVariable(name = "idMunicipio") Long idMunicipio,
            HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);

        return searchAdministrativeDivisionsService.searchAdministrativeDivisionsByIdMunicipio(idMunicipio);
    }
}
