package com.idgroup.Intermediary.pSearchCurrenciesCountries;

import com.idgroup.Intermediary.pRegister.aRegisterDTO.SearchCurrenciesCountriesDTO;
import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/CurrenciesCountries")
public class SearchCurrenciesCountriesController {

    @Autowired
    private SearchCurrenciesCountriesService searchCurrenciesCountriesService;

    @GetMapping("/SearchCurrenciesCountries/Param")
    public List<SearchCurrenciesCountriesDTO> searchCurrenciesCountries(
            @RequestParam(name = "searchTerm", required = false, defaultValue = "") String searchTerm,
            HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);

        return searchCurrenciesCountriesService.searchCurrenciesCountriesBySearchTerm(searchTerm.trim());
    }

}
