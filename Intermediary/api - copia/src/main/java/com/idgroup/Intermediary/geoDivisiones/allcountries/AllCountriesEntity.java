package com.idgroup.Intermediary.geoDivisiones.allcountries;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "allcountries09")
@Getter
@Setter
public class AllCountriesEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "geonameid")
    private Long geonameId;

    @Column(name = "name", length = 200)
    private String name;

    @Column(name = "asciiname", length = 200)
    private String asciiname;

    @Column(name = "alternatenames", columnDefinition = "TEXT")
    private String alternatenames;

    @Column(name = "latitude", precision = 10, scale = 8)
    private BigDecimal latitude;

    @Column(name = "longitude", precision = 11, scale = 8)
    private BigDecimal longitude;

    @Column(name = "feature_class", length = 1)
    private String featureClass;

    @Column(name = "feature_code", length = 10)
    private String featureCode;

    @Column(name = "country_code", length = 2)
    private String countryCode;

    @Column(name = "cc2", length = 200)
    private String cc2;

    @Column(name = "admin1_code", length = 20)
    private String admin1Code;

    @Column(name = "admin2_code", length = 80)
    private String admin2Code;

    @Column(name = "admin3_code", length = 20)
    private String admin3Code;

    @Column(name = "admin4_code", length = 20)
    private String admin4Code;

    @Column(name = "population")
    private Long population;

    @Column(name = "elevation")
    private Long elevation;

    @Column(name = "dem")
    private Long dem;

    @Column(name = "timezone", length = 40)
    private String timezone;

    @Column(name = "modification_date")
    private Date modificationDate;

}