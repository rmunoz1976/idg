package com.idgroup.Intermediary.geonames;

import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "hierarchies")
@IdClass(HierarchyId.class)
public class Hierarchy {

    @Id
    @Column(name = "parent_id", nullable = false)
    private Long parentId;

    @Id
    @Column(name = "child_id", nullable = false)
    private Long childId;

    @Column(name = "relation_type", length = 10)
    private String relationType;
}

// Clase para la clave compuesta
class HierarchyId implements java.io.Serializable {
    private Long parentId;
    private Long childId;

    // Constructor, equals y hashCode
    public HierarchyId() {
    }

    public HierarchyId(Long parentId, Long childId) {
        this.parentId = parentId;
        this.childId = childId;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        HierarchyId that = (HierarchyId) o;
        return parentId.equals(that.parentId) && childId.equals(that.childId);
    }

    @Override
    public int hashCode() {
        return 31 * parentId.hashCode() + childId.hashCode();
    }
}