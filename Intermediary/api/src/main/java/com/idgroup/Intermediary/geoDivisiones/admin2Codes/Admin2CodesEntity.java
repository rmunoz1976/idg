package com.idgroup.Intermediary.geoDivisiones.admin2Codes;


import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "admin2codes")
@Getter
@Setter
public class Admin2CodesEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "country_code", length = 2, nullable = false)
    private String countryCode;

    @Column(name = "admin1_code", length = 10, nullable = false)
    private String admin1Code;

    @Column(name = "admin2_code", length = 10, nullable = false)
    private String admin2Code;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "ascii_name", nullable = false)
    private String asciiName;

    @Column(name = "geoname_id", nullable = false)
    private Long geonameId;
}
