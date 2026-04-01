package com.idgroup.Intermediary.geoDivisiones.adminCode5;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "admincode5")
@Getter
@Setter
public class AdminCode5Entity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "geoname_id", nullable = false)
    private Long geonameId;

    @Column(name = "admin_code5", length = 20, nullable = false)
    private String adminCode5;
}