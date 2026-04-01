package com.idgroup.Intermediary.geoDivisiones.shapes_all_low;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "shapes_all_low")
@Getter
@Setter
public class ShapesAllLowEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "geoname_id", nullable = false)
    private Long geonameId;

    @Enumerated(EnumType.STRING)
    @Column(name = "shape_type", columnDefinition = "ENUM('Polygon', 'MultiPolygon')", nullable = false)
    private ShapeType shapeType;

    @Column(name = "coordinates", columnDefinition = "JSON", nullable = false)
    private String coordinates;

    public enum ShapeType {
        Polygon, MultiPolygon
    }
}