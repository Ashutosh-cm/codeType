package com.codetype;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.core.JsonProcessingException;
import org.springframework.dao.DuplicateKeyException;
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
    // Keep SQL token boundaries consistent with frontend/src/sql.ts.
    private static final java.util.regex.Pattern SQL_TOKENS = java.util.regex.Pattern.compile(
        "'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"|\\$\\w*\\$|\\b(?:ALL|AND|ARRAY|AS|ASC|BEGIN|BETWEEN|BY|CASE|"
            + "CONTINUE|CREATE|CROSS|CURRENT|DECLARE|DEFAULT|DELETE|DESC|DISTINCT|DO|ELSE|ELSIF|END|EXCEPT|EXISTS|"
            + "FALSE|FETCH|FOR|FOREACH|FROM|FULL|FUNCTION|GROUP|HAVING|IF|IMMUTABLE|IN|INNER|INSERT|INTEGER|"
            + "INTERSECT|INTO|IS|JOIN|LANGUAGE|LEFT|LIKE|LIMIT|LOOP|NOT|NULL|OFFSET|ON|OR|ORDER|OUTER|OVER|"
            + "PARTITION|PLPGSQL|PRECEDING|RECURSIVE|REPLACE|RETURN|RETURNS|RIGHT|ROW|ROWS|SELECT|SET|STRICT|TABLE|"
            + "TEXT|THEN|TRUE|UNBOUNDED|UNION|UPDATE|VALUES|WHEN|WHERE|WHILE|WITH)\\b|\\b(?:ABS|ARRAY_APPEND|AVG|"
            + "CARDINALITY|COALESCE|COUNT|DENSE_RANK|GREATEST|LAG|LEAD|LEAST|LENGTH|LOWER|MAX|MIN|RANK|ROUND|"
            + "ROW_NUMBER|SUBSTR|SUBSTRING|SUM|TRIM|UPPER)(?=\\s*\\()",
        java.util.regex.Pattern.CASE_INSENSITIVE);

    static BitSet sqlCaseMask(String code) {
        var mask = new BitSet();
        var tokens = SQL_TOKENS.matcher(code);
        while (tokens.find()) {
            if (Character.isLetter(code.charAt(tokens.start()))) mask.set(tokens.start(), tokens.end());
        }
        return mask;
    }
    private final JdbcClient db;
    private final Library library;

    private final ObjectMapper json;
    Assessments(JdbcClient db, Library library, ObjectMapper json) {
        this.json = json;
        this.db = db;
        this.library = library;
    }

    enum Mode { NORMAL, PHONE }
    record Create(@NotNull UUID contentId, @NotNull Mode mode) {}
    record Session(UUID id, UUID contentId, String mode, String status, OffsetDateTime startedAt,
                   Long durationMs, Integer mistakes, int assisted, @JsonIgnore String telemetry) {}
    record Submission(@NotEmpty @Size(max=20000) String attempts, @Size(max=20000) List<@NotNull Integer> automatic) {}
    record Result(Session session, int correct, double wpm, double rawWpm, double cpm, double accuracy, String scope, Double consistency) {}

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
        select id,content_id,mode,status,started_at,duration_ms,mistakes,assisted,telemetry from assessments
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
        var content = library.content(session.contentId);
        String code = content.code();
        var mask = content.language().equals("sql") ? sqlCaseMask(code) : new BitSet();
        int cursor = 0;
        for (char attempt : input.attempts.toCharArray()) {
            if (cursor == code.length()) throw new ResponseStatusException(BAD_REQUEST);
            char expected = code.charAt(cursor);
            if (attempt == expected || (mask.get(cursor) &&
                    Character.toLowerCase(attempt) == Character.toLowerCase(expected))) cursor++;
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

    @PostMapping("/users/me/assessments")
    Result save(Principal user, @Valid @RequestBody Analytics data) throws JsonProcessingException {
        data.validate(library);
        String payload = json.writeValueAsString(data);
        try {
            db.sql("""
                insert into assessments(id,user_id,content_id,mode,status,started_at,duration_ms,mistakes,assisted,telemetry)
                values (?,?,?,?,'COMPLETED',?,?,?,?,?)
                """).params(data.id(),UUID.fromString(user.getName()),data.contentId(),data.mode().name(),
                    OffsetDateTime.now().minusNanos(Math.round(data.elapsed()*1e9)),Math.round(data.elapsed()*1000),
                    data.attempts()-data.correct(),data.assisted(),payload).update();
        } catch (DuplicateKeyException duplicate) {
            // A retry is valid only for the same owner and immutable submission.
            if (!payload.equals(owned(data.id(),user,"").telemetry)) throw new ResponseStatusException(CONFLICT);
        }
        return result(owned(data.id(),user,""),0);
    }

    private Result result(Session session, int length) {
        if (session.telemetry != null) {
            try {
                var data = json.readValue(session.telemetry,Analytics.class);
                String scope = data.seconds()>0 ? data.seconds()+"s" : data.lines()>0 ? data.lines()+" lines" : "Full";
                return new Result(session,data.correct(),data.speed(data.correct()),data.speed(data.attempts()),
                    data.speed(data.attempts())*5,100.0*data.correct()/data.attempts(),scope,data.consistency());
            } catch (JsonProcessingException ex) {
                throw new IllegalStateException("Invalid saved analytics",ex);
            }
        }
        int correct = length - session.assisted;
        double minutes = session.durationMs / 60000.0;
        int total = correct + session.mistakes;
        return new Result(session,correct,correct/5.0/minutes,total/5.0/minutes,total/minutes,100.0*correct/total,null,null);
    }

    @GetMapping("/assessments/{id}/result")
    Result resultById(@PathVariable UUID id, Principal user, @RequestHeader(value="X-Guest-Token",defaultValue="") String guest) {
        Session session = owned(id,user,guest);
        if (!session.status.equals("COMPLETED")) throw new ResponseStatusException(CONFLICT);
        return result(session,library.content(session.contentId).code().length());
    }

    @PostMapping("/users/me/starts/{id}")
    void recordStart(Principal user, @PathVariable UUID id) {
        try {
            db.sql("insert into practice_starts(user_id,session_id) values (?,?)")
                .params(UUID.fromString(user.getName()),id).update();
        } catch (DuplicateKeyException alreadyStarted) {
            // A repeated start for the same account and session counts once.
        }
    }

    record Dashboard(OffsetDateTime joined, long started, int rank, int participants, List<Result> results) {}

    @GetMapping("/users/me/dashboard")
    Dashboard dashboard(Principal user) {
        UUID owner = UUID.fromString(user.getName());
        var joined = db.sql("select created_at from users where id=?").param(owner)
            .query(OffsetDateTime.class).single();
        long started = db.sql("""
            select count(*) from (
                select session_id from practice_starts where user_id=?
                union select id from assessments where user_id=? and started_at is not null
            ) starts
            """).params(owner,owner).query(Long.class).single();
        var best = new HashMap<UUID,Integer>();
        db.sql("""
            select user_id, telemetry from assessments where status='COMPLETED'
            and duration_ms=15000 and user_id is not null and telemetry is not null
            """).query((rs,n) -> {
                try {
                    var data = json.readTree(rs.getString(2));
                    if (data.path("seconds").asInt()==15)
                        best.merge(rs.getObject(1,UUID.class),data.path("correct").asInt(),Math::max);
                    return n;
                } catch (JsonProcessingException e) {
                    throw new IllegalStateException(e);
                }
            }).list();
        int rank = best.containsKey(owner) ? 1+(int)best.values().stream().filter(v -> v>best.get(owner)).count() : 0;
        return new Dashboard(joined,started,rank,best.size(),results(user,""));
    }

    @GetMapping("/users/me/assessments")
    List<Result> history(Principal user) {
        return results(user," limit 100");
    }

    private List<Result> results(Principal user, String limit) {
        var lengths = db.sql("select id,char_length(code) from practice_contents")
            .query((rs,i) -> Map.entry(rs.getObject(1,UUID.class),rs.getInt(2))).list().stream()
            .collect(java.util.stream.Collectors.toMap(Map.Entry::getKey,Map.Entry::getValue));
        return db.sql(SELECT+" where user_id=? and status='COMPLETED' order by started_at desc"+limit)
            .param(UUID.fromString(user.getName())).query(Session.class).list().stream()
            .map(s -> result(s,lengths.get(s.contentId))).toList();
    }
}

