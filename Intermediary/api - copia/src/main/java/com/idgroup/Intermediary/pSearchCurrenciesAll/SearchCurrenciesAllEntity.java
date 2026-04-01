package com.idgroup.Intermediary.pSearchCurrenciesAll;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "t053c_geo_tipo_moneda")
public class SearchCurrenciesAllEntity {
    @Id
    private Long id;
    // Solo este campo es necesario
}
