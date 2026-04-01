package com.idgroup.Intermediary.pRegister.dRegisterService;

import com.idgroup.Intermediary.pRegister.eRegisterRepository.RegisterJwtRepository;
import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.RoleEntity;
import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.UserEntity;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.RoleRepository;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.UserRepository;
import com.idgroup.Intermediary.zSeguridadJwt.zEnumsSeguridad.UserRole;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.HashSet;
import java.util.Set;
import java.util.concurrent.atomic.AtomicBoolean;

import static com.idgroup.Intermediary.zConstants.Constants.K_3123;

@Service
public class RegisterUserService {

    @Autowired
    UserRepository userRepository;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    RegisterJwtRepository registerJwtRepository;

    public Long registerUser(String username, String email, String password, Set<String> strRoles) {

        Log.debug(K_3123, this);

        if (userRepository.existsByUsername(username)) {
            return (long) -542;
        }
        if (userRepository.existsByEmail(email)) {
            return (long) -544;
        }

        UserEntity user = new UserEntity(username, email, passwordEncoder.encode(password));
        Set<RoleEntity> rolesBC = new HashSet<>();
        AtomicBoolean errorOccurred = new AtomicBoolean(false);
        if (strRoles == null) {

            RoleEntity standardRole = roleRepository.findByName(UserRole.ROLE_STANDARD.name())
                    .orElse(null);
            if (standardRole == null) {
                return (long) -546;
            }
            rolesBC.add(standardRole);
        } else {
            strRoles.forEach(role -> {
                switch (role) {
                    case "ROLE_MASTER":
                        if (roleRepository.countByRoleName(UserRole.ROLE_MASTER.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_MASTER.name())
                                    .orElseThrow(() -> new RuntimeException("Error: Role is not found."));
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;
                    case "ROLE_ADMINISTRATOR":
                        if (roleRepository.countByRoleName(UserRole.ROLE_ADMINISTRATOR.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_ADMINISTRATOR.name())
                                    .orElseThrow(() -> new RuntimeException("Error: Role is not found."));
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;
                    case "ROLE_TRANSACTIONAL":
                        if (roleRepository.countByRoleName(UserRole.ROLE_TRANSACTIONAL.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_TRANSACTIONAL.name())
                                    .orElseThrow(() -> new RuntimeException("Error: Role is not found."));
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;

                    case "ROLE_EXPORT":
                        if (roleRepository.countByRoleName(UserRole.ROLE_EXPORT.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_EXPORT.name())
                                    .orElseThrow(() -> new RuntimeException("Error: Role is not found."));
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;

                    case "ROLE_IMPORT":
                        if (roleRepository.countByRoleName(UserRole.ROLE_IMPORT.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_IMPORT.name())
                                    .orElseThrow(() -> new RuntimeException("Error: Role is not found."));
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;

                    case "ROLE_EXPLORER":
                        if (roleRepository.countByRoleName(UserRole.ROLE_EXPLORER.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_EXPLORER.name())
                                    .orElseThrow(() -> new RuntimeException("Error: Role is not found."));
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;
                    default:
                        if (roleRepository.countByRoleName(UserRole.ROLE_STANDARD.name()) == 1) {
                            RoleEntity roleEntity = roleRepository.findByName(UserRole.ROLE_STANDARD.name())
                                    .orElse(null);
                            rolesBC.add(roleEntity);
                        } else {
                            errorOccurred.set(true);
                        }
                        break;
                }
            });
        }

        if (errorOccurred.get()) {
            return (long) -550;
        }
        user.setRoles(rolesBC);
        userRepository.save(user);
        return user.getId();
    }

    public void updateTokenJWT(String token, String username, String password, String email) {

        Log.debug(K_3123, this);
        registerJwtRepository.updateUserToken(token, username, password, email);
    }
}
