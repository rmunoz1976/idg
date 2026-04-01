package com.idgroup.Intermediary.geonames;

import jakarta.persistence.*;
import lombok.Data;

import java.math.BigDecimal;
import java.util.Date;

@Data
@Entity
@Table(name = "places")
public class PlacesEntity {
    @Id
    @Column(name = "geonameid")
    private Long geonameid;

    @Column(name = "name", length = 200)
    private String name;

    @Column(name = "asciiname", length = 200)
    private String asciiname;

    @Column(name = "alternatenames", length = 200)
    private String alternatenames;

    @Column(name = "latitude", precision = 10, scale = 7)
    private BigDecimal latitude;

    @Column(name = "longitude", precision = 10, scale = 7)
    private BigDecimal longitude;

    @Column(name = "feature_class", length = 20)
    private String featureClass;

    @Column(name = "feature_code", length = 20)
    private String featureCode;

    @Column(name = "country_code", length = 2)
    private String countryCode;

    @Column(name = "cc2", length = 2)
    private String cc2;

    @Column(name = "admin1_code", length = 120)
    private String admin1Code;

    @Column(name = "admin2_code", length = 120)
    private String admin2Code;

    @Column(name = "admin3_code", length = 120)
    private String admin3Code;

    @Column(name = "admin4_code", length = 120)
    private String admin4Code;

    @Column(name = "population")
    private Long population;

    @Column(name = "elevation")
    private Long elevation;

    @Column(name = "dem", length = 20)
    private String dem;

    @Column(name = "timezone", length = 40)
    private String timezone;

    @Column(name = "modification_date")
    @Temporal(TemporalType.DATE)
    private Date modificationDate;
}