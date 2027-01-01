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
    @Autowired Library library;
    static final String API="/api/v1/";

    @Test void sqlKeywordsAndCallsIgnoreCaseButNamesAndLiteralsDoNot() {
        String code = "SELECT count(id), \"SELECT\", 'it''s FROM' FROM orders";
        var mask = Assessments.sqlCaseMask(code);
        org.junit.jupiter.api.Assertions.assertTrue(mask.get(0));
        org.junit.jupiter.api.Assertions.assertTrue(mask.get(code.indexOf("count")));
        org.junit.jupiter.api.Assertions.assertTrue(mask.get(code.lastIndexOf("FROM")));
        org.junit.jupiter.api.Assertions.assertEquals(15, mask.cardinality());
    }

    @Test void practiceCodeHasNoCommentsAndLongSnippets() {
        for (var exercise : library.contents("", "", "", false)) {
            String code = exercise.code();
            org.junit.jupiter.api.Assertions.assertFalse(code.lines().map(String::stripLeading)
                .anyMatch(line -> line.startsWith("//") || line.startsWith("# ") || line.startsWith("--")),
                exercise.title());
            if (exercise.contentType().equals("SNIPPET")) {
                org.junit.jupiter.api.Assertions.assertTrue(code.lines().count() >= 120, exercise.title());
            }
        }
    }

    @Test void cppExercisesUseOneNamespaceDirective() {
        var exercises = library.contents("cpp", "", "", false);
        org.junit.jupiter.api.Assertions.assertEquals(6, exercises.size());
        for (var exercise : exercises) {
            String code = exercise.code();
            org.junit.jupiter.api.Assertions.assertFalse(code.contains("std::"));
            org.junit.jupiter.api.Assertions.assertEquals(1L,
                code.lines().filter("using namespace std;"::equals).count());
        }
    }

    @Test void timedRotationWrapsFromEveryStartingExercise() {
        for (var language : library.languages()) {
            for (String kind : java.util.List.of("FUNCTION", "SNIPPET")) {
                var group = library.contents(language.slug(), kind, "", false);
                org.junit.jupiter.api.Assertions.assertEquals(3, group.size());
                for (int start = 0; start < group.size(); start++) {
                    var first = group.get(start);
                    var second = group.get((start + 1) % group.size());
                    var third = group.get((start + 2) % group.size());
                    int chars = (first.code() + second.code()).replace("\r", "").length() + 1;
                    int lines = (int)(first.code().lines().count() + second.code().lines().count());
                    var intervals = new java.util.ArrayList<Analytics.Interval>();
                    for (int i = 1; i <= 15; i++) {
                        int hits = i == 15 ? chars : 0;
                        intervals.add(new Analytics.Interval(i, hits, hits, i == 15 ? lines : 0));
                    }
                    new Analytics(java.util.UUID.randomUUID(), first.id(), Assessments.Mode.NORMAL,
                        15, 0, false, 15, chars, chars, 0, lines, 0, 0, null,
                        java.util.List.of(first.id(), second.id()), intervals).validate(library);
                    org.junit.jupiter.api.Assertions.assertTrue(third.code().lines().count() >= 50);
                }
            }
        }
    }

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
        String phone = body.replace("90000000-", "91000000-")
            .replace("\"NORMAL\"", "\"PHONE\",\"deletes\":1,\"progress\":26");
        mvc.perform(post(path).header("Authorization",token).contentType("application/json")
            .content(phone.replace("\"deletes\":1", "\"deletes\":2"))).andExpect(status().isBadRequest());
        mvc.perform(post(path).header("Authorization",token).contentType("application/json")
            .content(phone)).andExpect(status().isOk()).andExpect(jsonPath("$.session.mode").value("PHONE"));
    }

    @Test void guest() throws Exception {
        mvc.perform(get(API+"languages")).andExpect(jsonPath("$.length()").value(7));
        practice("X-Guest-Token","");
    }

    void practice(String header,String token) throws Exception {
        var content = json.readTree(mvc.perform(get(API+"contents?language=c&contentType=SNIPPET"))
            .andExpect(jsonPath("$.length()").value(3)).andReturn().getResponse().getContentAsString()).get(0);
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
            .content(json.writeValueAsString(java.util.Map.of("attempts","x"+content.get("code").asText())));
        mvc.perform(complete).andExpect(status().isOk()).andExpect(jsonPath("$.session.mistakes").value(1));
        mvc.perform(complete).andExpect(status().isConflict());
        mvc.perform(get(path+"/result")).andExpect(status().isNotFound());
    }
}
