package com.idgroup.Intermediary.sTrmVercelUrl;

import com.idgroup.Intermediary.zValidation.Log;
import kong.unirest.HttpResponse;
import kong.unirest.Unirest;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.select.Elements;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.K_4403;

@RestController
@RequestMapping("/api/trmVercelUrl")
public class TrmVercelUrlController {

    @GetMapping("/List/{date}")
    public Object getTRM(@PathVariable("date") String date)  {

        Log.debug(K_4403, this);
        if (date == null) {
            return new ErrorResponse("Parameter date undefined");
        } else if (!isValidDate(date)) {
            return new ErrorResponse("Date format invalid, must be yyyy-MM-dd");
        }
        HttpResponse<String> response = Unirest.post("https://www.superfinanciera.gov.co/SuperfinancieraWebServiceTRM/TCRMServicesWebService/TCRMServicesWebService")
                .header("Content-Type", "text/xml")
                .body("<Envelope xmlns=\"http://schemas.xmlsoap.org/soap/envelope/\">\n" +
                        "  <Body>\n" +
                        "    <queryTCRM xmlns=\"http://action.trm.services.generic.action.superfinanciera.nexura.sc.com.co/\">\n" +
                        "      <tcrmQueryAssociatedDate xmlns=\"\">" + date + "</tcrmQueryAssociatedDate>\n" +
                        "    </queryTCRM>\n" +
                        "  </Body>\n" +
                        "</Envelope>")
                .asString();
        if (response.getStatus() != 200) {
            return new ErrorResponse("Server error: " + response.getStatus());
        }
        try {
            String xml = response.getBody();
            Document doc = Jsoup.parse(xml, "", org.jsoup.parser.Parser.xmlParser());
            String unit = getText(doc, "unit");
            String validityFrom = getText(doc, "validityFrom");
            String validityTo = getText(doc, "validityTo");
            String value = getText(doc, "value");
            String success = getText(doc, "success");
            Map<String, Object> data = new HashMap<>();
            data.put("unit", unit);
            data.put("validityFrom", parseDate(validityFrom));
            data.put("validityTo", parseDate(validityTo));
            data.put("value", value);
            data.put("success", Boolean.parseBoolean(success));
            return new ApiResponse(data, "URL www.makaw.dev llamada desde la aplicación.");
        } catch (Exception e) {
            Log.debug(K_4403, this, e);
            return new ErrorResponse("Failed to parse response");
        }
    }

    private boolean isValidDate(String dateString) {

        return dateString.matches("^\\d{4}-\\d{2}-\\d{2}$");
    }

    /**
     * Intenta parsear fechas que pueden venir en distintos formatos, incluyendo zona horaria.
     */
    private Date parseDate(String dateString) throws ParseException {

        String[] patterns = {
                "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", // Ejemplo: 2025-04-08T00:00:00.000Z
                "yyyy-MM-dd'T'HH:mm:ssXXX",     // Ejemplo: 2025-04-08T00:00:00-05:00
                "yyyy-MM-dd'T'HH:mm:ss"         // Ejemplo: 2025-04-08T00:00:00
        };
        for (String pattern : patterns) {
            try {
                return new SimpleDateFormat(pattern).parse(dateString);
            } catch (ParseException ignored) {
            }
        }
        throw new ParseException("Unparseable date: " + dateString, 0);
    }

    private String getText(Document doc, String tagName) {

        Elements elements = doc.select(tagName);
        return elements.isEmpty() ? null : Objects.requireNonNull(elements.first()).text();
    }

    public static class ErrorResponse {

        public final String message;

        public ErrorResponse(String message) {

            this.message = message;
        }
    }

    public static class ApiResponse {

        public final Object data;

        public final String web;

        public ApiResponse(Object data, String web) {

            this.data = data;
            this.web = web;
        }
    }
}
