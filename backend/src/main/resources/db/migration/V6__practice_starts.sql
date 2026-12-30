create table practice_starts (
    user_id uuid not null references users(id),
    session_id uuid not null,
    started_at timestamp with time zone default current_timestamp not null,
    primary key (user_id, session_id)
);
create index assessment_duration on assessments(duration_ms, status);
