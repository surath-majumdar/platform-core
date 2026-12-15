package com.example.demo;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Reference test shipped by the IDP template.
 * It is the pattern developers (and Copilot/Claude) follow for every new endpoint.
 */
@SpringBootTest
@AutoConfigureMockMvc
@DisplayName("GET /api/hello")
class HelloEndpointTest {

    private static final String PATH = "/api/hello";

    @Autowired
    private MockMvc mockMvc;

    @Test
    @DisplayName("returns HTTP 200 with a JSON body")
    void returnsOkWithJson() throws Exception {
        mockMvc.perform(get(PATH))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON));
    }

    @Test
    @DisplayName("returns governance metadata (service, costCenter, status)")
    void returnsGovernanceMetadata() throws Exception {
        mockMvc.perform(get(PATH))
                .andExpect(jsonPath("$.service").value("${{ values.name }}"))
                .andExpect(jsonPath("$.costCenter").value("${{ values.costCenter }}"))
                .andExpect(jsonPath("$.status").value("UP"));
    }

    @Test
    @DisplayName("returns the expected message")
    void returnsMessage() throws Exception {
        mockMvc.perform(get(PATH))
                .andExpect(jsonPath("$.message").value("Governed Spring Boot service running on OrbStack Kubernetes"));
    }
}
