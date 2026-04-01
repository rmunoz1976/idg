package com.idgroup.Intermediary.pRegister.dRegisterService;

import com.idgroup.Intermediary.aEntity.T320eJwtRolEntity;
import com.idgroup.Intermediary.eRepository.T320eJwtRolRepository;
import com.idgroup.Intermediary.pRegister.aRegisterDTO.RegisterJwtRolDTO;
import com.idgroup.Intermediary.zSeguridadJwt.zEnumsSeguridad.UserRole;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class RegisterJwtRolService {

    private final T320eJwtRolRepository rolRepository;

    @Autowired
    public RegisterJwtRolService(T320eJwtRolRepository rolRepository) {
        this.rolRepository = rolRepository;
    }

    public List<RegisterJwtRolDTO> getRolesEspecificos() {
        List<String> codigosBuscados = Arrays.asList(
                UserRole.ROLE_EXPLORER.toString(),
                UserRole.ROLE_EXPORT.toString(),
                UserRole.ROLE_IMPORT.toString()
        );
        List<T320eJwtRolEntity> roles = rolRepository.findByCodigoIn(codigosBuscados);

        return roles.stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    private RegisterJwtRolDTO convertToDto(T320eJwtRolEntity entity) {
        RegisterJwtRolDTO dto = new RegisterJwtRolDTO();
        dto.setId(entity.getId());
        dto.setCodigo(entity.getCodigo());

        // Extraer alias eliminando el prefijo "ROLE_"
        if (entity.getCodigo() != null && entity.getCodigo().startsWith("ROLE_")) {
            dto.setAlias(entity.getCodigo().substring("ROLE_".length()));
        } else {
            dto.setAlias(entity.getCodigo()); // fallback
        }

        return dto;
    }
}