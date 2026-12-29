package com.codetype;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.*;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.security.Principal;
import static org.springframework.http.HttpStatus.*;

@RestController
@RequestMapping("/api/v1")
class Auth {
    private final JdbcClient db;
    private final JwtEncoder encoder;
    private final BCryptPasswordEncoder passwords = new BCryptPasswordEncoder();
    private final String dummy = passwords.encode(Security.token());
    @Value("${app.secure-cookie}") boolean secure;

    Auth(JdbcClient db, JwtEncoder encoder) {
        this.db = db;
        this.encoder = encoder;
    }

    record Registration(@NotNull @Pattern(regexp="[a-zA-Z0-9_]{3,32}") String username,
                        @NotBlank @Email @Size(max=254) String email,
                        @NotBlank @Size(min=8,max=72) String password) {}
    record Login(@NotBlank @Email @Size(max=254) String email,
                 @NotBlank @Size(max=72) String password) {}
    record User(UUID id, String username, String email) {}
    record Credentials(UUID id, String passwordHash) {}

    private void validate(String password) {
        if (password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72)
            throw new ResponseStatusException(BAD_REQUEST);
    }

    @PostMapping("/auth/register")
    @Transactional
    public ResponseEntity<?> register(@Valid @RequestBody Registration form) {
        validate(form.password);
        UUID id = UUID.randomUUID();
        try {
            db.sql("insert into users(id,username,email,password_hash) values (?,?,?,?)")
                .params(id, form.username.toLowerCase(Locale.ROOT), form.email.toLowerCase(Locale.ROOT),
                    passwords.encode(form.password)).update();
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(CONFLICT);
        }
        return issue(id, CREATED);
    }

    @PostMapping("/auth/login")
    ResponseEntity<?> login(@Valid @RequestBody Login form) {
        validate(form.password);
        Credentials row = db.sql("select id,password_hash from users where email=?")
            .param(form.email.toLowerCase(Locale.ROOT)).query(Credentials.class)
            .optional().orElse(new Credentials(null,dummy));
        if (!passwords.matches(form.password,row.passwordHash) || row.id == null)
            throw new ResponseStatusException(UNAUTHORIZED);
        return issue(row.id, OK);
    }

    @GetMapping("/users/me")
    User me(Principal principal) {
        return db.sql("select id,username,email from users where id=?")
            .param(UUID.fromString(principal.getName())).query(User.class).single();
    }

    private String cookie(String value, int days) {
        return ResponseCookie.from("refresh",value).httpOnly(true).secure(secure).sameSite("Strict")
            .path("/api/v1/auth").maxAge(Duration.ofDays(days)).build().toString();
    }

    private ResponseEntity<?> issue(UUID id, HttpStatus status) {
        Instant now = Instant.now();
        var claims = JwtClaimsSet.builder().subject(id.toString()).issuedAt(now)
            .id(UUID.randomUUID().toString()).expiresAt(now.plusSeconds(900)).build();
        var header = JwsHeader.with(MacAlgorithm.HS256).build();
        String access = encoder.encode(JwtEncoderParameters.from(header,claims)).getTokenValue();
        String refresh = Security.token();
        db.sql("insert into refresh_tokens values (?,?,?)")
            .params(Security.hash(refresh),id,OffsetDateTime.now().plusDays(14)).update();
        return ResponseEntity.status(status).header("Set-Cookie",cookie(refresh,14))
            .body(Map.of("accessToken",access,"expiresIn",900));
    }

    @Transactional
    @PostMapping(value="/auth/refresh", headers="X-CodeType=1")
    public ResponseEntity<?> refresh(@CookieValue(defaultValue="") String refresh) {
        String hash = Security.hash(refresh);
        UUID id = db.sql("select user_id from refresh_tokens where token_hash=? and expires_at>current_timestamp")
            .param(hash).query(UUID.class).optional().orElseThrow(() -> new ResponseStatusException(UNAUTHORIZED));
        if (revoke(hash) != 1) throw new ResponseStatusException(UNAUTHORIZED);
        return issue(id, OK);
    }

    private int revoke(String hash) {
        return db.sql("delete from refresh_tokens where token_hash=?").param(hash).update();
    }

    @PostMapping(value="/auth/logout", headers="X-CodeType=1")
    ResponseEntity<?> logout(@CookieValue(defaultValue="") String refresh) {
        revoke(Security.hash(refresh));
        return ResponseEntity.noContent().header("Set-Cookie",cookie("",0)).build();
    }
}
