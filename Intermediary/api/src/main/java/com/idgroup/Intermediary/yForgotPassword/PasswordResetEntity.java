package com.idgroup.Intermediary.yForgotPassword;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Setter
@Getter
@Entity
@Table(name = "t322e_jwt_usuario")
public class PasswordResetEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String email;
    private String password;
    private String verificationCode;
    private LocalDateTime verificationCodeExpiry;
}