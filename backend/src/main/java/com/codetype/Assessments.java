package com.codetype;

import java.security.Principal;
import java.time.*;
import java.util.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import static org.springframework.http.HttpStatus.*;

@RestController
@RequestMapping("/api/v1")
class Assessments {
    private final JdbcClient db;
    private final Library library;

    Assessments(JdbcClient db, Library library) {
        this.db = db;
        this.library = library;
    }

    enum Mode { NORMAL, PHONE }
    record Create(@NotNull UUID contentId, @NotNull Mode mode) {}
    record Session(UUID id, UUID contentId, String mode, String status, OffsetDateTime startedAt,
                   Long durationMs, Integer mistakes, int assisted) {}
    record Submission(@NotEmpty @Size(max=20000) String attempts, @Size(max=20000) List<@NotNull Integer> automatic) {}
    record Result(Session session, int correct, double wpm, double rawWpm, double cpm, double accuracy) {}

    @PostMapping("/assessments")
    @ResponseStatus(CREATED)
    Map<String,Object> create(Principal user, @Valid @RequestBody Create request) {
        var content = library.content(request.contentId);
        UUID id = UUID.randomUUID();
        String guest = Security.token();
        db.sql("""
            insert into assessments(id,content_id,mode,status,user_id,guest_hash)
            values (?,?,?,'READY',?,?)
            """).params(id,content.id(),request.mode.name(),user == null ? null : UUID.fromString(user.getName()),
                user == null ? Security.hash(guest) : null).update();
        return user == null ? Map.of("id",id,"guestToken",guest) : Map.of("id",id);
    }

    private static final String SELECT = """
        select id,content_id,mode,status,started_at,duration_ms,mistakes,assisted from assessments
        """;

    private Session owned(UUID id, Principal user, String guest) {
        return db.sql(SELECT+" where id=? and (user_id=? or guest_hash=?)")
            .params(id,user == null ? null : UUID.fromString(user.getName()),Security.hash(guest))
            .query(Session.class).optional().orElseThrow(() -> new ResponseStatusException(NOT_FOUND));
    }

    private void check(int changed) {
        if (changed != 1) throw new ResponseStatusException(CONFLICT);
    }

    @PostMapping("/assessments/{id}/start")
    void start(@PathVariable UUID id, Principal user, @RequestHeader(value="X-Guest-Token",defaultValue="") String guest) {
        owned(id,user,guest);
        check(db.sql("update assessments set started_at=?,status='IN_PROGRESS' where id=? and status='READY'")
            .params(OffsetDateTime.now(),id).update());
    }

    @PostMapping("/assessments/{id}/abandon")
    void abandon(@PathVariable UUID id, Principal user, @RequestHeader(value="X-Guest-Token",defaultValue="") String guest) {
        owned(id,user,guest);
        check(db.sql("update assessments set status='ABANDONED' where id=? and status in ('READY','IN_PROGRESS')")
            .param(id).update());
    }

    @PostMapping("/assessments/{id}/complete")
    Result complete(@PathVariable UUID id, Principal user, @RequestHeader(value="X-Guest-Token",defaultValue="") String guest,
                    @Valid @RequestBody Submission input) {
        Session session = owned(id,user,guest);
        if (!session.status.equals("IN_PROGRESS")) throw new ResponseStatusException(CONFLICT);
        long elapsed = Duration.between(session.startedAt,OffsetDateTime.now()).toMillis();
        if (elapsed < 1 || elapsed > 3600000) throw new ResponseStatusException(CONFLICT);
        String code = library.content(session.contentId).code();
        int cursor = 0;
        for (char attempt : input.attempts.toCharArray()) {
            if (cursor == code.length()) throw new ResponseStatusException(BAD_REQUEST);
            if (attempt == code.charAt(cursor)) cursor++;
        }
        if (cursor != code.length()) throw new ResponseStatusException(BAD_REQUEST);
        int assisted = 0, previous = -1;
        if (input.automatic != null) {
            for (int index : input.automatic) {
                if (index <= previous || index >= cursor)
                    throw new ResponseStatusException(BAD_REQUEST);
                char c = code.charAt(index);
                boolean indent = c == ' ' && code.substring(code.lastIndexOf('\n', index) + 1, index).isBlank();
                if (!indent && ")]}\"'".indexOf(c) < 0)
                    throw new ResponseStatusException(BAD_REQUEST);
                previous = index;
                assisted++;
            }
            if (assisted == cursor) throw new ResponseStatusException(BAD_REQUEST);
        }
        check(db.sql("""
            update assessments set status='COMPLETED',duration_ms=?,mistakes=?,assisted=?
            where id=? and status='IN_PROGRESS'
            """).params(elapsed,input.attempts.length()-cursor,assisted,id).update());
        return result(owned(id,user,guest),cursor);
    }

    private Result result(Session session, int length) {
        int correct = length - session.assisted;
        double minutes = session.durationMs / 60000.0;
        int total = correct + session.mistakes;
        return new Result(session,correct,correct/5.0/minutes,total/5.0/minutes,total/minutes,100.0*correct/total);
    }

    @GetMapping("/assessments/{id}/result")
    Result resultById(@PathVariable UUID id, Principal user, @RequestHeader(value="X-Guest-Token",defaultValue="") String guest) {
        Session session = owned(id,user,guest);
        if (!session.status.equals("COMPLETED")) throw new ResponseStatusException(CONFLICT);
        return result(session,library.content(session.contentId).code().length());
    }

    @GetMapping("/users/me/assessments")
    List<Result> history(Principal user) {
        var lengths = db.sql("select id,char_length(code) from practice_contents")
            .query((rs,i) -> Map.entry(rs.getObject(1,UUID.class),rs.getInt(2))).list().stream()
            .collect(java.util.stream.Collectors.toMap(Map.Entry::getKey,Map.Entry::getValue));
        return db.sql(SELECT+" where user_id=? and status='COMPLETED' order by started_at desc limit 100")
            .param(UUID.fromString(user.getName())).query(Session.class).list().stream()
            .map(s -> result(s,lengths.get(s.contentId))).toList();
    }
}

