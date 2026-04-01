package com.idgroup.Intermediary.geoDivisiones.hierarchyNew;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "hierarchy")
@Getter
@Setter
public class HierarchyNewEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "parent_id")
    private Long parentId;

    @Column(name = "child_id")
    private Long childId;

    @Column(name = "relation_type", length = 10)
    private String relationType;
}