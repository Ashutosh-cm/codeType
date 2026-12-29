create table users (
    id uuid primary key,
    username varchar(32) unique not null,
    email varchar(254) unique not null,
    password_hash varchar(100) not null,
    created_at timestamp with time zone default current_timestamp not null
);
create table refresh_tokens (
    token_hash varchar(64) primary key,
    user_id uuid not null references users(id),
    expires_at timestamp with time zone not null
);
create index token_expiry on refresh_tokens(expires_at);
create table programming_languages (
    id uuid primary key,
    name varchar(40) unique not null,
    slug varchar(20) unique not null,
    file_extension varchar(10) not null
);
create table practice_contents (
    id uuid primary key,
    language_id uuid not null references programming_languages(id),
    title varchar(100) not null,
    content_type varchar(20) not null,
    difficulty varchar(12) not null,
    code text not null
);
create table assessments (
    id uuid primary key,
    user_id uuid references users(id),
    guest_hash varchar(64),
    content_id uuid not null references practice_contents(id),
    mode varchar(10) not null check(mode in ('NORMAL','PHONE')),
    status varchar(16) not null,
    created_at timestamp with time zone default current_timestamp not null,
    started_at timestamp with time zone,
    duration_ms bigint,
    mistakes integer,
    check ((user_id is null) <> (guest_hash is null))
);
create index history on assessments(user_id,status,started_at);
