package com.idgroup.Intermediary.cServiceInterface;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.EntityUtils;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.jpa.repository.JpaRepository;

import java.lang.reflect.Field;
import java.util.List;

import static com.idgroup.Intermediary.zConstants.Constants.*;

public abstract class BaseEntityServiceImpl<EntityType, IdType, RepositoryType extends JpaRepository<EntityType, IdType>>
        implements BaseEntityService<EntityType, IdType> {

    @Autowired
    protected RepositoryType repository;

    public static void printObjectFields(Object obj) {
        if (obj == null) {
            System.out.println("El objeto es nulo");
            return;
        }

        System.out.println("=== Valores del objeto ===");
        Field[] fields = obj.getClass().getDeclaredFields();
        for (Field field : fields) {
            field.setAccessible(true); // Permite acceder a campos privados
            try {
                Object value = field.get(obj);
                System.out.println(field.getName() + " = " + value);
            } catch (IllegalAccessException e) {
                System.out.println(field.getName() + " = [No accesible]");
            }
        }
    }

    @Override
    public List<EntityType> findAll() {

        return repository.findAll();
    }

    @Override
    public EntityType create(EntityType t) throws Exception {

        Log.debug(K_2053, this);
        setIdToZero(t);
        if (isValid(convertToUpperCase(t))) {
            return repository.save(t);
        } else {
            Log.debug(K_2056, this);
            throw new Exception(MsgCode.ERR1801.getCode());
        }
    }

    @Override
    public EntityType update(EntityType t, IdType id) throws Exception {

        Log.debug(K_2059, this);
        if (repository.existsById(id)) {
            setId(t, id);
            if (isValid(convertToUpperCase(t))) {
                return repository.save(t);
            } else {
                Log.debug(K_2063, this);
                throw new Exception(MsgCode.ERR1802.getCode());
            }
        } else {
            Log.debug(K_2066, this);
            throw new Exception(MsgCode.ERR1998.getCode());
        }
    }

    @Override
    public EntityType deleteById(IdType id) throws Exception {

        Log.debug(K_2069, this);
        EntityType entity = repository.findById(id)
                .orElseThrow(() -> {
                    Log.debug(K_2073, this);
                    return new Exception(MsgCode.ERR1998.getCode());
                });
        repository.delete(entity);
        return entity;
    }

    @Override
    public boolean isValid(EntityType t) throws Exception {

        return isValid(t, true);
    }

    public boolean isValid(EntityType t, boolean validateAuth) throws Exception {

        Log.debug(K_2076, this);
        if (getId(t) != null && !isNewEntity(getId(t))) {
            EntityType entidadDb = repository.findById(getId(t))
                    .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + getId(t)));
            if (EntityUtils.areEntitiesEqual(t, entidadDb)) {
                Log.debug(K_2079, this);
                throw new Exception(MsgCode.ERR1141.getCode());
            }
        }
        validateEntitySpecific(t, validateAuth);
        return true;
    }

    protected abstract void setIdToZero(EntityType t);

    protected abstract void setId(EntityType t, IdType id);

    protected abstract IdType getId(EntityType t);

    protected abstract boolean isNewEntity(IdType id);

    protected abstract void validateEntitySpecific(EntityType t) throws Exception;

    protected void validateEntitySpecific(EntityType t, boolean validateAuth) throws Exception {

        validateEntitySpecific(t);
    }
}