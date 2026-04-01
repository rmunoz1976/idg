package com.idgroup.Intermediary.sTrmSFC.service.impl;

import com.idgroup.Intermediary.sTrmSFC.dto.TrmSFCResponseDto;
import com.idgroup.Intermediary.sTrmSFC.service.TrmSFCService;
import com.idgroup.Intermediary.zValidation.Log;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.w3c.dom.Document;
import org.w3c.dom.NodeList;
import org.xml.sax.InputSource;

import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import java.io.StringReader;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Date;

import static com.idgroup.Intermediary.zConstants.Constants.K_4103;

@Slf4j
@Service
public class TrmSFCServiceImpl implements TrmSFCService {

    private static final String SOAP_URL = "https://www.superfinanciera.gov.co/SuperfinancieraWebServiceTRM/TCRMServicesWebService/TCRMServicesWebService?wsdl";

    private static final String SOAP_ACTION_TRM_SERVICES = "http://action.trm.services.generic.action.superfinanciera.nexura.sc.com.co/";

    private static final String SOAP_ACTION_TRM_QUERY = "queryTCRM";

    @Override
    public TrmSFCResponseDto getTrmData(String date) throws Exception {

        Log.debug(K_4103, this);
        log.info("Consultando TRM para la fecha: {}", date);
        String soapRequest = buildSoapRequest(date);
        log.debug("SOAP Request: {}", soapRequest);
        String soapResponse = sendSoapRequest(soapRequest);
        log.debug("SOAP Response: {}", soapResponse);
        return parseSoapResponse(soapResponse);
    }

    private String buildSoapRequest(String date) {

        Log.debug(K_4103, this);
        // Validación adicional de la fecha
        if (!date.matches("\\d{4}-\\d{2}-\\d{2}")) {
            throw new IllegalArgumentException("Formato de fecha inválido. Use YYYY-MM-DD");
        }
        return """
                <soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/"
                                 xmlns:act="%s">
                   <soapenv:Header/>
                   <soapenv:Body>
                      <act:%s>
                         <tcrmQueryAssociatedDate xmlns="">%s</tcrmQueryAssociatedDate>
                      </act:%s>
                   </soapenv:Body>
                </soapenv:Envelope>""".formatted(SOAP_ACTION_TRM_SERVICES, SOAP_ACTION_TRM_QUERY, date, SOAP_ACTION_TRM_QUERY);
    }

    private String sendSoapRequest(String soapRequest) throws Exception {

        Log.debug(K_4103, this);
        HttpClient client = HttpClient.newBuilder()
                .version(HttpClient.Version.HTTP_1_1)
                .build();
        // Asegúrate de incluir todos los headers necesarios
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(SOAP_URL))
                .header("Content-Type", "text/xml;charset=UTF-8")
                .header("Accept", "text/xml")
                .header("SOAPAction", "")  // Valor vacío o el correcto según WSDL
                .POST(HttpRequest.BodyPublishers.ofString(soapRequest))
                .build();
        HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
        return response.body();
    }

    private TrmSFCResponseDto parseSoapResponse(String soapResponse)  {

        try {
            Log.debug(K_4103, this);
            TrmSFCResponseDto response = new TrmSFCResponseDto(
                    "https://www.superfinanciera.gov.co/SuperfinancieraWebServiceTRM"
            );
            TrmSFCResponseDto.Data data = new TrmSFCResponseDto.Data();
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            factory.setNamespaceAware(true);
            DocumentBuilder builder = factory.newDocumentBuilder();
            Document document = builder.parse(new InputSource(new StringReader(soapResponse)));
            // Namespace correcto para buscar los elementos
            data.setUnit(getElementValue(document, "unit"));
            data.setValidityFrom(parseDate(getElementValue(document, "validityFrom")));
            data.setValidityTo(parseDate(getElementValue(document, "validityTo")));
            data.setValue(Double.parseDouble(getElementValue(document, "value")));
            data.setSuccess(Boolean.parseBoolean(getElementValue(document, "success")));
            response.setData(data);
            return response;
        } catch (Exception e) {
            log.error("Error al parsear respuesta SOAP:\n{}", soapResponse);
            Log.debug(K_4103, this, e);
            throw new RuntimeException("Error procesando la respuesta del service", e);
        }
    }

    //private String getElementValue(Document document, namespace String, String elementName) {
    private String getElementValue(Document document, String elementName) {

        Log.debug(K_4103, this);
        NodeList nodes = document.getElementsByTagNameNS(TrmSFCServiceImpl.SOAP_ACTION_TRM_SERVICES, elementName);
        if (nodes.getLength() == 0) {
            // Intentar sin namespace como fallback
            nodes = document.getElementsByTagName(elementName);
            if (nodes.getLength() == 0) {
                throw new RuntimeException("Elemento '" + elementName + "' no encontrado en la respuesta SOAP");
            }
        }
        return nodes.item(0).getTextContent().trim();
    }

    private Date parseDate(String dateStr) {

        try {
            Log.debug(K_4103, this);
            // Ajuste para manejar diferentes formatos de fecha
            String datePart = dateStr.split("T")[0];
            LocalDate localDate = LocalDate.parse(datePart, DateTimeFormatter.ISO_LOCAL_DATE);
            return java.sql.Date.valueOf(localDate);
        } catch (Exception e) {
            Log.debug(K_4103, this, e);
            log.error("Error parseando fecha: {}", dateStr, e);
            return null;
        }
    }
}
