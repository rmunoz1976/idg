package com.idgroup.Intermediary.pSearchProducts;


import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "t528e_producto")
public class SearchProductsEntity {
    @Id
    private Long id;
    // Solo este campo es necesario
}
