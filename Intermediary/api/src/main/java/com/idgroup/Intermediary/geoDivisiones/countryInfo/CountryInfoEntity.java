package com.idgroup.Intermediary.geoDivisiones.countryInfo;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(name = "countryinfo")
@Getter
@Setter
public class CountryInfoEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "iso", length = 2)
    private String iso;

    @Column(name = "iso3", length = 3)
    private String iso3;

    @Column(name = "iso_numeric", length = 3)
    private String isoNumeric;

    @Column(name = "fips", length = 2)
    private String fips;

    @Column(name = "country", length = 100)
    private String country;

    @Column(name = "capital", length = 100)
    private String capital;

    @Column(name = "area_in_sq_km", precision = 12, scale = 2)
    private BigDecimal areaInSqKm;

    @Column(name = "population")
    private Long population;

    @Column(name = "continent", length = 2)
    private String continent;

    @Column(name = "tld", length = 10)
    private String tld;

    @Column(name = "currencycode", length = 3)
    private String currencyCode;

    @Column(name = "currencyname", length = 50)
    private String currencyName;

    @Column(name = "phone", length = 20)
    private String phone;

    @Column(name = "postal_code_format", length = 50)
    private String postalCodeFormat;

    @Column(name = "postal_code_regex", length = 100)
    private String postalCodeRegex;

    @Column(name = "languages")
    private String languages;

    @Column(name = "geonameid")
    private Long geonameId;

    @Column(name = "neighbours", length = 100)
    private String neighbours;

    @Column(name = "equivalentfipscode", length = 10)
    private String equivalentFipsCode;
}