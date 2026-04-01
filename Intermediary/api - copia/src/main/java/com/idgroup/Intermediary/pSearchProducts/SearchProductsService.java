package com.idgroup.Intermediary.pSearchProducts;

import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class SearchProductsService {

    private final SearchProductsRepository searchProductsRepository;

    public SearchProductsService(SearchProductsRepository searchProductsRepository) {
        this.searchProductsRepository = searchProductsRepository;
    }

    public List<SearchProductsDTO> searchProductOption(String opcion, String searchTerm) {
        List<SearchProductsInterface> resultados = searchProductsRepository
                .searchProductOption(opcion, searchTerm);

        return resultados.stream()
                .map(this::InterfaceToDto)
                .collect(Collectors.toList());
    }


    private SearchProductsDTO InterfaceToDto(SearchProductsInterface proyeccion) {

        return SearchProductsDTO.builder()
                .empresaId(proyeccion.getEmpresaId())
                .empresaIdentificacion(proyeccion.getEmpresaIdentificacion())
                .empresaNombre(proyeccion.getEmpresaNombre())
                .tipoIdentificacionCodigo(proyeccion.getTipoIdentificacionCodigo())
                .tipoIdentificacionDescripcion(proyeccion.getTipoIdentificacionDescripcion())
                .productoId(proyeccion.getProductoId())
                .productoCodigo(proyeccion.getProductoCodigo())
                .productoNombreCorto(proyeccion.getProductoNombreCorto())
                .productoNombreLargo(proyeccion.getProductoNombreLargo())
                .subgrupoId(proyeccion.getSubgrupoId())
                .subgrupoCodigo(proyeccion.getSubgrupoCodigo())
                .subgrupoDescripcion(proyeccion.getSubgrupoDescripcion())
                .grupoId(proyeccion.getGrupoId())
                .grupoCodigo(proyeccion.getGrupoCodigo())
                .grupoDescripcion(proyeccion.getGrupoDescripcion())
                .fichaId(proyeccion.getFichaId())
                .fichaDescripcion(proyeccion.getFichaDescripcion())
                .marcaCodigo(proyeccion.getMarcaCodigo())
                .marcaDescripcion(proyeccion.getMarcaDescripcion())
                .tipoEmpaqueCodigo(proyeccion.getTipoEmpaqueCodigo())
                .tipoEmpaqueDescripcion(proyeccion.getTipoEmpaqueDescripcion())
                .tipoMaterialCodigo(proyeccion.getTipoMaterialCodigo())
                .tipoMaterialDescripcion(proyeccion.getTipoMaterialDescripcion())
                .umDimensionCodigo(proyeccion.getUmDimensionCodigo())
                .umDimensionDescripcion(proyeccion.getUmDimensionDescripcion())
                .umDimensionSimbolo(proyeccion.getUmDimensionSimbolo())
                .valorLargo(proyeccion.getValorLargo())
                .valorAncho(proyeccion.getValorAncho())
                .valorAlto(proyeccion.getValorAlto())
                .umMasaCodigo(proyeccion.getUmMasaCodigo())
                .umMasaDescripcion(proyeccion.getUmMasaDescripcion())
                .umMasaSimbolo(proyeccion.getUmMasaSimbolo())
                .valorMasa(proyeccion.getValorMasa())
                .valorPrecio(proyeccion.getValorPrecio())
                .monedaCodigo(proyeccion.getMonedaCodigo())
                .monedaDescripcion(proyeccion.getMonedaDescripcion())
                .monedaSimbolo(proyeccion.getMonedaSimbolo())
                .monedaCodigoIso4217(proyeccion.getMonedaCodigoIso4217())
                .separadorMiles(proyeccion.getSeparadorMiles())
                .separadorDecimales(proyeccion.getSeparadorDecimales())
                .cantidadDecimales(proyeccion.getCantidadDecimales())
                .posicion(proyeccion.getPosicion())
                .colorCodigo(proyeccion.getColorCodigo())
                .colorDescripcion(proyeccion.getColorDescripcion())
                .rojo(proyeccion.getRojo())
                .verde(proyeccion.getVerde())
                .azul(proyeccion.getAzul())
                .imagenId(proyeccion.getImagenId())
                .imagenIdTipoArchivo(proyeccion.getImagenIdTipoArchivo())
                .imagenBase64(proyeccion.getImagenBase64())
                .imagenHash(proyeccion.getImagenHash())
                .imagenNombre(proyeccion.getImagenNombre())
                .imagenExtension(proyeccion.getImagenExtension())
                .imagenUbicacion(proyeccion.getImagenUbicacion())
                .idAdministrativeDivision(proyeccion.getIdAdministrativeDivision())
                .country(proyeccion.getCountry())
                .descripcionDepartamento(proyeccion.getDescripcionDepartamento())
                .descripcionMunicipio(proyeccion.getDescripcionMunicipio())
                .build();
    }

/*                .calificacion(proyeccion.getCalificacion())
                .esDestacado(proyeccion.getEsDestacado())*/
}