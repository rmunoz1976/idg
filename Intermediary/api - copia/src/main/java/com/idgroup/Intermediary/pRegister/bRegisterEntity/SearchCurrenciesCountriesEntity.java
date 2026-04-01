package com.idgroup.Intermediary.pRegister.bRegisterEntity;

import jakarta.persistence.*;


@Entity
@Table(name = "t053c_geo_tipo_moneda")
public class SearchCurrenciesCountriesEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

}