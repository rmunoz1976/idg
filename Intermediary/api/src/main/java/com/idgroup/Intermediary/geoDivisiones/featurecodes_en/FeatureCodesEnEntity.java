package com.idgroup.Intermediary.geoDivisiones.featurecodes_en;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "featurecodes_en")
@Getter
@Setter
public class FeatureCodesEnEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "feature_code", length = 10, nullable = false)
    private String featureCode;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
}