package com.idgroup.Intermediary.geoDivisiones.admin1CodesAscii;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "admin1codesascii")
@Getter
@Setter
public class Admin1CodesAsciiEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "country_admin1_code", length = 20, nullable = false)
    private String countryAdmin1Code;

    @Column(name = "admin1_name", nullable = false)
    private String admin1Name;

    @Column(name = "admin1_name_ascii", nullable = false)
    private String admin1NameAscii;

    @Column(name = "geonameid", nullable = false)
    private Long geonameId;
}