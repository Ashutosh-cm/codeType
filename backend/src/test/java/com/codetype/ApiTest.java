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

    @Test void analytics() throws Exception {
        String account = """
            {"username":"analytics","email":"analytics@example.org","password":"test-pass"}
            """;
        var auth = mvc.perform(post(API+"auth/register").contentType("application/json").content(account))
            .andExpect(status().isCreated()).andReturn().getResponse();
        String token = "Bearer "+json.readTree(auth.getContentAsString()).get("accessToken").asText();
        String path = API+"users/me/assessments";
        String dashboard = API+"users/me/dashboard";
        mvc.perform(get(dashboard)).andExpect(status().isUnauthorized());
        for (int i=0;i<2;i++)
            mvc.perform(post(API+"users/me/starts/90000000-0000-4000-8000-000000000001")
                .header("Authorization",token)).andExpect(status().isOk());
        mvc.perform(get(dashboard).header("Authorization",token))
            .andExpect(jsonPath("$.started").value(1)).andExpect(jsonPath("$.results").isEmpty());
        String body = """
            {"id":"90000000-0000-4000-8000-000000000001","contentId":"10000000-0000-4000-8000-000000000001",
            "mode":"NORMAL","elapsed":1.5,"attempts":27,"correct":26,"corrected":1,"linesCompleted":1,
            "completed":["10000000-0000-4000-8000-000000000001"],
            "intervals":[{"end":1,"delta":20,"hits":19,"lines":0},{"end":1.5,"delta":7,"hits":7,"lines":1}]}
            """;
        mvc.perform(post(path).contentType("application/json").content(body)).andExpect(status().isUnauthorized());
        mvc.perform(post(path).header("Authorization",token).contentType("application/json")
            .content(body.replace("1.5","2.5"))).andExpect(status().isBadRequest());
        for (int i=0;i<2;i++) mvc.perform(post(path).header("Authorization",token).contentType("application/json")
            .content(body)).andExpect(status().isOk()).andExpect(jsonPath("$.wpm").value(208));
        mvc.perform(get(path).header("Authorization",token)).andExpect(jsonPath("$.length()").value(1));
        mvc.perform(get(dashboard).header("Authorization",token))
            .andExpect(jsonPath("$.started").value(1)).andExpect(jsonPath("$.results[0].wpm").value(208));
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
