package com.idgroup.Intermediary.aDto;

import java.time.LocalDateTime;

public interface T536eProductoDocumentoFullProjection {
    Long getId();

    Long getIdProducto();

    String getCodigo();

    String getNombreCorto();

    String getDescripcion();

    Long getIdProductoFicha();

    Long getIdTipoArchivo();

    byte[] getBase64();

    String getHash();

    String getNombre();

    String getExtension();

    Long getIdUbicacion();

    Long getIdEmpresa();

    Long getIdEstadoRegistro();

    Long getIdUsuarioCreacion();

    LocalDateTime getFechaCreacion();

    Long getIdUsuarioModificacion();

    LocalDateTime getFechaModificacion();
}
