-- DDL
-- create, alter, drop
drop database if exists telegram;
create database telegram;
use telegram;

DROP TABLE IF EXISTS users;
create table users(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 # id serial, 
 firstname varchar(100),
 lastname varchar(100) COMMENT 'фамилия',
 login varchar(100),
 email varchar(100) unique,
 password_hash varchar(256),
 phone bigint UNSIGNED UNIQUE,

INDEX idx_users_username(firstname, lastname)
) COMMENT 'пользователи';

# 1 x 1
DROP TABLE IF EXISTS user_settings;
CREATE TABLE user_settings(
user_id bigint UNSIGNED NOT NULL,
is_premium_account bit, 
is_night_mode_enabled bit,
color_scheme enum('classic', 'day', 'tinted','night'),
language_user enum('english', 'russian', 'french', 'german', 'belorussian'),
status_text varchar(70),
notifications_and_sounds JSON,
created_at datetime DEFAULT now()
);

ALTER TABLE user_settings ADD CONSTRAINT fk_user_settings_user_id
FOREIGN KEY (user_id) REFERENCES users(id)
ON UPDATE CASCADE
ON DELETE RESTRICT;

ALTER TABLE users ADD COLUMN birthday datetime;
ALTER TABLE users MODIFY COLUMN birthday date;
ALTER TABLE users RENAME COLUMN birthday TO date_of_birth;
# ALTER TABLE users DROP COLUMN date_of_birth;

/* DROP TABLE IF EXISTS media_types;
CREATE TABLE media_types(
id serial,
name varchar(50)
); */

DROP TABLE IF EXISTS private_messages;
CREATE TABLE private_messages(
id serial,
sender_id BIGINT UNSIGNED NOT NULL,
receiver_id BIGINT UNSIGNED NOT NULL,
reply_to_id bigint UNSIGNED NULL,
media_type enum('text', 'image', 'audio', 'video'),
# media_type_id BIGINT UNSIGNED NOT NULL
body text,
filename varchar(200),
created_at datetime DEFAULT now(),

# PRIMARY KEY (`id`),
FOREIGN KEY (sender_id) REFERENCES users(id),
FOREIGN KEY (receiver_id) REFERENCES users(id),
FOREIGN KEY (reply_to_id) REFERENCES private_messages(id)
);

ALTER TABLE user_settings ADD PRIMARY KEY (user_id);
# ALTER TABLE user_settings MODIFY COLUMN user_id bigint UNSIGNED NOT NULL PRIMARY KEY;

DROP TABLE IF EXISTS `groups`;
CREATE TABLE `groups`(
id serial,
title varchar(45),
icon varchar(45),
invite_link varchar(100),
settings json,
owner_user_id bigint UNSIGNED NOT NULL,
is_private bit,
created_at datetime DEFAULT now(),

FOREIGN KEY (owner_user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS group_members;
CREATE TABLE group_members(
id serial,
group_id bigint UNSIGNED NOT NULL,
user_id bigint UNSIGNED NOT NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (user_id) REFERENCES users(id),
FOREIGN KEY (group_id) REFERENCES `groups`(id)
);

DROP TABLE IF EXISTS group_messages;
CREATE TABLE group_messages(
id serial,
group_id bigint UNSIGNED NOT NULL,
sender_id bigint UNSIGNED NOT NULL,
reply_to_id bigint UNSIGNED NULL,
media_type enum('text', 'image', 'audio', 'video'),
body text,
filename varchar(200) NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (group_id) REFERENCES `groups`(id),
FOREIGN KEY (sender_id) REFERENCES users(id),
FOREIGN KEY (reply_to_id) REFERENCES group_messages(id)
);

DROP TABLE IF EXISTS channels;
CREATE TABLE channels(
id serial,
title varchar(45),
icon varchar(45),
invite_link varchar(100),
settings json,
owner_user_id bigint UNSIGNED NOT NULL,
is_private bit,
created_at datetime DEFAULT now(),

FOREIGN KEY (owner_user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS channel_subscribers;
CREATE TABLE channel_subscribers(
channel_id bigint UNSIGNED NOT NULL,
user_id bigint UNSIGNED NOT NULL,
status enum ('requested', 'joined', 'left'),
created_at datetime DEFAULT now(),
updated_at datetime ON UPDATE now(),

PRIMARY KEY (user_id, channel_id),
FOREIGN KEY (channel_id) REFERENCES channels(id),
FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS channel_messages;
CREATE TABLE channel_messages(
id serial,
channel_id bigint UNSIGNED NOT NULL,
sender_id bigint UNSIGNED NOT NULL,
media_type enum('text', 'image', 'audio', 'video'),
body text,
filename varchar(200) NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (channel_id) REFERENCES channels(id),
FOREIGN KEY (sender_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS saved_messages;
CREATE TABLE saved_messages(
id serial,
user_id bigint UNSIGNED NOT NULL,
body text,
created_at datetime DEFAULT now(),

FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS reactions_list;
CREATE TABLE reactions_list(
id serial,
code varchar(1)
)DEFAULT charset=utf8mb4 COLLATE utf8mb4_unicode_ci;

DROP TABLE IF EXISTS private_message_reactions;
CREATE TABLE private_message_reactions(
reaction_id bigint UNSIGNED NOT NULL,
message_id bigint UNSIGNED NOT NULL,
user_id bigint UNSIGNED NOT NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (reaction_id) REFERENCES reactions_list(id),
FOREIGN KEY (message_id) REFERENCES private_messages(id),
FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS channel_message_reactions;
CREATE TABLE channel_message_reactions(
reaction_id bigint UNSIGNED NOT NULL,
message_id bigint UNSIGNED NOT NULL,
user_id bigint UNSIGNED NOT NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (reaction_id) REFERENCES reactions_list(id),
FOREIGN KEY (message_id) REFERENCES channel_messages(id),
FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS group_message_reactions;
CREATE TABLE group_message_reactions(
reaction_id bigint UNSIGNED NOT NULL,
message_id bigint UNSIGNED NOT NULL,
user_id bigint UNSIGNED NOT NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (reaction_id) REFERENCES reactions_list(id),
FOREIGN KEY (message_id) REFERENCES group_messages(id),
FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS stories;
CREATE TABLE stories(
id serial,
user_id bigint UNSIGNED NOT NULL,
caption varchar(140),
filename varchar(100),
views_count int UNSIGNED,
created_at datetime DEFAULT now(),

FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS stories_likes;
CREATE TABLE stories_likes(
id serial,
story_id bigint UNSIGNED NOT NULL,
user_id bigint UNSIGNED NOT NULL,
created_at datetime DEFAULT now(),

FOREIGN KEY (story_id) REFERENCES stories(id),
FOREIGN KEY (user_id) REFERENCES users(id)

);

DROP TABLE IF EXISTS contacts;
CREATE TABLE contacts(
    user_id BIGINT UNSIGNED NOT NULL COMMENT 'владелец контакта',
    contact_id BIGINT UNSIGNED NOT NULL COMMENT 'человек в списке контактов',
    firstname VARCHAR(100) DEFAULT NULL,
    lastname VARCHAR(100) DEFAULT NULL, 
    userpic VARCHAR(100) COMMENT 'фотка контакта, имя файла',
    date_added DATETIME,
    
    FOREIGN KEY (user_id) REFERENCES users (id),
    FOREIGN KEY (contact_id) REFERENCES users (id)
);
