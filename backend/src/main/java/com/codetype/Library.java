package com.codetype;

import java.util.*;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import static org.springframework.http.HttpStatus.NOT_FOUND;

@RestController
@RequestMapping("/api/v1")
class Library {
    private final JdbcClient db;
    Library(JdbcClient db) { this.db = db; }

    record Language(UUID id, String name, String slug, String fileExtension) {}
    record Content(UUID id, String language, String title, String contentType, String difficulty, String code, boolean active) {
        public boolean isLongFunction() {
            return contentType.equals("FUNCTION") && code.lines().count() >= 50;
        }
    }

    @GetMapping("/languages")
    List<Language> languages() {
        return db.sql("select * from programming_languages order by name").query(Language.class).list();
    }

    static final String SELECT = """
        select c.id,l.slug as language,c.title,c.content_type,c.difficulty,c.code,c.active
        from practice_contents c join programming_languages l on c.language_id=l.id
        """;

    @GetMapping("/contents")
    List<Content> contents(@RequestParam(defaultValue="") String language,
                           @RequestParam(defaultValue="") String contentType,
                           @RequestParam(defaultValue="") String difficulty,
                           @RequestParam(defaultValue="false") boolean includeArchived) {
        return db.sql(SELECT + """
            where (active or ?) and (?='' or l.slug=?) and (?='' or content_type=?) and (?='' or difficulty=?)
            order by c.id
            """).params(includeArchived,language,language,contentType,contentType,difficulty,difficulty)
            .query(Content.class).list();
    }

    @GetMapping("/contents/{id}")
    Content content(@PathVariable UUID id) {
        return db.sql(SELECT+" where c.id=?").param(id).query(Content.class).optional()
            .orElseThrow(() -> new ResponseStatusException(NOT_FOUND));
    }
}
