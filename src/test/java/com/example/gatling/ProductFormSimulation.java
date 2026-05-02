package com.example.gatling;

import java.util.Iterator;
import java.util.Map;

import io.gatling.javaapi.core.*;
import io.gatling.javaapi.http.*;

import static io.gatling.javaapi.core.CoreDsl.*;
import static io.gatling.javaapi.http.HttpDsl.*;

/**
 * Gatling performance test for the Product addition form.
 *
 * This simulation:
 * 1. Signs up a test user and logs in to get auth state
 * 2. Sends multipart product data to POST /product/add
 * 3. Measures response times under load
 *
 * Run with: mvn gatling:test
 */
public class ProductFormSimulation extends Simulation {

    private static final String[][] PRODUCT_DATA = {
            {"Liquid Foundation", "Provides full coverage.", "2200", "10% OFF"},
            {"Matte Lipstick", "Long lasting color.", "1500", ""},
            {"Volume Mascara", "For thicker lashes.", "1800", "Buy 1 Get 1"},
            {"Vitamin C Serum", "Brightens the skin.", "2500", ""},
            {"Blush Palette", "Contains 5 shades.", "1700", "15% OFF"}
    };

    HttpProtocolBuilder httpProtocol = http
            .baseUrl("http://localhost:8080/SpringMvcHelloWorld")
            .acceptHeader("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8");

    Iterator<Map<String, Object>> productFeeder = new Iterator<>() {
        private int index = 0;

        @Override
        public boolean hasNext() {
            return true;
        }

        @Override
        public Map<String, Object> next() {
            String[] row = PRODUCT_DATA[index % PRODUCT_DATA.length];
            index++;
            return Map.of(
                    "name", row[0],
                    "description", row[1],
                    "price", row[2],
                    "offer", row[3]
            );
        }
    };

    ScenarioBuilder addProductScenario = scenario("Add Product")
            // Step 1: Sign up a test user (ignore if already exists)
            .exec(
                    http("Sign Up Test User")
                            .post("/api/users/signup")
                            .header("Content-Type", "application/json")
                            .body(StringBody("{\"firstName\":\"gatling\",\"lastName\":\"user\",\"email\":\"gatlingproduct@example.com\",\"password\":\"gatlingpass123\"}"))
                            .check(status().is(200))
            )
            // Step 2: Login via API (though /product/add isn't actually protected in your current intereceptor if disabled, but we login just in case)
            .exec(
                    http("Login to Get Session")
                            .post("/login")
                            .formParam("email", "gatlingproduct@example.com")
                            .formParam("password", "gatlingpass123")
                            .check(status().in(200, 302))
            )
            // Step 3: Submit multipart product form
            .feed(productFeeder)
            .exec(
                    http("Submit Product Form")
                            .post("/product/add")
                            .asMultipartForm()
                            .formParam("name", "#{name}")
                            .formParam("description", "#{description}")
                            .formParam("price", "#{price}")
                            .formParam("offer", "#{offer}")
                            // Mocking a file upload for testing
                            .bodyPart(StringBodyPart("imageFile", "dummy image content").fileName("product.jpg").contentType("image/jpeg"))
                            .check(status().in(200, 302, 303)) // 302 Redirects to /product/summary
            );

    {
        setUp(
                addProductScenario.injectOpen(
                        rampUsers(5).during(5)
                )
        ).protocols(httpProtocol)
         .assertions(
                 global().responseTime().max().lt(5000),       // No request > 5 seconds
                 global().successfulRequests().percent().gt(95.0) // > 95% success rate
         );
    }
}
