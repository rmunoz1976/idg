package com.idgroup.Intermediary.pUserProfile;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "t322e_jwt_usuario")
public class UserProfileEntity {
    @Id
    private Long id;
    // Solo este campo es necesario
}