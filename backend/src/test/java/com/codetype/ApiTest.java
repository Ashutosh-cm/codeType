package com.codetype;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class ApiTest {
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    static final String API="/api/v1/";

    @Test void account() throws Exception {
        String body = """
            {"username":"tester","email":"tester@example.org","password":"test-pass"}
            """;
        mvc.perform(get(API+"users/me")).andExpect(status().isUnauthorized());
        mvc.perform(post(API+"auth/register").contentType("application/json").content(body))
            .andExpect(status().isCreated());
        mvc.perform(post(API+"auth/register").contentType("application/json").content(body))
            .andExpect(status().isConflict());
        var response = mvc.perform(post(API+"auth/login").contentType("application/json").content(body))
            .andExpect(status().isOk()).andReturn().getResponse();
        String bearer = "Bearer "+json.readTree(response.getContentAsString()).get("accessToken").asText();
        mvc.perform(get(API+"users/me").header("Authorization",bearer))
            .andExpect(jsonPath("$.username").value("tester"));
        Cookie cookie = response.getCookie("refresh");
        mvc.perform(post(API+"auth/refresh").cookie(cookie).header("X-CodeType","1")).andExpect(status().isOk());
        mvc.perform(post(API+"auth/refresh").cookie(cookie).header("X-CodeType","1")).andExpect(status().isUnauthorized());
        practice("Authorization",bearer);
        mvc.perform(get(API+"users/me/assessments").header("Authorization",bearer))
            .andExpect(jsonPath("$.length()").value(1));
    }

    @Test void guest() throws Exception {
        mvc.perform(get(API+"languages")).andExpect(jsonPath("$.length()").value(7));
        practice("X-Guest-Token","");
    }

    void practice(String header,String token) throws Exception {
        var content = json.readTree(mvc.perform(get(API+"contents?language=c&contentType=SNIPPET"))
            .andExpect(jsonPath("$.length()").value(1)).andReturn().getResponse().getContentAsString()).get(0);
        var session = json.readTree(mvc.perform(post(API+"assessments").header(header,token)
            .contentType("application/json").content("{\"mode\":\"NORMAL\",\"contentId\":"+content.get("id")+"}"))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString());
        if (token.isEmpty()) token = session.get("guestToken").asText();
        String path = API+"assessments/"+session.get("id").asText();
        mvc.perform(post(path+"/start")).andExpect(status().isNotFound());
        mvc.perform(post(path+"/start").header(header,token)).andExpect(status().isOk());
        mvc.perform(post(path+"/complete").header(header,token).contentType("application/json")
            .content("{\"attempts\":\"partial\"}")).andExpect(status().isBadRequest());
        var complete = post(path+"/complete").header(header,token).contentType("application/json")
            .content("{\"attempts\":\"xint count = 0;\"}");
        mvc.perform(complete).andExpect(status().isOk()).andExpect(jsonPath("$.session.mistakes").value(1));
        mvc.perform(complete).andExpect(status().isConflict());
        mvc.perform(get(path+"/result")).andExpect(status().isNotFound());
    }
}
