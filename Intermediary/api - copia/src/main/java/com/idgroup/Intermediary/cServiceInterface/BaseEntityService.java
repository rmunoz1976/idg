package com.idgroup.Intermediary.cServiceInterface;

import java.util.List;

public interface BaseEntityService<EntityType, IdType> {

    List<EntityType> findAll();

    List<EntityType> findByIdEmpresa(IdType idEmpresa);

//    List<EntityType> findById(IdType id);

    EntityType convertToUpperCase(EntityType entity);

    EntityType create(EntityType entity) throws Exception;

    EntityType update(EntityType entity, IdType id) throws Exception;

    EntityType deleteById(IdType id) throws Exception;

    boolean isValid(EntityType t) throws Exception;
}