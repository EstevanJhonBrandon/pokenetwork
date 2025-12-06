--
-- PostgreSQL database dump
--

\restrict COMqbfAuZH0IMTf5kcGh98VPqoMLSKyeptI1nlG09suDx0nlrQL7zwcZaVWwmUS

-- Dumped from database version 16.11 (Ubuntu 16.11-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.11 (Ubuntu 16.11-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: admin; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA admin;


ALTER SCHEMA admin OWNER TO postgres;

--
-- Name: SCHEMA admin; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA admin IS 'Administration and monitoring';


--
-- Name: geo; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA geo;


ALTER SCHEMA geo OWNER TO postgres;

--
-- Name: SCHEMA geo; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA geo IS 'Geospatial data: sightings, events, locations';


--
-- Name: pokemon; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA pokemon;


ALTER SCHEMA pokemon OWNER TO postgres;

--
-- Name: SCHEMA pokemon; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA pokemon IS 'Pokémon base data and statistics';


--
-- Name: social; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA social;


ALTER SCHEMA social OWNER TO postgres;

--
-- Name: SCHEMA social; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA social IS 'Social features: users, posts, friends, messages';


--
-- Name: trading; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA trading;


ALTER SCHEMA trading OWNER TO postgres;

--
-- Name: SCHEMA trading; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA trading IS 'Trading system: offers, trades, marketplace';


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA public;


--
-- Name: EXTENSION pg_stat_statements; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pg_stat_statements IS 'track planning and execution statistics of all SQL statements executed';


--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA social;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: system_logs; Type: TABLE; Schema: admin; Owner: postgres
--

CREATE TABLE admin.system_logs (
    log_id uuid DEFAULT gen_random_uuid() NOT NULL,
    level character varying(20) NOT NULL,
    service character varying(50) NOT NULL,
    message text NOT NULL,
    user_id uuid,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT system_logs_level_check CHECK (((level)::text = ANY ((ARRAY['debug'::character varying, 'info'::character varying, 'warning'::character varying, 'error'::character varying, 'critical'::character varying])::text[])))
);


ALTER TABLE admin.system_logs OWNER TO postgres;

--
-- Name: system_metrics; Type: TABLE; Schema: admin; Owner: postgres
--

CREATE TABLE admin.system_metrics (
    metric_id uuid DEFAULT gen_random_uuid() NOT NULL,
    metric_name character varying(100) NOT NULL,
    metric_value numeric(15,4) NOT NULL,
    service character varying(50) NOT NULL,
    recorded_at timestamp with time zone DEFAULT now()
);


ALTER TABLE admin.system_metrics OWNER TO postgres;

--
-- Name: user_reports; Type: TABLE; Schema: admin; Owner: postgres
--

CREATE TABLE admin.user_reports (
    report_id uuid DEFAULT gen_random_uuid() NOT NULL,
    reporter_id uuid NOT NULL,
    reported_user_id uuid NOT NULL,
    report_type character varying(50) NOT NULL,
    description text NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying,
    created_at timestamp with time zone DEFAULT now(),
    resolved_at timestamp with time zone,
    resolved_by uuid,
    CONSTRAINT user_reports_check CHECK ((reporter_id <> reported_user_id)),
    CONSTRAINT user_reports_report_type_check CHECK (((report_type)::text = ANY ((ARRAY['spam'::character varying, 'harassment'::character varying, 'cheating'::character varying, 'inappropriate'::character varying, 'other'::character varying])::text[]))),
    CONSTRAINT user_reports_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'investigating'::character varying, 'resolved'::character varying, 'dismissed'::character varying])::text[])))
);


ALTER TABLE admin.user_reports OWNER TO postgres;

--
-- Name: event_participants; Type: TABLE; Schema: geo; Owner: postgres
--

CREATE TABLE geo.event_participants (
    participation_id uuid DEFAULT gen_random_uuid() NOT NULL,
    event_id uuid NOT NULL,
    user_id uuid NOT NULL,
    joined_at timestamp with time zone DEFAULT now()
);


ALTER TABLE geo.event_participants OWNER TO postgres;

--
-- Name: events; Type: TABLE; Schema: geo; Owner: postgres
--

CREATE TABLE geo.events (
    event_id uuid DEFAULT gen_random_uuid() NOT NULL,
    title character varying(200) NOT NULL,
    description text NOT NULL,
    event_type character varying(30) NOT NULL,
    latitude double precision NOT NULL,
    longitude double precision NOT NULL,
    location_name character varying(100) NOT NULL,
    organizer_id uuid NOT NULL,
    start_time timestamp with time zone NOT NULL,
    end_time timestamp with time zone NOT NULL,
    max_participants integer,
    pokemon_targets jsonb,
    rarity character varying(20) DEFAULT 'common'::character varying,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT events_check CHECK ((end_time > start_time)),
    CONSTRAINT events_event_type_check CHECK (((event_type)::text = ANY ((ARRAY['community_hunt'::character varying, 'rare_sighting'::character varying, 'trading_meetup'::character varying, 'tournament'::character varying])::text[]))),
    CONSTRAINT events_max_participants_check CHECK (((max_participants IS NULL) OR (max_participants > 0))),
    CONSTRAINT events_rarity_check CHECK (((rarity)::text = ANY ((ARRAY['common'::character varying, 'uncommon'::character varying, 'rare'::character varying, 'legendary'::character varying])::text[])))
);


ALTER TABLE geo.events OWNER TO postgres;

--
-- Name: popular_locations; Type: TABLE; Schema: geo; Owner: postgres
--

CREATE TABLE geo.popular_locations (
    location_id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(100) NOT NULL,
    latitude double precision NOT NULL,
    longitude double precision NOT NULL,
    description text,
    pokemon_common integer[],
    rarity_distribution jsonb,
    active_users_count integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE geo.popular_locations OWNER TO postgres;

--
-- Name: sightings; Type: TABLE; Schema: geo; Owner: postgres
--

CREATE TABLE geo.sightings (
    sighting_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    pokemon_id integer NOT NULL,
    pokemon_name character varying(100) NOT NULL,
    latitude double precision NOT NULL,
    longitude double precision NOT NULL,
    rarity character varying(20) DEFAULT 'common'::character varying,
    verified boolean DEFAULT false,
    verification_count integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT sightings_rarity_check CHECK (((rarity)::text = ANY ((ARRAY['common'::character varying, 'uncommon'::character varying, 'rare'::character varying, 'legendary'::character varying])::text[]))),
    CONSTRAINT sightings_verification_count_check CHECK ((verification_count >= 0))
);


ALTER TABLE geo.sightings OWNER TO postgres;

--
-- Name: TABLE sightings; Type: COMMENT; Schema: geo; Owner: postgres
--

COMMENT ON TABLE geo.sightings IS 'Pokémon sightings reported by users';


--
-- Name: COLUMN sightings.latitude; Type: COMMENT; Schema: geo; Owner: postgres
--

COMMENT ON COLUMN geo.sightings.latitude IS 'Latitude of the sighting';


--
-- Name: COLUMN sightings.longitude; Type: COMMENT; Schema: geo; Owner: postgres
--

COMMENT ON COLUMN geo.sightings.longitude IS 'Longitude of the sighting';


--
-- Name: moves; Type: TABLE; Schema: pokemon; Owner: postgres
--

CREATE TABLE pokemon.moves (
    move_id integer NOT NULL,
    name character varying(100) NOT NULL,
    type character varying(50) NOT NULL,
    power integer,
    accuracy integer,
    pp integer,
    damage_class character varying(20),
    description text,
    CONSTRAINT moves_accuracy_check CHECK (((accuracy IS NULL) OR ((accuracy >= 0) AND (accuracy <= 100)))),
    CONSTRAINT moves_damage_class_check CHECK (((damage_class)::text = ANY ((ARRAY['physical'::character varying, 'special'::character varying, 'status'::character varying])::text[]))),
    CONSTRAINT moves_power_check CHECK (((power IS NULL) OR (power >= 0))),
    CONSTRAINT moves_pp_check CHECK (((pp IS NULL) OR (pp > 0)))
);


ALTER TABLE pokemon.moves OWNER TO postgres;

--
-- Name: pokemon; Type: TABLE; Schema: pokemon; Owner: postgres
--

CREATE TABLE pokemon.pokemon (
    pokemon_id integer NOT NULL,
    name character varying(100) NOT NULL,
    types character varying(50)[] NOT NULL,
    height numeric(5,2) NOT NULL,
    weight numeric(5,2) NOT NULL,
    base_experience integer,
    sprite_url text,
    official_artwork_url text,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT pokemon_base_experience_check CHECK ((base_experience > 0)),
    CONSTRAINT pokemon_height_check CHECK ((height > (0)::numeric)),
    CONSTRAINT pokemon_types_check CHECK (((array_length(types, 1) >= 1) AND (array_length(types, 1) <= 2))),
    CONSTRAINT pokemon_weight_check CHECK ((weight > (0)::numeric))
);


ALTER TABLE pokemon.pokemon OWNER TO postgres;

--
-- Name: TABLE pokemon; Type: COMMENT; Schema: pokemon; Owner: postgres
--

COMMENT ON TABLE pokemon.pokemon IS 'Base Pokémon data from PokéAPI';


--
-- Name: pokemon_moves; Type: TABLE; Schema: pokemon; Owner: postgres
--

CREATE TABLE pokemon.pokemon_moves (
    pokemon_move_id uuid DEFAULT gen_random_uuid() NOT NULL,
    pokemon_id integer NOT NULL,
    move_id integer NOT NULL,
    level_learned integer,
    learn_method character varying(50),
    CONSTRAINT pokemon_moves_learn_method_check CHECK (((learn_method)::text = ANY ((ARRAY['level-up'::character varying, 'machine'::character varying, 'tutor'::character varying, 'egg'::character varying])::text[]))),
    CONSTRAINT pokemon_moves_level_learned_check CHECK ((level_learned >= 0))
);


ALTER TABLE pokemon.pokemon_moves OWNER TO postgres;

--
-- Name: pokemon_stats; Type: TABLE; Schema: pokemon; Owner: postgres
--

CREATE TABLE pokemon.pokemon_stats (
    stat_id uuid DEFAULT gen_random_uuid() NOT NULL,
    pokemon_id integer NOT NULL,
    hp integer NOT NULL,
    attack integer NOT NULL,
    defense integer NOT NULL,
    special_attack integer NOT NULL,
    special_defense integer NOT NULL,
    speed integer NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT pokemon_stats_attack_check CHECK ((attack >= 0)),
    CONSTRAINT pokemon_stats_defense_check CHECK ((defense >= 0)),
    CONSTRAINT pokemon_stats_hp_check CHECK ((hp >= 0)),
    CONSTRAINT pokemon_stats_special_attack_check CHECK ((special_attack >= 0)),
    CONSTRAINT pokemon_stats_special_defense_check CHECK ((special_defense >= 0)),
    CONSTRAINT pokemon_stats_speed_check CHECK ((speed >= 0))
);


ALTER TABLE pokemon.pokemon_stats OWNER TO postgres;

--
-- Name: friendships; Type: TABLE; Schema: social; Owner: postgres
--

CREATE TABLE social.friendships (
    friendship_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    friend_id uuid NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying,
    created_at timestamp with time zone DEFAULT now(),
    accepted_at timestamp with time zone,
    CONSTRAINT friendships_check CHECK ((user_id <> friend_id)),
    CONSTRAINT friendships_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'accepted'::character varying, 'blocked'::character varying])::text[])))
);


ALTER TABLE social.friendships OWNER TO postgres;

--
-- Name: TABLE friendships; Type: COMMENT; Schema: social; Owner: postgres
--

COMMENT ON TABLE social.friendships IS 'Friendship relationships between users';


--
-- Name: group_members; Type: TABLE; Schema: social; Owner: postgres
--

CREATE TABLE social.group_members (
    group_member_id uuid DEFAULT gen_random_uuid() NOT NULL,
    group_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role character varying(20) DEFAULT 'member'::character varying,
    joined_at timestamp with time zone DEFAULT now(),
    CONSTRAINT group_members_role_check CHECK (((role)::text = ANY ((ARRAY['member'::character varying, 'moderator'::character varying, 'admin'::character varying])::text[])))
);


ALTER TABLE social.group_members OWNER TO postgres;

--
-- Name: groups; Type: TABLE; Schema: social; Owner: postgres
--

CREATE TABLE social.groups (
    group_id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    image_url text,
    creator_id uuid NOT NULL,
    is_public boolean DEFAULT true,
    max_members integer,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT groups_max_members_check CHECK (((max_members IS NULL) OR (max_members > 0)))
);


ALTER TABLE social.groups OWNER TO postgres;

--
-- Name: messages; Type: TABLE; Schema: social; Owner: postgres
--

CREATE TABLE social.messages (
    message_id uuid DEFAULT gen_random_uuid() NOT NULL,
    sender_id uuid NOT NULL,
    receiver_id uuid NOT NULL,
    content text NOT NULL,
    message_type character varying(20) DEFAULT 'text'::character varying,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT messages_check CHECK ((sender_id <> receiver_id)),
    CONSTRAINT messages_content_check CHECK ((length(content) <= 1000)),
    CONSTRAINT messages_message_type_check CHECK (((message_type)::text = ANY ((ARRAY['text'::character varying, 'trade'::character varying, 'system'::character varying])::text[])))
);


ALTER TABLE social.messages OWNER TO postgres;

--
-- Name: TABLE messages; Type: COMMENT; Schema: social; Owner: postgres
--

COMMENT ON TABLE social.messages IS 'Private messages between users';


--
-- Name: posts; Type: TABLE; Schema: social; Owner: postgres
--

CREATE TABLE social.posts (
    post_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    content text NOT NULL,
    image_url text,
    latitude double precision,
    longitude double precision,
    location_name character varying(100),
    post_type character varying(20) DEFAULT 'text'::character varying,
    likes_count integer DEFAULT 0,
    comments_count integer DEFAULT 0,
    shares_count integer DEFAULT 0,
    tags text[] DEFAULT '{}'::text[],
    is_public boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT posts_comments_count_check CHECK ((comments_count >= 0)),
    CONSTRAINT posts_content_check CHECK ((length(content) <= 2000)),
    CONSTRAINT posts_likes_count_check CHECK ((likes_count >= 0)),
    CONSTRAINT posts_post_type_check CHECK (((post_type)::text = ANY ((ARRAY['text'::character varying, 'image'::character varying, 'event'::character varying, 'achievement'::character varying])::text[]))),
    CONSTRAINT posts_shares_count_check CHECK ((shares_count >= 0))
);


ALTER TABLE social.posts OWNER TO postgres;

--
-- Name: TABLE posts; Type: COMMENT; Schema: social; Owner: postgres
--

COMMENT ON TABLE social.posts IS 'User posts and social content';


--
-- Name: COLUMN posts.latitude; Type: COMMENT; Schema: social; Owner: postgres
--

COMMENT ON COLUMN social.posts.latitude IS 'Latitude of the post location';


--
-- Name: COLUMN posts.longitude; Type: COMMENT; Schema: social; Owner: postgres
--

COMMENT ON COLUMN social.posts.longitude IS 'Longitude of the post location';


--
-- Name: COLUMN posts.location_name; Type: COMMENT; Schema: social; Owner: postgres
--

COMMENT ON COLUMN social.posts.location_name IS 'Human-readable name of the location';


--
-- Name: users; Type: TABLE; Schema: social; Owner: postgres
--

CREATE TABLE social.users (
    user_id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(50) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    avatar_url text,
    bio text,
    level integer DEFAULT 1,
    reputation integer DEFAULT 0,
    pokemon_count integer DEFAULT 0,
    trades_completed integer DEFAULT 0,
    friends_count integer DEFAULT 0,
    team character varying(20),
    region character varying(50) DEFAULT 'Kanto'::character varying,
    experience bigint DEFAULT 0,
    last_active timestamp with time zone DEFAULT now(),
    is_verified boolean DEFAULT false,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT users_experience_check CHECK ((experience >= 0)),
    CONSTRAINT users_friends_count_check CHECK ((friends_count >= 0)),
    CONSTRAINT users_level_check CHECK (((level >= 1) AND (level <= 100))),
    CONSTRAINT users_pokemon_count_check CHECK ((pokemon_count >= 0)),
    CONSTRAINT users_reputation_check CHECK ((reputation >= 0)),
    CONSTRAINT users_team_check CHECK (((team)::text = ANY ((ARRAY['Valor'::character varying, 'Mystic'::character varying, 'Instinct'::character varying])::text[]))),
    CONSTRAINT users_trades_completed_check CHECK ((trades_completed >= 0))
);


ALTER TABLE social.users OWNER TO postgres;

--
-- Name: trade_history; Type: TABLE; Schema: trading; Owner: postgres
--

CREATE TABLE trading.trade_history (
    history_id uuid DEFAULT gen_random_uuid() NOT NULL,
    trade_id uuid NOT NULL,
    user_id uuid NOT NULL,
    action character varying(50) NOT NULL,
    details jsonb,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE trading.trade_history OWNER TO postgres;

--
-- Name: TABLE trade_history; Type: COMMENT; Schema: trading; Owner: postgres
--

COMMENT ON TABLE trading.trade_history IS 'Audit trail for trade activities';


--
-- Name: trade_offers; Type: TABLE; Schema: trading; Owner: postgres
--

CREATE TABLE trading.trade_offers (
    offer_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    pokemon_offer_id integer NOT NULL,
    pokemon_wanted_ids integer[] NOT NULL,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT trade_offers_pokemon_wanted_ids_check CHECK ((array_length(pokemon_wanted_ids, 1) > 0))
);


ALTER TABLE trading.trade_offers OWNER TO postgres;

--
-- Name: TABLE trade_offers; Type: COMMENT; Schema: trading; Owner: postgres
--

COMMENT ON TABLE trading.trade_offers IS 'Public trade offers from users';


--
-- Name: trades; Type: TABLE; Schema: trading; Owner: postgres
--

CREATE TABLE trading.trades (
    trade_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_offer_id uuid NOT NULL,
    user_receive_id uuid NOT NULL,
    pokemon_offer_id integer NOT NULL,
    pokemon_receive_id integer NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying,
    pokemon_offer_data jsonb,
    pokemon_receive_data jsonb,
    notes text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    completed_at timestamp with time zone,
    CONSTRAINT trades_check CHECK ((user_offer_id <> user_receive_id)),
    CONSTRAINT trades_check1 CHECK ((pokemon_offer_id <> pokemon_receive_id)),
    CONSTRAINT trades_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'accepted'::character varying, 'rejected'::character varying, 'completed'::character varying, 'cancelled'::character varying])::text[])))
);


ALTER TABLE trading.trades OWNER TO postgres;

--
-- Name: TABLE trades; Type: COMMENT; Schema: trading; Owner: postgres
--

COMMENT ON TABLE trading.trades IS 'Pokémon trade transactions between users';


--
-- Data for Name: system_logs; Type: TABLE DATA; Schema: admin; Owner: postgres
--

COPY admin.system_logs (log_id, level, service, message, user_id, metadata, created_at) FROM stdin;
\.


--
-- Data for Name: system_metrics; Type: TABLE DATA; Schema: admin; Owner: postgres
--

COPY admin.system_metrics (metric_id, metric_name, metric_value, service, recorded_at) FROM stdin;
\.


--
-- Data for Name: user_reports; Type: TABLE DATA; Schema: admin; Owner: postgres
--

COPY admin.user_reports (report_id, reporter_id, reported_user_id, report_type, description, status, created_at, resolved_at, resolved_by) FROM stdin;
\.


--
-- Data for Name: event_participants; Type: TABLE DATA; Schema: geo; Owner: postgres
--

COPY geo.event_participants (participation_id, event_id, user_id, joined_at) FROM stdin;
\.


--
-- Data for Name: events; Type: TABLE DATA; Schema: geo; Owner: postgres
--

COPY geo.events (event_id, title, description, event_type, latitude, longitude, location_name, organizer_id, start_time, end_time, max_participants, pokemon_targets, rarity, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: popular_locations; Type: TABLE DATA; Schema: geo; Owner: postgres
--

COPY geo.popular_locations (location_id, name, latitude, longitude, description, pokemon_common, rarity_distribution, active_users_count, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: sightings; Type: TABLE DATA; Schema: geo; Owner: postgres
--

COPY geo.sightings (sighting_id, user_id, pokemon_id, pokemon_name, latitude, longitude, rarity, verified, verification_count, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: moves; Type: TABLE DATA; Schema: pokemon; Owner: postgres
--

COPY pokemon.moves (move_id, name, type, power, accuracy, pp, damage_class, description) FROM stdin;
1	Pound	Normal	40	100	35	physical	A physical attack delivered with a long tail, a foreleg, or the like.
2	Karate Chop	Fighting	50	100	25	physical	The target is attacked with a sharp chop. Critical hits land more easily.
3	Double Slap	Normal	15	85	10	physical	The target is slapped repeatedly, back and forth, two to five times in a row.
4	Comet Punch	Normal	18	85	15	physical	The target is hit with a flurry of punches that strike two to five times in a row.
5	Mega Punch	Normal	80	85	20	physical	The target is slugged by a punch thrown with muscle-packed power.
6	Pay Day	Normal	40	100	20	physical	Numerous coins are hurled at the target to inflict damage. Money is earned after the battle.
7	Fire Punch	Fire	75	100	15	physical	The target is punched with a fiery fist. This may also leave the target with a burn.
8	Ice Punch	Ice	75	100	15	physical	The target is punched with an icy fist. This may also leave the target frozen.
9	Thunder Punch	Electric	75	100	15	physical	The target is punched with an electrified fist. This may also leave the target with paralysis.
10	Scratch	Normal	40	100	35	physical	Hard, pointed, sharp claws rake the target to inflict damage.
11	Vice Grip	Normal	55	100	30	physical	The target is gripped and squeezed from both sides to inflict damage.
12	Guillotine	Normal	\N	30	5	physical	A vicious, tearing attack with big pincers. The target faints instantly if this attack hits.
13	Razor Wind	Normal	80	100	10	special	A two-turn attack. Blades of wind hit opposing Pokémon on the second turn. Critical hits land more easily.
14	Swords Dance	Normal	\N	\N	20	status	A frenetic dance to uplift the fighting spirit. This sharply raises the user's Attack stat.
15	Cut	Normal	50	95	30	physical	The target is cut with a scythe or claw.
16	Gust	Flying	40	100	35	special	A gust of wind is whipped up by wings and launched at the target to inflict damage.
17	Wing Attack	Flying	60	100	35	physical	The target is struck with large, imposing wings spread wide to inflict damage.
18	Whirlwind	Normal	\N	\N	20	status	The target is blown away, and a different Pokémon is dragged out. In the wild, this ends a battle against a single Pokémon.
19	Fly	Flying	90	95	15	physical	The user flies up into the sky and then strikes its target on the next turn.
20	Bind	Normal	15	85	20	physical	Things such as long bodies or tentacles are used to bind and squeeze the target for four to five turns.
21	Slam	Normal	80	75	20	physical	The target is slammed with a long tail, vines, or the like to inflict damage.
22	Vine Whip	Grass	45	100	25	physical	The target is struck with slender, whiplike vines to inflict damage.
23	Stomp	Normal	65	100	20	physical	The target is stomped with a big foot. This may also make the target flinch.
24	Double Kick	Fighting	30	100	30	physical	The target is quickly kicked twice in succession using both feet.
25	Mega Kick	Normal	120	75	5	physical	The target is attacked by a kick launched with muscle-packed power.
26	Jump Kick	Fighting	100	95	10	physical	The user jumps up high, then strikes with a kick. If the kick misses, the user hurts itself.
27	Rolling Kick	Fighting	60	85	15	physical	The user lashes out with a quick, spinning kick. This may also make the target flinch.
28	Sand Attack	Ground	\N	100	15	status	Sand is hurled in the target's face, reducing the target's accuracy.
29	Headbutt	Normal	70	100	15	physical	The user sticks out its head and attacks by charging straight into the target. This may also make the target flinch.
30	Horn Attack	Normal	65	100	25	physical	The target is jabbed with a sharply pointed horn to inflict damage.
31	Fury Attack	Normal	15	85	20	physical	The target is jabbed repeatedly with a horn or beak two to five times in a row.
32	Horn Drill	Normal	\N	30	5	physical	The user stabs the target with a horn that rotates like a drill. The target faints instantly if this attack hits.
33	Tackle	Normal	40	100	35	physical	A physical attack in which the user charges and slams into the target with its whole body.
34	Body Slam	Normal	85	100	15	physical	The user drops onto the target with its full body weight. This may also leave the target with paralysis.
35	Wrap	Normal	15	90	20	physical	A long body, vines, or the like are used to wrap and squeeze the target for four to five turns.
36	Take Down	Normal	90	85	20	physical	A reckless, full-body charge attack for slamming into the target. This also damages the user a little.
37	Thrash	Normal	120	100	10	physical	The user rampages and attacks for two to three turns. The user then becomes confused.
38	Double-Edge	Normal	120	100	15	physical	A reckless, life-risking tackle in which the user rushes the target. This also damages the user quite a lot.
39	Tail Whip	Normal	\N	100	30	status	The user wags its tail cutely, making opposing Pokémon less wary and lowering their Defense stat.
40	Poison Sting	Poison	15	100	35	physical	The user stabs the target with a poisonous stinger. This may also poison the target.
41	Twineedle	Bug	25	100	20	physical	The user damages the target twice in succession by jabbing it with two spikes. This may also poison the target.
42	Pin Missile	Bug	25	95	20	physical	Sharp spikes are shot at the target in rapid succession. They hit two to five times in a row.
43	Leer	Normal	\N	100	30	status	The user gives opposing Pokémon an intimidating leer that lowers the Defense stat.
44	Bite	Dark	60	100	25	physical	The target is bitten with viciously sharp fangs. This may also make the target flinch.
45	Growl	Normal	\N	100	40	status	The user growls in an endearing way, making opposing Pokémon less wary. This lowers their Attack stat.
46	Roar	Normal	\N	\N	20	status	The target is scared off, and a different Pokémon is dragged out. In the wild, this ends a battle against a single Pokémon.
47	Sing	Normal	\N	55	15	status	A soothing lullaby is sung in a calming voice that puts the target into a deep slumber.
48	Supersonic	Normal	\N	55	20	status	The user generates odd sound waves from its body that confuse the target.
49	Sonic Boom	Normal	\N	90	20	special	The target is hit with a destructive shock wave that always inflicts 20 HP damage.
50	Disable	Normal	\N	100	20	status	For four turns, this move prevents the target from using the move it last used.
51	Acid	Poison	40	100	30	special	The opposing Pokémon are attacked with a spray of harsh acid. This may also lower their Sp. Def stat.
52	Ember	Fire	40	100	25	special	The target is attacked with small flames. This may also leave the target with a burn.
53	Flamethrower	Fire	90	100	15	special	The target is scorched with an intense blast of fire. This may also leave the target with a burn.
54	Mist	Ice	\N	\N	30	status	The user cloaks itself and its allies in a white mist that prevents any of their stats from being lowered for five turns.
55	Water Gun	Water	40	100	25	special	The target is blasted with a forceful shot of water.
56	Hydro Pump	Water	110	80	5	special	The target is blasted by a huge volume of water launched under great pressure.
57	Surf	Water	90	100	15	special	The user attacks everything around it by swamping its surroundings with a giant wave.
58	Ice Beam	Ice	90	100	10	special	The target is struck with an icy-cold beam of energy. This may also leave the target frozen.
59	Blizzard	Ice	110	70	5	special	A howling blizzard is summoned to strike opposing Pokémon. This may also leave the opposing Pokémon frozen.
60	Psybeam	Psychic	65	100	20	special	The target is attacked with a peculiar ray. This may also leave the target confused.
61	Bubble Beam	Water	65	100	20	special	A spray of bubbles is forcefully ejected at the target. This may also lower the target's Speed stat.
62	Aurora Beam	Ice	65	100	20	special	The target is hit with a rainbow-colored beam. This may also lower the target's Attack stat.
63	Hyper Beam	Normal	150	90	5	special	The target is attacked with a powerful beam. The user can't move on the next turn.
64	Peck	Flying	35	100	35	physical	The target is jabbed with a sharply pointed beak or horn.
65	Drill Peck	Flying	80	100	20	physical	A corkscrewing attack with a sharp beak acting as a drill.
66	Submission	Fighting	80	80	20	physical	The user grabs the target and recklessly dives for the ground. This also damages the user a little.
67	Low Kick	Fighting	\N	100	20	physical	A powerful low kick that makes the target fall over. The heavier the target, the greater the move's power.
68	Counter	Fighting	\N	100	20	physical	A retaliation move that counters any physical attack, inflicting double the damage taken.
69	Seismic Toss	Fighting	\N	100	20	physical	The target is thrown using the power of gravity. It inflicts damage equal to the user's level.
70	Strength	Normal	80	100	15	physical	The target is slugged with a punch thrown at maximum power.
71	Absorb	Grass	20	100	25	special	A nutrient-draining attack. The user's HP is restored by half the damage taken by the target.
72	Mega Drain	Grass	40	100	15	special	A nutrient-draining attack. The user's HP is restored by half the damage taken by the target.
73	Leech Seed	Grass	\N	90	10	status	A seed is planted on the target. It steals some HP from the target every turn.
74	Growth	Normal	\N	\N	20	status	The user's body grows all at once, raising the Attack and Sp. Atk stats.
75	Razor Leaf	Grass	55	95	25	physical	Sharp-edged leaves are launched to slash at the opposing Pokémon. Critical hits land more easily.
76	Solar Beam	Grass	120	100	10	special	In this two-turn attack, the user gathers light, then blasts a bundled beam on the next turn.
77	Poison Powder	Poison	\N	75	35	status	The user scatters a cloud of poisonous dust that poisons the target.
78	Stun Spore	Grass	\N	75	30	status	The user scatters a cloud of numbing powder that paralyzes the target.
79	Sleep Powder	Grass	\N	75	15	status	The user scatters a big cloud of sleep-inducing dust around the target.
80	Petal Dance	Grass	120	100	10	special	The user attacks the target by scattering petals for two to three turns. The user then becomes confused.
81	String Shot	Bug	\N	95	40	status	The user blows silk from its mouth that binds opposing Pokémon. This harshly lowers their Speed stat.
82	Dragon Rage	Dragon	\N	100	10	special	This attack hits the target with a shock wave of pure rage. This attack always inflicts 40 HP damage.
83	Fire Spin	Fire	35	85	15	special	The target becomes trapped within a fierce vortex of fire that rages for four to five turns.
84	Thunder Shock	Electric	40	100	30	special	A jolt of electricity crashes down on the target to inflict damage. This may also leave the target with paralysis.
85	Thunderbolt	Electric	90	100	15	special	A strong electric blast crashes down on the target. This may also leave the target with paralysis.
86	Thunder Wave	Electric	\N	90	20	status	The user launches a weak jolt of electricity that paralyzes the target.
87	Thunder	Electric	110	70	10	special	A wicked thunderbolt is dropped on the target to inflict damage. This may also leave the target with paralysis.
88	Rock Throw	Rock	50	90	15	physical	The user picks up and throws a small rock at the target to attack.
89	Earthquake	Ground	100	100	10	physical	The user sets off an earthquake that strikes every Pokémon around it.
90	Fissure	Ground	\N	30	5	physical	The user opens up a fissure in the ground and drops the target in. The target faints instantly if this attack hits.
91	Dig	Ground	80	100	10	physical	The user burrows, then attacks on the next turn.
92	Toxic	Poison	\N	90	10	status	A move that leaves the target badly poisoned. Its poison damage worsens every turn.
93	Confusion	Psychic	50	100	25	special	The target is hit by a weak telekinetic force. This may also leave the target confused.
94	Psychic	Psychic	90	100	10	special	The target is hit by a strong telekinetic force. This may also lower the target's Sp. Def stat.
95	Hypnosis	Psychic	\N	60	20	status	The user employs hypnotic suggestion to make the target fall into a deep sleep.
96	Meditate	Psychic	\N	\N	40	status	The user meditates to awaken the power deep within its body and raise its Attack stat.
97	Agility	Psychic	\N	\N	30	status	The user relaxes and lightens its body to move faster. This sharply raises the Speed stat.
98	Quick Attack	Normal	40	100	30	physical	The user lunges at the target at a speed that makes it almost invisible. This move always goes first.
99	Rage	Normal	20	100	20	physical	As long as this move is in use, the user's Attack rises each time the user is hit in battle.
100	Teleport	Psychic	\N	\N	20	status	Use it to flee from any wild Pokémon.
101	Night Shade	Ghost	\N	100	15	special	The user makes the target see a frightening mirage. It inflicts damage equal to the user's level.
102	Mimic	Normal	\N	\N	10	status	The user copies the target's last move. The move can be used during battle until the Pokémon is switched out.
103	Screech	Normal	\N	85	40	status	An earsplitting screech harshly lowers the target's Defense stat.
104	Double Team	Normal	\N	\N	15	status	By moving rapidly, the user makes illusory copies of itself to raise its evasiveness.
105	Recover	Normal	\N	\N	10	status	Restoring its own cells, the user restores its own HP by half of its max HP.
106	Harden	Normal	\N	\N	30	status	The user stiffens all the muscles in its body to raise its Defense stat.
107	Minimize	Normal	\N	\N	10	status	The user compresses its body to make itself look smaller, which sharply raises its evasiveness.
108	Smokescreen	Normal	\N	100	20	status	The user releases an obscuring cloud of smoke or ink. This lowers the target's accuracy.
109	Confuse Ray	Ghost	\N	100	10	status	The target is exposed to a sinister ray that triggers confusion.
110	Withdraw	Water	\N	\N	40	status	The user withdraws its body into its hard shell, raising its Defense stat.
111	Defense Curl	Normal	\N	\N	40	status	The user curls up to conceal weak spots and raise its Defense stat.
112	Barrier	Psychic	\N	\N	20	status	The user throws up a sturdy wall that sharply raises its Defense stat.
113	Light Screen	Psychic	\N	\N	30	status	A wondrous wall of light is put up to reduce damage from special attacks for five turns.
114	Haze	Ice	\N	\N	30	status	The user creates a haze that eliminates every stat change among all the Pokémon engaged in battle.
115	Reflect	Psychic	\N	\N	20	status	A wondrous wall of light is put up to reduce damage from physical attacks for five turns.
116	Focus Energy	Normal	\N	\N	30	status	The user takes a deep breath and focuses so that critical hits land more easily.
117	Bide	Normal	\N	\N	10	physical	The user endures attacks for two turns, then strikes back to cause double the damage taken.
118	Metronome	Normal	\N	\N	10	status	The user waggles a finger and stimulates its brain into randomly using nearly any move.
119	Mirror Move	Flying	\N	\N	20	status	The user counters the target by mimicking the target's last move.
120	Self-Destruct	Normal	200	100	5	physical	The user attacks everything around it by causing an explosion. The user faints upon using this move.
121	Egg Bomb	Normal	100	75	10	physical	A large egg is hurled at the target with maximum force to inflict damage.
122	Lick	Ghost	30	100	30	physical	The target is licked with a long tongue, causing damage. This may also leave the target with paralysis.
123	Smog	Poison	30	70	20	special	The target is attacked with a discharge of filthy gases. This may also poison the target.
124	Sludge	Poison	65	100	20	special	Unsanitary sludge is hurled at the target. This may also poison the target.
125	Bone Club	Ground	65	85	20	physical	The user clubs the target with a bone. This may also make the target flinch.
126	Fire Blast	Fire	110	85	5	special	The target is attacked with an intense blast of all-consuming fire. This may also leave the target with a burn.
127	Waterfall	Water	80	100	15	physical	The user charges at the target and may make it flinch.
128	Clamp	Water	35	85	15	physical	The target is clamped and squeezed by the user's very thick and sturdy shell for four to five turns.
129	Swift	Normal	60	\N	20	special	Star-shaped rays are shot at the opposing Pokémon. This attack never misses.
130	Skull Bash	Normal	130	100	10	physical	The user tucks in its head to raise its Defense stat on the first turn, then rams the target on the next turn.
131	Spike Cannon	Normal	20	100	15	physical	Sharp spikes are shot at the target in rapid succession. They hit two to five times in a row.
132	Constrict	Normal	10	100	35	physical	The target is attacked with long, creeping tentacles, vines, or the like. This may also lower the target's Speed stat.
133	Amnesia	Psychic	\N	\N	20	status	The user temporarily empties its mind to forget its concerns. This sharply raises the user's Sp. Def stat.
134	Kinesis	Psychic	\N	80	15	status	The user distracts the target by bending a spoon. This lowers the target's accuracy.
135	Soft-Boiled	Normal	\N	\N	10	status	The user restores its own HP by up to half of its max HP.
136	High Jump Kick	Fighting	130	90	10	physical	The target is attacked with a knee kick from a jump. If it misses, the user is hurt instead.
137	Glare	Normal	\N	100	30	status	The user intimidates the target with the pattern on its belly to cause paralysis.
138	Dream Eater	Psychic	100	100	15	special	The user eats the dreams of a sleeping target. It absorbs half the damage caused to heal its own HP.
139	Poison Gas	Poison	\N	90	40	status	A cloud of poison gas is sprayed in the face of opposing Pokémon, poisoning those it hits.
140	Barrage	Normal	15	85	20	physical	Round objects are hurled at the target to strike two to five times in a row.
141	Leech Life	Bug	80	100	10	physical	The user drains the target's blood. The user's HP is restored by half the damage taken by the target.
142	Lovely Kiss	Normal	\N	75	10	status	With a scary face, the user tries to force a kiss on the target. If it succeeds, the target falls asleep.
143	Sky Attack	Flying	140	90	5	physical	A second-turn attack move where critical hits land more easily. This may also make the target flinch.
144	Transform	Normal	\N	\N	10	status	The user transforms into a copy of the target right down to having the same move set.
145	Bubble	Water	40	100	30	special	A spray of countless bubbles is jetted at the opposing Pokémon. This may also lower their Speed stat.
146	Dizzy Punch	Normal	70	100	10	physical	The target is hit with rhythmically launched punches. This may also leave the target confused.
147	Spore	Grass	\N	100	15	status	The user scatters bursts of spores that induce sleep.
148	Flash	Normal	\N	100	20	status	The user flashes a bright light that cuts the target's accuracy.
149	Psywave	Psychic	\N	100	15	special	The target is attacked with an odd psychic wave. The attack varies in intensity.
150	Splash	Normal	\N	\N	40	status	The user just flops and splashes around to no effect at all...
151	Acid Armor	Poison	\N	\N	20	status	The user alters its cellular structure to liquefy itself, sharply raising its Defense stat.
152	Crabhammer	Water	100	90	10	physical	The target is hammered with a large pincer. Critical hits land more easily.
153	Explosion	Normal	250	100	5	physical	The user attacks everything around it by causing a tremendous explosion. The user faints upon using this move.
154	Fury Swipes	Normal	18	80	15	physical	The target is raked with sharp claws or scythes quickly two to five times in a row.
155	Bonemerang	Ground	50	90	10	physical	The user throws the bone it holds. The bone loops around to hit the target twice—coming and going.
156	Rest	Psychic	\N	\N	10	status	The user goes to sleep for two turns. This fully restores the user's HP and heals any status conditions.
157	Rock Slide	Rock	75	90	10	physical	Large boulders are hurled at the opposing Pokémon to inflict damage. This may also make the opposing Pokémon flinch.
158	Hyper Fang	Normal	80	90	15	physical	The user bites hard on the target with its sharp front fangs. This may also make the target flinch.
159	Sharpen	Normal	\N	\N	30	status	The user reduces its polygon count to make itself more jagged, raising the Attack stat.
160	Conversion	Normal	\N	\N	30	status	The user changes its type to become the same type as the move at the top of the list of moves it knows.
161	Tri Attack	Normal	80	100	10	special	The user strikes with a simultaneous three-beam attack. This may also burn, freeze, or paralyze the target.
162	Super Fang	Normal	\N	90	10	physical	The user chomps hard on the target with its sharp front fangs. This cuts the target's HP in half.
163	Slash	Normal	70	100	20	physical	The target is attacked with a slash of claws or blades. Critical hits land more easily.
164	Substitute	Normal	\N	\N	10	status	The user creates a substitute for itself using some of its HP. The substitute serves as the user's decoy.
165	Struggle	Normal	50	\N	1	physical	An attack that is used in desperation only if the user has no PP. This also damages the user a little.
166	Sketch	Normal	\N	\N	1	status	It enables the user to permanently learn the move last used by the target. Once used, Sketch disappears.
167	Triple Kick	Fighting	10	90	10	physical	A consecutive three-kick attack that becomes more powerful with each successful hit.
168	Thief	Dark	60	100	25	physical	The user attacks and steals the target's held item simultaneously.
169	Spider Web	Bug	\N	\N	10	status	The user ensnares the target with thin, gooey silk so it can't flee from battle.
170	Mind Reader	Normal	\N	\N	5	status	The user senses the target's movements with its mind to ensure its next attack does not miss the target.
171	Nightmare	Ghost	\N	100	15	status	A sleeping target sees a nightmare that inflicts some damage every turn.
172	Flame Wheel	Fire	60	100	25	physical	The user cloaks itself in fire and charges at the target. This may also leave the target with a burn.
173	Snore	Normal	50	100	15	special	An attack that can be used only if the user is asleep. The harsh noise may also make the target flinch.
174	Curse	Ghost	\N	\N	10	status	A move that works differently for the Ghost type than for all other types.
175	Flail	Normal	\N	100	15	physical	The user flails about aimlessly to attack. The less HP the user has, the greater the move's power.
176	Conversion 2	Normal	\N	\N	30	status	The user changes its type to make itself resistant to the type of the attack the opponent used last.
177	Aeroblast	Flying	100	95	5	special	A vortex of air is shot at the target to inflict damage. Critical hits land more easily.
178	Cotton Spore	Grass	\N	100	40	status	The user releases cotton-like spores that cling to the opposing Pokémon, which harshly lowers their Speed stat.
179	Reversal	Fighting	\N	100	15	physical	An all-out attack that becomes more powerful the less HP the user has.
180	Spite	Ghost	\N	100	10	status	The user unleashes its grudge on the move last used by the target by cutting 4 PP from it.
181	Powder Snow	Ice	40	100	25	special	The user attacks with a chilling gust of powdery snow. This may also freeze the opposing Pokémon.
182	Protect	Normal	\N	\N	10	status	Enables the user to evade all attacks. Its chance of failing rises if it is used in succession.
183	Mach Punch	Fighting	40	100	30	physical	The user throws a punch at blinding speed. This move always goes first.
184	Scary Face	Normal	\N	100	10	status	The user frightens the target with a scary face to harshly lower its Speed stat.
185	Feint Attack	Dark	60	\N	20	physical	The user approaches the target disarmingly, then throws a sucker punch. This attack never misses.
186	Sweet Kiss	Fairy	\N	75	10	status	The user kisses the target with a sweet, angelic cuteness that causes confusion.
187	Belly Drum	Normal	\N	\N	10	status	The user maximizes its Attack stat in exchange for HP equal to half its max HP.
188	Sludge Bomb	Poison	90	100	10	special	Unsanitary sludge is hurled at the target. This may also poison the target.
189	Mud-Slap	Ground	20	100	10	special	The user hurls mud in the target's face to inflict damage and lower its accuracy.
190	Octazooka	Water	65	85	10	special	The user attacks by spraying ink in the target's face or eyes. This may also lower the target's accuracy.
191	Spikes	Ground	\N	\N	20	status	The user lays a trap of spikes at the opposing team's feet. The trap hurts Pokémon that switch into battle.
192	Zap Cannon	Electric	120	50	5	special	The user fires an electric blast like a cannon to inflict damage and cause paralysis.
193	Foresight	Normal	\N	\N	40	status	Enables a Ghost-type target to be hit by Normal- and Fighting-type attacks. This also lowers the target's evasiveness.
194	Destiny Bond	Ghost	\N	\N	5	status	When this move is used, if the user faints, the Pokémon that landed the knockout hit also faints.
195	Perish Song	Normal	\N	\N	5	status	Any Pokémon that hears this song faints in three turns, unless it switches out of battle.
196	Icy Wind	Ice	55	95	15	special	The user attacks with a gust of chilled air. This also lowers the opposing Pokémon's Speed stat.
197	Detect	Fighting	\N	\N	5	status	Enables the user to evade all attacks. Its chance of failing rises if it is used in succession.
198	Bone Rush	Ground	25	90	10	physical	The user strikes the target with a hard bone two to five times in a row.
199	Lock-On	Normal	\N	\N	5	status	The user takes sure aim at the target. This ensures the next attack does not miss the target.
200	Outrage	Dragon	120	100	10	physical	The user rampages and attacks for two to three turns. The user then becomes confused.
201	Sandstorm	Rock	\N	\N	10	status	A five-turn sandstorm is summoned to hurt all combatants except Rock, Ground, and Steel types.
202	Giga Drain	Grass	75	100	10	special	A nutrient-draining attack. The user's HP is restored by half the damage taken by the target.
203	Endure	Normal	\N	\N	10	status	The user endures any attack with at least 1 HP. Its chance of failing rises if it is used in succession.
204	Charm	Fairy	\N	100	20	status	The user gazes at the target rather charmingly, making it less wary. This harshly lowers the target's Attack stat.
205	Rollout	Rock	30	90	20	physical	The user continually rolls into the target over five turns. It becomes stronger each time it hits.
206	False Swipe	Normal	40	100	40	physical	A restrained attack that prevents the target from fainting. The target is left with at least 1 HP.
207	Swagger	Normal	\N	85	15	status	The user enrages and confuses the target. However, this also sharply raises the target's Attack stat.
208	Milk Drink	Normal	\N	\N	10	status	The user restores its own HP by up to half of its max HP.
209	Spark	Electric	65	100	20	physical	The user throws an electrically charged tackle at the target. This may also leave the target with paralysis.
210	Fury Cutter	Bug	40	95	20	physical	The target is slashed with scythes or claws. This attack becomes more powerful if it hits in succession.
211	Steel Wing	Steel	70	90	25	physical	The target is hit with wings of steel. This may also raise the user's Defense stat.
212	Mean Look	Normal	\N	\N	5	status	The user pins the target with a dark, arresting look. The target becomes unable to flee.
213	Attract	Normal	\N	100	15	status	If it is the opposite gender of the user, the target becomes infatuated and less likely to attack.
214	Sleep Talk	Normal	\N	\N	10	status	While it is asleep, the user randomly uses one of the moves it knows.
215	Heal Bell	Normal	\N	\N	5	status	The user makes a soothing bell chime to heal the status conditions of all the party Pokémon.
216	Return	Normal	\N	100	20	physical	A full-power attack that grows more powerful the more the user likes its Trainer.
217	Present	Normal	\N	90	15	physical	The user attacks by giving the target a gift with a hidden trap. It restores HP sometimes, however.
218	Frustration	Normal	\N	100	20	physical	A full-power attack that grows more powerful the less the user likes its Trainer.
219	Safeguard	Normal	\N	\N	25	status	The user creates a protective field that prevents status conditions for five turns.
220	Pain Split	Normal	\N	\N	20	status	The user adds its HP to the target's HP, then equally shares the combined HP with the target.
221	Sacred Fire	Fire	100	95	5	physical	The target is razed with a mystical fire of great intensity. This may also leave the target with a burn.
222	Magnitude	Ground	\N	100	30	physical	The user attacks everything around it with a ground-shaking quake. Its power varies.
223	Dynamic Punch	Fighting	100	50	5	physical	The user punches the target with full, concentrated power. This confuses the target if it hits.
224	Megahorn	Bug	120	85	10	physical	Using its tough and impressive horn, the user rams into the target with no letup.
225	Dragon Breath	Dragon	60	100	20	special	The user exhales a mighty gust that inflicts damage. This may also leave the target with paralysis.
226	Baton Pass	Normal	\N	\N	40	status	The user switches places with a party Pokémon in waiting and passes along any stat changes.
227	Encore	Normal	\N	100	5	status	The user compels the target to keep using the move it encored for three turns.
228	Pursuit	Dark	40	100	20	physical	An attack move that inflicts double damage if used on a target that is switching out of battle.
229	Rapid Spin	Normal	50	100	40	physical	A spin attack that can also eliminate such moves as Bind, Wrap, Leech Seed, and Spikes.
230	Sweet Scent	Normal	\N	100	20	status	A sweet scent that harshly lowers opposing Pokémon's evasiveness.
231	Iron Tail	Steel	100	75	15	physical	The target is slammed with a steel-hard tail. This may also lower the target's Defense stat.
232	Metal Claw	Steel	50	95	35	physical	The target is raked with steel claws. This may also raise the user's Attack stat.
233	Vital Throw	Fighting	70	\N	10	physical	The user attacks last. In return, this throw move never misses.
234	Morning Sun	Normal	\N	\N	5	status	The user restores its own HP. The amount of HP regained varies with the weather.
235	Synthesis	Grass	\N	\N	5	status	The user restores its own HP. The amount of HP regained varies with the weather.
236	Moonlight	Fairy	\N	\N	5	status	The user restores its own HP. The amount of HP regained varies with the weather.
237	Hidden Power	Normal	60	100	15	special	A unique attack that varies in type depending on the Pokémon using it.
238	Cross Chop	Fighting	100	80	5	physical	The user delivers a double chop with its forearms crossed. Critical hits land more easily.
239	Twister	Dragon	40	100	20	special	The user whips up a vicious tornado to tear at the opposing Pokémon. This may also make them flinch.
240	Rain Dance	Water	\N	\N	5	status	The user summons a heavy rain that falls for five turns, powering up Water-type moves.
241	Sunny Day	Fire	\N	\N	5	status	The user intensifies the sun for five turns, powering up Fire-type moves.
242	Crunch	Dark	80	100	15	physical	The user crunches up the target with sharp fangs. This may also lower the target's Defense stat.
243	Mirror Coat	Psychic	\N	100	20	special	A retaliation move that counters any special attack, inflicting double the damage taken.
244	Psych Up	Normal	\N	\N	10	status	The user hypnotizes itself into copying any stat change made by the target.
245	Extreme Speed	Normal	80	100	5	physical	The user charges the target at blinding speed. This move always goes first.
246	Ancient Power	Rock	60	100	5	special	The user attacks with a prehistoric power. This may also raise all the user's stats at once.
247	Shadow Ball	Ghost	80	100	15	special	The user hurls a shadowy blob at the target. This may also lower the target's Sp. Def stat.
248	Future Sight	Psychic	120	100	10	special	Two turns after this move is used, a hunk of psychic energy attacks the target.
249	Rock Smash	Fighting	40	100	15	physical	The user attacks with a punch. This may also lower the target's Defense stat.
250	Whirlpool	Water	35	85	15	special	The user traps the target in a violent swirling whirlpool for four to five turns.
251	Beat Up	Dark	\N	100	10	physical	The user gets all party Pokémon to attack the target. The more party Pokémon, the greater the number of attacks.
252	Fake Out	Normal	40	100	10	physical	An attack that hits first and makes the target flinch. It only works the first turn the user is in battle.
253	Uproar	Normal	90	100	10	special	The user attacks in an uproar for three turns. During that time, no Pokémon can fall asleep.
254	Stockpile	Normal	\N	\N	20	status	The user charges up power and raises both its Defense and Sp. Def stats. The move can be used three times.
255	Spit Up	Normal	\N	100	10	special	The power stored using the move Stockpile is released at once in an attack.
256	Swallow	Normal	\N	\N	10	status	The power stored using the move Stockpile is absorbed by the user to heal its HP.
257	Heat Wave	Fire	95	90	10	special	The user attacks by exhaling hot breath on the opposing Pokémon. This may also leave them with a burn.
258	Hail	Ice	\N	\N	10	status	The user summons a hailstorm lasting five turns. It damages all Pokémon except Ice types.
259	Torment	Dark	\N	100	15	status	The user torments and enrages the target, making it incapable of using the same move twice in a row.
260	Flatter	Dark	\N	100	15	status	Flattery is used to confuse the target. However, this also raises the target's Sp. Atk stat.
261	Will-O-Wisp	Fire	\N	85	15	status	The user shoots a sinister, bluish-white flame at the target to inflict a burn.
262	Memento	Dark	\N	100	10	status	The user faints when using this move. In return, this harshly lowers the target's Attack and Sp. Atk stats.
263	Facade	Normal	70	100	20	physical	An attack move that doubles its power if the user is poisoned, burned, or has paralysis.
264	Focus Punch	Fighting	150	100	20	physical	The user focuses its mind before launching a punch. This move fails if the user is hit before it is used.
265	Smelling Salts	Normal	70	100	10	physical	This attack inflicts double damage on a target with paralysis. This also cures the target's paralysis, however.
266	Follow Me	Normal	\N	\N	20	status	The user draws attention to itself, making all targets take aim only at the user.
267	Nature Power	Normal	\N	\N	20	status	An attack that makes use of nature's power. Its effects vary depending on the user's environment.
268	Charge	Electric	\N	\N	20	status	The user boosts the power of the Electric move it uses on the next turn. This also raises the user's Sp. Def stat.
269	Taunt	Dark	\N	100	20	status	The target is taunted into a rage that allows it to use only attack moves for three turns.
270	Helping Hand	Normal	\N	\N	20	status	The user assists an ally by boosting the power of that ally's attack.
271	Trick	Psychic	\N	100	10	status	The user catches the target off guard and swaps the target's held item with its own.
272	Role Play	Psychic	\N	\N	10	status	The user mimics the target completely, copying the target's Ability.
273	Wish	Normal	\N	\N	10	status	One turn after this move is used, the user's or its replacement's HP is restored by half the user's max HP.
274	Assist	Normal	\N	\N	20	status	The user hurriedly and randomly uses a move among those known by other Pokémon in the party.
275	Ingrain	Grass	\N	\N	20	status	The user lays roots that restore its HP on every turn. Because it is rooted, it can't switch out.
276	Superpower	Fighting	120	100	5	physical	The user attacks the target with great power. However, this also lowers the user's Attack and Defense.
277	Magic Coat	Psychic	\N	\N	15	status	A barrier reflects back to the target moves like Leech Seed and moves that damage status.
278	Recycle	Normal	\N	\N	10	status	The user recycles a held item that has been used in battle so it can be used again.
279	Revenge	Fighting	60	100	10	physical	An attack move that inflicts double the damage if the user has been hurt by the opponent in the same turn.
280	Brick Break	Fighting	75	100	15	physical	The user attacks with a swift chop. It can also break barriers such as Light Screen and Reflect.
281	Yawn	Normal	\N	\N	10	status	The user lets loose a huge yawn that lulls the target into falling asleep on the next turn.
282	Knock Off	Dark	65	100	20	physical	The user slaps down the target's held item, and that item can't be used in that battle.
283	Endeavor	Normal	\N	100	5	physical	An attack move that cuts down the target's HP to equal the user's HP.
284	Eruption	Fire	150	100	5	special	The user attacks opposing Pokémon with explosive fury. The lower the user's HP, the lower the move's power.
285	Skill Swap	Psychic	\N	\N	10	status	The user employs its psychic power to exchange Abilities with the target.
286	Imprison	Psychic	\N	\N	10	status	If opposing Pokémon know any move also known by the user, they are prevented from using it.
287	Refresh	Normal	\N	\N	20	status	The user rests to cure itself of a poisoning, burn, or paralysis.
288	Grudge	Ghost	\N	\N	5	status	If the user faints, the user's grudge fully depletes the PP of the opponent's move that knocked it out.
289	Snatch	Dark	\N	\N	10	status	The user steals the effects of any attempts to use a healing or stat-changing move.
290	Secret Power	Normal	70	100	20	physical	The additional effects of this attack depend upon where it was used.
291	Dive	Water	80	100	10	physical	Diving on the first turn, the user floats up and attacks on the next turn.
292	Arm Thrust	Fighting	15	100	20	physical	The user lets loose a flurry of open-palmed arm thrusts that hit two to five times in a row.
293	Camouflage	Normal	\N	\N	20	status	The user's type is changed depending on its environment, such as at water's edge, in grass, or in a cave.
294	Tail Glow	Bug	\N	\N	20	status	The user stares at flashing lights to focus its mind, drastically raising its Sp. Atk stat.
295	Luster Purge	Psychic	70	100	5	special	The user lets loose a damaging burst of light. This may also lower the target's Sp. Def stat.
296	Mist Ball	Psychic	70	100	5	special	A mist-like flurry of down envelops and damages the target. This may also lower the target's Sp. Atk stat.
297	Feather Dance	Flying	\N	100	15	status	The user covers the target's body with a mass of down that harshly lowers the target's Attack stat.
298	Teeter Dance	Normal	\N	100	20	status	The user performs a wobbly dance that confuses the Pokémon around it.
299	Blaze Kick	Fire	85	90	10	physical	The user launches a kick that lands a critical hit more easily. This may also leave the target with a burn.
300	Mud Sport	Ground	\N	\N	15	status	The user covers itself with mud. This weakens Electric-type moves for five turns.
301	Ice Ball	Ice	30	90	20	physical	The user attacks the target for five turns. The move's power increases each time it hits.
302	Needle Arm	Grass	60	100	15	physical	The user attacks by wildly swinging its thorny arms. This may also make the target flinch.
303	Slack Off	Normal	\N	\N	10	status	The user slacks off, restoring its own HP by up to half of its max HP.
304	Hyper Voice	Normal	90	100	10	special	The user lets loose a horribly echoing shout with the power to inflict damage.
305	Poison Fang	Poison	50	100	15	physical	The user bites the target with toxic fangs. This may also leave the target badly poisoned.
306	Crush Claw	Normal	75	95	10	physical	The user slashes the target with hard and sharp claws. This may also lower the target's Defense stat.
307	Blast Burn	Fire	150	90	5	special	The target is razed by a fiery explosion. The user can't move on the next turn.
308	Hydro Cannon	Water	150	90	5	special	The target is hit with a watery blast. The user can't move on the next turn.
309	Meteor Mash	Steel	90	90	10	physical	The target is hit with a hard punch fired like a meteor. This may also raise the user's Attack stat.
310	Astonish	Ghost	30	100	15	physical	The user attacks the target while shouting in a startling fashion. This may also make the target flinch.
311	Weather Ball	Normal	50	100	10	special	An attack move that varies in power and type depending on the weather.
312	Aromatherapy	Grass	\N	\N	5	status	The user releases a soothing scent that heals all status conditions affecting the user's party.
313	Fake Tears	Dark	\N	100	20	status	The user feigns crying to fluster the target, harshly lowering its Sp. Def stat.
314	Air Cutter	Flying	60	95	25	special	The user launches razor-like wind to slash the opposing Pokémon. Critical hits land more easily.
315	Overheat	Fire	130	90	5	special	The user attacks the target at full power. The attack's recoil harshly lowers the user's Sp. Atk stat.
316	Odor Sleuth	Normal	\N	\N	40	status	Enables a Ghost-type target to be hit by Normal- and Fighting-type attacks. This also lowers the target's evasiveness.
317	Rock Tomb	Rock	60	95	15	physical	Boulders are hurled at the target. This also lowers the target's Speed stat by preventing its movement.
318	Silver Wind	Bug	60	100	5	special	The target is attacked with powdery scales blown by wind. This may also raise all the user's stats.
319	Metal Sound	Steel	\N	85	40	status	A horrible sound like scraping metal harshly lowers the target's Sp. Def stat.
320	Grass Whistle	Grass	\N	55	15	status	The user plays a pleasant melody that lulls the target into a deep sleep.
321	Tickle	Normal	\N	100	20	status	The user tickles the target into laughing, reducing its Attack and Defense stats.
322	Cosmic Power	Psychic	\N	\N	20	status	The user absorbs a mystical power from space to raise its Defense and Sp. Def stats.
323	Water Spout	Water	150	100	5	special	The user spouts water to damage opposing Pokémon. The lower the user's HP, the lower the move's power.
324	Signal Beam	Bug	75	100	15	special	The user attacks with a sinister beam of light. This may also confuse the target.
325	Shadow Punch	Ghost	60	\N	20	physical	The user throws a punch from the shadows. This attack never misses.
326	Extrasensory	Psychic	80	100	20	special	The user attacks with an odd, unseeable power. This may also make the target flinch.
327	Sky Uppercut	Fighting	85	90	15	physical	The user attacks the target with an uppercut thrown skyward with force.
328	Sand Tomb	Ground	35	85	15	physical	The user traps the target inside a harshly raging sandstorm for four to five turns.
329	Sheer Cold	Ice	\N	30	5	special	The target faints instantly. It's less likely to hit the target if it's used by Pokémon other than Ice types.
330	Muddy Water	Water	90	85	10	special	The user attacks by shooting muddy water at the opposing Pokémon. This may also lower their accuracy.
331	Bullet Seed	Grass	25	100	30	physical	The user forcefully shoots seeds at the target two to five times in a row.
332	Aerial Ace	Flying	60	\N	20	physical	The user confounds the target with speed, then slashes. This attack never misses.
333	Icicle Spear	Ice	25	100	30	physical	The user launches sharp icicles at the target two to five times in a row.
334	Iron Defense	Steel	\N	\N	15	status	The user hardens its body's surface like iron, sharply raising its Defense stat.
335	Block	Normal	\N	\N	5	status	The user blocks the target's way with arms spread wide to prevent escape.
336	Howl	Normal	\N	\N	40	status	The user howls loudly to raise its spirit, which raises its Attack stat.
337	Dragon Claw	Dragon	80	100	15	physical	The user slashes the target with huge, sharp claws.
338	Frenzy Plant	Grass	150	90	5	special	The user slams the target with the roots of an enormous tree. The user can't move on the next turn.
339	Bulk Up	Fighting	\N	\N	20	status	The user tenses its muscles to bulk up its body, raising both its Attack and Defense stats.
340	Bounce	Flying	85	85	5	physical	The user bounces up high, then drops on the target on the second turn. This may also leave the target with paralysis.
341	Mud Shot	Ground	55	95	15	special	The user attacks by hurling a blob of mud at the target. This also lowers the target's Speed stat.
342	Poison Tail	Poison	50	100	25	physical	The user hits the target with its tail. This may also poison the target. Critical hits land more easily.
343	Covet	Normal	60	100	25	physical	The user endearingly approaches the target, then steals the target's held item.
344	Volt Tackle	Electric	120	100	15	physical	The user electrifies itself and charges the target. This also damages the user quite a lot. This may leave the target with paralysis.
345	Magical Leaf	Grass	60	\N	20	special	The user scatters curious leaves that chase the target. This attack never misses.
346	Water Sport	Water	\N	\N	15	status	The user soaks itself with water. This weakens Fire-type moves for five turns.
347	Calm Mind	Psychic	\N	\N	20	status	The user quietly focuses its mind and calms its spirit to raise its Sp. Atk and Sp. Def stats.
348	Leaf Blade	Grass	90	100	15	physical	The user handles a sharp leaf like a sword and attacks by cutting its target. Critical hits land more easily.
349	Dragon Dance	Dragon	\N	\N	20	status	The user vigorously performs a mystic, powerful dance that raises its Attack and Speed stats.
350	Rock Blast	Rock	25	90	10	physical	The user hurls hard rocks at the target. Two to five rocks are launched in a row.
351	Shock Wave	Electric	60	\N	20	special	The user strikes the target with a quick jolt of electricity. This attack never misses.
352	Water Pulse	Water	60	100	20	special	The user attacks the target with a pulsing blast of water. This may also confuse the target.
353	Doom Desire	Steel	140	100	5	special	Two turns after this move is used, the user blasts the target with a concentrated bundle of light.
354	Psycho Boost	Psychic	140	90	5	special	The user attacks the target at full power. The attack's recoil harshly lowers the user's Sp. Atk stat.
355	Roost	Flying	\N	\N	10	status	The user lands and rests its body. It restores the user's HP by up to half of its max HP.
356	Gravity	Psychic	\N	\N	5	status	Gravity is intensified for five turns, making moves involving flying unusable and negating Levitate.
357	Miracle Eye	Psychic	\N	\N	40	status	Enables a Dark-type target to be hit by Psychic-type attacks. This also lowers the target's evasiveness.
358	Wake-Up Slap	Fighting	70	100	10	physical	This attack inflicts big damage on a sleeping target. This also wakes the target up, however.
359	Hammer Arm	Fighting	100	90	10	physical	The user swings and hits with its strong, heavy fist. It lowers the user's Speed, however.
360	Gyro Ball	Steel	\N	100	5	physical	The user tackles the target with a high-speed spin. The slower the user compared to the target, the greater the move's power.
361	Healing Wish	Psychic	\N	\N	10	status	The user faints. In return, the Pokémon taking its place will have its HP restored and status conditions cured.
362	Brine	Water	65	100	10	special	If the target's HP is half or less, this attack will hit with double the power.
363	Natural Gift	Normal	\N	100	15	physical	The user draws power to attack by using its held Berry. The Berry determines the move's type and power.
364	Feint	Normal	30	100	10	physical	An attack that hits a target using Protect or Detect. This also lifts the effects of those moves.
365	Pluck	Flying	60	100	20	physical	The user pecks the target. If the target is holding a Berry, the user eats it and gains its effect.
366	Tailwind	Flying	\N	\N	15	status	The user whips up a turbulent whirlwind that ups the Speed stat of the user and its allies for four turns.
367	Acupressure	Normal	\N	\N	30	status	The user applies pressure to stress points, sharply boosting one of its or its allies' stats.
368	Metal Burst	Steel	\N	100	10	physical	The user retaliates with much greater force against the opponent that last inflicted damage on it.
369	U-turn	Bug	70	100	20	physical	After making its attack, the user rushes back to switch places with a party Pokémon in waiting.
370	Close Combat	Fighting	120	100	5	physical	The user fights the target up close without guarding itself. This also lowers the user's Defense and Sp. Def.
371	Payback	Dark	50	100	10	physical	The user stores power, then attacks. If the user moves after the target, this attack's power will be doubled.
372	Assurance	Dark	60	100	10	physical	If the target has already taken some damage in the same turn, this attack's power is doubled.
373	Embargo	Dark	\N	100	15	status	This move prevents the target from using its held item for five turns. Its Trainer is also prevented from using items on it.
374	Fling	Dark	\N	100	10	physical	The user flings its held item at the target to attack. This move's power and effects depend on the item.
375	Psycho Shift	Psychic	\N	100	10	status	Using its psychic power of suggestion, the user transfers its status conditions to the target.
376	Trump Card	Normal	\N	\N	5	special	The fewer PP this move has, the greater its power.
377	Heal Block	Psychic	\N	100	15	status	For five turns, the user prevents the opposing team from using any moves, Abilities, or held items that recover HP.
378	Wring Out	Normal	\N	100	5	special	The user powerfully wrings the target. The more HP the target has, the greater the move's power.
379	Power Trick	Psychic	\N	\N	10	status	The user employs its psychic power to switch its Attack stat with its Defense stat.
380	Gastro Acid	Poison	\N	100	10	status	The user hurls up its stomach acids on the target. The fluid eliminates the effect of the target's Ability.
381	Lucky Chant	Normal	\N	\N	30	status	The user chants an incantation toward the sky, preventing opposing Pokémon from landing critical hits for five turns.
382	Me First	Normal	\N	\N	20	status	The user cuts ahead of the target to copy and use the target's intended move with greater power.
383	Copycat	Normal	\N	\N	20	status	The user mimics the move used immediately before it. The move fails if no other move has been used yet.
384	Power Swap	Psychic	\N	\N	10	status	The user employs its psychic power to switch changes to its Attack and Sp. Atk stats with the target.
385	Guard Swap	Psychic	\N	\N	10	status	The user employs its psychic power to switch changes to its Defense and Sp. Def stats with the target.
386	Punishment	Dark	\N	100	5	physical	The more the target has powered up with stat changes, the greater the move's power.
387	Last Resort	Normal	140	100	5	physical	This move can be used only after the user has used all the other moves it knows in the battle.
388	Worry Seed	Grass	\N	100	10	status	A seed that causes worry is planted on the target. It prevents sleep by making the target's Ability Insomnia.
389	Sucker Punch	Dark	70	100	5	physical	This move enables the user to attack first. This move fails if the target is not readying an attack.
390	Toxic Spikes	Poison	\N	\N	20	status	The user lays a trap of poison spikes at the opposing team's feet. They poison opposing Pokémon that switch into battle.
391	Heart Swap	Psychic	\N	\N	10	status	The user employs its psychic power to switch stat changes with the target.
392	Aqua Ring	Water	\N	\N	20	status	The user envelops itself in a veil made of water. It regains some HP every turn.
393	Magnet Rise	Electric	\N	\N	10	status	The user levitates using electrically generated magnetism for five turns.
394	Flare Blitz	Fire	120	100	15	physical	The user cloaks itself in fire and charges the target. This also damages the user quite a lot. This may leave the target with a burn.
395	Force Palm	Fighting	60	100	10	physical	The target is attacked with a shock wave. This may also leave the target with paralysis.
396	Aura Sphere	Fighting	80	\N	20	special	The user lets loose a blast of aura power from deep within its body. This attack never misses.
397	Rock Polish	Rock	\N	\N	20	status	The user polishes its body to reduce drag. This sharply raises the Speed stat.
398	Poison Jab	Poison	80	100	20	physical	The target is stabbed with a tentacle or arm seeped with poison. This may also poison the target.
399	Dark Pulse	Dark	80	100	15	special	The user releases a horrible aura imbued with dark thoughts. This may also make the target flinch.
400	Night Slash	Dark	70	100	15	physical	The user slashes the target the instant an opportunity arises. Critical hits land more easily.
401	Aqua Tail	Water	90	90	10	physical	The user attacks by swinging its tail as if it were a vicious wave in a raging storm.
402	Seed Bomb	Grass	80	100	15	physical	The user slams a barrage of hard-shelled seeds down on the target from above.
403	Air Slash	Flying	75	95	15	special	The user attacks with a blade of air that slices even the sky. This may also make the target flinch.
404	X-Scissor	Bug	80	100	15	physical	The user slashes at the target by crossing its scythes or claws as if they were a pair of scissors.
405	Bug Buzz	Bug	90	100	10	special	The user generates a damaging sound wave by vibration. This may also lower the target's Sp. Def stat.
406	Dragon Pulse	Dragon	85	100	10	special	The target is attacked with a shock wave generated by the user's gaping mouth.
407	Dragon Rush	Dragon	100	75	10	physical	The user tackles the target while exhibiting overwhelming menace. This may also make the target flinch.
408	Power Gem	Rock	80	100	20	special	The user attacks with a ray of light that sparkles as if it were made of gemstones.
409	Drain Punch	Fighting	75	100	10	physical	An energy-draining punch. The user's HP is restored by half the damage taken by the target.
410	Vacuum Wave	Fighting	40	100	30	special	The user whirls its fists to send a wave of pure vacuum at the target. This move always goes first.
411	Focus Blast	Fighting	120	70	5	special	The user heightens its mental focus and unleashes its power. This may also lower the target's Sp. Def stat.
412	Energy Ball	Grass	90	100	10	special	The user draws power from nature and fires it at the target. This may also lower the target's Sp. Def stat.
413	Brave Bird	Flying	120	100	15	physical	The user tucks in its wings and charges from a low altitude. This also damages the user quite a lot.
414	Earth Power	Ground	90	100	10	special	The user makes the ground under the target erupt with power. This may also lower the target's Sp. Def stat.
415	Switcheroo	Dark	\N	100	10	status	The user trades held items with the target faster than the eye can follow.
416	Giga Impact	Normal	150	90	5	physical	The user charges at the target using every bit of its power. The user can't move on the next turn.
417	Nasty Plot	Dark	\N	\N	20	status	The user stimulates its brain by thinking bad thoughts. This sharply raises the user's Sp. Atk stat.
418	Bullet Punch	Steel	40	100	30	physical	The user strikes the target with tough punches as fast as bullets. This move always goes first.
419	Avalanche	Ice	60	100	10	physical	The power of this attack move is doubled if the user has been hurt by the target in the same turn.
420	Ice Shard	Ice	40	100	30	physical	The user flash-freezes chunks of ice and hurls them at the target. This move always goes first.
421	Shadow Claw	Ghost	70	100	15	physical	The user slashes with a sharp claw made from shadows. Critical hits land more easily.
422	Thunder Fang	Electric	65	95	15	physical	The user bites with electrified fangs. This may also make the target flinch or leave it with paralysis.
423	Ice Fang	Ice	65	95	15	physical	The user bites with cold-infused fangs. This may also make the target flinch or leave it frozen.
424	Fire Fang	Fire	65	95	15	physical	The user bites with flame-cloaked fangs. This may also make the target flinch or leave it with a burn.
425	Shadow Sneak	Ghost	40	100	30	physical	The user extends its shadow and attacks the target from behind. This move always goes first.
426	Mud Bomb	Ground	65	85	10	special	The user launches a hard-packed mud ball to attack. This may also lower the target's accuracy.
427	Psycho Cut	Psychic	70	100	20	physical	The user tears at the target with blades formed by psychic power. Critical hits land more easily.
428	Zen Headbutt	Psychic	80	90	15	physical	The user focuses its willpower to its head and attacks the target. This may also make the target flinch.
429	Mirror Shot	Steel	65	85	10	special	The user lets loose a flash of energy from its polished body. This may also lower the target's accuracy.
430	Flash Cannon	Steel	80	100	10	special	The user gathers all its light energy and releases it at once. This may also lower the target's Sp. Def stat.
431	Rock Climb	Normal	90	85	20	physical	The user attacks the target by smashing into it with incredible force. This may also confuse the target.
432	Defog	Flying	\N	\N	15	status	A strong wind blows away the target's barriers such as Reflect or Light Screen. This also lowers the target's evasiveness.
433	Trick Room	Psychic	\N	\N	5	status	The user creates a bizarre area in which slower Pokémon get to move first for five turns.
434	Draco Meteor	Dragon	130	90	5	special	Comets are summoned down from the sky onto the target. The attack's recoil harshly lowers the user's Sp. Atk stat.
435	Discharge	Electric	80	100	15	special	The user strikes everything around it by letting loose a flare of electricity. This may also cause paralysis.
436	Lava Plume	Fire	80	100	15	special	The user torches everything around it with an inferno of scarlet flames. This may also leave those hit with a burn.
437	Leaf Storm	Grass	130	90	5	special	The user whips up a storm of leaves around the target. The attack's recoil harshly lowers the user's Sp. Atk stat.
438	Power Whip	Grass	120	85	10	physical	The user violently whirls its vines, tentacles, or the like to harshly lash the target.
439	Rock Wrecker	Rock	150	90	5	physical	The user launches a huge rock at the target to attack. The user can't move on the next turn.
440	Cross Poison	Poison	70	100	20	physical	A slashing attack with a poisonous blade that may also poison the target. Critical hits land more easily.
441	Gunk Shot	Poison	120	80	5	physical	The user shoots filthy garbage at the target to attack. This may also poison the target.
442	Iron Head	Steel	80	100	15	physical	The user slams the target with its steel-hard head. This may also make the target flinch.
443	Magnet Bomb	Steel	60	\N	20	physical	The user launches steel bombs that stick to the target. This attack never misses.
444	Stone Edge	Rock	100	80	5	physical	The user stabs the target with sharpened stones from below. Critical hits land more easily.
445	Captivate	Normal	\N	100	20	status	If any opposing Pokémon is the opposite gender of the user, it is charmed, which harshly lowers its Sp. Atk stat.
446	Stealth Rock	Rock	\N	\N	20	status	The user lays a trap of levitating stones around the opposing team. The trap hurts opposing Pokémon that switch into battle.
447	Grass Knot	Grass	\N	100	20	special	The user snares the target with grass and trips it. The heavier the target, the greater the move's power.
448	Chatter	Flying	65	100	20	special	The user attacks the target with sound waves of deafening chatter. This confuses the target.
449	Judgment	Normal	100	100	10	special	The user releases countless shots of light at the target. This move's type varies depending on the kind of Plate the user is holding.
450	Bug Bite	Bug	60	100	20	physical	The user bites the target. If the target is holding a Berry, the user eats it and gains its effect.
451	Charge Beam	Electric	50	90	10	special	The user attacks with an electric charge. The user may use any remaining electricity to raise its Sp. Atk stat.
452	Wood Hammer	Grass	120	100	15	physical	The user slams its rugged body into the target to attack. This also damages the user quite a lot.
453	Aqua Jet	Water	40	100	20	physical	The user lunges at the target at a speed that makes it almost invisible. This move always goes first.
454	Attack Order	Bug	90	100	15	physical	The user calls out its underlings to pummel the target. Critical hits land more easily.
455	Defend Order	Bug	\N	\N	10	status	The user calls out its underlings to shield its body, raising its Defense and Sp. Def stats.
456	Heal Order	Bug	\N	\N	10	status	The user calls out its underlings to heal it. The user regains up to half of its max HP.
457	Head Smash	Rock	150	80	5	physical	The user attacks the target with a hazardous, full-power headbutt. This also damages the user terribly.
458	Double Hit	Normal	35	90	10	physical	The user slams the target with a long tail, vines, or a tentacle. The target is hit twice in a row.
459	Roar of Time	Dragon	150	90	5	special	The user blasts the target with power that distorts even time. The user can't move on the next turn.
460	Spacial Rend	Dragon	100	95	5	special	The user tears the target along with the space around it. Critical hits land more easily.
461	Lunar Dance	Psychic	\N	\N	10	status	The user faints. In return, the Pokémon taking its place will have its status and HP fully restored.
462	Crush Grip	Normal	\N	100	5	physical	The target is crushed with great force. The more HP the target has left, the greater this move's power.
463	Magma Storm	Fire	100	75	5	special	The target becomes trapped within a maelstrom of fire that rages for four to five turns.
464	Dark Void	Dark	\N	50	10	status	Opposing Pokémon are dragged into a world of total darkness that makes them sleep.
465	Seed Flare	Grass	120	85	5	special	The user emits a shock wave from its body to attack the target. This may also harshly lower the target's Sp. Def stat.
466	Ominous Wind	Ghost	60	100	5	special	The user blasts the target with a gust of repulsive wind. This may also raise all the user's stats at once.
467	Shadow Force	Ghost	120	100	5	physical	The user disappears, then strikes the target on the next turn. This move hits even if the target protects itself.
468	Hone Claws	Dark	\N	\N	15	status	The user sharpens its claws to boost its Attack stat and accuracy.
469	Wide Guard	Rock	\N	\N	10	status	The user and its allies are protected from wide-ranging attacks for one turn.
470	Guard Split	Psychic	\N	\N	10	status	The user employs its psychic power to average its Defense and Sp. Def stats with those of the target.
471	Power Split	Psychic	\N	\N	10	status	The user employs its psychic power to average its Attack and Sp. Atk stats with those of the target.
472	Wonder Room	Psychic	\N	\N	10	status	The user creates a bizarre area in which Pokémon's Defense and Sp. Def stats are swapped for five turns.
473	Psyshock	Psychic	80	100	10	special	The user materializes an odd psychic wave to attack the target. This attack does physical damage.
474	Venoshock	Poison	65	100	10	special	The user drenches the target in a special poisonous liquid. This move's power is doubled if the target is poisoned.
475	Autotomize	Steel	\N	\N	15	status	The user sheds part of its body to make itself lighter and sharply raise its Speed stat.
476	Rage Powder	Bug	\N	\N	20	status	The user scatters a cloud of irritating powder to draw attention to itself. Opponents aim only at the user.
477	Telekinesis	Psychic	\N	\N	15	status	The user makes the target float with its psychic power. The target is easier to hit for three turns.
478	Magic Room	Psychic	\N	\N	10	status	The user creates a bizarre area in which Pokémon's held items lose their effects for five turns.
479	Smack Down	Rock	50	100	15	physical	The user throws a stone or similar projectile to attack an opponent. A flying Pokémon will fall to the ground when hit.
480	Storm Throw	Fighting	60	100	10	physical	The user strikes the target with a fierce blow. This attack always results in a critical hit.
481	Flame Burst	Fire	70	100	15	special	The user attacks the target with a bursting flame. The bursting flame damages Pokémon next to the target as well.
482	Sludge Wave	Poison	95	100	10	special	The user strikes everything around it by swamping the area with a giant sludge wave. This may also poison those hit.
483	Quiver Dance	Bug	\N	\N	20	status	The user lightly performs a beautiful, mystic dance. This boosts the user's Sp. Atk, Sp. Def, and Speed stats.
484	Heavy Slam	Steel	\N	100	10	physical	The user slams into the target with its heavy body. The more the user outweighs the target, the greater the move's power.
485	Synchronoise	Psychic	120	100	10	special	Using an odd shock wave, the user inflicts damage on any Pokémon of the same type in the area around it.
486	Electro Ball	Electric	\N	100	10	special	The user hurls an electric orb at the target. The faster the user is than the target, the greater the move's power.
487	Soak	Water	\N	100	20	status	The user shoots a torrent of water at the target and changes the target's type to Water.
488	Flame Charge	Fire	50	100	20	physical	Cloaking itself in flame, the user attacks. Then, building up more power, the user raises its Speed stat.
489	Coil	Poison	\N	\N	20	status	The user coils up and concentrates. This raises its Attack and Defense stats as well as its accuracy.
490	Low Sweep	Fighting	65	100	20	physical	The user makes a swift attack on the target's legs, which lowers the target's Speed stat.
491	Acid Spray	Poison	40	100	20	special	The user spits fluid that works to melt the target. This harshly lowers the target's Sp. Def stat.
492	Foul Play	Dark	95	100	15	physical	The user turns the target's power against it. The higher the target's Attack stat, the greater the move's power.
493	Simple Beam	Normal	\N	100	15	status	The user's mysterious psychic wave changes the target's Ability to Simple.
494	Entrainment	Normal	\N	100	15	status	The user dances with an odd rhythm that compels the target to mimic it, making the target's Ability the same as the user's.
495	After You	Normal	\N	\N	15	status	The user helps the target and makes it use its move right after the user.
496	Round	Normal	60	100	15	special	The user attacks the target with a song. Others can join in the Round to increase the power of the attack.
497	Echoed Voice	Normal	40	100	15	special	The user attacks the target with an echoing voice. If this move is used every turn, its power is increased.
498	Chip Away	Normal	70	100	20	physical	Looking for an opening, the user strikes consistently. The target's stat changes don't affect this attack's damage.
499	Clear Smog	Poison	50	\N	15	special	The user attacks by throwing a clump of special mud. All stat changes are returned to normal.
500	Stored Power	Psychic	20	100	10	special	The user attacks the target with stored power. The more the user's stats are raised, the greater the move's power.
501	Metal Burst	Steel	\N	100	10	physical	The user retaliates with much greater power against the target that last inflicted damage on it.
502	U-turn	Bug	70	100	20	physical	After making its attack, the user rushes back to switch places with a party Pokémon in waiting.
503	Close Combat	Fighting	120	100	5	physical	The user fights the target up close without guarding itself. This also lowers the user's Defense and Sp. Def.
504	Payback	Dark	50	100	10	physical	The user stores power, then attacks. If the user moves after the target, this attack's power will be doubled.
505	Assurance	Dark	60	100	10	physical	If the target has already taken some damage in the same turn, this attack's power is doubled.
506	Embargo	Dark	\N	100	15	status	This move prevents the target from using its held item. Its Trainer is also prevented from using items on it.
507	Fling	Dark	\N	100	10	physical	The user flings its held item at the target to attack. This move's power and effects depend on the item.
508	Psycho Shift	Psychic	\N	100	10	status	Using its psychic power of suggestion, the user transfers its status conditions to the target.
509	Trump Card	Normal	\N	\N	5	special	The fewer PP this move has, the greater its power.
510	Heal Block	Psychic	\N	100	15	status	For five turns, the target is prevented from using any moves, Abilities, or held items that recover HP.
511	Wring Out	Normal	\N	100	5	special	The user powerfully wrings the target. The more HP the target has, the greater the move's power.
512	Power Trick	Psychic	\N	\N	10	status	The user employs its psychic power to switch its Attack stat with its Defense stat.
513	Gastro Acid	Poison	\N	100	10	status	The user hurls up its stomach acids on the target. The fluid eliminates the effect of the target's Ability.
514	Lucky Chant	Normal	\N	\N	30	status	The user chants an incantation toward the sky, preventing opposing Pokémon from landing critical hits.
515	Me First	Normal	\N	\N	20	status	The user cuts ahead of the target to copy and use the target's intended move with greater power.
516	Copycat	Normal	\N	\N	20	status	The user mimics the move used immediately before it. The move fails if no other move has been used yet.
517	Power Swap	Psychic	\N	\N	10	status	The user employs its psychic power to switch changes to its Attack and Sp. Atk stats with the target.
518	Guard Swap	Psychic	\N	\N	10	status	The user employs its psychic power to switch changes to its Defense and Sp. Def stats with the target.
519	Punishment	Dark	\N	100	5	physical	The more the target has powered up with stat changes, the greater the move's power.
520	Last Resort	Normal	140	100	5	physical	This move can be used only after the user has used all the other moves it knows in the battle.
521	Worry Seed	Grass	\N	100	10	status	A seed that causes worry is planted on the target. It prevents sleep by making the target's Ability Insomnia.
522	Sucker Punch	Dark	70	100	5	physical	This move enables the user to attack first. This move fails if the target is not readying an attack.
523	Toxic Spikes	Poison	\N	\N	20	status	The user lays a trap of poison spikes at the feet of the opposing team. The spikes will poison opposing Pokémon that switch into battle.
524	Heart Swap	Psychic	\N	\N	10	status	The user employs its psychic power to switch stat changes with the target.
525	Aqua Ring	Water	\N	\N	20	status	The user envelops itself in a veil made of water. It regains some HP every turn.
526	Magnet Rise	Electric	\N	\N	10	status	The user levitates using electrically generated magnetism for five turns.
527	Flare Blitz	Fire	120	100	15	physical	The user cloaks itself in fire and charges the target. This also damages the user quite a lot. This may leave the target with a burn.
528	Force Palm	Fighting	60	100	10	physical	The target is attacked with a shock wave. This may also leave the target with paralysis.
529	Aura Sphere	Fighting	80	\N	20	special	The user lets loose a blast of aura power from deep within its body. This move never misses.
530	Rock Polish	Rock	\N	\N	20	status	The user polishes its body to reduce drag. This sharply raises the Speed stat.
531	Poison Jab	Poison	80	100	20	physical	The target is stabbed with a tentacle or arm steeped in poison. This may also poison the target.
532	Dark Pulse	Dark	80	100	15	special	The user releases a horrible aura imbued with dark thoughts. This may also make the target flinch.
533	Night Slash	Dark	70	100	15	physical	The user slashes the target the instant an opportunity arises. Critical hits land more easily.
534	Aqua Tail	Water	90	90	10	physical	The user attacks by swinging its tail as if it were a vicious wave in a raging storm.
535	Seed Bomb	Grass	80	100	15	physical	The user slams a barrage of hard-shelled seeds down on the target from above.
536	Air Slash	Flying	75	95	15	special	The user attacks with a blade of air that slices even the sky. This may also make the target flinch.
537	X-Scissor	Bug	80	100	15	physical	The user slashes at the target by crossing its scythes or claws as if they were a pair of scissors.
538	Bug Buzz	Bug	90	100	10	special	The user generates a damaging sound wave by vibration. This may also lower the target's Sp. Def stat.
539	Dragon Pulse	Dragon	85	100	10	special	The target is attacked with a shock wave generated by the user's gaping mouth.
540	Dragon Rush	Dragon	100	75	10	physical	The user tackles the target while exhibiting overwhelming menace. This may also make the target flinch.
541	Power Gem	Rock	80	100	20	special	The user attacks with a ray of light that sparkles as if it were made of gemstones.
542	Drain Punch	Fighting	75	100	10	physical	An energy-draining punch. The user's HP is restored by half the damage taken by the target.
543	Vacuum Wave	Fighting	40	100	30	special	The user whirls its fists to send a wave of pure vacuum at the target. This move always goes first.
544	Focus Blast	Fighting	120	70	5	special	The user heightens its mental focus and unleashes its power. This may also lower the target's Sp. Def.
545	Energy Ball	Grass	90	100	10	special	The user draws power from nature and fires it at the target. This may also lower the target's Sp. Def.
546	Brave Bird	Flying	120	100	15	physical	The user tucks in its wings and charges from a low altitude. This also damages the user quite a lot.
547	Earth Power	Ground	90	100	10	special	The user makes the ground under the target erupt with power. This may also lower the target's Sp. Def.
548	Switcheroo	Dark	\N	100	10	status	The user trades held items with the target faster than the eye can follow.
549	Giga Impact	Normal	150	90	5	physical	The user charges at the target using every bit of its power. The user can't move on the next turn.
550	Nasty Plot	Dark	\N	\N	20	status	The user stimulates its brain by thinking bad thoughts. This sharply raises the user's Sp. Atk.
551	Bullet Punch	Steel	40	100	30	physical	The user strikes the target with tough punches as fast as bullets. This move always goes first.
552	Avalanche	Ice	60	100	10	physical	The power of this attack move is doubled if the user has been hurt by the target in the same turn.
553	Ice Shard	Ice	40	100	30	physical	The user flash-freezes chunks of ice and hurls them at the target. This move always goes first.
554	Shadow Claw	Ghost	70	100	15	physical	The user slashes with a sharp claw made from shadows. Critical hits land more easily.
555	Thunder Fang	Electric	65	95	15	physical	The user bites with electrified fangs. This may also make the target flinch or leave it with paralysis.
556	Ice Fang	Ice	65	95	15	physical	The user bites with cold-infused fangs. This may also make the target flinch or leave it frozen.
557	Fire Fang	Fire	65	95	15	physical	The user bites with flame-cloaked fangs. This may also make the target flinch or leave it with a burn.
558	Shadow Sneak	Ghost	40	100	30	physical	The user extends its shadow and attacks the target from behind. This move always goes first.
559	Mud Bomb	Ground	65	85	10	special	The user launches a hard-packed mud ball to attack. This may also lower the target's accuracy.
560	Psycho Cut	Psychic	70	100	20	physical	The user tears at the target with blades formed by psychic power. Critical hits land more easily.
561	Zen Headbutt	Psychic	80	90	15	physical	The user focuses its willpower to its head and attacks the target. This may also make the target flinch.
562	Mirror Shot	Steel	65	85	10	special	The user lets loose a flash of energy at the target from its polished body. This may also lower the target's accuracy.
563	Flash Cannon	Steel	80	100	10	special	The user gathers all its light energy and releases it at once. This may also lower the target's Sp. Def stat.
564	Rock Climb	Normal	90	85	20	physical	The user attacks the target by smashing into it with incredible force. This may also confuse the target.
565	Defog	Flying	\N	\N	15	status	A strong wind blows away the target's barriers such as Reflect or Light Screen. This also lowers the target's evasiveness.
566	Trick Room	Psychic	\N	\N	5	status	The user creates a bizarre area in which slower Pokémon get to move first for five turns.
567	Draco Meteor	Dragon	130	90	5	special	Comets are summoned down from the sky onto the target. The attack's recoil harshly lowers the user's Sp. Atk stat.
568	Discharge	Electric	80	100	15	special	The user strikes everything around it by letting loose a flare of electricity. This may also cause paralysis.
569	Lava Plume	Fire	80	100	15	special	The user torches everything around it with an inferno of scarlet flames. This may also leave those hit with a burn.
570	Leaf Storm	Grass	130	90	5	special	The user whips up a storm of leaves around the target. The attack's recoil harshly lowers the user's Sp. Atk stat.
571	Power Whip	Grass	120	85	10	physical	The user violently whirls its vines, tentacles, or the like to harshly lash the target.
572	Rock Wrecker	Rock	150	90	5	physical	The user launches a huge boulder at the target to attack. The user can't move on the next turn.
573	Cross Poison	Poison	70	100	20	physical	A slashing attack with a poisonous blade that may also poison the target. Critical hits land more easily.
574	Gunk Shot	Poison	120	80	5	physical	The user shoots filthy garbage at the target to attack. This may also poison the target.
575	Iron Head	Steel	80	100	15	physical	The user slams the target with its steel-hard head. This may also make the target flinch.
576	Magnet Bomb	Steel	60	\N	20	physical	The user launches steel bombs that stick to the target. This attack never misses.
577	Stone Edge	Rock	100	80	5	physical	The user stabs the target with sharpened stones from below. Critical hits land more easily.
578	Captivate	Normal	\N	100	20	status	If any opposing Pokémon is the opposite gender of the user, it is charmed, which harshly lowers its Sp. Atk stat.
579	Stealth Rock	Rock	\N	\N	20	status	The user lays a trap of levitating stones around the opposing team. The trap hurts opposing Pokémon that switch into battle.
580	Grass Knot	Grass	\N	100	20	special	The user snares the target with grass and trips it. The heavier the target, the greater the move's power.
581	Chatter	Flying	65	100	20	special	The user attacks the target with sound waves of deafening chatter. This confuses the target.
582	Judgment	Normal	100	100	10	special	The user releases countless shots of light at the target. This move's type varies depending on the kind of Plate the user is holding.
583	Bug Bite	Bug	60	100	20	physical	The user bites the target. If the target is holding a Berry, the user eats it and gains its effect.
584	Charge Beam	Electric	50	90	10	special	The user attacks with an electric charge. The user may use any remaining electricity to raise its Sp. Atk stat.
585	Wood Hammer	Grass	120	100	15	physical	The user slams its rugged body into the target to attack. This also damages the user quite a lot.
586	Aqua Jet	Water	40	100	20	physical	The user lunges at the target at a speed that makes it almost invisible. This move always goes first.
587	Attack Order	Bug	90	100	15	physical	The user calls out its underlings to pummel the target. Critical hits land more easily.
588	Defend Order	Bug	\N	\N	10	status	The user calls out its underlings to shield its body, raising its Defense and Sp. Def stats.
589	Heal Order	Bug	\N	\N	10	status	The user calls out its underlings to heal it. The user regains up to half of its max HP.
590	Head Smash	Rock	150	80	5	physical	The user attacks the target with a hazardous, full-power headbutt. This also damages the user terribly.
591	Double Hit	Normal	35	90	10	physical	The user slams the target with a long tail, vines, or a tentacle. The target is hit twice in a row.
592	Roar of Time	Dragon	150	90	5	special	The user blasts the target with power that distorts even time. The user can't move on the next turn.
593	Spacial Rend	Dragon	100	95	5	special	The user tears the target along with the space around it. Critical hits land more easily.
594	Lunar Dance	Psychic	\N	\N	10	status	The user faints. In return, the Pokémon taking its place will have its status and HP fully restored.
595	Crush Grip	Normal	\N	100	5	physical	The target is crushed with great force. The more HP the target has left, the greater this move's power.
596	Magma Storm	Fire	100	75	5	special	The target becomes trapped within a maelstrom of fire that rages for four to five turns.
597	Dark Void	Dark	\N	50	10	status	Opposing Pokémon are dragged into a world of total darkness that makes them sleep.
598	Seed Flare	Grass	120	85	5	special	The user emits a shock wave from its body to attack. This may also harshly lower the target's Sp. Def.
599	Ominous Wind	Ghost	60	100	5	special	The user blasts the target with a gust of repulsive wind. This may also raise all the user's stats at once.
600	Shadow Force	Ghost	120	100	5	physical	The user disappears, then strikes the target on the next turn. This move hits even if the target protects itself.
601	Hone Claws	Dark	\N	\N	15	status	The user sharpens its claws to boost its Attack stat and accuracy.
602	Wide Guard	Rock	\N	\N	10	status	The user and its allies are protected from wide-ranging attacks for one turn.
603	Guard Split	Psychic	\N	\N	10	status	The user employs its psychic power to average its Defense and Sp. Def stats with those of the target.
604	Power Split	Psychic	\N	\N	10	status	The user employs its psychic power to average its Attack and Sp. Atk stats with those of the target.
605	Wonder Room	Psychic	\N	\N	10	status	The user creates a bizarre area in which Pokémon's Defense and Sp. Def stats are swapped for five turns.
606	Psyshock	Psychic	80	100	10	special	The user materializes an odd psychic wave to attack the target. This attack does physical damage.
607	Venoshock	Poison	65	100	10	special	The user drenches the target in a special poisonous liquid. This move's power is doubled if the target is poisoned.
608	Autotomize	Steel	\N	\N	15	status	The user sheds part of its body to make itself lighter and sharply raise its Speed stat.
609	Rage Powder	Bug	\N	\N	20	status	The user scatters a cloud of irritating powder to draw attention to itself. Opponents aim only at the user.
610	Telekinesis	Psychic	\N	\N	15	status	The user makes the target float with its psychic power. The target is easier to hit for three turns.
611	Magic Room	Psychic	\N	\N	10	status	The user creates a bizarre area in which Pokémon's held items lose their effects for five turns.
612	Smack Down	Rock	50	100	15	physical	The user throws a stone or similar projectile to attack. Also, this move hits flying Pokémon and knocks them to the ground.
613	Storm Throw	Fighting	60	100	10	physical	The user strikes the target with a fierce blow. This attack always results in a critical hit.
614	Flame Burst	Fire	70	100	15	special	The user attacks the target with a bursting flame. The bursting flame damages Pokémon next to the target as well.
615	Sludge Wave	Poison	95	100	10	special	The user strikes everything around it by swamping the area with a giant sludge wave. This may also poison those hit.
616	Quiver Dance	Bug	\N	\N	20	status	The user lightly performs a beautiful, mystic dance. This boosts the user's Sp. Atk, Sp. Def, and Speed stats.
617	Heavy Slam	Steel	\N	100	10	physical	The user slams into the target with its heavy body. The more the user outweighs the target, the greater the move's power.
618	Synchronoise	Psychic	120	100	10	special	Using an odd shock wave, the user inflicts damage on any Pokémon of the same type in the area around it.
619	Electro Ball	Electric	\N	100	10	special	The user hurls an electric orb at the target. The faster the user is than the target, the greater the move's power.
620	Soak	Water	\N	100	20	status	The user shoots a torrent of water at the target and changes the target's type to Water.
621	Flame Charge	Fire	50	100	20	physical	Cloaking itself in flame, the user attacks. Then, building up more power, the user raises its Speed stat.
622	Coil	Poison	\N	\N	20	status	The user coils up and concentrates. This raises its Attack and Defense stats as well as its accuracy.
623	Low Sweep	Fighting	65	100	20	physical	The user makes a swift attack on the target's legs, which lowers the target's Speed stat.
624	Acid Spray	Poison	40	100	20	special	The user spits fluid that works to melt the target. This harshly lowers the target's Sp. Def stat.
625	Foul Play	Dark	95	100	15	physical	The user turns the target's power against it. The higher the target's Attack stat, the greater the damage.
626	Simple Beam	Normal	\N	100	15	status	The user's mysterious psychic wave changes the target's Ability to Simple.
627	Entrainment	Normal	\N	100	15	status	The user dances with an odd rhythm that compels the target to mimic it, making the target's Ability the same as the user's.
628	After You	Normal	\N	\N	15	status	The user helps the target and makes it use its move right after the user.
629	Round	Normal	60	100	15	special	The user attacks the target with a song. Others can join in the Round to increase the power of the attack.
630	Echoed Voice	Normal	40	100	15	special	The user attacks the target with an echoing voice. If this move is used every turn, its power is increased.
631	Chip Away	Normal	70	100	20	physical	Looking for an opening, the user strikes consistently. The target's stat changes don't affect this attack's damage.
632	Clear Smog	Poison	50	100	15	special	The user attacks by throwing a clump of special mud. All stat changes are returned to normal.
633	Stored Power	Psychic	20	100	10	special	The user attacks the target with stored power. The more the user's stats are raised, the greater the move's power.
634	Quick Guard	Fighting	\N	\N	15	status	The user protects itself and its allies from priority moves.
635	Ally Switch	Psychic	\N	\N	15	status	The user teleports using a strange power and switches places with one of its allies.
636	Scald	Water	80	100	15	special	The user shoots boiling hot water at its target. This may also leave the target with a burn.
637	Shell Smash	Normal	\N	\N	15	status	The user breaks its shell, which lowers Defense and Sp. Def but sharply raises its Attack, Sp. Atk, and Speed stats.
638	Heal Pulse	Psychic	\N	\N	10	status	The user emits a healing pulse that restores the target's HP by up to half of its max HP.
639	Hex	Ghost	65	100	10	special	This relentless attack does massive damage to a target affected by status conditions.
640	Sky Drop	Flying	60	100	10	physical	The user takes the target into the sky, then drops it during the next turn. The target cannot attack while in the sky.
641	Shift Gear	Steel	\N	\N	10	status	The user rotates its gears, raising its Attack and sharply raising its Speed.
642	Circle Throw	Fighting	60	90	10	physical	The target is thrown, and a different Pokémon is dragged out. In the wild, this ends a battle against a single Pokémon.
643	Incinerate	Fire	60	100	15	special	The user attacks opposing Pokémon with fire. If a Pokémon is holding a certain item, such as a Berry, the item becomes burned up and unusable.
644	Quash	Dark	\N	100	15	status	The user suppresses the target and makes its move go last.
645	Acrobatics	Flying	55	100	15	physical	The user nimbly strikes the target. If the user is not holding an item, this attack inflicts massive damage.
646	Reflect Type	Normal	\N	\N	15	status	The user reflects the target's type, making it the same type as the target.
647	Retaliate	Normal	70	100	5	physical	The user gets revenge for a fainted ally. If an ally fainted in the previous turn, this move becomes more powerful.
648	Final Gambit	Fighting	\N	100	5	special	The user risks everything to attack the target. The user faints but does damage equal to its HP.
649	Bestow	Normal	\N	\N	15	status	The user passes its held item to the target when the target isn't holding an item.
650	Inferno	Fire	100	50	5	special	The user attacks by engulfing the target in an intense fire. This leaves the target with a burn.
651	Water Pledge	Water	80	100	10	special	A column of water hits the target. When combined with its fire equivalent, the damage increases and a rainbow appears.
652	Fire Pledge	Fire	80	100	10	special	A column of fire hits the target. When combined with its grass equivalent, the damage increases and a sea of fire appears.
653	Grass Pledge	Grass	80	100	10	special	A column of grass hits the target. When combined with its water equivalent, the damage increases and a swamp appears.
654	Volt Switch	Electric	70	100	20	special	After making its attack, the user rushes back to switch places with a party Pokémon in waiting.
655	Struggle Bug	Bug	50	100	20	special	While resisting, the user attacks the opposing Pokémon. This lowers the Sp. Atk stat of those hit.
656	Bulldoze	Ground	60	100	20	physical	The user strikes everything around it by stomping down on the ground. This lowers the Speed stat of those hit.
657	Frost Breath	Ice	60	90	10	special	The user blows its cold breath on the target. This attack always results in a critical hit.
658	Dragon Tail	Dragon	60	90	10	physical	The target is knocked away, and a different Pokémon is dragged out. In the wild, this ends a battle against a single Pokémon.
659	Work Up	Normal	\N	\N	30	status	The user is roused, and its Attack and Sp. Atk stats increase.
660	Electroweb	Electric	55	95	15	special	The user attacks and captures opposing Pokémon using an electric net. This lowers their Speed stat.
661	Wild Charge	Electric	90	100	15	physical	The user shrouds itself in electricity and smashes into its target. This also damages the user a little.
662	Drill Run	Ground	80	95	10	physical	The user crashes into its target while rotating its body like a drill. Critical hits land more easily.
663	Dual Chop	Dragon	40	90	15	physical	The user attacks its target by hitting it with brutal strikes. The target is hit twice in a row.
664	Heart Stamp	Psychic	60	100	25	physical	The user unleashes a vicious blow after its cute act makes the target less wary. This may also make the target flinch.
665	Horn Leech	Grass	75	100	10	physical	The user drains the target's energy with its horns. The user's HP is restored by half the damage taken by the target.
666	Sacred Sword	Fighting	90	100	15	physical	The user attacks by slicing with a long horn. The target's stat changes don't affect this attack's damage.
667	Razor Shell	Water	75	95	10	physical	The user cuts its target with sharp shells. This may also lower the target's Defense stat.
668	Heat Crash	Fire	\N	100	10	physical	The user slams its target with its flame-covered body. The more the user outweighs the target, the greater the move's power.
669	Leaf Tornado	Grass	65	90	10	special	The user attacks its target by encircling it in sharp leaves. This attack may also lower the target's accuracy.
670	Steamroller	Bug	65	100	20	physical	The user crushes its target by rolling over the target with its body. This may also make the target flinch.
671	Cotton Guard	Grass	\N	\N	10	status	The user protects itself by wrapping its body in soft cotton, which drastically raises the user's Defense stat.
672	Night Daze	Dark	85	95	10	special	The user lets loose a pitch-black shock wave at its target. This may also lower the target's accuracy.
673	Psystrike	Psychic	100	100	10	special	The user materializes an odd psychic wave to attack the target. This attack does physical damage.
674	Tail Slap	Normal	25	85	10	physical	The user attacks by striking the target with its hard tail. It hits the target two to five times in a row.
675	Hurricane	Flying	110	70	10	special	The user attacks by wrapping its opponent in a fierce wind that flies up into the sky. This may also confuse the target.
676	Head Charge	Normal	120	100	15	physical	The user charges its head into its target, using its powerful guard hair. This also damages the user a little.
677	Gear Grind	Steel	50	85	15	physical	The user attacks by throwing two steel gears at its target.
678	Searing Shot	Fire	100	100	5	special	The user torches everything around it with an inferno of scarlet flames. This may also leave those hit with a burn.
679	Techno Blast	Normal	120	100	5	special	The user fires a beam of light at its target. The move's type changes depending on the Drive the user holds.
680	Relic Song	Normal	75	100	10	special	The user sings an ancient song and attacks by appealing to the hearts of the listening opposing Pokémon. This may also induce sleep.
681	Secret Sword	Fighting	85	100	10	special	The user cuts with its long horn. The odd power contained in the horn does physical damage to the target.
682	Glaciate	Ice	65	95	10	special	The user attacks by blowing freezing cold air at opposing Pokémon. This lowers their Speed stat.
683	Bolt Strike	Electric	130	85	5	physical	The user charges its target, surrounding itself with a great amount of electricity. This may also leave the target with paralysis.
684	Blue Flare	Fire	130	85	5	special	The user attacks by engulfing the target in an intense, yet beautiful, blue flame. This may also leave the target with a burn.
685	Fiery Dance	Fire	80	100	10	special	Cloaked in flames, the user attacks the target. Then, building up more power, the user raises its Sp. Atk stat.
686	Freeze Shock	Ice	140	90	5	physical	On the second turn, the user hits the target with electrically charged ice. This may also leave the target with paralysis.
687	Ice Burn	Ice	140	90	5	special	On the second turn, an ultracold, freezing wind surrounds the target. This may also leave the target with a burn.
688	Snarl	Dark	55	95	15	special	The user yells as if it's ranting about something, which lowers the Sp. Atk stat of opposing Pokémon.
689	Icicle Crash	Ice	85	90	10	physical	The user attacks by harshly dropping large icicles onto the target. This may also make the target flinch.
690	V-create	Fire	180	95	5	physical	With a hot flame on its forehead, the user hurls itself at its target. This lowers the user's Defense, Sp. Def, and Speed stats.
691	Fusion Flare	Fire	100	100	5	special	The user brings down a giant flame. This move is more powerful when influenced by an enormous lightning bolt.
692	Fusion Bolt	Electric	100	100	5	physical	The user throws down a giant lightning bolt. This move is more powerful when influenced by an enormous flame.
693	Flying Press	Fighting	100	95	10	physical	The user dives down onto the target from the sky. This move is Fighting and Flying type simultaneously.
694	Mat Block	Fighting	\N	\N	10	status	Using a pulled-up mat as a shield, the user protects itself and its allies from damaging moves. This does not stop status moves.
695	Belch	Poison	120	90	10	special	The user lets out a damaging belch at the target. The user must eat a held Berry to use this move.
696	Rototiller	Ground	\N	\N	10	status	Tilling the soil, the user makes it easier for plants to grow. This raises the Attack and Sp. Atk stats of Grass-type Pokémon.
697	Sticky Web	Bug	\N	\N	20	status	The user weaves a sticky net around the opposing team, which lowers their Speed stat upon switching into battle.
698	Fell Stinger	Bug	50	100	25	physical	When the user knocks out a target with this move, the user's Attack stat rises sharply.
699	Phantom Force	Ghost	90	100	10	physical	The user vanishes somewhere, then strikes the target on the next turn. This move hits even if the target protects itself.
700	Trick-or-Treat	Ghost	\N	100	20	status	The user takes the target trick-or-treating. This adds Ghost type to the target's type.
701	Baby-Doll Eyes	Fairy	\N	100	30	status	The user stares at the target with its baby-doll eyes, which lowers its Attack stat. This move always goes first.
702	Play Nice	Normal	\N	\N	20	status	The user and the target become friends, and the target loses its will to fight. This lowers the target's Attack stat.
703	Confide	Normal	\N	\N	20	status	The user tells the target a secret, and the target loses its ability to concentrate. This lowers the target's Sp. Atk stat.
704	Water Shuriken	Water	15	100	20	special	The user hits the target with throwing stars two to five times in a row. This move always goes first.
705	Mystical Fire	Fire	75	100	10	special	The user attacks by breathing a special, hot fire. This also lowers the target's Sp. Atk stat.
706	Spiky Shield	Grass	\N	\N	10	status	In addition to protecting the user from attacks, this move also damages any attacker that makes direct contact.
707	Aromatic Mist	Fairy	\N	\N	20	status	The user raises the Sp. Def stat of an ally Pokémon by using a mysterious aroma.
708	Eerie Impulse	Electric	\N	100	15	status	The user's body generates an eerie impulse. Exposing the target to it harshly lowers the target's Sp. Atk stat.
709	Venom Drench	Poison	\N	100	20	status	Opposing Pokémon are drenched in an odd poisonous liquid. This lowers the Attack, Sp. Atk, and Speed of poisoned targets.
710	Powder	Bug	\N	100	20	status	The user covers the target in a combustible powder. If the target uses a Fire-type move, the powder explodes and damages the target.
711	Geomancy	Fairy	\N	\N	10	status	The user absorbs energy and sharply raises its Sp. Atk, Sp. Def, and Speed stats on the next turn.
712	Magnetic Flux	Electric	\N	\N	20	status	The user manipulates magnetic fields, which raises the Defense and Sp. Def stats of ally Pokémon with the Plus or Minus Ability.
713	Happy Hour	Normal	\N	\N	30	status	Using Happy Hour doubles the amount of prize money received after battle.
714	Electric Terrain	Electric	\N	\N	10	status	The user electrifies the ground under everyone's feet for five turns, powering up Electric-type moves and preventing sleep.
715	Dazzling Gleam	Fairy	80	100	10	special	The user damages opposing Pokémon by emitting a powerful flash.
716	Celebrate	Normal	\N	\N	40	status	The Pokémon congratulates you on your special day! No battle effect.
717	Hold Hands	Normal	\N	\N	40	status	The user and an ally hold hands. This makes them very happy.
718	Baby-Doll Eyes	Fairy	\N	100	30	status	The user stares at the target with its baby-doll eyes, which lowers its Attack stat. This move always goes first.
719	Nuzzle	Electric	20	100	20	physical	The user attacks by nuzzling its electrified cheeks against the target. This also leaves the target with paralysis.
720	Hold Back	Normal	40	100	40	physical	The user holds back when it attacks, and the target is left with at least 1 HP.
721	Infestation	Bug	20	100	20	special	The target is infested and attacked for four to five turns. The target can't flee during this time.
722	Power-Up Punch	Fighting	40	100	20	physical	Striking opponents over and over makes the user's fists harder. Hitting a target raises the Attack stat.
723	Oblivion Wing	Flying	80	100	10	special	The user absorbs its target's HP. The user's HP is restored by over half of the damage taken by the target.
724	Thousand Arrows	Ground	90	100	10	physical	This move also hits opposing Pokémon that are in the air. Those Pokémon are knocked down to the ground.
725	Thousand Waves	Ground	90	100	10	physical	The user attacks with a wave that crawls along the ground. Those hit can't flee from battle.
726	Land's Wrath	Ground	90	100	10	physical	The user gathers the energy of the land and focuses that power on opposing Pokémon to damage them.
727	Light of Ruin	Fairy	140	90	5	special	Drawing power from the Eternal Flower, the user fires a powerful beam of light. This also damages the user quite a lot.
728	Origin Pulse	Water	110	85	10	special	The user attacks opposing Pokémon with countless beams of light that glow a deep and brilliant blue.
729	Precipice Blades	Ground	120	85	10	physical	The user attacks opposing Pokémon by manifesting the power of the land in fearsome blades of stone.
730	Dragon Ascent	Flying	120	100	5	physical	After soaring upward, the user attacks its target by dropping out of the sky at high speeds, although it lowers its own Defense and Sp. Def.
731	Hyperspace Fury	Dark	100	\N	5	physical	Using its many arms, the user unleashes a barrage of attacks that ignore the effects of moves like Protect and Detect. This lowers the user's Defense.
732	Breakneck Blitz	Normal	\N	\N	1	physical	This is a Normal-type attack Dynamax Pokémon use. This move's power increases the more PP is used.
733	All-Out Pummeling	Fighting	\N	\N	1	physical	This is a Fighting-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
734	Supersonic Skystrike	Flying	\N	\N	1	physical	This is a Flying-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
735	Acid Downpour	Poison	\N	\N	1	physical	This is a Poison-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
736	Tectonic Rage	Ground	\N	\N	1	physical	This is a Ground-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
737	Continental Crush	Rock	\N	\N	1	physical	This is a Rock-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
738	Savage Spin-Out	Bug	\N	\N	1	physical	This is a Bug-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
739	Never-Ending Nightmare	Ghost	\N	\N	1	physical	This is a Ghost-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
740	Corkscrew Crash	Steel	\N	\N	1	physical	This is a Steel-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
741	Inferno Overdrive	Fire	\N	\N	1	special	This is a Fire-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
742	Hydro Vortex	Water	\N	\N	1	special	This is a Water-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
743	Bloom Doom	Grass	\N	\N	1	special	This is a Grass-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
744	Gigavolt Havoc	Electric	\N	\N	1	special	This is an Electric-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
745	Shattered Psyche	Psychic	\N	\N	1	special	This is a Psychic-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
746	Subzero Slammer	Ice	\N	\N	1	special	This is an Ice-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
747	Devastating Drake	Dragon	\N	\N	1	special	This is a Dragon-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
748	Black Hole Eclipse	Dark	\N	\N	1	special	This is a Dark-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
749	Twinkle Tackle	Fairy	\N	\N	1	special	This is a Fairy-type attack Dynamax Pokémon use. The more PP is used, the greater the move's power.
750	Catastropika	Electric	210	\N	1	physical	The user, Pikachu, surrounds itself with the maximum amount of electricity using its Z-Power and pounces on its target.
751	Shore Up	Ground	\N	\N	10	status	The user regains up to half of its max HP. It restores more HP in a sandstorm.
752	First Impression	Bug	90	100	10	physical	Although this move has great power, it only works on the first turn each time the user enters battle.
753	Baneful Bunker	Poison	\N	\N	10	status	In addition to protecting the user from attacks, this move also poisons any attacker that makes direct contact.
754	Spirit Shackle	Ghost	80	100	10	physical	The user attacks while simultaneously stitching the target's shadow to the ground to prevent the target from escaping.
755	Darkest Lariat	Dark	85	100	10	physical	The user swings both arms and hits the target. The target's stat changes don't affect this attack's damage.
756	Sparkling Aria	Water	90	100	10	special	The user bursts into song, emitting many bubbles. Any Pokémon suffering from a burn will be healed by the touch of these bubbles.
757	Ice Hammer	Ice	100	90	10	physical	The user swings and hits with its strong, heavy fist. It lowers the user's Speed, however.
758	Floral Healing	Fairy	\N	\N	10	status	The user restores the target's HP by up to half of its max HP. It restores more HP when the terrain is grass.
759	High Horsepower	Ground	95	95	10	physical	The user fiercely attacks the target using its entire body.
760	Strength Sap	Grass	\N	100	10	status	The user restores its HP by the same amount as the target's Attack stat. It also lowers the target's Attack stat.
761	Solar Blade	Grass	125	100	10	physical	In this two-turn attack, the user gathers light and fills a blade with the light's energy, attacking the target on the next turn.
762	Leafage	Grass	40	100	40	physical	The user attacks by pelting the target with leaves.
763	Spotlight	Normal	\N	\N	15	status	The user shines a spotlight on the target so that only the target will be attacked during the turn.
764	Toxic Thread	Poison	\N	100	20	status	The user shoots poisonous threads to poison the target and lower the target's Speed stat.
765	Laser Focus	Normal	\N	\N	30	status	The user concentrates intensely. The attack on the next turn always results in a critical hit.
766	Gear Up	Steel	\N	\N	20	status	The user engages its gears to raise the Attack and Sp. Atk stats of ally Pokémon with the Plus or Minus Ability.
767	Throat Chop	Dark	80	100	15	physical	The user attacks the target's throat, and the resultant suffering prevents the target from using moves that emit sound for two turns.
768	Pollen Puff	Bug	90	100	15	special	The user attacks the enemy with a pollen puff that explodes. If the target is an ally, it gives the ally a pollen puff that restores its HP instead.
769	Anchor Shot	Steel	80	100	20	physical	The user entangles the target with its anchor chain while attacking. The target becomes unable to flee.
770	Psychic Terrain	Psychic	\N	\N	10	status	This protects Pokémon on the ground from priority moves and powers up Psychic-type moves for five turns.
771	Lunge	Bug	80	100	15	physical	The user makes a lunge at the target, attacking with full force. This also lowers the target's Attack stat.
772	Fire Lash	Fire	80	100	15	physical	The user strikes the target with a burning lash. This also lowers the target's Defense stat.
773	Power Trip	Dark	20	100	10	physical	The user boasts its strength and attacks the target. The more the user's stats are raised, the greater the move's power.
774	Burn Up	Fire	130	100	5	special	To inflict massive damage, the user burns itself out. After using this move, the user will no longer be Fire type.
775	Speed Swap	Psychic	\N	\N	10	status	The user exchanges Speed stats with the target.
776	Smart Strike	Steel	70	\N	10	physical	The user stabs the target with a sharp horn. This attack never misses.
777	Purify	Poison	\N	\N	20	status	The user heals the target's status condition. If the move succeeds, it also restores the user's own HP.
778	Revelation Dance	Normal	90	100	15	special	The user attacks the target by dancing very hard. The user's type determines the type of this move.
779	Core Enforcer	Dragon	100	100	10	special	If the Pokémon the user has inflicted damage on have already used their moves, this move eliminates the effect of the target's Ability.
780	Trop Kick	Grass	70	100	15	physical	The user lands an intense kick of tropical origins on the target. This also lowers the target's Attack stat.
781	Instruct	Psychic	\N	\N	15	status	The user instructs the target to use the target's last move again.
782	Beak Blast	Flying	100	100	15	physical	The user first heats up its beak, and then it attacks the target. Making direct contact with the user while it's heating up its beak results in a burn.
783	Clanging Scales	Dragon	110	100	5	special	The user rubs the scales on its entire body and makes a huge noise to attack opposing Pokémon. The user's Defense stat goes down after the attack.
784	Dragon Hammer	Dragon	90	100	15	physical	The user uses its body like a hammer to attack the target and inflict damage.
785	Brutal Swing	Dark	60	100	20	physical	The user swings its body around violently to inflict damage on everything in its vicinity.
786	Aurora Veil	Ice	\N	\N	20	status	This move reduces damage from physical and special moves for five turns. This can be used only in a hailstorm.
787	Sinister Arrow Raid	Ghost	180	\N	1	physical	The user, Decidueye, creates countless arrows using its Z-Power and shoots the target with full force.
788	Malicious Moonsault	Dark	180	\N	1	physical	The user, Incineroar, strengthens its body using its Z-Power and crashes into the target with full force.
789	Oceanic Operetta	Water	195	\N	1	special	The user, Primarina, summons a massive amount of water using its Z-Power and attacks the target with full force.
790	Guardian of Alola	Fairy	\N	\N	1	special	The user, the Land Spirit Pokémon, obtains Alola's energy using its Z-Power and attacks the target with full force. This reduces the target's HP greatly.
791	Soul-Stealing 7-Star Strike	Ghost	195	\N	1	physical	After obtaining Z-Power, the user, Marshadow, punches and kicks the target consecutively with full force.
792	Stoked Sparksurfer	Electric	175	\N	1	special	After obtaining Z-Power, the user, Alolan Raichu, attacks the target with full force. This move leaves the target with paralysis.
793	Pulverizing Pancake	Normal	210	\N	1	physical	Z-Power brings out the true capabilities of the user, Snorlax. The Pokémon moves its enormous body energetically and attacks the target with full force.
794	Extreme Evoboost	Normal	\N	\N	1	status	After obtaining Z-Power, the user, Eevee, gets energy from its evolved friends and boosts its stats sharply.
795	Genesis Supernova	Psychic	185	\N	1	special	After obtaining Z-Power, the user, Mew, attacks the target with full force. The terrain will be charged with psychic energy.
796	Shell Trap	Fire	150	100	5	special	The user sets a shell trap. If the user is hit by a physical move, the trap will explode and inflict damage on opposing Pokémon.
797	Fleur Cannon	Fairy	130	90	5	special	The user unleashes a strong beam. The attack's recoil harshly lowers the user's Sp. Atk stat.
798	Psychic Fangs	Psychic	85	100	10	physical	The user bites the target with its psychic capabilities. This can also destroy Light Screen and Reflect.
799	Stomping Tantrum	Ground	75	100	10	physical	Driven by frustration, the user attacks the target. If the user's previous move has failed, the power of this move doubles.
800	Shadow Bone	Ghost	85	100	10	physical	The user attacks by beating the target with a bone that contains a spirit. This may also lower the target's Defense stat.
801	Accelerock	Rock	40	100	20	physical	The user smashes into the target at high speed. This move always goes first.
802	Liquidation	Water	85	100	10	physical	The user slams into the target using a full-force blast of water. This may also lower the target's Defense stat.
803	Prismatic Laser	Psychic	160	100	10	special	The user shoots powerful lasers using the power of a prism. The user can't move on the next turn.
804	Spectral Thief	Ghost	90	100	10	physical	The user hides in the target's shadow, steals the target's stat boosts, and then attacks.
805	Sunsteel Strike	Steel	100	100	5	physical	The user slams into the target with the force of a meteor. This move can be used on the target regardless of its Abilities.
806	Moongeist Beam	Ghost	100	100	5	special	The user emits a sinister ray to attack the target. This move can be used on the target regardless of its Abilities.
807	Tearful Look	Normal	\N	\N	20	status	The user gets teary eyed to make the target lose its combative spirit. This lowers the target's Attack and Sp. Atk stats.
808	Zing Zap	Electric	80	100	10	physical	A strong electric blast crashes down on the target, giving it an electric shock. This may also make the target flinch.
809	Nature's Madness	Fairy	\N	90	10	special	The user hits the target with the force of nature. It halves the target's HP.
810	Multi-Attack	Normal	120	100	10	physical	Cloaking itself in high energy, the user slams into the target. The memory held determines the move's type.
811	10,000,000 Volt Thunderbolt	Electric	195	\N	1	special	The user, Pikachu wearing a cap, powers up a jolt of electricity using its Z-Power and unleashes it. Critical hits land more easily.
812	Mind Blown	Fire	150	100	5	special	The user attacks everything around it by causing its own head to explode. This also damages the user.
813	Plasma Fists	Electric	100	100	15	physical	The user attacks with electrically charged fists. This move changes Normal-type moves to Electric-type moves.
814	Photon Geyser	Psychic	100	100	5	special	The user attacks a target with a pillar of light. This move inflicts Attack or Sp. Atk damage—whichever stat is higher for the user.
815	Light That Burns the Sky	Psychic	200	\N	1	special	This attack inflicts Attack or Sp. Atk damage—whichever stat is higher for the user, Necrozma. This move ignores the target's Ability.
816	Searing Sunraze Smash	Steel	200	\N	1	physical	After obtaining Z-Power, the user, Solgaleo, attacks the target with full force. This move can ignore the effect of the target's Ability.
817	Menacing Moonraze Maelstrom	Ghost	200	\N	1	special	After obtaining Z-Power, the user, Lunala, attacks the target with full force. This move can ignore the effect of the target's Ability.
818	Let's Snuggle Forever	Fairy	190	\N	1	physical	After obtaining Z-Power, the user, Mimikyu, punches the target with full force.
819	Splintered Stormshards	Rock	190	\N	1	physical	After obtaining Z-Power, the user, Lycanroc, attacks the target with full force. This move negates the effect on the terrain.
820	Clangorous Soulblaze	Dragon	185	\N	1	special	After obtaining Z-Power, the user, Kommo-o, attacks the opposing Pokémon with full force. This move boosts the user's stats.
821	Zippy Zap	Electric	80	100	10	physical	The user attacks the target with bursts of electricity at high speed. This move always goes first and results in a critical hit.
822	Splishy Splash	Water	90	100	15	special	The user charges a huge wave with electricity and hits the opposing Pokémon with the wave. This may also leave the opposing Pokémon with paralysis.
823	Floaty Fall	Flying	90	95	15	physical	The user floats in the air, and then dives at a steep angle to attack the target. This may also make the target flinch.
824	Pika Papow	Electric	\N	\N	20	special	The more Pikachu loves its Trainer, the greater the move's power. It never misses.
825	Bouncy Bubble	Water	60	100	20	special	The user attacks by shooting water bubbles at the target. It then absorbs water and restores its HP by half the damage taken by the target.
826	Buzzy Buzz	Electric	60	100	20	special	The user shoots a jolt of electricity to attack the target. This also leaves the target with paralysis.
827	Sizzly Slide	Fire	60	100	20	physical	The user cloaks itself in fire and charges at the target. This also leaves the target with a burn.
828	Glitzy Glow	Psychic	80	95	15	special	The user bombards the target with telekinetic force. A wondrous wall of light is put up to weaken the power of the opposing Pokémon's special moves.
829	Baddy Bad	Dark	80	95	15	special	The user acts bad and attacks the target. A wondrous wall of light is put up to weaken the power of the opposing Pokémon's physical moves.
830	Sappy Seed	Grass	100	90	10	physical	The user grows a gigantic stalk that scatters seeds to attack the target. The seeds drain the target's HP every turn.
831	Freezy Frost	Ice	100	90	10	special	The user attacks with a crystal made of cold frozen haze. It eliminates every stat change among all the Pokémon engaged in battle.
832	Sparkly Swirl	Fairy	120	85	5	special	The user attacks the target by wrapping it with a whirlwind of an overpowering scent. This also heals all status conditions of the user's party.
833	Veevee Volley	Normal	\N	\N	20	physical	The more Eevee loves its Trainer, the greater the move's power. It never misses.
834	Double Iron Bash	Steel	60	100	5	physical	The user rotates, centering the hex nut in its chest, and then strikes with its arms twice in a row. This may also make the target flinch.
835	Max Guard	Normal	\N	\N	10	status	This move enables the user to protect itself from all attacks. Its chance of failing rises if it is used in succession.
836	Dynamax Cannon	Dragon	100	100	5	special	The user unleashes a strong beam from its core. This move deals twice the damage if the target is Dynamaxed.
837	Snipe Shot	Water	80	100	15	special	The user ignores the effects of opposing Pokémon's moves and Abilities that draw in moves, allowing this move to hit the chosen target.
838	Jaw Lock	Dark	80	100	10	physical	This move prevents the user and the target from switching out until either of them faints. The effect goes away if either of the Pokémon leaves the field.
839	Stuff Cheeks	Normal	\N	\N	10	status	The user eats its held Berry, then sharply raises its Defense stat.
840	No Retreat	Fighting	\N	\N	5	status	This move raises all the user's stats but prevents the user from switching out or fleeing.
841	Tar Shot	Rock	\N	100	15	status	The user pours sticky tar over the target, lowering the target's Speed stat. The target becomes weaker to Fire-type moves.
842	Magic Powder	Psychic	\N	100	20	status	The user scatters a cloud of magic powder that changes the target to Psychic type.
843	Dragon Darts	Dragon	50	100	10	physical	The user attacks twice using Dreepy. If there are two targets, this move hits each target once.
844	Teatime	Normal	\N	\N	10	status	The user has teatime with all the Pokémon in the battle. Each Pokémon eats its held Berry.
845	Octolock	Fighting	\N	100	15	status	The user locks the target in and prevents it from fleeing. This move also lowers the target's Defense and Sp. Def every turn.
846	Bolt Beak	Electric	85	100	10	physical	The user stabs the target with its electrified beak. If the user attacks before the target, the power of this move is doubled.
847	Fishious Rend	Water	85	100	10	physical	The user rends the target with its hard gills. If the user attacks before the target, the power of this move is doubled.
848	Court Change	Normal	\N	100	10	status	With its mysterious power, the user swaps the effects on either side of the field.
849	Max Flare	Fire	\N	\N	10	physical	This is a Fire-type attack Dynamax Pokémon use. The user intensifies the sun for five turns.
850	Max Flutterby	Bug	\N	\N	10	physical	This is a Bug-type attack Dynamax Pokémon use. This lowers the target's Sp. Atk stat.
851	Max Lightning	Electric	\N	\N	10	physical	This is an Electric-type attack Dynamax Pokémon use. The user turns the ground into Electric Terrain for five turns.
852	Max Strike	Normal	\N	\N	10	physical	This is a Normal-type attack Dynamax Pokémon use. This lowers the target's Speed stat.
853	Max Knuckle	Fighting	\N	\N	10	physical	This is a Fighting-type attack Dynamax Pokémon use. This raises ally Pokémon's Attack stats.
854	Max Phantasm	Ghost	\N	\N	10	physical	This is a Ghost-type attack Dynamax Pokémon use. This lowers the target's Defense stat.
855	Max Hailstorm	Ice	\N	\N	10	physical	This is an Ice-type attack Dynamax Pokémon use. The user summons a hailstorm lasting five turns.
856	Max Ooze	Poison	\N	\N	10	physical	This is a Poison-type attack Dynamax Pokémon use. This raises ally Pokémon's Sp. Atk stats.
857	Max Geyser	Water	\N	\N	10	physical	This is a Water-type attack Dynamax Pokémon use. The user summons a heavy rain that falls for five turns.
858	Max Airstream	Flying	\N	\N	10	physical	This is a Flying-type attack Dynamax Pokémon use. This raises ally Pokémon's Speed stats.
859	Max Starfall	Fairy	\N	\N	10	physical	This is a Fairy-type attack Dynamax Pokémon use. The user turns the ground into Misty Terrain for five turns.
860	Max Wyrmwind	Dragon	\N	\N	10	physical	This is a Dragon-type attack Dynamax Pokémon use. This lowers the target's Attack stat.
861	Max Mindstorm	Psychic	\N	\N	10	physical	This is a Psychic-type attack Dynamax Pokémon use. The user turns the ground into Psychic Terrain for five turns.
862	Max Rockfall	Rock	\N	\N	10	physical	This is a Rock-type attack Dynamax Pokémon use. The user summons a sandstorm lasting five turns.
863	Max Quake	Ground	\N	\N	10	physical	This is a Ground-type attack Dynamax Pokémon use. This raises ally Pokémon's Sp. Def stats.
864	Max Darkness	Dark	\N	\N	10	physical	This is a Dark-type attack Dynamax Pokémon use. This lowers the target's Sp. Def stat.
865	Max Overgrowth	Grass	\N	\N	10	physical	This is a Grass-type attack Dynamax Pokémon use. The user turns the ground into Grassy Terrain for five turns.
866	Max Steelspike	Steel	\N	\N	10	physical	This is a Steel-type attack Dynamax Pokémon use. This raises ally Pokémon's Defense stats.
867	Clangorous Soul	Dragon	\N	100	5	status	The user raises all its stats by using some of its HP.
868	Body Press	Fighting	80	100	10	physical	The user attacks by slamming its body into the target. The higher the user's Defense, the more damage it can inflict on the target.
869	Decorate	Fairy	\N	\N	15	status	The user sharply raises the target's Attack and Sp. Atk stats by decorating the target.
870	Drum Beating	Grass	80	100	10	physical	The user plays its drum, controlling the drum's roots to attack the target. This also lowers the target's Speed stat.
871	Snap Trap	Grass	35	100	15	physical	The user snares the target in a snap trap for four to five turns.
872	Pyro Ball	Fire	120	90	5	physical	The user attacks by igniting a small stone and launching it as a fiery ball at the target. This may also leave the target with a burn.
873	Behemoth Blade	Steel	100	100	5	physical	The user becomes a gigantic sword and cuts the target. This move deals twice the damage if the target is Dynamaxed.
874	Behemoth Bash	Steel	100	100	5	physical	The user becomes a gigantic shield and slams into the target. This move deals twice the damage if the target is Dynamaxed.
875	Aura Wheel	Electric	110	100	10	physical	Morpeko attacks and raises its Speed with the energy stored in its cheeks. This move's type changes depending on the user's form.
876	Breaking Swipe	Dragon	60	100	15	physical	The user swings its tough tail wildly and attacks opposing Pokémon. This also lowers their Attack stats.
877	Branch Poke	Grass	40	100	40	physical	The user attacks the target by poking it with a sharply pointed branch.
878	Overdrive	Electric	80	100	10	special	The user attacks opposing Pokémon by twanging a guitar or bass guitar, causing a huge echo and strong vibration.
879	Apple Acid	Grass	80	100	10	special	The user attacks the target with an acidic liquid created from tart apples. This also lowers the target's Sp. Def stat.
880	Grav Apple	Grass	80	100	10	physical	The user inflicts damage by dropping an apple from high above. This also lowers the target's Defense stat.
881	Spirit Break	Fairy	75	100	15	physical	The user attacks the target with so much force that it could break the target's spirit. This also lowers the target's Sp. Atk stat.
882	Strange Steam	Fairy	90	95	10	special	The user attacks the target by emitting steam. This may also confuse the target.
883	Life Dew	Water	\N	\N	10	status	The user scatters mysterious water around and restores the HP of itself and its ally Pokémon in the battle.
884	Obstruct	Dark	\N	100	10	status	This move protects the user from all attacks. Its chance of failing rises if it is used in succession. Contact with the user lowers the attacker's Defense harshly.
885	False Surrender	Dark	80	\N	10	physical	The user pretends to bow its head, but then it stabs the target with its disheveled hair. This attack never misses.
886	Meteor Assault	Fighting	150	100	5	physical	The user attacks wildly with its thick leek. The user can't move on the next turn.
887	Eternabeam	Dragon	160	90	5	special	This is Eternatus's most powerful attack in its original form. The user can't move on the next turn.
888	Steel Beam	Steel	140	95	5	special	The user fires a beam of steel that it collected from its entire body. This also damages the user.
889	Expanding Force	Psychic	80	100	10	special	The user attacks the target with its psychic power. This move's power goes up and damages all opposing Pokémon on Psychic Terrain.
890	Steel Roller	Steel	130	100	5	physical	The user attacks while destroying the terrain. This move fails when the ground hasn't been turned into a terrain.
891	Scale Shot	Dragon	25	90	20	physical	The user attacks by shooting scales two to five times in a row. This move boosts the user's Speed stat but lowers its Defense stat.
892	Meteor Beam	Rock	120	90	10	special	In this two-turn attack, the user gathers space power and boosts its Sp. Atk stat, then attacks the target on the next turn.
893	Shell Side Arm	Poison	90	100	10	special	This move inflicts physical or special damage, whichever will be more effective. This may also poison the target.
894	Misty Explosion	Fairy	100	100	5	special	The user attacks everything around it and faints upon using this move. This move's power is increased on Misty Terrain.
895	Grassy Glide	Grass	55	100	20	physical	Gliding on the ground, the user attacks the target. This move always goes first on Grassy Terrain.
896	Rising Voltage	Electric	70	100	20	special	The user attacks with electric voltage rising from the ground. This move's power doubles when the target is on Electric Terrain.
897	Terrain Pulse	Normal	50	100	10	special	The user utilizes the power of the terrain to attack. This move's type and power change depending on the terrain when it's used.
898	Skitter Smack	Bug	70	90	10	physical	The user skitters behind the target to attack. This also lowers the target's Sp. Atk stat.
899	Burning Jealousy	Fire	70	100	5	special	The user attacks with energy from jealousy. This leaves all opposing Pokémon that have had their stats boosted during the turn with a burn.
900	Lash Out	Dark	75	100	5	physical	The user lashes out to vent its frustration toward the target. If the user's stats were lowered during this turn, the power of this move is doubled.
901	Poltergeist	Ghost	110	90	5	physical	The user attacks the target by controlling the target's item. The move fails if the target isn't holding an item.
902	Corrosive Gas	Poison	\N	100	40	status	The user surrounds everything around it with highly acidic gas and melts away items they hold.
903	Coaching	Fighting	\N	\N	10	status	The user properly coaches its ally Pokémon, boosting their Attack and Defense stats.
904	Flip Turn	Water	60	100	20	physical	After making its attack, the user rushes back to switch places with a party Pokémon in waiting.
905	Triple Axel	Ice	20	90	10	physical	A consecutive three-kick attack that becomes more powerful with each successful hit.
906	Dual Wingbeat	Flying	40	90	10	physical	The user slams the target with its wings to inflict damage. The target is hit twice in a row.
907	Scorching Sands	Ground	70	100	10	special	The user throws scorching sand at the target to attack. This may also leave the target with a burn.
908	Jungle Healing	Grass	\N	\N	10	status	The user becomes one with the jungle, restoring HP and healing any status conditions of itself and its ally Pokémon in battle.
909	Wicked Blow	Dark	80	100	5	physical	The user, having mastered the Dark style, strikes the target with a fierce blow. This attack always results in a critical hit.
910	Surging Strikes	Water	25	100	5	physical	The user, having mastered the Water style, strikes the target with a flowing motion three times in a row. This attack always results in a critical hit.
911	Thunder Cage	Electric	80	90	15	special	The user traps the target in a cage of sparking electricity for four to five turns.
912	Dragon Energy	Dragon	150	100	5	special	Converting its life-force into power, the user attacks opposing Pokémon. The lower the user's HP, the lower the move's power.
913	Freezing Glare	Psychic	90	100	10	special	The user shoots its psychic power from its eyes to attack. This may also leave the target frozen.
914	Fiery Wrath	Dark	90	100	10	special	The user transforms its wrath into a fire-like aura to attack. This may also make opposing Pokémon flinch.
915	Thunderous Kick	Fighting	90	100	10	physical	The user overwhelms the target with lightning-like movement before delivering a kick. This also lowers the target's Defense stat.
916	Glacial Lance	Ice	130	100	5	physical	The user attacks by hurling a blizzard-cloaked icicle lance at opposing Pokémon.
917	Astral Barrage	Ghost	120	100	5	special	The user attacks by sending a frightful amount of small ghosts at opposing Pokémon.
918	Eerie Spell	Psychic	80	100	5	special	The user attacks with its tremendous psychic power. This also removes 3 PP from the target's last move.
919	Dire Claw	Poison	80	100	15	physical	The user lashes out at the target with ruinous claws. This may also leave the target poisoned, paralyzed, or asleep.
920	Psyshield Bash	Psychic	70	90	10	physical	Cloaking itself in psychic energy, the user slams into the target. This also raises the user's Defense stat.
\.


--
-- Data for Name: pokemon; Type: TABLE DATA; Schema: pokemon; Owner: postgres
--

COPY pokemon.pokemon (pokemon_id, name, types, height, weight, base_experience, sprite_url, official_artwork_url, created_at) FROM stdin;
1	Bulbasaur	{Grass,Poison}	0.70	6.90	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/1.png	2025-12-05 18:45:00.06068+09
2	Ivysaur	{Grass,Poison}	1.00	13.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/2.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/2.png	2025-12-05 18:45:00.06068+09
3	Venusaur	{Grass,Poison}	2.00	100.00	236	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/3.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/3.png	2025-12-05 18:45:00.06068+09
4	Charmander	{Fire}	0.60	8.50	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/4.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/4.png	2025-12-05 18:45:00.06068+09
5	Charmeleon	{Fire}	1.10	19.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/5.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/5.png	2025-12-05 18:45:00.06068+09
6	Charizard	{Fire,Flying}	1.70	90.50	240	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/6.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/6.png	2025-12-05 18:45:00.06068+09
7	Squirtle	{Water}	0.50	9.00	63	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/7.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/7.png	2025-12-05 18:45:00.06068+09
8	Wartortle	{Water}	1.00	22.50	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/8.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/8.png	2025-12-05 18:45:00.06068+09
9	Blastoise	{Water}	1.60	85.50	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/9.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/9.png	2025-12-05 18:45:00.06068+09
10	Caterpie	{Bug}	0.30	2.90	39	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/10.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/10.png	2025-12-05 18:45:00.06068+09
11	Metapod	{Bug}	0.70	9.90	72	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/11.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/11.png	2025-12-05 18:45:00.06068+09
12	Butterfree	{Bug,Flying}	1.10	32.00	178	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/12.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/12.png	2025-12-05 18:45:00.06068+09
13	Weedle	{Bug,Poison}	0.30	3.20	39	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/13.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/13.png	2025-12-05 18:45:00.06068+09
14	Kakuna	{Bug,Poison}	0.60	10.00	72	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/14.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/14.png	2025-12-05 18:45:00.06068+09
15	Beedrill	{Bug,Poison}	1.00	29.50	178	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/15.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/15.png	2025-12-05 18:45:00.06068+09
16	Pidgey	{Normal,Flying}	0.30	1.80	50	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/16.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/16.png	2025-12-05 18:45:00.06068+09
17	Pidgeotto	{Normal,Flying}	1.10	30.00	122	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/17.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/17.png	2025-12-05 18:45:00.06068+09
18	Pidgeot	{Normal,Flying}	1.50	39.50	216	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/18.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/18.png	2025-12-05 18:45:00.06068+09
19	Rattata	{Normal}	0.30	3.50	51	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/19.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/19.png	2025-12-05 18:45:00.06068+09
20	Raticate	{Normal}	0.70	18.50	145	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/20.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/20.png	2025-12-05 18:45:00.06068+09
21	Spearow	{Normal,Flying}	0.30	2.00	52	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/21.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/21.png	2025-12-05 18:45:00.06068+09
22	Fearow	{Normal,Flying}	1.20	38.00	155	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/22.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/22.png	2025-12-05 18:45:00.06068+09
23	Ekans	{Poison}	2.00	6.90	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/23.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/23.png	2025-12-05 18:45:00.06068+09
24	Arbok	{Poison}	3.50	65.00	157	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/24.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/24.png	2025-12-05 18:45:00.06068+09
25	Pikachu	{Electric}	0.40	6.00	112	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/25.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/25.png	2025-12-05 18:45:00.06068+09
26	Raichu	{Electric}	0.80	30.00	218	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/26.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/26.png	2025-12-05 18:45:00.06068+09
27	Sandshrew	{Ground}	0.60	12.00	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/27.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/27.png	2025-12-05 18:45:00.06068+09
28	Sandslash	{Ground}	1.00	29.50	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/28.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/28.png	2025-12-05 18:45:00.06068+09
29	Nidoran♀	{Poison}	0.40	7.00	55	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/29.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/29.png	2025-12-05 18:45:00.06068+09
30	Nidorina	{Poison}	0.80	20.00	128	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/30.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/30.png	2025-12-05 18:45:00.06068+09
31	Nidoqueen	{Poison,Ground}	1.30	60.00	227	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/31.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/31.png	2025-12-05 18:45:00.06068+09
32	Nidoran♂	{Poison}	0.50	9.00	55	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/32.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/32.png	2025-12-05 18:45:00.06068+09
33	Nidorino	{Poison}	0.90	19.50	128	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/33.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/33.png	2025-12-05 18:45:00.06068+09
34	Nidoking	{Poison,Ground}	1.40	62.00	227	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/34.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/34.png	2025-12-05 18:45:00.06068+09
35	Clefairy	{Fairy}	0.60	7.50	113	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/35.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/35.png	2025-12-05 18:45:00.06068+09
36	Clefable	{Fairy}	1.30	40.00	217	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/36.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/36.png	2025-12-05 18:45:00.06068+09
37	Vulpix	{Fire}	0.60	9.90	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/37.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/37.png	2025-12-05 18:45:00.06068+09
38	Ninetales	{Fire}	1.10	19.90	177	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/38.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/38.png	2025-12-05 18:45:00.06068+09
39	Jigglypuff	{Normal,Fairy}	0.50	5.50	95	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/39.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/39.png	2025-12-05 18:45:00.06068+09
40	Wigglytuff	{Normal,Fairy}	1.00	12.00	196	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/40.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/40.png	2025-12-05 18:45:00.06068+09
41	Zubat	{Poison,Flying}	0.80	7.50	49	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/41.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/41.png	2025-12-05 18:45:00.06068+09
42	Golbat	{Poison,Flying}	1.60	55.00	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/42.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/42.png	2025-12-05 18:45:00.06068+09
43	Oddish	{Grass,Poison}	0.50	5.40	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/43.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/43.png	2025-12-05 18:45:00.06068+09
44	Gloom	{Grass,Poison}	0.80	8.60	138	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/44.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/44.png	2025-12-05 18:45:00.06068+09
45	Vileplume	{Grass,Poison}	1.20	18.60	221	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/45.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/45.png	2025-12-05 18:45:00.06068+09
46	Paras	{Bug,Grass}	0.30	5.40	57	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/46.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/46.png	2025-12-05 18:45:00.06068+09
47	Parasect	{Bug,Grass}	1.00	29.50	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/47.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/47.png	2025-12-05 18:45:00.06068+09
48	Venonat	{Bug,Poison}	1.00	30.00	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/48.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/48.png	2025-12-05 18:45:00.06068+09
49	Venomoth	{Bug,Poison}	1.50	12.50	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/49.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/49.png	2025-12-05 18:45:00.06068+09
50	Diglett	{Ground}	0.20	0.80	53	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/50.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/50.png	2025-12-05 18:45:00.06068+09
51	Dugtrio	{Ground}	0.70	33.30	149	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/51.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/51.png	2025-12-05 18:45:00.06068+09
52	Meowth	{Normal}	0.40	4.20	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/52.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/52.png	2025-12-05 18:45:00.06068+09
53	Persian	{Normal}	1.00	32.00	154	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/53.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/53.png	2025-12-05 18:45:00.06068+09
54	Psyduck	{Water}	0.80	19.60	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/54.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/54.png	2025-12-05 18:45:00.06068+09
55	Golduck	{Water}	1.70	76.60	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/55.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/55.png	2025-12-05 18:45:00.06068+09
56	Mankey	{Fighting}	0.50	28.00	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/56.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/56.png	2025-12-05 18:45:00.06068+09
57	Primeape	{Fighting}	1.00	32.00	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/57.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/57.png	2025-12-05 18:45:00.06068+09
58	Growlithe	{Fire}	0.70	19.00	70	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/58.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/58.png	2025-12-05 18:45:00.06068+09
59	Arcanine	{Fire}	1.90	155.00	194	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/59.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/59.png	2025-12-05 18:45:00.06068+09
60	Poliwag	{Water}	0.60	12.40	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/60.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/60.png	2025-12-05 18:45:00.06068+09
61	Poliwhirl	{Water}	1.00	20.00	135	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/61.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/61.png	2025-12-05 18:45:00.06068+09
62	Poliwrath	{Water,Fighting}	1.30	54.00	230	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/62.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/62.png	2025-12-05 18:45:00.06068+09
63	Abra	{Psychic}	0.90	19.50	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/63.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/63.png	2025-12-05 18:45:00.06068+09
64	Kadabra	{Psychic}	1.30	56.50	140	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/64.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/64.png	2025-12-05 18:45:00.06068+09
65	Alakazam	{Psychic}	1.50	48.00	225	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/65.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/65.png	2025-12-05 18:45:00.06068+09
66	Machop	{Fighting}	0.80	19.50	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/66.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/66.png	2025-12-05 18:45:00.06068+09
67	Machoke	{Fighting}	1.50	70.50	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/67.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/67.png	2025-12-05 18:45:00.06068+09
68	Machamp	{Fighting}	1.60	130.00	227	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/68.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/68.png	2025-12-05 18:45:00.06068+09
69	Bellsprout	{Grass,Poison}	0.70	4.00	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/69.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/69.png	2025-12-05 18:45:00.06068+09
70	Weepinbell	{Grass,Poison}	1.00	6.40	137	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/70.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/70.png	2025-12-05 18:45:00.06068+09
71	Victreebel	{Grass,Poison}	1.70	15.50	221	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/71.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/71.png	2025-12-05 18:45:00.06068+09
72	Tentacool	{Water,Poison}	0.90	45.50	67	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/72.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/72.png	2025-12-05 18:45:00.06068+09
73	Tentacruel	{Water,Poison}	1.60	55.00	180	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/73.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/73.png	2025-12-05 18:45:00.06068+09
74	Geodude	{Rock,Ground}	0.40	20.00	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/74.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/74.png	2025-12-05 18:45:00.06068+09
75	Graveler	{Rock,Ground}	1.00	105.00	137	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/75.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/75.png	2025-12-05 18:45:00.06068+09
76	Golem	{Rock,Ground}	1.40	300.00	223	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/76.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/76.png	2025-12-05 18:45:00.06068+09
77	Ponyta	{Fire}	1.00	30.00	82	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/77.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/77.png	2025-12-05 18:45:00.06068+09
78	Rapidash	{Fire}	1.70	95.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/78.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/78.png	2025-12-05 18:45:00.06068+09
79	Slowpoke	{Water,Psychic}	1.20	36.00	63	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/79.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/79.png	2025-12-05 18:45:00.06068+09
80	Slowbro	{Water,Psychic}	1.60	78.50	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/80.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/80.png	2025-12-05 18:45:00.06068+09
81	Magnemite	{Electric,Steel}	0.30	6.00	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/81.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/81.png	2025-12-05 18:45:00.06068+09
82	Magneton	{Electric,Steel}	1.00	60.00	163	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/82.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/82.png	2025-12-05 18:45:00.06068+09
83	Farfetch'd	{Normal,Flying}	0.80	15.00	132	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/83.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/83.png	2025-12-05 18:45:00.06068+09
84	Doduo	{Normal,Flying}	1.40	39.20	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/84.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/84.png	2025-12-05 18:45:00.06068+09
85	Dodrio	{Normal,Flying}	1.80	85.20	165	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/85.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/85.png	2025-12-05 18:45:00.06068+09
86	Seel	{Water}	1.10	90.00	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/86.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/86.png	2025-12-05 18:45:00.06068+09
87	Dewgong	{Water,Ice}	1.70	120.00	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/87.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/87.png	2025-12-05 18:45:00.06068+09
88	Grimer	{Poison}	0.90	30.00	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/88.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/88.png	2025-12-05 18:45:00.06068+09
89	Muk	{Poison}	1.20	30.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/89.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/89.png	2025-12-05 18:45:00.06068+09
90	Shellder	{Water}	0.30	4.00	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/90.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/90.png	2025-12-05 18:45:00.06068+09
91	Cloyster	{Water,Ice}	1.50	132.50	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/91.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/91.png	2025-12-05 18:45:00.06068+09
92	Gastly	{Ghost,Poison}	1.30	0.10	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/92.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/92.png	2025-12-05 18:45:00.06068+09
93	Haunter	{Ghost,Poison}	1.60	0.10	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/93.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/93.png	2025-12-05 18:45:00.06068+09
94	Gengar	{Ghost,Poison}	1.50	40.50	225	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/94.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/94.png	2025-12-05 18:45:00.06068+09
95	Onix	{Rock,Ground}	8.80	210.00	77	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/95.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/95.png	2025-12-05 18:45:00.06068+09
96	Drowzee	{Psychic}	1.00	32.40	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/96.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/96.png	2025-12-05 18:45:00.06068+09
97	Hypno	{Psychic}	1.60	75.60	169	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/97.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/97.png	2025-12-05 18:45:00.06068+09
98	Krabby	{Water}	0.40	6.50	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/98.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/98.png	2025-12-05 18:45:00.06068+09
99	Kingler	{Water}	1.30	60.00	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/99.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/99.png	2025-12-05 18:45:00.06068+09
100	Voltorb	{Electric}	0.50	10.40	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/100.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/100.png	2025-12-05 18:45:00.06068+09
101	Electrode	{Electric}	1.20	66.60	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/101.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/101.png	2025-12-05 18:45:00.06068+09
102	Exeggcute	{Grass,Psychic}	0.40	2.50	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/102.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/102.png	2025-12-05 18:45:00.06068+09
103	Exeggutor	{Grass,Psychic}	2.00	120.00	186	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/103.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/103.png	2025-12-05 18:45:00.06068+09
104	Cubone	{Ground}	0.40	6.50	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/104.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/104.png	2025-12-05 18:45:00.06068+09
105	Marowak	{Ground}	1.00	45.00	149	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/105.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/105.png	2025-12-05 18:45:00.06068+09
106	Hitmonlee	{Fighting}	1.50	49.80	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/106.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/106.png	2025-12-05 18:45:00.06068+09
107	Hitmonchan	{Fighting}	1.40	50.20	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/107.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/107.png	2025-12-05 18:45:00.06068+09
108	Lickitung	{Normal}	1.20	65.50	77	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/108.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/108.png	2025-12-05 18:45:00.06068+09
109	Koffing	{Poison}	0.60	1.00	68	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/109.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/109.png	2025-12-05 18:45:00.06068+09
110	Weezing	{Poison}	1.20	9.50	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/110.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/110.png	2025-12-05 18:45:00.06068+09
111	Rhyhorn	{Ground,Rock}	1.00	115.00	69	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/111.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/111.png	2025-12-05 18:45:00.06068+09
112	Rhydon	{Ground,Rock}	1.90	120.00	170	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/112.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/112.png	2025-12-05 18:45:00.06068+09
113	Chansey	{Normal}	1.10	34.60	395	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/113.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/113.png	2025-12-05 18:45:00.06068+09
114	Tangela	{Grass}	1.00	35.00	87	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/114.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/114.png	2025-12-05 18:45:00.06068+09
115	Kangaskhan	{Normal}	2.20	80.00	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/115.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/115.png	2025-12-05 18:45:00.06068+09
116	Horsea	{Water}	0.40	8.00	59	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/116.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/116.png	2025-12-05 18:45:00.06068+09
117	Seadra	{Water}	1.20	25.00	154	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/117.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/117.png	2025-12-05 18:45:00.06068+09
118	Goldeen	{Water}	0.60	15.00	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/118.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/118.png	2025-12-05 18:45:00.06068+09
119	Seaking	{Water}	1.30	39.00	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/119.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/119.png	2025-12-05 18:45:00.06068+09
120	Staryu	{Water}	0.80	34.50	68	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/120.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/120.png	2025-12-05 18:45:00.06068+09
121	Starmie	{Water,Psychic}	1.10	80.00	182	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/121.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/121.png	2025-12-05 18:45:00.06068+09
122	Mr. Mime	{Psychic,Fairy}	1.30	54.50	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/122.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/122.png	2025-12-05 18:45:00.06068+09
123	Scyther	{Bug,Flying}	1.50	56.00	100	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/123.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/123.png	2025-12-05 18:45:00.06068+09
124	Jynx	{Ice,Psychic}	1.40	40.60	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/124.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/124.png	2025-12-05 18:45:00.06068+09
125	Electabuzz	{Electric}	1.10	30.00	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/125.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/125.png	2025-12-05 18:45:00.06068+09
126	Magmar	{Fire}	1.30	44.50	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/126.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/126.png	2025-12-05 18:45:00.06068+09
127	Pinsir	{Bug}	1.50	55.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/127.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/127.png	2025-12-05 18:45:00.06068+09
128	Tauros	{Normal}	1.40	88.40	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/128.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/128.png	2025-12-05 18:45:00.06068+09
129	Magikarp	{Water}	0.90	10.00	40	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/129.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/129.png	2025-12-05 18:45:00.06068+09
130	Gyarados	{Water,Flying}	6.50	235.00	189	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/130.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/130.png	2025-12-05 18:45:00.06068+09
131	Lapras	{Water,Ice}	2.50	220.00	187	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/131.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/131.png	2025-12-05 18:45:00.06068+09
132	Ditto	{Normal}	0.30	4.00	101	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/132.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/132.png	2025-12-05 18:45:00.06068+09
133	Eevee	{Normal}	0.30	6.50	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/133.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/133.png	2025-12-05 18:45:00.06068+09
134	Vaporeon	{Water}	1.00	29.00	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/134.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/134.png	2025-12-05 18:45:00.06068+09
135	Jolteon	{Electric}	0.80	24.50	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/135.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/135.png	2025-12-05 18:45:00.06068+09
136	Flareon	{Fire}	0.90	25.00	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/136.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/136.png	2025-12-05 18:45:00.06068+09
137	Porygon	{Normal}	0.80	36.50	79	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/137.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/137.png	2025-12-05 18:45:00.06068+09
138	Omanyte	{Rock,Water}	0.40	7.50	71	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/138.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/138.png	2025-12-05 18:45:00.06068+09
139	Omastar	{Rock,Water}	1.00	35.00	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/139.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/139.png	2025-12-05 18:45:00.06068+09
140	Kabuto	{Rock,Water}	0.50	11.50	71	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/140.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/140.png	2025-12-05 18:45:00.06068+09
141	Kabutops	{Rock,Water}	1.30	40.50	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/141.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/141.png	2025-12-05 18:45:00.06068+09
142	Aerodactyl	{Rock,Flying}	1.80	59.00	180	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/142.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/142.png	2025-12-05 18:45:00.06068+09
143	Snorlax	{Normal}	2.10	460.00	189	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/143.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/143.png	2025-12-05 18:45:00.06068+09
144	Articuno	{Ice,Flying}	1.70	55.40	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/144.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/144.png	2025-12-05 18:45:00.06068+09
145	Zapdos	{Electric,Flying}	1.60	52.60	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/145.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/145.png	2025-12-05 18:45:00.06068+09
146	Moltres	{Fire,Flying}	2.00	60.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/146.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/146.png	2025-12-05 18:45:00.06068+09
147	Dratini	{Dragon}	1.80	3.30	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/147.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/147.png	2025-12-05 18:45:00.06068+09
148	Dragonair	{Dragon}	4.00	16.50	147	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/148.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/148.png	2025-12-05 18:45:00.06068+09
149	Dragonite	{Dragon,Flying}	2.20	210.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/149.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/149.png	2025-12-05 18:45:00.06068+09
150	Mewtwo	{Psychic}	2.00	122.00	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/150.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/150.png	2025-12-05 18:45:00.06068+09
151	Mew	{Psychic}	0.40	4.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/151.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/151.png	2025-12-05 19:00:45.137669+09
152	Chikorita	{Grass}	0.90	6.40	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/152.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/152.png	2025-12-05 19:00:45.137669+09
153	Bayleef	{Grass}	1.20	15.80	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/153.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/153.png	2025-12-05 19:00:45.137669+09
154	Meganium	{Grass}	1.80	100.50	236	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/154.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/154.png	2025-12-05 19:00:45.137669+09
155	Cyndaquil	{Fire}	0.50	7.90	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/155.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/155.png	2025-12-05 19:00:45.137669+09
156	Quilava	{Fire}	0.90	19.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/156.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/156.png	2025-12-05 19:00:45.137669+09
157	Typhlosion	{Fire}	1.70	79.50	240	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/157.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/157.png	2025-12-05 19:00:45.137669+09
158	Totodile	{Water}	0.60	9.50	63	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/158.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/158.png	2025-12-05 19:00:45.137669+09
159	Croconaw	{Water}	1.10	25.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/159.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/159.png	2025-12-05 19:00:45.137669+09
160	Feraligatr	{Water}	2.30	88.80	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/160.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/160.png	2025-12-05 19:00:45.137669+09
161	Sentret	{Normal}	0.80	6.00	43	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/161.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/161.png	2025-12-05 19:00:45.137669+09
162	Furret	{Normal}	1.80	32.50	145	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/162.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/162.png	2025-12-05 19:00:45.137669+09
163	Hoothoot	{Normal,Flying}	0.70	21.20	52	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/163.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/163.png	2025-12-05 19:00:45.137669+09
164	Noctowl	{Normal,Flying}	1.60	40.80	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/164.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/164.png	2025-12-05 19:00:45.137669+09
165	Ledyba	{Bug,Flying}	1.00	10.80	53	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/165.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/165.png	2025-12-05 19:00:45.137669+09
166	Ledian	{Bug,Flying}	1.40	35.60	137	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/166.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/166.png	2025-12-05 19:00:45.137669+09
167	Spinarak	{Bug,Poison}	0.50	8.50	50	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/167.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/167.png	2025-12-05 19:00:45.137669+09
168	Ariados	{Bug,Poison}	1.10	33.50	140	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/168.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/168.png	2025-12-05 19:00:45.137669+09
169	Crobat	{Poison,Flying}	1.80	75.00	241	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/169.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/169.png	2025-12-05 19:00:45.137669+09
170	Chinchou	{Water,Electric}	0.50	12.00	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/170.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/170.png	2025-12-05 19:00:45.137669+09
171	Lanturn	{Water,Electric}	1.20	22.50	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/171.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/171.png	2025-12-05 19:00:45.137669+09
172	Pichu	{Electric}	0.30	2.00	41	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/172.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/172.png	2025-12-05 19:00:45.137669+09
173	Cleffa	{Fairy}	0.30	3.00	44	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/173.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/173.png	2025-12-05 19:00:45.137669+09
174	Igglybuff	{Normal,Fairy}	0.30	1.00	42	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/174.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/174.png	2025-12-05 19:00:45.137669+09
175	Togepi	{Fairy}	0.30	1.50	49	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/175.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/175.png	2025-12-05 19:00:45.137669+09
176	Togetic	{Fairy,Flying}	0.60	3.20	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/176.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/176.png	2025-12-05 19:00:45.137669+09
177	Natu	{Psychic,Flying}	0.20	2.00	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/177.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/177.png	2025-12-05 19:00:45.137669+09
178	Xatu	{Psychic,Flying}	1.50	15.00	165	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/178.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/178.png	2025-12-05 19:00:45.137669+09
179	Mareep	{Electric}	0.60	7.80	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/179.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/179.png	2025-12-05 19:00:45.137669+09
180	Flaaffy	{Electric}	0.80	13.30	128	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/180.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/180.png	2025-12-05 19:00:45.137669+09
181	Ampharos	{Electric}	1.40	61.50	230	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/181.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/181.png	2025-12-05 19:00:45.137669+09
182	Bellossom	{Grass}	0.40	5.80	221	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/182.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/182.png	2025-12-05 19:00:45.137669+09
183	Marill	{Water,Fairy}	0.40	8.50	88	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/183.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/183.png	2025-12-05 19:00:45.137669+09
184	Azumarill	{Water,Fairy}	0.80	28.50	189	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/184.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/184.png	2025-12-05 19:00:45.137669+09
185	Sudowoodo	{Rock}	1.20	38.00	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/185.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/185.png	2025-12-05 19:00:45.137669+09
186	Politoed	{Water}	1.10	33.90	225	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/186.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/186.png	2025-12-05 19:00:45.137669+09
187	Hoppip	{Grass,Flying}	0.40	0.50	50	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/187.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/187.png	2025-12-05 19:00:45.137669+09
188	Skiploom	{Grass,Flying}	0.60	1.00	119	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/188.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/188.png	2025-12-05 19:00:45.137669+09
189	Jumpluff	{Grass,Flying}	0.80	3.00	207	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/189.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/189.png	2025-12-05 19:00:45.137669+09
190	Aipom	{Normal}	0.80	11.50	72	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/190.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/190.png	2025-12-05 19:00:45.137669+09
191	Sunkern	{Grass}	0.30	1.80	36	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/191.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/191.png	2025-12-05 19:00:45.137669+09
192	Sunflora	{Grass}	0.80	8.50	149	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/192.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/192.png	2025-12-05 19:00:45.137669+09
193	Yanma	{Bug,Flying}	1.20	38.00	78	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/193.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/193.png	2025-12-05 19:00:45.137669+09
194	Wooper	{Water,Ground}	0.40	8.50	42	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/194.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/194.png	2025-12-05 19:00:45.137669+09
195	Quagsire	{Water,Ground}	1.40	75.00	151	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/195.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/195.png	2025-12-05 19:00:45.137669+09
196	Espeon	{Psychic}	0.90	26.50	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/196.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/196.png	2025-12-05 19:00:45.137669+09
197	Umbreon	{Dark}	1.00	27.00	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/197.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/197.png	2025-12-05 19:00:45.137669+09
198	Murkrow	{Dark,Flying}	0.50	2.10	81	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/198.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/198.png	2025-12-05 19:00:45.137669+09
199	Slowking	{Water,Psychic}	2.00	79.50	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/199.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/199.png	2025-12-05 19:00:45.137669+09
200	Misdreavus	{Ghost}	0.70	1.00	87	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/200.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/200.png	2025-12-05 19:00:45.137669+09
201	Unown	{Psychic}	0.50	5.00	118	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/201.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/201.png	2025-12-05 19:00:45.137669+09
202	Wobbuffet	{Psychic}	1.30	28.50	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/202.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/202.png	2025-12-05 19:00:45.137669+09
203	Girafarig	{Normal,Psychic}	1.50	41.50	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/203.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/203.png	2025-12-05 19:00:45.137669+09
204	Pineco	{Bug}	0.60	7.20	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/204.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/204.png	2025-12-05 19:00:45.137669+09
205	Forretress	{Bug,Steel}	1.20	125.80	163	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/205.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/205.png	2025-12-05 19:00:45.137669+09
206	Dunsparce	{Normal}	1.50	14.00	145	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/206.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/206.png	2025-12-05 19:00:45.137669+09
207	Gligar	{Ground,Flying}	1.10	64.80	86	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/207.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/207.png	2025-12-05 19:00:45.137669+09
208	Steelix	{Steel,Ground}	9.20	400.00	179	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/208.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/208.png	2025-12-05 19:00:45.137669+09
209	Snubbull	{Fairy}	0.60	7.80	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/209.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/209.png	2025-12-05 19:00:45.137669+09
210	Granbull	{Fairy}	1.40	48.70	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/210.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/210.png	2025-12-05 19:00:45.137669+09
211	Qwilfish	{Water,Poison}	0.50	3.90	88	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/211.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/211.png	2025-12-05 19:00:45.137669+09
212	Scizor	{Bug,Steel}	1.80	118.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/212.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/212.png	2025-12-05 19:00:45.137669+09
213	Shuckle	{Bug,Rock}	0.60	20.50	177	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/213.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/213.png	2025-12-05 19:00:45.137669+09
214	Heracross	{Bug,Fighting}	1.50	54.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/214.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/214.png	2025-12-05 19:00:45.137669+09
215	Sneasel	{Dark,Ice}	0.90	28.00	86	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/215.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/215.png	2025-12-05 19:00:45.137669+09
216	Teddiursa	{Normal}	0.60	8.80	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/216.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/216.png	2025-12-05 19:00:45.137669+09
217	Ursaring	{Normal}	1.80	125.80	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/217.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/217.png	2025-12-05 19:00:45.137669+09
218	Slugma	{Fire}	0.70	35.00	50	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/218.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/218.png	2025-12-05 19:00:45.137669+09
219	Magcargo	{Fire,Rock}	0.80	55.00	151	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/219.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/219.png	2025-12-05 19:00:45.137669+09
220	Swinub	{Ice,Ground}	0.40	6.50	50	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/220.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/220.png	2025-12-05 19:00:45.137669+09
221	Piloswine	{Ice,Ground}	1.10	55.80	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/221.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/221.png	2025-12-05 19:00:45.137669+09
222	Corsola	{Water,Rock}	0.60	5.00	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/222.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/222.png	2025-12-05 19:00:45.137669+09
223	Remoraid	{Water}	0.60	12.00	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/223.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/223.png	2025-12-05 19:00:45.137669+09
224	Octillery	{Water}	0.90	28.50	168	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/224.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/224.png	2025-12-05 19:00:45.137669+09
225	Delibird	{Ice,Flying}	0.90	16.00	116	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/225.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/225.png	2025-12-05 19:00:45.137669+09
226	Mantine	{Water,Flying}	2.10	220.00	170	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/226.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/226.png	2025-12-05 19:00:45.137669+09
227	Skarmory	{Steel,Flying}	1.70	50.50	163	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/227.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/227.png	2025-12-05 19:00:45.137669+09
228	Houndour	{Dark,Fire}	0.60	10.80	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/228.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/228.png	2025-12-05 19:00:45.137669+09
229	Houndoom	{Dark,Fire}	1.40	35.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/229.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/229.png	2025-12-05 19:00:45.137669+09
230	Kingdra	{Water,Dragon}	1.80	152.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/230.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/230.png	2025-12-05 19:00:45.137669+09
231	Phanpy	{Ground}	0.50	33.50	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/231.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/231.png	2025-12-05 19:00:45.137669+09
232	Donphan	{Ground}	1.10	120.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/232.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/232.png	2025-12-05 19:00:45.137669+09
233	Porygon2	{Normal}	0.60	32.50	180	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/233.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/233.png	2025-12-05 19:00:45.137669+09
234	Stantler	{Normal}	1.40	71.20	163	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/234.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/234.png	2025-12-05 19:00:45.137669+09
235	Smeargle	{Normal}	1.20	58.00	88	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/235.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/235.png	2025-12-05 19:00:45.137669+09
236	Tyrogue	{Fighting}	0.70	21.00	42	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/236.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/236.png	2025-12-05 19:00:45.137669+09
237	Hitmontop	{Fighting}	1.40	48.00	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/237.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/237.png	2025-12-05 19:00:45.137669+09
238	Smoochum	{Ice,Psychic}	0.40	6.00	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/238.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/238.png	2025-12-05 19:00:45.137669+09
239	Elekid	{Electric}	0.60	23.50	72	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/239.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/239.png	2025-12-05 19:00:45.137669+09
240	Magby	{Fire}	0.70	21.40	73	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/240.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/240.png	2025-12-05 19:00:45.137669+09
241	Miltank	{Normal}	1.20	75.50	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/241.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/241.png	2025-12-05 19:00:45.137669+09
242	Blissey	{Normal}	1.50	46.80	608	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/242.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/242.png	2025-12-05 19:00:45.137669+09
243	Raikou	{Electric}	1.90	178.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/243.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/243.png	2025-12-05 19:00:45.137669+09
244	Entei	{Fire}	2.10	198.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/244.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/244.png	2025-12-05 19:00:45.137669+09
245	Suicune	{Water}	2.00	187.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/245.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/245.png	2025-12-05 19:00:45.137669+09
246	Larvitar	{Rock,Ground}	0.60	72.00	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/246.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/246.png	2025-12-05 19:00:45.137669+09
247	Pupitar	{Rock,Ground}	1.20	152.00	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/247.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/247.png	2025-12-05 19:00:45.137669+09
248	Tyranitar	{Rock,Dark}	2.00	202.00	300	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/248.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/248.png	2025-12-05 19:00:45.137669+09
249	Lugia	{Psychic,Flying}	5.20	216.00	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/249.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/249.png	2025-12-05 19:00:45.137669+09
250	Ho-Oh	{Fire,Flying}	3.80	199.00	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/250.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/250.png	2025-12-05 19:00:45.137669+09
251	Celebi	{Psychic,Grass}	0.60	5.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/251.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/251.png	2025-12-05 19:00:45.137669+09
252	Treecko	{Grass}	0.50	5.00	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/252.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/252.png	2025-12-05 19:00:45.137669+09
253	Grovyle	{Grass}	0.90	21.60	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/253.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/253.png	2025-12-05 19:00:45.137669+09
254	Sceptile	{Grass}	1.70	52.20	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/254.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/254.png	2025-12-05 19:00:45.137669+09
255	Torchic	{Fire}	0.40	2.50	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/255.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/255.png	2025-12-05 19:00:45.137669+09
256	Combusken	{Fire,Fighting}	0.90	19.50	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/256.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/256.png	2025-12-05 19:00:45.137669+09
257	Blaziken	{Fire,Fighting}	1.90	52.00	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/257.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/257.png	2025-12-05 19:00:45.137669+09
258	Mudkip	{Water}	0.40	7.60	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/258.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/258.png	2025-12-05 19:00:45.137669+09
259	Marshtomp	{Water,Ground}	0.70	28.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/259.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/259.png	2025-12-05 19:00:45.137669+09
260	Swampert	{Water,Ground}	1.50	81.90	241	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/260.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/260.png	2025-12-05 19:00:45.137669+09
261	Poochyena	{Dark}	0.50	13.60	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/261.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/261.png	2025-12-05 19:00:45.137669+09
262	Mightyena	{Dark}	1.00	37.00	147	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/262.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/262.png	2025-12-05 19:00:45.137669+09
263	Zigzagoon	{Normal}	0.40	17.50	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/263.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/263.png	2025-12-05 19:00:45.137669+09
264	Linoone	{Normal}	0.50	32.50	147	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/264.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/264.png	2025-12-05 19:00:45.137669+09
265	Wurmple	{Bug}	0.30	3.60	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/265.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/265.png	2025-12-05 19:00:45.137669+09
266	Silcoon	{Bug}	0.60	10.00	72	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/266.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/266.png	2025-12-05 19:00:45.137669+09
267	Beautifly	{Bug,Flying}	1.00	28.40	178	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/267.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/267.png	2025-12-05 19:00:45.137669+09
268	Cascoon	{Bug}	0.70	11.50	72	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/268.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/268.png	2025-12-05 19:00:45.137669+09
269	Dustox	{Bug,Poison}	1.20	31.60	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/269.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/269.png	2025-12-05 19:00:45.137669+09
270	Lotad	{Water,Grass}	0.50	2.60	44	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/270.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/270.png	2025-12-05 19:00:45.137669+09
271	Lombre	{Water,Grass}	1.20	32.50	119	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/271.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/271.png	2025-12-05 19:00:45.137669+09
272	Ludicolo	{Water,Grass}	1.50	55.00	216	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/272.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/272.png	2025-12-05 19:00:45.137669+09
273	Seedot	{Grass}	0.50	4.00	44	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/273.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/273.png	2025-12-05 19:00:45.137669+09
274	Nuzleaf	{Grass,Dark}	1.00	28.00	119	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/274.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/274.png	2025-12-05 19:00:45.137669+09
275	Shiftry	{Grass,Dark}	1.30	59.60	216	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/275.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/275.png	2025-12-05 19:00:45.137669+09
276	Taillow	{Normal,Flying}	0.30	2.30	54	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/276.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/276.png	2025-12-05 19:00:45.137669+09
277	Swellow	{Normal,Flying}	0.70	19.80	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/277.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/277.png	2025-12-05 19:00:45.137669+09
278	Wingull	{Water,Flying}	0.60	9.50	54	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/278.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/278.png	2025-12-05 19:00:45.137669+09
279	Pelipper	{Water,Flying}	1.20	28.00	154	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/279.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/279.png	2025-12-05 19:00:45.137669+09
280	Ralts	{Psychic,Fairy}	0.40	6.60	40	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/280.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/280.png	2025-12-05 19:00:45.137669+09
281	Kirlia	{Psychic,Fairy}	0.80	20.20	97	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/281.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/281.png	2025-12-05 19:00:45.137669+09
282	Gardevoir	{Psychic,Fairy}	1.60	48.40	233	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/282.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/282.png	2025-12-05 19:00:45.137669+09
283	Surskit	{Bug,Water}	0.50	1.70	54	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/283.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/283.png	2025-12-05 19:00:45.137669+09
284	Masquerain	{Bug,Flying}	0.80	3.60	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/284.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/284.png	2025-12-05 19:00:45.137669+09
285	Shroomish	{Grass}	0.40	4.50	59	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/285.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/285.png	2025-12-05 19:00:45.137669+09
286	Breloom	{Grass,Fighting}	1.20	39.20	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/286.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/286.png	2025-12-05 19:00:45.137669+09
287	Slakoth	{Normal}	0.80	24.00	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/287.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/287.png	2025-12-05 19:00:45.137669+09
288	Vigoroth	{Normal}	1.40	46.50	154	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/288.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/288.png	2025-12-05 19:00:45.137669+09
289	Slaking	{Normal}	2.00	130.50	252	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/289.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/289.png	2025-12-05 19:00:45.137669+09
290	Nincada	{Bug,Ground}	0.50	5.50	53	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/290.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/290.png	2025-12-05 19:00:45.137669+09
291	Ninjask	{Bug,Flying}	0.80	12.00	160	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/291.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/291.png	2025-12-05 19:00:45.137669+09
292	Shedinja	{Bug,Ghost}	0.80	1.20	83	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/292.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/292.png	2025-12-05 19:00:45.137669+09
293	Whismur	{Normal}	0.60	16.30	48	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/293.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/293.png	2025-12-05 19:00:45.137669+09
294	Loudred	{Normal}	1.00	40.50	126	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/294.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/294.png	2025-12-05 19:00:45.137669+09
295	Exploud	{Normal}	1.50	84.00	221	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/295.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/295.png	2025-12-05 19:00:45.137669+09
296	Makuhita	{Fighting}	1.00	86.40	47	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/296.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/296.png	2025-12-05 19:00:45.137669+09
297	Hariyama	{Fighting}	2.30	253.80	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/297.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/297.png	2025-12-05 19:00:45.137669+09
298	Azurill	{Normal,Fairy}	0.20	2.00	38	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/298.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/298.png	2025-12-05 19:00:45.137669+09
299	Nosepass	{Rock}	1.00	97.00	75	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/299.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/299.png	2025-12-05 19:00:45.137669+09
300	Skitty	{Normal}	0.60	11.00	52	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/300.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/300.png	2025-12-05 19:00:45.137669+09
301	Delcatty	{Normal}	1.10	32.60	140	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/301.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/301.png	2025-12-05 19:13:12.567238+09
302	Sableye	{Dark,Ghost}	0.50	11.00	133	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/302.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/302.png	2025-12-05 19:13:12.567238+09
303	Mawile	{Steel,Fairy}	0.60	11.50	133	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/303.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/303.png	2025-12-05 19:13:12.567238+09
304	Aron	{Steel,Rock}	0.40	60.00	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/304.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/304.png	2025-12-05 19:13:12.567238+09
305	Lairon	{Steel,Rock}	0.90	120.00	151	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/305.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/305.png	2025-12-05 19:13:12.567238+09
306	Aggron	{Steel,Rock}	2.10	360.00	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/306.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/306.png	2025-12-05 19:13:12.567238+09
307	Meditite	{Fighting,Psychic}	0.60	11.20	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/307.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/307.png	2025-12-05 19:13:12.567238+09
308	Medicham	{Fighting,Psychic}	1.30	31.50	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/308.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/308.png	2025-12-05 19:13:12.567238+09
309	Electrike	{Electric}	0.60	15.20	59	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/309.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/309.png	2025-12-05 19:13:12.567238+09
310	Manectric	{Electric}	1.50	40.20	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/310.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/310.png	2025-12-05 19:13:12.567238+09
311	Plusle	{Electric}	0.40	4.20	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/311.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/311.png	2025-12-05 19:13:12.567238+09
312	Minun	{Electric}	0.40	4.20	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/312.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/312.png	2025-12-05 19:13:12.567238+09
313	Volbeat	{Bug}	0.70	17.70	151	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/313.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/313.png	2025-12-05 19:13:12.567238+09
314	Illumise	{Bug}	0.60	17.70	151	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/314.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/314.png	2025-12-05 19:13:12.567238+09
315	Roselia	{Grass,Poison}	0.30	2.00	140	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/315.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/315.png	2025-12-05 19:13:12.567238+09
316	Gulpin	{Poison}	0.40	10.30	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/316.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/316.png	2025-12-05 19:13:12.567238+09
317	Swalot	{Poison}	1.70	80.00	163	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/317.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/317.png	2025-12-05 19:13:12.567238+09
318	Carvanha	{Water,Dark}	0.80	20.80	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/318.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/318.png	2025-12-05 19:13:12.567238+09
319	Sharpedo	{Water,Dark}	1.80	88.80	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/319.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/319.png	2025-12-05 19:13:12.567238+09
320	Wailmer	{Water}	2.00	130.00	80	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/320.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/320.png	2025-12-05 19:13:12.567238+09
321	Wailord	{Water}	14.50	398.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/321.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/321.png	2025-12-05 19:13:12.567238+09
322	Numel	{Fire,Ground}	0.70	24.00	61	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/322.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/322.png	2025-12-05 19:13:12.567238+09
323	Camerupt	{Fire,Ground}	1.90	220.00	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/323.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/323.png	2025-12-05 19:13:12.567238+09
324	Torkoal	{Fire}	0.50	80.40	165	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/324.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/324.png	2025-12-05 19:13:12.567238+09
325	Spoink	{Psychic}	0.70	30.60	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/325.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/325.png	2025-12-05 19:13:12.567238+09
326	Grumpig	{Psychic}	0.90	71.50	165	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/326.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/326.png	2025-12-05 19:13:12.567238+09
327	Spinda	{Normal}	1.10	5.00	126	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/327.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/327.png	2025-12-05 19:13:12.567238+09
328	Trapinch	{Ground}	0.70	15.00	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/328.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/328.png	2025-12-05 19:13:12.567238+09
329	Vibrava	{Ground,Dragon}	1.10	15.30	119	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/329.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/329.png	2025-12-05 19:13:12.567238+09
330	Flygon	{Ground,Dragon}	2.00	82.00	234	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/330.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/330.png	2025-12-05 19:13:12.567238+09
331	Cacnea	{Grass}	0.40	51.30	67	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/331.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/331.png	2025-12-05 19:13:12.567238+09
332	Cacturne	{Grass,Dark}	1.30	77.40	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/332.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/332.png	2025-12-05 19:13:12.567238+09
333	Swablu	{Normal,Flying}	0.40	1.20	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/333.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/333.png	2025-12-05 19:13:12.567238+09
334	Altaria	{Dragon,Flying}	1.10	20.60	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/334.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/334.png	2025-12-05 19:13:12.567238+09
335	Zangoose	{Normal}	1.30	40.30	160	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/335.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/335.png	2025-12-05 19:13:12.567238+09
336	Seviper	{Poison}	2.70	52.50	160	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/336.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/336.png	2025-12-05 19:13:12.567238+09
337	Lunatone	{Rock,Psychic}	1.00	168.00	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/337.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/337.png	2025-12-05 19:13:12.567238+09
338	Solrock	{Rock,Psychic}	1.20	154.00	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/338.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/338.png	2025-12-05 19:13:12.567238+09
339	Barboach	{Water,Ground}	0.40	1.90	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/339.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/339.png	2025-12-05 19:13:12.567238+09
340	Whiscash	{Water,Ground}	0.90	23.60	164	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/340.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/340.png	2025-12-05 19:13:12.567238+09
341	Corphish	{Water}	0.60	11.50	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/341.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/341.png	2025-12-05 19:13:12.567238+09
342	Crawdaunt	{Water,Dark}	1.10	32.80	164	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/342.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/342.png	2025-12-05 19:13:12.567238+09
343	Baltoy	{Ground,Psychic}	0.50	21.50	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/343.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/343.png	2025-12-05 19:13:12.567238+09
344	Claydol	{Ground,Psychic}	1.50	108.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/344.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/344.png	2025-12-05 19:13:12.567238+09
345	Lileep	{Rock,Grass}	1.00	23.80	71	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/345.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/345.png	2025-12-05 19:13:12.567238+09
346	Cradily	{Rock,Grass}	1.50	60.40	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/346.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/346.png	2025-12-05 19:13:12.567238+09
347	Anorith	{Rock,Bug}	0.70	12.50	71	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/347.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/347.png	2025-12-05 19:13:12.567238+09
348	Armaldo	{Rock,Bug}	1.50	68.20	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/348.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/348.png	2025-12-05 19:13:12.567238+09
349	Feebas	{Water}	0.60	7.40	40	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/349.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/349.png	2025-12-05 19:13:12.567238+09
350	Milotic	{Water}	6.20	162.00	189	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/350.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/350.png	2025-12-05 19:13:12.567238+09
351	Castform	{Normal}	0.30	0.80	147	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/351.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/351.png	2025-12-05 19:13:12.567238+09
352	Kecleon	{Normal}	1.00	22.00	154	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/352.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/352.png	2025-12-05 19:13:12.567238+09
353	Shuppet	{Ghost}	0.60	2.30	59	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/353.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/353.png	2025-12-05 19:13:12.567238+09
354	Banette	{Ghost}	1.10	12.50	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/354.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/354.png	2025-12-05 19:13:12.567238+09
355	Duskull	{Ghost}	0.80	15.00	59	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/355.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/355.png	2025-12-05 19:13:12.567238+09
356	Dusclops	{Ghost}	1.60	30.60	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/356.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/356.png	2025-12-05 19:13:12.567238+09
357	Tropius	{Grass,Flying}	2.00	100.00	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/357.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/357.png	2025-12-05 19:13:12.567238+09
358	Chimecho	{Psychic}	0.60	1.00	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/358.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/358.png	2025-12-05 19:13:12.567238+09
359	Absol	{Dark}	1.20	47.00	163	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/359.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/359.png	2025-12-05 19:13:12.567238+09
360	Wynaut	{Psychic}	0.60	14.00	52	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/360.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/360.png	2025-12-05 19:13:12.567238+09
361	Snorunt	{Ice}	0.70	16.80	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/361.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/361.png	2025-12-05 19:13:12.567238+09
362	Glalie	{Ice}	1.50	256.50	168	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/362.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/362.png	2025-12-05 19:13:12.567238+09
363	Spheal	{Ice,Water}	0.80	39.50	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/363.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/363.png	2025-12-05 19:13:12.567238+09
364	Sealeo	{Ice,Water}	1.10	87.60	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/364.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/364.png	2025-12-05 19:13:12.567238+09
365	Walrein	{Ice,Water}	1.40	150.60	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/365.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/365.png	2025-12-05 19:13:12.567238+09
366	Clamperl	{Water}	0.40	52.50	69	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/366.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/366.png	2025-12-05 19:13:12.567238+09
367	Huntail	{Water}	1.70	27.00	170	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/367.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/367.png	2025-12-05 19:13:12.567238+09
368	Gorebyss	{Water}	1.80	22.60	170	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/368.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/368.png	2025-12-05 19:13:12.567238+09
369	Relicanth	{Water,Rock}	1.00	23.40	170	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/369.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/369.png	2025-12-05 19:13:12.567238+09
370	Luvdisc	{Water}	0.60	8.70	116	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/370.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/370.png	2025-12-05 19:13:12.567238+09
371	Bagon	{Dragon}	0.60	42.10	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/371.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/371.png	2025-12-05 19:13:12.567238+09
372	Shelgon	{Dragon}	1.10	110.50	147	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/372.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/372.png	2025-12-05 19:13:12.567238+09
373	Salamence	{Dragon,Flying}	1.50	102.60	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/373.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/373.png	2025-12-05 19:13:12.567238+09
374	Beldum	{Steel,Psychic}	0.60	95.20	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/374.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/374.png	2025-12-05 19:13:12.567238+09
375	Metang	{Steel,Psychic}	1.20	202.50	147	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/375.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/375.png	2025-12-05 19:13:12.567238+09
376	Metagross	{Steel,Psychic}	1.60	550.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/376.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/376.png	2025-12-05 19:13:12.567238+09
377	Regirock	{Rock}	1.70	230.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/377.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/377.png	2025-12-05 19:13:12.567238+09
378	Regice	{Ice}	1.80	175.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/378.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/378.png	2025-12-05 19:13:12.567238+09
379	Registeel	{Steel}	1.90	205.00	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/379.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/379.png	2025-12-05 19:13:12.567238+09
380	Latias	{Dragon,Psychic}	1.40	40.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/380.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/380.png	2025-12-05 19:13:12.567238+09
381	Latios	{Dragon,Psychic}	2.00	60.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/381.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/381.png	2025-12-05 19:13:12.567238+09
382	Kyogre	{Water}	4.50	352.00	302	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/382.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/382.png	2025-12-05 19:13:12.567238+09
383	Groudon	{Ground}	3.50	950.00	302	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/383.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/383.png	2025-12-05 19:13:12.567238+09
384	Rayquaza	{Dragon,Flying}	7.00	206.50	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/384.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/384.png	2025-12-05 19:13:12.567238+09
385	Jirachi	{Steel,Psychic}	0.30	1.10	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/385.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/385.png	2025-12-05 19:13:12.567238+09
386	Deoxys	{Psychic}	1.70	60.80	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/386.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/386.png	2025-12-05 19:13:12.567238+09
387	Turtwig	{Grass}	0.40	10.20	64	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/387.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/387.png	2025-12-05 19:13:12.567238+09
388	Grotle	{Grass}	1.10	97.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/388.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/388.png	2025-12-05 19:13:12.567238+09
389	Torterra	{Grass,Ground}	2.20	310.00	236	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/389.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/389.png	2025-12-05 19:13:12.567238+09
390	Chimchar	{Fire}	0.50	6.20	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/390.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/390.png	2025-12-05 19:13:12.567238+09
391	Monferno	{Fire,Fighting}	0.90	22.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/391.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/391.png	2025-12-05 19:13:12.567238+09
392	Infernape	{Fire,Fighting}	1.20	55.00	240	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/392.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/392.png	2025-12-05 19:13:12.567238+09
393	Piplup	{Water}	0.40	5.20	63	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/393.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/393.png	2025-12-05 19:13:12.567238+09
394	Prinplup	{Water}	0.80	23.00	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/394.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/394.png	2025-12-05 19:13:12.567238+09
395	Empoleon	{Water,Steel}	1.70	84.50	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/395.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/395.png	2025-12-05 19:13:12.567238+09
396	Starly	{Normal,Flying}	0.30	2.00	49	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/396.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/396.png	2025-12-05 19:13:12.567238+09
397	Staravia	{Normal,Flying}	0.60	15.50	119	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/397.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/397.png	2025-12-05 19:13:12.567238+09
398	Staraptor	{Normal,Flying}	1.20	24.90	218	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/398.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/398.png	2025-12-05 19:13:12.567238+09
399	Bidoof	{Normal}	0.50	20.00	50	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/399.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/399.png	2025-12-05 19:13:12.567238+09
400	Bibarel	{Normal,Water}	1.00	31.50	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/400.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/400.png	2025-12-05 19:13:12.567238+09
401	Kricketot	{Bug}	0.30	2.20	39	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/401.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/401.png	2025-12-05 19:13:12.567238+09
402	Kricketune	{Bug}	1.00	25.50	134	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/402.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/402.png	2025-12-05 19:13:12.567238+09
403	Shinx	{Electric}	0.50	9.50	53	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/403.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/403.png	2025-12-05 19:13:12.567238+09
404	Luxio	{Electric}	0.90	30.50	127	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/404.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/404.png	2025-12-05 19:13:12.567238+09
405	Luxray	{Electric}	1.40	42.00	235	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/405.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/405.png	2025-12-05 19:13:12.567238+09
406	Budew	{Grass,Poison}	0.20	1.20	56	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/406.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/406.png	2025-12-05 19:13:12.567238+09
407	Roserade	{Grass,Poison}	0.90	14.50	232	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/407.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/407.png	2025-12-05 19:13:12.567238+09
408	Cranidos	{Rock}	0.90	31.50	70	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/408.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/408.png	2025-12-05 19:13:12.567238+09
409	Rampardos	{Rock}	1.60	102.50	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/409.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/409.png	2025-12-05 19:13:12.567238+09
410	Shieldon	{Rock,Steel}	0.50	57.00	70	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/410.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/410.png	2025-12-05 19:13:12.567238+09
411	Bastiodon	{Rock,Steel}	1.30	149.50	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/411.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/411.png	2025-12-05 19:13:12.567238+09
412	Burmy	{Bug}	0.20	3.40	45	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/412.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/412.png	2025-12-05 19:13:12.567238+09
440	Happiny	{Normal}	0.60	24.40	110	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/440.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/440.png	2025-12-05 19:13:12.567238+09
413	Wormadam	{Bug,Grass}	0.50	6.50	148	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/413.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/413.png	2025-12-05 19:13:12.567238+09
414	Mothim	{Bug,Flying}	0.90	23.30	148	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/414.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/414.png	2025-12-05 19:13:12.567238+09
415	Combee	{Bug,Flying}	0.30	5.50	49	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/415.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/415.png	2025-12-05 19:13:12.567238+09
416	Vespiquen	{Bug,Flying}	1.20	38.50	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/416.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/416.png	2025-12-05 19:13:12.567238+09
417	Pachirisu	{Electric}	0.40	3.90	142	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/417.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/417.png	2025-12-05 19:13:12.567238+09
418	Buizel	{Water}	0.70	29.50	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/418.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/418.png	2025-12-05 19:13:12.567238+09
419	Floatzel	{Water}	1.10	33.50	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/419.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/419.png	2025-12-05 19:13:12.567238+09
420	Cherubi	{Grass}	0.40	3.30	55	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/420.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/420.png	2025-12-05 19:13:12.567238+09
421	Cherrim	{Grass}	0.50	9.30	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/421.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/421.png	2025-12-05 19:13:12.567238+09
422	Shellos	{Water}	0.30	6.30	65	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/422.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/422.png	2025-12-05 19:13:12.567238+09
423	Gastrodon	{Water,Ground}	0.90	29.90	166	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/423.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/423.png	2025-12-05 19:13:12.567238+09
424	Ambipom	{Normal}	1.20	20.30	169	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/424.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/424.png	2025-12-05 19:13:12.567238+09
425	Drifloon	{Ghost,Flying}	0.40	1.20	70	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/425.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/425.png	2025-12-05 19:13:12.567238+09
426	Drifblim	{Ghost,Flying}	1.20	15.00	174	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/426.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/426.png	2025-12-05 19:13:12.567238+09
427	Buneary	{Normal}	0.40	5.50	70	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/427.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/427.png	2025-12-05 19:13:12.567238+09
428	Lopunny	{Normal}	1.20	33.30	168	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/428.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/428.png	2025-12-05 19:13:12.567238+09
429	Mismagius	{Ghost}	0.90	4.40	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/429.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/429.png	2025-12-05 19:13:12.567238+09
430	Honchkrow	{Dark,Flying}	0.90	27.30	177	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/430.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/430.png	2025-12-05 19:13:12.567238+09
431	Glameow	{Normal}	0.50	3.90	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/431.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/431.png	2025-12-05 19:13:12.567238+09
432	Purugly	{Normal}	1.00	43.80	158	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/432.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/432.png	2025-12-05 19:13:12.567238+09
433	Chingling	{Psychic}	0.20	0.60	57	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/433.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/433.png	2025-12-05 19:13:12.567238+09
434	Stunky	{Poison,Dark}	0.40	19.20	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/434.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/434.png	2025-12-05 19:13:12.567238+09
435	Skuntank	{Poison,Dark}	1.00	38.00	168	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/435.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/435.png	2025-12-05 19:13:12.567238+09
436	Bronzor	{Steel,Psychic}	0.50	60.50	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/436.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/436.png	2025-12-05 19:13:12.567238+09
437	Bronzong	{Steel,Psychic}	1.30	187.00	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/437.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/437.png	2025-12-05 19:13:12.567238+09
438	Bonsly	{Rock}	0.50	15.00	58	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/438.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/438.png	2025-12-05 19:13:12.567238+09
439	Mime Jr.	{Psychic,Fairy}	0.60	13.00	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/439.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/439.png	2025-12-05 19:13:12.567238+09
441	Chatot	{Normal,Flying}	0.50	1.90	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/441.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/441.png	2025-12-05 19:13:12.567238+09
442	Spiritomb	{Ghost,Dark}	1.00	108.00	170	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/442.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/442.png	2025-12-05 19:13:12.567238+09
443	Gible	{Dragon,Ground}	0.70	20.50	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/443.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/443.png	2025-12-05 19:13:12.567238+09
444	Gabite	{Dragon,Ground}	1.40	56.00	144	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/444.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/444.png	2025-12-05 19:13:12.567238+09
445	Garchomp	{Dragon,Ground}	1.90	95.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/445.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/445.png	2025-12-05 19:13:12.567238+09
446	Munchlax	{Normal}	0.60	105.00	78	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/446.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/446.png	2025-12-05 19:13:12.567238+09
447	Riolu	{Fighting}	0.70	20.20	57	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/447.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/447.png	2025-12-05 19:13:12.567238+09
448	Lucario	{Fighting,Steel}	1.20	54.00	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/448.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/448.png	2025-12-05 19:13:12.567238+09
449	Hippopotas	{Ground}	0.80	49.50	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/449.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/449.png	2025-12-05 19:13:12.567238+09
450	Hippowdon	{Ground}	2.00	300.00	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/450.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/450.png	2025-12-05 19:13:12.567238+09
451	Skorupi	{Poison,Bug}	0.80	12.00	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/451.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/451.png	2025-12-05 19:13:12.567238+09
452	Drapion	{Poison,Dark}	1.30	61.50	175	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/452.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/452.png	2025-12-05 19:13:12.567238+09
453	Croagunk	{Poison,Fighting}	0.70	23.00	60	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/453.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/453.png	2025-12-05 19:13:12.567238+09
454	Toxicroak	{Poison,Fighting}	1.30	44.40	172	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/454.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/454.png	2025-12-05 19:13:12.567238+09
455	Carnivine	{Grass}	1.40	27.00	159	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/455.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/455.png	2025-12-05 19:13:12.567238+09
456	Finneon	{Water}	0.40	7.00	66	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/456.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/456.png	2025-12-05 19:13:12.567238+09
457	Lumineon	{Water}	1.20	24.00	161	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/457.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/457.png	2025-12-05 19:13:12.567238+09
458	Mantyke	{Water,Flying}	1.00	65.00	69	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/458.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/458.png	2025-12-05 19:13:12.567238+09
459	Snover	{Grass,Ice}	1.00	50.50	67	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/459.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/459.png	2025-12-05 19:13:12.567238+09
460	Abomasnow	{Grass,Ice}	2.20	135.50	173	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/460.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/460.png	2025-12-05 19:13:12.567238+09
461	Weavile	{Dark,Ice}	1.10	34.00	179	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/461.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/461.png	2025-12-05 19:13:12.567238+09
462	Magnezone	{Electric,Steel}	1.20	180.00	241	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/462.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/462.png	2025-12-05 19:13:12.567238+09
463	Lickilicky	{Normal}	1.70	140.00	180	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/463.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/463.png	2025-12-05 19:13:12.567238+09
464	Rhyperior	{Ground,Rock}	2.40	282.80	241	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/464.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/464.png	2025-12-05 19:13:12.567238+09
465	Tangrowth	{Grass}	2.00	128.60	187	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/465.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/465.png	2025-12-05 19:13:12.567238+09
466	Electivire	{Electric}	1.80	138.60	243	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/466.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/466.png	2025-12-05 19:13:12.567238+09
467	Magmortar	{Fire}	1.60	68.00	243	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/467.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/467.png	2025-12-05 19:13:12.567238+09
468	Togekiss	{Fairy,Flying}	1.50	38.00	245	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/468.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/468.png	2025-12-05 19:13:12.567238+09
469	Yanmega	{Bug,Flying}	1.90	51.50	180	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/469.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/469.png	2025-12-05 19:13:12.567238+09
470	Leafeon	{Grass}	1.00	25.50	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/470.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/470.png	2025-12-05 19:13:12.567238+09
471	Glaceon	{Ice}	0.80	25.90	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/471.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/471.png	2025-12-05 19:13:12.567238+09
472	Gliscor	{Ground,Flying}	2.00	42.50	179	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/472.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/472.png	2025-12-05 19:13:12.567238+09
473	Mamoswine	{Ice,Ground}	2.50	291.00	239	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/473.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/473.png	2025-12-05 19:13:12.567238+09
474	Porygon-Z	{Normal}	0.90	34.00	241	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/474.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/474.png	2025-12-05 19:13:12.567238+09
475	Gallade	{Psychic,Fighting}	1.60	52.00	233	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/475.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/475.png	2025-12-05 19:13:12.567238+09
476	Probopass	{Rock,Steel}	1.40	340.00	184	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/476.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/476.png	2025-12-05 19:13:12.567238+09
477	Dusknoir	{Ghost}	2.20	106.60	236	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/477.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/477.png	2025-12-05 19:13:12.567238+09
478	Froslass	{Ice,Ghost}	1.30	26.60	168	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/478.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/478.png	2025-12-05 19:13:12.567238+09
479	Rotom	{Electric,Ghost}	0.30	0.30	154	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/479.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/479.png	2025-12-05 19:13:12.567238+09
480	Uxie	{Psychic}	0.30	0.30	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/480.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/480.png	2025-12-05 19:13:12.567238+09
481	Mesprit	{Psychic}	0.30	0.30	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/481.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/481.png	2025-12-05 19:13:12.567238+09
482	Azelf	{Psychic}	0.30	0.30	261	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/482.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/482.png	2025-12-05 19:13:12.567238+09
483	Dialga	{Steel,Dragon}	5.40	683.00	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/483.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/483.png	2025-12-05 19:13:12.567238+09
484	Palkia	{Water,Dragon}	4.20	336.00	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/484.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/484.png	2025-12-05 19:13:12.567238+09
485	Heatran	{Fire,Steel}	1.70	430.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/485.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/485.png	2025-12-05 19:13:12.567238+09
486	Regigigas	{Normal}	3.70	420.00	302	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/486.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/486.png	2025-12-05 19:13:12.567238+09
487	Giratina	{Ghost,Dragon}	4.50	750.00	306	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/487.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/487.png	2025-12-05 19:13:12.567238+09
488	Cresselia	{Psychic}	1.50	85.60	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/488.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/488.png	2025-12-05 19:13:12.567238+09
489	Phione	{Water}	0.40	3.10	216	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/489.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/489.png	2025-12-05 19:13:12.567238+09
490	Manaphy	{Water}	0.30	1.40	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/490.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/490.png	2025-12-05 19:13:12.567238+09
491	Darkrai	{Dark}	1.50	50.50	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/491.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/491.png	2025-12-05 19:13:12.567238+09
492	Shaymin	{Grass}	0.20	2.10	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/492.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/492.png	2025-12-05 19:13:12.567238+09
493	Arceus	{Normal}	3.20	320.00	324	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/493.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/493.png	2025-12-05 19:13:12.567238+09
494	Victini	{Psychic,Fire}	0.40	4.00	270	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/494.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/494.png	2025-12-05 19:13:12.567238+09
495	Snivy	{Grass}	0.60	8.10	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/495.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/495.png	2025-12-05 19:13:12.567238+09
496	Servine	{Grass}	0.80	16.00	145	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/496.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/496.png	2025-12-05 19:13:12.567238+09
497	Serperior	{Grass}	3.30	63.00	238	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/497.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/497.png	2025-12-05 19:13:12.567238+09
498	Tepig	{Fire}	0.50	9.90	62	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/498.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/498.png	2025-12-05 19:13:12.567238+09
499	Pignite	{Fire,Fighting}	1.00	55.50	146	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/499.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/499.png	2025-12-05 19:13:12.567238+09
500	Emboar	{Fire,Fighting}	1.60	150.00	238	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/500.png	https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/500.png	2025-12-05 19:13:12.567238+09
\.


--
-- Data for Name: pokemon_moves; Type: TABLE DATA; Schema: pokemon; Owner: postgres
--

COPY pokemon.pokemon_moves (pokemon_move_id, pokemon_id, move_id, level_learned, learn_method) FROM stdin;
e88a9860-64d5-44ad-b68e-aee8a046f51e	1	33	1	level-up
742e09df-e0a5-45ec-9717-d0c1121c1123	1	45	1	level-up
df8028f3-1694-4390-96ae-b6f3a52cf653	1	73	7	level-up
ae21874d-de96-483f-ac8b-aa11e5bee06f	1	22	13	level-up
9aedbb7e-812f-44a8-9060-ff11cf62bc5f	1	77	20	level-up
d356972d-0e8e-42b5-a9b1-ce01159f7619	1	75	27	level-up
22317596-9d05-455b-95ea-7897c635b583	1	79	34	level-up
071a066f-1a87-46bc-85b4-a35c737b3015	1	76	41	level-up
eb332f2f-3f8d-46e8-a4b0-d64cf6a8a39d	1	14	15	machine
dacfd386-2b00-4e2e-b257-a33eabcc954b	1	15	31	machine
e3d0c389-ac57-4ecf-bfc1-9d949c439e5e	2	33	1	level-up
31d1b0af-d924-42a8-a68d-9d8f5674bab1	2	45	1	level-up
21421146-4221-4e3c-9c68-24e7be7dcdbe	2	73	1	level-up
e6f87065-4407-4760-bcb4-ff3bd7a7b41a	2	73	7	level-up
6d41f03e-94aa-4dec-8ff2-c8c9fc47abc9	2	22	13	level-up
d0fa6d4e-4c25-4cf0-ab35-3b2e97fa10d5	2	77	22	level-up
adf78b5e-1153-47c8-989b-c21295879257	2	75	30	level-up
3346b274-177a-44ff-ade2-273bc74cf30a	2	79	38	level-up
c6cd30c4-584c-4200-b009-dfcea772fe08	2	76	46	level-up
9082e31e-d47e-476d-9adf-b8d00a941f62	3	33	1	level-up
12162cfa-0dc1-451a-b445-d0d39a273635	3	45	1	level-up
b4640062-aade-4ca6-8885-60a42dde0ee3	3	73	1	level-up
4d30d2be-5938-4db7-a98a-d7e3a8db2dd2	3	73	7	level-up
997b4cb3-432e-486b-962c-eb7e7c952938	3	22	13	level-up
2411a449-6305-44af-8eef-e8f50efc011d	3	77	22	level-up
43443ae2-ba70-4ebd-ada4-967899b7677f	3	75	30	level-up
0d6676a3-a4ec-4ca7-a98a-3c69d6c8d08b	3	79	43	level-up
6a30a299-dad7-48ae-82cc-a8f1cf518638	3	76	55	level-up
3c16b704-d599-4f5c-aa07-838fea17d729	4	10	1	level-up
6c01f2dc-e420-4b46-ba7a-c071a3fd21e4	4	45	1	level-up
7474347d-247c-4a48-95c5-ca9098319da6	4	52	9	level-up
556e0679-eeb3-4280-a838-556aaea49a6b	4	43	15	level-up
de07faf5-b406-4529-98f8-f71d678a98d2	4	99	22	level-up
68bc9c5e-ff63-46a3-823a-d0b2fbff8ce0	4	163	30	level-up
3e6a10df-fa45-4a8c-aef6-fcf9a3186173	4	53	38	level-up
219f6c95-4ab2-4f66-9c72-edd228b4f6ab	4	83	46	level-up
72ab5012-26f9-4111-9cee-36af1bf8c064	5	10	1	level-up
3b33feee-1620-46ee-80d4-77b978d255b5	5	45	1	level-up
8f227fc2-e7b5-43be-850c-6c88ffd68250	5	52	1	level-up
28a3266a-ace1-45cb-8c5f-76a0a8c45ea4	5	52	9	level-up
13f6752b-f076-472b-94f7-d31d4781428a	5	43	15	level-up
d1246ba0-476f-45c2-998f-c4778956870a	5	99	24	level-up
ab9431ba-c1b2-4a94-b954-66acb7551dd6	5	163	33	level-up
6d73c777-972c-47e8-add6-d69e7f10353f	5	53	42	level-up
53e7c1ef-e92b-49b7-aaea-006cbdc0efc8	5	83	56	level-up
7065042f-711b-4a43-9304-46e8fdbbb003	6	10	1	level-up
6c92c60b-151e-432a-8545-a06d331ab69b	6	45	1	level-up
fe41815c-410a-4662-865c-708842d05ef1	6	52	1	level-up
a032c155-3573-4e0d-bd54-f335daa5ba10	6	52	9	level-up
4762bcd3-2f06-4478-a242-cb49a8511b28	6	43	15	level-up
b6bb9172-9478-4f53-8e2a-c3bb1ac41cca	6	99	24	level-up
37c1aa15-af51-4440-a3fd-01cb2c22a282	6	163	36	level-up
99808348-2294-4154-a01b-a1ca87ad3155	6	53	46	level-up
3bb08dd2-53a6-49a7-a476-477bc61cffbe	6	83	55	level-up
84abb783-c63c-4562-b8ec-5334bad20d58	7	33	1	level-up
207bb8db-8158-4ad9-98e4-cd97d3252d33	7	39	1	level-up
dcbb4f30-add9-498a-a50e-d567c9075513	7	145	8	level-up
81046649-2dd1-4689-a5ef-a4adb89b1919	7	55	15	level-up
21cbf720-7693-4792-840f-59ece283b31e	7	110	22	level-up
fefc47e3-0766-4bc3-8133-7a668c68548b	7	44	28	level-up
9779c2fe-8c43-4035-ae6f-4047318138e8	7	130	35	level-up
0c1fdf2a-3322-44ac-817a-db29c48aabe8	7	56	42	level-up
de2ecffc-2fad-4127-b48a-1123c3463594	8	33	1	level-up
70da606d-71d7-495e-bbd7-2268201a6b70	8	39	1	level-up
d0338767-8687-4ac2-a08c-1588b0279e07	8	145	1	level-up
8dc61193-382e-4603-8701-b8eba3a5580a	8	145	8	level-up
704aac70-b561-4afb-956b-3a3cac5d1386	8	55	15	level-up
b35bc734-e85b-469e-b9f8-755f0c30da20	8	110	24	level-up
8d8fd845-43eb-4b10-92a7-27c05b4cb99a	8	44	31	level-up
73b0175c-42cd-4f19-802c-12eef6c69bc9	8	130	39	level-up
1a1d29d4-da72-4d19-9ae3-0e9d38327368	8	56	47	level-up
b0841998-4277-4938-b2f6-097eeed99d69	9	33	1	level-up
a7bd196c-b236-4586-aa26-2b964609f1d3	9	39	1	level-up
0ce9f8c8-d06b-45d6-bfa2-f5fb54d3c829	9	145	1	level-up
21509cb5-7820-47ac-a17e-59f3f5b56133	9	145	8	level-up
2b3395bd-b4ac-4d3e-8b29-714633118486	9	55	15	level-up
669cf69c-dc66-4cf1-a51c-66b0fd5d6153	9	110	24	level-up
c2c981a9-504d-46fd-9c1e-65c8617eb447	9	44	31	level-up
8843916c-3508-42e0-9998-a945bc33a2e4	9	130	42	level-up
b33cb2ae-0664-4185-9882-f7bc5afd954a	9	56	52	level-up
dd1dfad6-40d7-40c7-9839-baac7597c0b8	10	33	1	level-up
a120e210-91ce-45f2-9f58-40ba0ec21c52	10	81	1	level-up
d24eadd4-7f78-4f9d-b91a-91fa637c253e	11	106	1	level-up
e84b184a-a6b0-4f3e-9405-0186acfe82b2	11	106	7	level-up
eab62ded-39d8-4b15-9a68-e69b245ef2a7	12	93	1	level-up
08ff29a4-5457-437b-9233-4a3299b98b32	12	93	12	level-up
de95f4ae-9b9d-4d17-8cd5-4ce3eacfda5f	12	77	15	level-up
9ce2ae08-dcc6-470e-9ad8-ba6d8a7f9241	12	78	16	level-up
a5cb96a4-ab91-4a9c-bc6c-b5d847297b44	12	79	17	level-up
cc1e4db6-1a50-4046-bcef-d1c3524ab75a	12	48	21	level-up
672715d0-6f9b-41f4-b318-90159ad3f60b	12	18	26	level-up
c3bb5b5e-edaf-4798-91de-8e7419bdfbf8	12	60	32	level-up
7db811ac-5532-455d-bf72-31890a6ee8f3	13	40	1	level-up
3aa42e43-e729-4ef0-8a76-aa769ff9a1fa	13	81	1	level-up
ed0f6d63-7448-4d69-9fea-28c94c3bf316	14	106	1	level-up
7eef02aa-a348-414a-a5cc-a6f5fbe464ec	14	106	7	level-up
63ea7cf1-2a42-4261-ac4a-ffebdca4f6c4	15	31	1	level-up
2f344dcb-dabe-4954-9dd8-9416a6cd4d5e	15	31	12	level-up
393e8468-7ff0-480d-9d5d-a2ab6fc127b6	15	41	16	level-up
0cdd16d9-410b-4d7f-b05e-37549014e387	15	42	20	level-up
ca768210-f1dc-44e5-aa9c-96be09641d46	15	116	25	level-up
0cefde04-98b6-4a03-a2f8-3f5c00c967a3	15	99	30	level-up
af62eccc-d968-4571-bfe3-1cd6c669cbaf	15	42	35	level-up
2076c147-afbe-49fa-bcfc-7a2c18274350	16	33	1	level-up
d2234cd1-ea5d-4514-a5e4-951f1384469a	16	45	5	level-up
e3df6334-84c1-49b5-96fe-90f66ce4068a	16	98	12	level-up
8587858d-c88e-4ade-be3d-8135c2f4a603	16	17	19	level-up
0be0a7bb-8990-4651-8806-d4038112a8ed	16	18	28	level-up
aee883d4-34b3-49ab-9dcf-f720b6de69cb	16	97	36	level-up
3deda60e-2e73-4dd3-9b2a-de999f31c06c	16	143	44	level-up
2eef2e0b-2fd1-4d6e-93a6-11979680ed7d	17	33	1	level-up
ef75ef3e-485e-469c-aa78-38c93d57a861	17	45	1	level-up
8c8be75b-ebb5-4def-88c8-de7dc784f1e3	17	45	5	level-up
0464c5b0-f9fc-4081-bb51-8021f7c85262	17	98	12	level-up
db8e6b70-c8c3-4394-a58d-98ba1af3c779	17	17	21	level-up
4ab9cae7-0fc0-4222-8524-6687f2d27256	17	18	31	level-up
95570131-8a82-4bd3-86d0-1c48fd877703	17	97	40	level-up
feb20df7-69f8-4ccc-abe3-c18f95d7b198	17	143	49	level-up
5a87e742-5d6a-44a6-afc5-09aeccd7dc91	18	33	1	level-up
c95d8fa7-c605-4a4f-8572-831058737c4b	18	45	1	level-up
2a2ecf50-c37a-4e2b-a331-9be698faf2d7	18	45	5	level-up
eb7f7eb7-b807-47f8-8b9a-2de66e3b9a81	18	98	12	level-up
4dad0c32-ed4f-48c9-aac7-8618cb739a2c	18	17	21	level-up
afe217bc-bc75-43e2-94bb-4e45e5c0b27b	18	18	31	level-up
cb199161-508e-4476-8341-347ceca662c3	18	97	44	level-up
07df6621-6093-4c0d-9c3c-5d5b18771d87	18	143	54	level-up
5b686d54-9d1d-42a8-98bd-f9c5753dbf7a	19	33	1	level-up
3976e1fd-cd15-4e3a-94cc-f904dc1acf29	19	45	1	level-up
4fd02dbc-f7ea-483e-b3a6-4a94674e2c37	19	98	7	level-up
0c0f9415-cffd-4828-a203-e4aade9a3c31	19	158	14	level-up
8a84012f-3a6d-4b94-bba5-055b528214d1	19	116	23	level-up
faf699c4-cec6-4fbb-a515-6f7ea9fd9316	19	162	34	level-up
a48ec26d-5ab9-462c-8b2f-6e729dfdb120	20	33	1	level-up
12b75643-4261-4289-a7b7-a56f2504fae8	20	45	1	level-up
73c929b7-27b3-4d99-9a89-2ab135a5aabf	20	98	1	level-up
996fcf65-72db-479e-91be-ab251ad60c6b	20	98	7	level-up
cf20576a-8eda-49e8-aae3-0c7a89511b84	20	158	14	level-up
d93f3b9e-e756-44ef-a701-5a68645d0fed	20	116	27	level-up
22a5a706-971f-4703-8e1f-6e1bff96676d	20	162	41	level-up
d4bfc815-a0f2-4147-a5ed-3a2222952c42	21	64	1	level-up
12543b4e-19e7-4751-bc1c-218a19eba80a	21	45	1	level-up
07045d01-4475-4df2-948c-52150c05afcd	21	31	9	level-up
0379872e-e079-4a2e-8ec4-7514a0ac18f7	21	99	15	level-up
0e45307d-acd3-45cf-a4e4-10ba9488022a	21	97	22	level-up
8e5aa612-54fb-4e83-b253-5bde597aef5d	21	18	29	level-up
06ef534b-351d-46bf-bf9f-cb6fed2d4809	21	119	36	level-up
f27ba876-c6b3-4262-a76a-d4b8f58504ee	22	64	1	level-up
06376577-8351-48ea-9f17-218146ad2a16	22	45	1	level-up
a4faa606-a082-4f59-b8ab-5517555b104c	22	31	1	level-up
3b763e9c-48c3-4dba-a3d1-b66e62e88815	22	31	9	level-up
0ef7fce8-c78b-4b4a-8ba1-2aa50326e8bb	22	99	15	level-up
f682ed6d-111a-491d-aaf3-4aa4d3fe80c2	22	97	25	level-up
a71e47aa-4964-47e5-8d43-9030195dc2e1	22	18	34	level-up
eb1787bc-0bc6-44ba-ac1e-d9ec35bd4af1	22	119	43	level-up
66162fb9-7b1e-47bc-9477-62f384e82aed	23	35	1	level-up
50e7912c-a596-4833-8ee0-7175ef25dd58	23	43	1	level-up
58bd8855-0435-4710-b0fb-cebb2d10bc9b	23	40	10	level-up
4645a70d-3f23-4353-9dbd-fffd674fab78	23	44	17	level-up
2f55a915-3f80-407f-a4b0-368f58df6f53	23	103	24	level-up
23da5335-8373-4c75-b7ae-bc06c405199f	23	51	31	level-up
d60122c5-3085-4d74-88ab-d349875791bf	23	21	38	level-up
d7eb9ab9-08b4-41b5-a723-38eedaeaf46a	24	35	1	level-up
d4a300e2-0e4a-4321-b060-2b7cfc833ac0	24	43	1	level-up
0dd5a605-7793-4c8f-b7f2-0296dce3aeec	24	40	1	level-up
45e4263e-8094-4035-9ff2-f2e073eb2175	24	40	10	level-up
88e0b9c6-e170-4dc8-975d-dbf8bfffb563	24	44	17	level-up
ff119324-e36f-4fa8-8057-d5ce668ae8bd	24	103	27	level-up
f793f011-8ab6-4c02-bfd7-22e49f50c93f	24	51	36	level-up
e38f4ceb-b482-4996-a25f-1948f22451a1	24	21	47	level-up
02de2dc2-d660-482d-a40b-039e686e8cb2	25	84	1	level-up
9de69dbd-5889-4fec-96f5-048c90bc0657	25	45	1	level-up
60b8ed0a-d3be-45d4-8104-bdeec8a8f24c	25	86	9	level-up
49a0c30e-3582-4d98-be0c-5083786f6f45	25	98	16	level-up
9b185acc-4596-4dd4-9658-ebac96ef38f3	25	104	26	level-up
ff66d8b0-2c4f-4434-8ac0-3a219a04c704	25	129	33	level-up
10d93c48-37c4-401d-b912-d533fc4c3484	25	85	43	level-up
2ee40fbd-b6f0-463e-afaf-dbc497a8c192	26	84	1	level-up
ca3c8218-f3ce-4348-bdad-873558ec9843	26	86	1	level-up
d0195404-3eb8-4736-9427-7577c686a535	26	98	1	level-up
9d2faa83-2b26-4c78-a5df-5b9ff8fc2068	26	104	1	level-up
2bbe75dd-ac9a-4d50-8451-b15976bdb6b6	27	10	1	level-up
f387108c-4c57-48ce-9286-e2bb044693bd	27	28	10	level-up
b602b747-953c-4640-a911-6dd681722e28	27	40	17	level-up
d3f194d2-a852-4e27-9db3-16aecaaba5de	27	163	24	level-up
a03ed451-8c9d-454f-8158-67c9ac809b30	27	129	31	level-up
c9834d96-ecf3-44fd-b7d8-01c8383bbc2e	27	154	38	level-up
688f8cca-80f8-4740-bf7e-d915e553cd74	28	10	1	level-up
b55302d3-54fe-4e5e-b43f-c40202a8625f	28	28	1	level-up
f9931f43-cc57-4f43-9882-18ed7ef6e984	28	28	10	level-up
cadf7d09-71bb-4af2-b841-6bdc59cc1e64	28	40	17	level-up
9de99934-6279-4003-951d-ad61fd1ffe17	28	163	27	level-up
1ffc43b2-963e-4ddc-9c48-9b7e5f618648	28	129	36	level-up
9c37ac77-0545-45d4-aa85-757984f4b4bc	28	154	47	level-up
d574fc98-e8a7-41a2-9d7d-55cc9455c52b	29	45	1	level-up
690d60b7-8e43-4845-b50c-dd8d46bb1f3a	29	33	8	level-up
b5d6d6c1-5c92-47be-bbf9-19ce1a41333b	29	40	14	level-up
3761e95b-490f-4e8f-9053-09b61f5e8fb0	29	39	21	level-up
dcaa5c36-da6f-40b0-85cc-537b70fb04be	29	30	29	level-up
7b995a4a-0918-413a-b555-55983861811a	29	31	36	level-up
5aa58a16-a0b8-4bdc-bfc6-9376fe7053c2	29	32	43	level-up
3492e8b1-0efb-45f1-bfc0-9b9156f64f92	30	45	1	level-up
c4c56d3d-86b7-480f-b8cb-711bab445103	30	33	1	level-up
e3bd3eaa-69e9-47a3-855b-8de4f9be0858	30	33	8	level-up
5aab4727-5c8e-49bc-9acd-55a00c8aca69	30	40	14	level-up
67792df3-d948-4d8a-806b-fba3e39f51c3	30	39	23	level-up
76d6a46f-a47f-4258-9700-4df488b9fbec	30	30	32	level-up
44b907a8-5423-4f3f-a0b1-222be89e2d58	30	31	41	level-up
c4a9b8f5-39cf-494a-98b7-bd0c28e90f36	30	32	50	level-up
0f524294-7156-48a8-9d99-689e3de78b74	31	45	1	level-up
2f553faf-989b-45e4-9c10-17d232b8188b	31	33	1	level-up
617aa8cd-f66a-42bb-a170-a3f8ea81051a	31	40	1	level-up
0cdb569e-6007-4019-a86e-f43d5b8102fc	31	39	1	level-up
662e30ee-46f4-449f-b5e3-49e82e5086e7	31	34	23	level-up
a262045f-36d0-49ee-bd3c-1b978866b052	32	33	1	level-up
6e8ffcab-49aa-4943-bc22-8d8da5fe218d	32	43	8	level-up
7e11f685-1945-4fa3-96f1-c2215d852988	32	40	14	level-up
ee7a25b9-5d5a-4621-828f-c744ab6cf865	32	39	21	level-up
4307ef07-af43-4d35-a002-70fd2dd7c8d7	32	30	29	level-up
580519b9-dc8f-4ad7-a646-f225bfdd6b58	32	31	36	level-up
8772602b-ea62-43b2-b51e-1a11418fe3e5	32	32	43	level-up
59594dd6-cbdd-42d1-b109-0b434f514b8d	33	33	1	level-up
f3e89b7e-0eab-40ef-957a-fa0c5c3fe5f6	33	43	1	level-up
97533701-3ddd-4a2f-893d-81ea678a3fbb	33	43	8	level-up
1d221017-c4cb-4a81-8aeb-25cb48657592	33	40	14	level-up
6fe9daec-fdd5-4744-b632-694057f61f58	33	39	23	level-up
bc471eb9-9931-43b1-be50-f6a6f7a8ee6e	33	30	32	level-up
c4562beb-9838-41f1-b2cf-5ab64a1eb9c7	33	31	41	level-up
382f0a29-313f-4f1d-84e2-c62575f464d3	33	32	50	level-up
d40b392d-93c7-4c88-83a4-2802929902cc	34	33	1	level-up
5aea30f8-0f80-4f89-af79-37ab615d2ab5	34	43	1	level-up
5cf148b2-67ba-4136-920e-80089e7e57b2	34	40	1	level-up
714e2672-be14-4065-8e7f-127cc9f2d1ab	34	39	1	level-up
e57fb9e4-d99d-454d-bec6-1a74dd5eb645	34	37	23	level-up
6399ccb8-6b67-4911-a8ff-8e40bfa4df6d	35	1	1	level-up
3d15f522-bace-40eb-b8b1-fe15c565e59e	35	45	1	level-up
3977ce36-09ed-4718-a0ff-7b13ff1a1bdb	35	47	13	level-up
ce4756fe-4f45-4cd8-ba37-17c53f8e07d8	35	107	18	level-up
1ac9fd91-5326-4522-9615-eff05b0265fa	35	118	24	level-up
9e4e50cc-f56b-476f-8f84-64455208b824	35	3	31	level-up
015fce3f-c4c6-42bc-920c-b38c2de42ad2	35	111	39	level-up
fd225bbb-78f7-4ed6-83de-2fc1a59fb8e2	35	113	48	level-up
721fb391-c395-40e8-94e4-774560138074	36	1	1	level-up
c4341c6c-f497-4d46-9ac7-1648b82a7fd7	36	47	1	level-up
086d8d1a-f5d6-44f3-b28f-ad5bf4a11b97	36	107	1	level-up
e48e0626-42dc-4882-b322-3fde4b7eacc6	36	118	1	level-up
d6d18f09-c590-44fd-a6ee-78c962762c91	37	52	1	level-up
e6a84f7d-1ed4-4202-acf9-5157c2188147	37	39	1	level-up
f42439c3-beb9-429a-9cba-cc503799b498	37	98	16	level-up
5f486e41-070c-4db8-9ade-672d15b223db	37	109	21	level-up
bd6dfb40-e44f-4291-9341-4d49f05275c1	37	83	28	level-up
3505fd44-3c87-466d-b473-b6aada7bfc29	37	53	35	level-up
6669747c-4ac0-4c8d-b014-0ac1281ab20f	37	83	42	level-up
0551ab72-e64c-49ce-89c5-cfd4eaeaee9d	38	52	1	level-up
888b9045-deb1-4e7a-b5ff-b84e8f800ffd	38	39	1	level-up
e0707b19-d031-4f37-9e32-604d8f5bc5bc	38	98	1	level-up
24006299-43e2-49c6-8a8e-e94200997a4f	38	109	1	level-up
d1feec86-25bb-4b20-98ec-187c9ccc2529	38	83	1	level-up
49b9bc60-e133-4214-a5b6-ae70884cf89c	39	47	1	level-up
d1fcb8fa-f8d1-4a94-92e8-8c3e6ea5288c	39	1	9	level-up
193cf4d4-74e3-4e0f-827d-e4b821f702a9	39	50	14	level-up
95487754-9cec-45ea-8d53-c8a35e3a00d9	39	111	19	level-up
1ea0e3e4-13a3-487b-808d-2cfb916e92cd	39	3	24	level-up
f55a0a42-e2e8-4c85-8ff9-eb6eb2cc69f8	39	156	29	level-up
2ebbaf32-d7f7-4502-9bfd-5bb7830136c6	39	38	34	level-up
d30b76ee-3f3a-418f-a539-9d8135a0e82c	39	102	39	level-up
82149f4a-b844-405b-b00e-eb66389685bf	40	47	1	level-up
bf7aae62-85cd-42ed-9d93-fc9f4e8d4fb6	40	1	1	level-up
cac07bfa-895e-4155-8c8f-2a93121a6824	40	50	1	level-up
76ff177e-a7b0-4627-9476-6d54605b89fd	40	111	1	level-up
7111873c-91c0-4693-8c68-adee385a9186	41	141	1	level-up
0fd716d7-9f3f-4939-ba88-9309ce07c90f	41	48	10	level-up
dbb91e3a-c4e1-4d54-a2a2-52c217e1d2c5	41	44	15	level-up
3e471e58-cd65-46f8-ba6e-e5bd6dd9de63	41	109	21	level-up
e657b8b9-7903-4925-87ec-773c2923049a	41	114	28	level-up
6eb36f3d-8633-4949-81d4-74213247286f	41	17	36	level-up
6aace547-1a78-443a-8c58-d3aa7083bd47	42	141	1	level-up
1db051af-5b47-4dc4-ae45-1459c00f742b	42	48	1	level-up
af9d590e-4da1-4932-8219-55f9c5825a00	42	48	10	level-up
0f15589b-f040-4d0e-9b0a-635eaa72e186	42	44	15	level-up
9b73c47e-45a6-499c-a94a-f6dbef297a13	42	109	21	level-up
76201c6b-5668-4940-b416-fa96d5172a1a	42	114	32	level-up
8c6aaba2-5e3c-45dc-9ed2-d5a95e59cf1a	42	17	43	level-up
39e35dd3-3a8d-4c5f-8232-f265aba9a233	43	71	1	level-up
a9d04f5a-e808-4873-aa51-f7707ada7daf	43	77	7	level-up
2538c94a-bf5d-4762-ae1f-313a2d51f422	43	78	14	level-up
7aceec7f-c94f-4e79-ad2f-037791487900	43	79	16	level-up
3ac10257-2f34-4c54-bddd-6a3bc4d04d01	43	51	23	level-up
f5bfbc24-84d1-4132-aec4-db58664bacd2	43	80	32	level-up
d32d6875-96cb-4c21-855e-185193426a77	43	76	39	level-up
2e34edf9-a9bc-4866-bffb-e7dd78ace0c1	44	71	1	level-up
c6bc3152-deac-4b5f-9102-e6040f381b82	44	77	1	level-up
a1ab9e36-c363-415d-b969-890440f25a6c	44	77	7	level-up
67ffa236-4cb4-4644-bbc6-09c6c764e83c	44	78	14	level-up
1ba2f8f9-8bcc-41ef-9da1-11a3dbaf68bd	44	79	16	level-up
08ff4cb1-b50b-45aa-abc5-bb0c96bdd6e9	44	51	24	level-up
fbaa4f34-6faf-4f53-912e-3b0c50e707da	44	80	35	level-up
1e8c34b6-7bd8-4b0e-b581-99189fe945e1	44	76	44	level-up
909c02b4-9241-4de0-bd2b-f43512ac28c3	45	71	1	level-up
42d8cbe1-a174-448d-8ba3-3206839b8d26	45	77	1	level-up
0f6d366c-e95b-4135-be7c-ede3ec4610d4	45	78	1	level-up
b7e32191-88b2-4f9a-850e-4979b1ab073e	45	79	1	level-up
669ea68a-fd46-4a7b-a8e3-9f1e29ca5677	45	51	1	level-up
86566d80-9d36-4599-ae1f-d2f031b7544a	46	10	1	level-up
dc65c988-d756-4616-996b-ac8959e4b1e2	46	78	13	level-up
4829818c-29e3-465e-a2c6-3303195d2bc8	46	141	20	level-up
8981fcbf-f13e-46be-b6bf-1fc29b084ce5	46	147	27	level-up
81008d7b-b96e-4bb9-b005-599610172a25	46	163	34	level-up
5b7b9fef-51e3-40aa-b23a-f976593d6db8	46	74	41	level-up
d2d49c64-2f29-44f1-8407-3adaf750b2b7	47	10	1	level-up
75c119e1-cb46-4ef2-a252-4f2ffb78b25c	47	78	1	level-up
921294b9-81b2-4c99-8e34-cbf92c9ee2d3	47	78	13	level-up
accad41f-14be-470f-a72b-ed333c1b3019	47	141	20	level-up
287c7343-c689-4abe-a0c5-2f0eb028a3bb	47	147	30	level-up
24796dd8-f5dc-4285-a168-8370cd8ed3ac	47	163	39	level-up
13d6e1fb-699c-4078-8717-e5a8a7a43f96	47	74	48	level-up
298015e9-d89a-4429-871c-db6be2828489	48	33	1	level-up
89d62aed-a2d6-4756-8c19-d5b74d68b5af	48	48	1	level-up
ca03d673-e208-4cc5-8b2d-60f40f51b563	48	77	24	level-up
d842633e-6149-48cd-b2f6-7eb8f6a383ae	48	141	27	level-up
8c02e9b9-bbc9-43ec-a8e8-49b87c78b66b	48	78	30	level-up
51cba1e5-b9ae-4ac4-9559-33a23931e2ff	48	60	35	level-up
c28aa25d-4ef4-4783-9852-8349eb43b6f5	48	79	38	level-up
7295f4e8-c9fa-4937-96ce-e479460d9b9b	48	94	43	level-up
5ac54d14-1a58-4ac1-8c39-efffc10ea64a	49	33	1	level-up
f3ca16f0-4139-4c10-91b6-2d8a558f1ed9	49	48	1	level-up
c740f8b6-a5da-4e59-8081-fe182d0eaa9c	49	77	1	level-up
9a3a2d5c-bcf6-4c08-a2cf-835d66fa6f42	49	77	24	level-up
8ec30d9f-7cd2-4bab-a4c3-d5b034210074	49	141	27	level-up
3e5fb020-c7f1-4509-a3fb-bad511983de2	49	78	30	level-up
2283e4cf-5589-4a5d-b415-27a7565f8d64	49	60	38	level-up
c2f8476c-84e5-4d1b-b42d-28ef120ffb62	49	79	43	level-up
9f32c707-d7c8-4924-8136-3aa316624767	49	94	50	level-up
ccf7785d-046c-4831-b959-4689f2920a54	50	10	1	level-up
eab4f849-2a21-46c1-bd07-7471b14df874	50	45	15	level-up
e4c0af80-1a2d-46c8-9a89-194a44cc1850	50	91	19	level-up
0f9c3369-a648-4a63-9494-827640048c13	50	28	24	level-up
d13b2077-1425-4900-90ea-e79a96d73a0e	50	163	31	level-up
563075f8-773d-40e4-8b21-3e952916f1df	50	89	40	level-up
abcc74f0-1451-49da-805d-f464b3c2a1fb	51	10	1	level-up
10f48d39-bd7f-40e0-9ce1-50a22373296f	51	45	1	level-up
98717b9c-56db-424c-a461-c51485a06ed3	51	45	15	level-up
ff508bc8-1677-4e51-81cb-e251cea1f9bf	51	91	19	level-up
ed27826d-490a-4d37-9ae8-373e79817b5e	51	28	24	level-up
59c3b398-b9b3-4fe9-9b6b-c7fcea1df95a	51	163	35	level-up
e207e4f8-3779-4648-951c-edb730ae04c1	51	89	47	level-up
4c7d465f-0186-47c7-83ca-cdce1ff2f9f6	52	10	1	level-up
ecba0eb6-6a5c-4b13-b269-5a0ddc811ada	52	45	1	level-up
6c33f9e6-fbe6-463c-aee6-0dc67f2cbfe5	52	44	12	level-up
d95f7d93-db7f-4d51-8531-b19fc8503fee	52	103	17	level-up
026c8ce3-c691-444f-9e71-278c4ed77991	52	154	24	level-up
8126ef39-8a3b-45f5-8d5f-4529097a8f3b	52	163	33	level-up
4338bfbf-1b60-42fa-87da-78f0c4e87000	52	6	44	level-up
5c8366a1-15ac-46dd-9af0-e95d30c95963	53	10	1	level-up
6b5cc613-45bf-496f-a985-d1ca903df4d3	53	45	1	level-up
643a1c1e-9bad-4b37-b626-dd9f5e823133	53	44	1	level-up
f8376958-ad58-4204-8613-cef992807bd4	53	44	12	level-up
a31e8561-6e6a-4973-bd45-c4e453beca0b	53	103	17	level-up
6c024278-9fd2-4b59-8ae6-0695aeae42fb	53	154	24	level-up
707dad78-300b-4965-a647-a8776ee6f1e8	53	163	37	level-up
e5b053b1-cc05-4e0c-aecf-c9d0f405cb61	53	6	51	level-up
88c1209e-aa35-435c-a8a3-be0468f413f2	54	10	1	level-up
3e9a8408-804b-4ff6-92d6-ce480558f6f1	54	39	28	level-up
a3410c69-1a8a-471a-804f-66f96e79e188	54	50	31	level-up
012a9513-3d50-4c62-8cb3-dd3480c686c0	54	93	36	level-up
97ff5dbd-1284-4835-8ef9-02727a7be2d0	54	55	43	level-up
3385ef42-602b-48e4-9268-0f194777b00d	54	133	52	level-up
da7c780e-4528-499f-a0ac-d5aa8ac5e9c7	55	10	1	level-up
05f37519-2913-489d-812f-b706d34f273d	55	39	1	level-up
f81192ae-a86e-4f96-8276-837743213006	55	39	28	level-up
dd5f539f-efca-4d38-844c-47a4606e8ba3	55	50	31	level-up
8e16d07c-c493-455e-97dd-a8ba16ffcc29	55	93	39	level-up
d0c06cfa-aa48-43d2-85af-406a8a87c8c7	55	55	48	level-up
9fb3c5c4-3277-441e-9aab-55b82874c6db	55	133	59	level-up
3f072b9f-2d8e-468a-94a2-1113ae3fb078	56	10	1	level-up
5392a5a8-1767-42b4-9096-5722e5337759	56	43	1	level-up
e668843e-7b68-48c2-b5a7-0564affbec34	56	2	15	level-up
eedac831-a6f5-47b3-aeab-3d8ea6f18bde	56	154	21	level-up
35528042-601b-4a24-b2e1-fd176fa2f7ef	56	116	27	level-up
f0831a97-0aad-4b23-a954-550422c91a46	56	99	33	level-up
c639f3d5-3526-409d-b6d2-5978b7249d6a	56	146	39	level-up
0e75ad5f-133c-4e27-9f71-2f368d950e81	56	157	45	level-up
78fec85b-a12c-4e49-a0fc-74a9cba7a5e1	57	10	1	level-up
dd736c02-9ce3-45bb-83ad-2cd8eaabdcea	57	43	1	level-up
37ce92c3-fbfb-4d72-a694-8a8a24072d08	57	2	1	level-up
d323d0af-2106-4e9a-a38b-e39d820719ae	57	2	15	level-up
6cd0f727-683e-4eb0-b592-ccbd75c884ad	57	154	21	level-up
62b38e8d-9012-4cc1-9183-fb3ce79b8246	57	116	27	level-up
d61796c8-05f4-471b-930e-50bc64bb83a2	57	99	37	level-up
d323e852-d26d-45a7-be46-4efad88dab23	57	146	46	level-up
006e8102-246f-49b7-9d17-f509c2c1b0b7	57	157	55	level-up
c4b5970e-a494-4ea8-9131-edf22b0bfe8a	58	44	1	level-up
236e46b9-4af1-412e-bfa6-673fed3c369c	58	46	1	level-up
d637a425-cf1b-44ac-8f81-4112e16923b9	58	52	18	level-up
f67d5e62-be6f-4664-839f-3697d460908d	58	43	23	level-up
3c964efc-7726-4633-8083-e744b40f23b0	58	36	30	level-up
19190229-6e18-4837-bd73-74d4dd766379	58	97	39	level-up
a4a0fbfa-7483-4422-b2d4-fa7794fa2b8d	58	53	50	level-up
f728be3e-a8ff-4717-8363-e1818df50eeb	59	44	1	level-up
fa220c44-6a50-4edd-bc42-8efa9849772a	59	46	1	level-up
60910ec8-7228-4fb8-804d-4ff2fd376d87	59	52	1	level-up
42077bd2-9b75-4bb9-bb9c-ed28147d8931	59	43	1	level-up
bae88bed-6574-493c-9773-7b579137c53f	60	145	1	level-up
f7b86b34-9500-4d9f-9bb2-362b1db740f2	60	95	16	level-up
e4a620ab-5a5f-4662-abaa-84f5b8d92453	60	55	19	level-up
a808c3ca-edb4-4af2-85aa-d505212a389d	60	3	25	level-up
8db53b6d-6a11-4c08-bba1-548c40547ed4	60	34	31	level-up
f8f65074-4889-4870-b9b8-a3f946b5771c	60	133	38	level-up
d69a11d6-3105-4e93-a499-22dda2d10e49	60	56	45	level-up
2fa72908-75b9-4769-99c5-f5be0eb1243a	61	145	1	level-up
3fad382d-a02e-41e8-b1f0-2134d2a74711	61	95	1	level-up
1daa6f1c-44b9-42ce-ad42-02a1eff60a11	61	95	16	level-up
7963f9f7-0942-4538-b818-686bda911057	61	55	19	level-up
899098c6-c066-4736-98dd-6832faae9e9e	61	3	26	level-up
445da4b1-bc21-40bd-9887-f1795196948e	61	34	33	level-up
554832b5-e3a5-465b-ba24-9957abfb4fef	61	133	41	level-up
fb0dc6d3-f042-4707-a23d-679831b175d9	61	56	49	level-up
eb41e6a1-6e82-4a2f-913e-1fd4a4b80e99	62	145	1	level-up
33845399-0279-4b00-b882-c7069d3b9150	62	95	1	level-up
b9d05638-9e3d-4001-90a2-a427463134c7	62	55	1	level-up
620cfae7-3826-42df-bfe8-25038d82436e	62	3	1	level-up
f7ebdf8a-f824-4b85-80a8-f77fce5abfcd	62	2	16	level-up
c0ccba01-bad4-4b35-8fd4-63ebf34b34b5	63	100	1	level-up
01212252-c041-4ec9-9ba6-816e214e020f	64	100	1	level-up
24b569b2-3ce3-4adf-a1d8-8791cf4396e1	64	93	16	level-up
99389485-81ab-49c8-898e-2acd278963a8	64	50	20	level-up
c6db83fa-585f-4b95-8a98-ac6984920d8b	64	60	27	level-up
6766d71d-713b-4b4e-9318-8469e7e3a350	64	105	31	level-up
9bc623d4-2b14-457f-894c-894c2433dd08	64	94	38	level-up
cfe1b538-9c3a-497f-9f32-33ff6666b48d	64	134	42	level-up
f4e274ba-90aa-4a37-b4e8-ec2d6efc7dea	65	100	1	level-up
8372ea07-db4b-4c7c-b6fc-d1668840ed36	65	93	1	level-up
8efa846d-d3bf-4322-b8af-1ca9f4613e85	65	93	16	level-up
1d0ac919-acd4-4034-9853-97f558054789	65	50	20	level-up
2597e21c-ca66-41d7-a486-b475cd4f5bca	65	60	27	level-up
6c59ff17-4316-424d-8561-b595b53eb0d1	65	105	31	level-up
0266d2dc-03ec-444c-bd19-43107233b510	65	94	38	level-up
fac51b42-7dc0-4075-9ed9-9b81c51b93ac	65	134	42	level-up
5b078537-2728-4fa5-a5fd-40eea1d52331	66	2	1	level-up
fe52063a-74eb-451c-a960-3aed661e47bd	66	43	20	level-up
68035a3a-b831-48db-afc8-a79df61e321f	66	67	25	level-up
d8566ad7-bf63-40e1-aebe-e71a28f21a9e	66	116	32	level-up
da657d2b-7846-43b4-81bc-dd693f172a3f	66	69	39	level-up
6acdcba7-4efb-4725-925e-d816c30a7324	66	66	46	level-up
14c22e2b-050b-4069-87f2-5d794f6f221e	67	2	1	level-up
d06640a3-dbc3-4163-a01d-149259351922	67	43	1	level-up
8ad77ac1-17da-424e-b5c7-76c144da38da	67	43	20	level-up
6a056474-2c62-40ed-b198-19252ed0fc87	67	67	25	level-up
7a3f3010-907c-49c7-a380-293365b72111	67	116	36	level-up
b4b6dad4-772f-4ad3-93d0-1d58930073eb	67	69	44	level-up
a8caf961-e477-42a3-99b5-b773b94a2fcf	67	66	52	level-up
a794bdc1-d345-43a6-9e8b-ab9c5966fae4	68	2	1	level-up
bc284a3f-e297-47ed-8fac-c9dfcdc116c0	68	43	1	level-up
9b978129-b649-4a60-92f3-97cdf1c49fef	68	67	1	level-up
8af53778-6d70-4448-a3a6-1ebc07f48271	68	116	1	level-up
c40e027b-2590-4b72-b4e6-271b8c30490e	68	69	1	level-up
6ae6ad08-c363-4141-84d9-c6c7c4554bef	69	22	1	level-up
404bbda7-38b7-4743-8895-2ff4f2cd28dc	69	74	13	level-up
ddcb96bb-8d01-48f2-8b7f-6546e0af22ba	69	77	15	level-up
edce55bb-80bb-45a6-beab-faf23da992e1	69	78	18	level-up
590a0160-0858-4071-8620-322ae40ca82f	69	79	21	level-up
1013cada-6931-4d26-8469-5b8cba5447ed	69	51	26	level-up
d7153fd2-2c91-4225-9f9f-2f58f26288f3	69	75	33	level-up
c248e8d3-bc22-4637-864e-04fa3393f617	69	21	42	level-up
4aa2bbc6-d5fa-4384-a5dd-8ab77eacfcaa	70	22	1	level-up
7f8cdfeb-f84c-494e-9039-bc18f6e63579	70	74	1	level-up
4213618d-77f1-4cc1-b393-3af88feeb9a9	70	74	13	level-up
12b0ccd5-7335-4b96-9780-a346f2eea30e	70	77	15	level-up
c35b8545-1486-444f-b595-c40d4a40a86c	70	78	18	level-up
025af6e4-0654-40d8-bf75-ca7f2d95cd50	70	79	23	level-up
9068b2f5-7a56-48e1-9fb3-f579cbf49f97	70	51	29	level-up
8eb3ea42-a7c2-421c-8174-ab78123cba4b	70	75	38	level-up
f721123e-a6c7-4abd-b24a-1198c6f1ff99	70	21	49	level-up
\.


--
-- Data for Name: pokemon_stats; Type: TABLE DATA; Schema: pokemon; Owner: postgres
--

COPY pokemon.pokemon_stats (stat_id, pokemon_id, hp, attack, defense, special_attack, special_defense, speed, created_at) FROM stdin;
566707c1-fe6a-46d8-bae3-c5a47d576fc5	1	45	49	49	65	65	45	2025-12-05 19:31:31.030816+09
beeccbe1-b7c4-419f-bc60-624de93a34b2	2	60	62	63	80	80	60	2025-12-05 19:31:31.030816+09
fffc93d0-0533-4039-a12d-2f079439d8bf	3	80	82	83	100	100	80	2025-12-05 19:31:31.030816+09
3208b507-0dbe-45a3-9e23-2a59790b4acb	4	39	52	43	60	50	65	2025-12-05 19:31:31.030816+09
2e4cbc57-a84a-40c2-9e4e-5d7504472754	5	58	64	58	80	65	80	2025-12-05 19:31:31.030816+09
146f785b-078c-4dfa-b571-ef43c58a48a7	6	78	84	78	109	85	100	2025-12-05 19:31:31.030816+09
6f5dc861-d6e5-4722-9890-defa820aaeb5	7	44	48	65	50	64	43	2025-12-05 19:31:31.030816+09
4aadac2c-6955-46d5-aefc-0128567629b4	8	59	63	80	65	80	58	2025-12-05 19:31:31.030816+09
67d1aed0-b799-42af-ab96-da8a40c889e2	9	79	83	100	85	105	78	2025-12-05 19:31:31.030816+09
a5b391e2-a279-4b27-b833-45af7a3687cf	10	45	30	35	20	20	45	2025-12-05 19:31:31.030816+09
7d5fa07e-f67d-470e-9144-21d10aea5d51	11	50	20	55	25	25	30	2025-12-05 19:31:31.030816+09
90364f6b-f133-4cbb-8720-68964a8e9f93	12	60	45	50	90	80	70	2025-12-05 19:31:31.030816+09
b1ab1ff1-11d6-4b30-a0c7-408e9fda0bb4	13	40	35	30	20	20	50	2025-12-05 19:31:31.030816+09
a3aed48a-9e8e-4f6b-8dd7-29963e84dfd6	14	45	25	50	25	25	35	2025-12-05 19:31:31.030816+09
a2824bfb-e3d6-44e2-80aa-d0abdaee9c02	15	65	90	40	45	80	75	2025-12-05 19:31:31.030816+09
8e2a9649-50bb-4dd4-aec1-c18df7d86a2e	16	40	45	40	35	35	56	2025-12-05 19:31:31.030816+09
57236634-46ce-4dbd-8bf2-a6a9f21e2db2	17	63	60	55	50	50	71	2025-12-05 19:31:31.030816+09
13feeb11-039d-40d0-986a-a009423240f1	18	83	80	75	70	70	101	2025-12-05 19:31:31.030816+09
d2f4c480-c7b8-40fc-850f-90cd43210088	19	30	56	35	25	35	72	2025-12-05 19:31:31.030816+09
5e26acb9-8800-4266-bbc0-1f4d7895f832	20	55	81	60	50	70	97	2025-12-05 19:31:31.030816+09
71c809b2-28f7-4d43-8381-8c1400a60321	21	40	60	30	31	31	70	2025-12-05 19:31:31.030816+09
9f007321-2122-4db1-8198-e96bce17b643	22	65	90	65	61	61	100	2025-12-05 19:31:31.030816+09
498822c8-198b-4465-91df-429b5ef75e72	23	35	60	44	40	54	55	2025-12-05 19:31:31.030816+09
a6fc7338-26ef-469e-a5aa-0d717165d588	24	60	95	69	65	79	80	2025-12-05 19:31:31.030816+09
56adfb78-298a-49fd-8f65-da0fe504693d	25	35	55	40	50	50	90	2025-12-05 19:31:31.030816+09
fb09aed4-19f9-433e-be16-d4e516cb8846	26	60	90	55	90	80	110	2025-12-05 19:31:31.030816+09
c2294f1d-52eb-4a4d-845e-6b9a5152d838	27	50	75	85	20	30	40	2025-12-05 19:31:31.030816+09
ae4a2bc1-2c34-4b22-8c02-5287c72bf20f	28	75	100	110	45	55	65	2025-12-05 19:31:31.030816+09
ed854fd4-83f9-4f6e-a550-e8b77b9d0ead	29	55	47	52	40	40	41	2025-12-05 19:31:31.030816+09
d02688f6-59d0-4aff-89a1-e6a9b49eda78	30	70	62	67	55	55	56	2025-12-05 19:31:31.030816+09
4b54f97b-9271-410c-909c-eedb9d2e879e	31	90	92	87	75	85	76	2025-12-05 19:31:31.030816+09
d500386d-ddcf-451f-ba58-2073977bf0cc	32	46	57	40	40	40	50	2025-12-05 19:31:31.030816+09
4db3e3ed-3159-4382-af06-303292cc2194	33	61	72	57	55	55	65	2025-12-05 19:31:31.030816+09
bf501945-3037-40fb-b975-d70dee01b457	34	81	102	77	85	75	85	2025-12-05 19:31:31.030816+09
19c15067-6f93-4072-bc1e-16339028cdac	35	70	45	48	60	65	35	2025-12-05 19:31:31.030816+09
943776a3-7d44-4670-9512-7f074206057e	36	95	70	73	95	90	60	2025-12-05 19:31:31.030816+09
514dcbd0-a72a-4b5e-ab52-6875dd5dbd0b	37	38	41	40	50	65	65	2025-12-05 19:31:31.030816+09
ea0a67da-89f0-488d-83f7-806be32d4cc1	38	73	76	75	81	100	100	2025-12-05 19:31:31.030816+09
ba3155fe-6b06-4826-9195-93535eaca0e8	39	115	45	20	45	25	20	2025-12-05 19:31:31.030816+09
f45970c3-fba4-49e4-a877-d635c5dbbd0b	40	140	70	45	85	50	45	2025-12-05 19:31:31.030816+09
be632a50-7628-4c85-ac00-20ed4fd8b9dd	41	40	45	35	30	40	55	2025-12-05 19:31:31.030816+09
f0cb2d6c-c629-4e23-9636-d7cc40a6da54	42	75	80	70	65	75	90	2025-12-05 19:31:31.030816+09
32f2df60-d29d-4a83-86c4-84e6c7abac7c	43	45	50	55	75	65	30	2025-12-05 19:31:31.030816+09
9f0c856c-e965-4de8-9038-21819a4cafd6	44	60	65	70	85	75	40	2025-12-05 19:31:31.030816+09
b44d7a09-c0f9-4720-9e21-d0ce6c9f44e9	45	75	80	85	110	90	50	2025-12-05 19:31:31.030816+09
5aa8df07-2b63-4df3-bcc5-01433cfedf1b	46	35	70	55	45	55	25	2025-12-05 19:31:31.030816+09
15fdae7c-aa5c-4c8a-ad10-f5aff22989da	47	60	95	80	60	80	30	2025-12-05 19:31:31.030816+09
afc5db22-b874-4c26-bfd3-fdfccb1de954	48	60	55	50	40	55	45	2025-12-05 19:31:31.030816+09
d43cde39-e36b-4866-8e96-b1b8868fb218	49	70	65	60	90	75	90	2025-12-05 19:31:31.030816+09
5381fa9c-f298-41ea-8878-b00cb35aa93b	50	10	55	25	35	45	95	2025-12-05 19:31:31.030816+09
87da8a59-ba20-4023-9003-ec20e8e7dcc7	51	35	100	50	50	70	120	2025-12-05 19:33:30.894028+09
896928d7-49e8-4892-9917-8eb4e97449a6	52	40	45	35	40	40	90	2025-12-05 19:33:30.894028+09
b373378a-75da-4a01-8479-60380a38b403	53	65	70	60	65	65	115	2025-12-05 19:33:30.894028+09
fd75c1e9-8aa3-4f64-8bf5-8f813e2976b7	54	50	52	48	65	50	55	2025-12-05 19:33:30.894028+09
76e02e7c-38de-4d9a-911d-5ed0805e399e	55	80	82	78	95	80	85	2025-12-05 19:33:30.894028+09
14077d40-6264-47a4-aaf2-8faf48bc6308	56	40	80	35	35	45	70	2025-12-05 19:33:30.894028+09
02d7cb16-1953-443c-8d4f-f755d5ff30e7	57	65	105	60	60	70	95	2025-12-05 19:33:30.894028+09
ebeef974-b0bd-4c2f-9568-93d379130989	58	55	70	45	70	50	60	2025-12-05 19:33:30.894028+09
2e7e5a34-16aa-48c8-8225-00c7bd6bb77a	59	90	110	80	100	80	95	2025-12-05 19:33:30.894028+09
c7db1a98-39d6-4dc8-b4f7-1e1fc6bdc544	60	40	50	40	40	40	90	2025-12-05 19:33:30.894028+09
dc0138b9-d035-4106-98a7-a3a8638927e2	61	65	65	65	50	50	90	2025-12-05 19:33:30.894028+09
0622bbdc-5ce2-437b-9d6f-f38cea189375	62	90	95	95	70	90	70	2025-12-05 19:33:30.894028+09
84b3da07-8ecd-4e60-aa2e-1627c976d5bf	63	25	20	15	105	55	90	2025-12-05 19:33:30.894028+09
dab8e68a-f3d8-4363-8b76-babe8215ad86	64	40	35	30	120	70	105	2025-12-05 19:33:30.894028+09
3cc9ea6d-0d72-4142-bdd9-e75b4ed4c58f	65	55	50	45	135	95	120	2025-12-05 19:33:30.894028+09
9a5ab29a-3e77-4c76-a867-11edd0b9b8ca	66	70	80	50	35	35	35	2025-12-05 19:33:30.894028+09
b8e49f93-1d17-40a7-9586-fd8e80ae92bd	67	80	100	70	50	60	45	2025-12-05 19:33:30.894028+09
672ec677-886e-4674-bbcb-195cec03918f	68	90	130	80	65	85	55	2025-12-05 19:33:30.894028+09
becb4b0b-2c3b-4094-ad0f-95fad180037c	69	50	75	35	70	30	40	2025-12-05 19:33:30.894028+09
21b575c7-5883-4e5e-bda4-9e08b4d12093	70	65	90	50	85	45	55	2025-12-05 19:33:30.894028+09
9c6fb83e-b623-4f05-a7a6-8ff6efc178ad	71	80	105	65	100	70	70	2025-12-05 19:33:30.894028+09
5103b054-9888-4f0d-bfd1-cf3dee0fbad8	72	40	40	35	50	100	70	2025-12-05 19:33:30.894028+09
03c51aac-31f3-4395-8b5c-089559587348	73	80	70	65	80	120	100	2025-12-05 19:33:30.894028+09
5362ab00-1d73-46ba-a908-f9333c8bb7fb	74	40	80	100	30	30	20	2025-12-05 19:33:30.894028+09
8481e873-a843-42e4-bf40-62dbde1d6d17	75	55	95	115	45	45	35	2025-12-05 19:33:30.894028+09
409ff6a5-4637-43a7-a8ab-efbe54c2cfcd	76	80	120	130	55	65	45	2025-12-05 19:33:30.894028+09
326dd815-7cbd-4807-823f-d183d5b40d25	77	50	85	55	65	65	90	2025-12-05 19:33:30.894028+09
d89983dd-6ab6-4d7f-9e17-1a463d07b274	78	65	100	70	80	80	105	2025-12-05 19:33:30.894028+09
1865eced-ac99-4e2d-93c1-e869e0af79d2	79	90	65	65	40	40	15	2025-12-05 19:33:30.894028+09
a191e28d-6a40-4003-b1cc-5eb0ecc8252f	80	95	75	110	100	80	30	2025-12-05 19:33:30.894028+09
967b90fe-ea88-4e6d-b5ed-04493f56b58a	81	25	35	70	95	55	45	2025-12-05 19:33:30.894028+09
4d9ebee3-4b67-4f89-92d6-1d9ae53cb11c	82	50	60	95	120	70	70	2025-12-05 19:33:30.894028+09
bd3d11f5-b19d-4692-9c65-1b6937f3c8e6	83	52	90	55	58	62	60	2025-12-05 19:33:30.894028+09
e34b6d05-b817-45b2-bce7-ffc53cac9906	84	35	85	45	35	35	75	2025-12-05 19:33:30.894028+09
feff4f57-8d47-4682-a09f-27081c6064d7	85	60	110	70	60	60	110	2025-12-05 19:33:30.894028+09
aad154e7-e6c4-4f89-ab33-0ce83406a7e0	86	65	45	55	45	70	45	2025-12-05 19:33:30.894028+09
3407107d-e2fb-4180-b358-6d8b2ae303c5	87	90	70	80	70	95	70	2025-12-05 19:33:30.894028+09
4df0d9a4-8b55-4db4-a2a3-56289ce63583	88	80	80	50	40	50	25	2025-12-05 19:33:30.894028+09
6cc3ec9f-516b-4b99-b1e8-1656b6b416cb	89	105	105	75	65	100	50	2025-12-05 19:33:30.894028+09
571e276f-2536-4724-ae59-e496c7b20c51	90	30	65	100	45	25	40	2025-12-05 19:33:30.894028+09
d3b82e06-02b3-41a7-ae7e-91dfeb17ac44	91	50	95	180	85	45	70	2025-12-05 19:33:30.894028+09
63a910cc-6b1b-4d6f-85d0-97084f44a17f	92	30	35	30	100	35	80	2025-12-05 19:33:30.894028+09
0966d2f3-5b6b-40da-bfab-dd31731b8000	93	45	50	45	115	55	95	2025-12-05 19:33:30.894028+09
2acaed96-0b7b-404d-9a68-58e952785eac	94	60	65	60	130	75	110	2025-12-05 19:33:30.894028+09
5e69732d-2c7f-460d-aa6c-ae11240904bc	95	35	45	160	30	45	70	2025-12-05 19:33:30.894028+09
60bd85cf-157d-41cd-ad5f-32e81aacdc04	96	60	48	45	43	90	42	2025-12-05 19:33:30.894028+09
b1c78525-8e27-47df-b011-afd1850e4a07	97	85	73	70	73	115	67	2025-12-05 19:33:30.894028+09
834a0ed4-34b8-4bce-ae16-d62e71babb9a	98	30	105	90	25	25	50	2025-12-05 19:33:30.894028+09
57f37b3d-df63-45f9-8d5f-8f0557fec1cf	99	55	130	115	50	50	75	2025-12-05 19:33:30.894028+09
346bae6a-3904-4815-8bff-9e798a1d9d16	100	40	30	50	55	55	100	2025-12-05 19:33:30.894028+09
00497c1f-042c-4cc3-836e-9b9940321ed3	101	60	50	70	80	80	150	2025-12-05 19:33:58.028017+09
7b1d9f4c-4cbb-4e0c-92fb-940e6b18b563	102	60	40	80	60	45	40	2025-12-05 19:33:58.028017+09
d61e5cd6-9cde-4545-a684-ea1f9189dc52	103	95	95	85	125	75	55	2025-12-05 19:33:58.028017+09
39ccc9b9-89c6-4589-a068-70518b7a8864	104	50	50	95	40	50	35	2025-12-05 19:33:58.028017+09
995122dc-9195-4811-a31d-2779eaa0032d	105	60	80	110	50	80	45	2025-12-05 19:33:58.028017+09
1d5d9e41-9539-4595-956d-4aed735c5c26	106	50	120	53	35	110	87	2025-12-05 19:33:58.028017+09
628fada0-903c-4d59-97ac-72c93aaf5d8f	107	50	105	79	35	110	76	2025-12-05 19:33:58.028017+09
f2b8c898-8105-4de6-a96f-74d8df28c5ee	108	90	55	75	60	75	30	2025-12-05 19:33:58.028017+09
e82ac731-d833-42c1-a84c-f5a48b00c2ef	109	40	65	95	60	45	35	2025-12-05 19:33:58.028017+09
817f7e2a-4f78-4f25-a91f-9d4701427d84	110	65	90	120	85	70	60	2025-12-05 19:33:58.028017+09
f37ba256-c45f-49eb-90c7-a8f06b0805ab	111	80	85	95	30	30	25	2025-12-05 19:33:58.028017+09
f5559f06-c7a7-4a77-8bd9-99d3efb3cb87	112	105	130	120	45	45	40	2025-12-05 19:33:58.028017+09
c27ec9e4-0409-4386-9363-14a50bff4ac3	113	250	5	5	35	105	50	2025-12-05 19:33:58.028017+09
e9eb5eba-8824-4a40-a1f5-53b4b511d5b0	114	65	55	115	100	40	60	2025-12-05 19:33:58.028017+09
90decfb4-5a5d-4d41-bede-aba46146ccc5	115	105	95	80	40	80	90	2025-12-05 19:33:58.028017+09
388c2bc7-2cb7-4511-8566-a976bffdc73e	116	30	40	70	70	25	60	2025-12-05 19:33:58.028017+09
be978a15-f554-44b6-b25b-1eb5c6e532bc	117	55	65	95	95	45	85	2025-12-05 19:33:58.028017+09
f74f8d2a-ad57-4b80-b457-9dbc51cc3007	118	45	67	60	35	50	63	2025-12-05 19:33:58.028017+09
7e500cef-7442-477a-9ea4-4c8b2fd4f45b	119	80	92	65	65	80	68	2025-12-05 19:33:58.028017+09
e4e1b52f-6dd1-4354-9f0a-08ab52697144	120	30	45	55	70	55	85	2025-12-05 19:33:58.028017+09
a82ea796-e45b-4998-b957-6e1f044b4c63	121	60	75	85	100	85	115	2025-12-05 19:33:58.028017+09
c33fed05-abba-4bd0-bbc9-93b391bb7560	122	40	45	65	100	120	90	2025-12-05 19:33:58.028017+09
d40f822a-b9ff-436a-bc7a-00d8346cc166	123	70	110	80	55	80	105	2025-12-05 19:33:58.028017+09
614e265a-b157-42c1-b4e7-ca20b0b7c5dd	124	65	50	35	115	95	95	2025-12-05 19:33:58.028017+09
c9e752be-c4e9-4f0b-a99e-ab5dc9e3a0f3	125	65	83	57	95	85	105	2025-12-05 19:33:58.028017+09
d7be1eda-ea20-42ec-baae-7e3399e8742f	126	65	95	57	100	85	93	2025-12-05 19:33:58.028017+09
8560c296-9df9-43b5-be2b-72335aa0195a	127	65	125	100	55	70	85	2025-12-05 19:33:58.028017+09
6343f185-6705-499f-952f-c0fb425fc802	128	75	100	95	40	70	110	2025-12-05 19:33:58.028017+09
3a03d415-7bcf-496f-b848-9cffb357b8ab	129	20	10	55	15	20	80	2025-12-05 19:33:58.028017+09
fdb58187-aeb6-46f3-9a2e-bc320e4c20bf	130	95	125	79	60	100	81	2025-12-05 19:33:58.028017+09
84f563b6-4835-48d0-a813-cc850e962539	131	130	85	80	85	95	60	2025-12-05 19:33:58.028017+09
46283f1b-d845-4e65-88fe-6fcd5eca9b30	132	48	48	48	48	48	48	2025-12-05 19:33:58.028017+09
10ce2721-1c2d-4c7d-aaca-6f0a8582c378	133	55	55	50	45	65	55	2025-12-05 19:33:58.028017+09
5546bea8-53a9-4acd-bb55-18fbf8839b25	134	130	65	60	110	95	65	2025-12-05 19:33:58.028017+09
565b5ad0-9368-499a-9a20-1d5cdbf01739	135	65	65	60	110	95	130	2025-12-05 19:33:58.028017+09
62cbc9e8-3ab9-4f86-865d-65ea47a1fbb2	136	65	130	60	95	110	65	2025-12-05 19:33:58.028017+09
58a141ec-ab62-4473-a603-49c9946fe195	137	65	60	70	85	75	40	2025-12-05 19:33:58.028017+09
1aa36cfc-1c16-4c16-a7be-908566d61465	138	35	40	100	90	55	35	2025-12-05 19:33:58.028017+09
12d36f5f-51a4-47b0-b7af-059cc5096234	139	70	60	125	115	70	55	2025-12-05 19:33:58.028017+09
3fd819b4-5bf7-4dcc-abdf-4c15452b6370	140	30	80	90	55	45	55	2025-12-05 19:33:58.028017+09
73dad580-0716-43a8-994a-ae5aa0e30911	141	60	115	105	65	70	80	2025-12-05 19:33:58.028017+09
45e07054-6061-407a-be7d-1f431677a08c	142	80	105	65	60	75	130	2025-12-05 19:33:58.028017+09
4e8a6cdf-2fd9-4c3c-a436-cf332515b47c	143	160	110	65	65	110	30	2025-12-05 19:33:58.028017+09
1e40fc69-d638-40db-bbab-12e0eb3b1cff	144	90	85	100	95	125	85	2025-12-05 19:33:58.028017+09
150b466e-1c0d-4cee-9c62-b2efd1475b2a	145	90	90	85	125	90	100	2025-12-05 19:33:58.028017+09
25ccaf82-5c37-438f-bb90-aafacd0e70bd	146	90	100	90	125	85	90	2025-12-05 19:33:58.028017+09
8a60ca43-89b1-4414-a1ad-3995e7a10de4	147	41	64	45	50	50	50	2025-12-05 19:33:58.028017+09
cde3581d-012b-4c30-8143-da19d1139cd8	148	61	84	65	70	70	70	2025-12-05 19:33:58.028017+09
2aa23740-564a-49a7-8447-94efd72ed77b	149	91	134	95	100	100	80	2025-12-05 19:33:58.028017+09
d861430e-9f01-407a-a33d-8918797a3bc3	150	106	110	90	154	90	130	2025-12-05 19:33:58.028017+09
9ca9048a-ebaf-4a9b-928e-6bbc93f75d01	151	100	100	100	100	100	100	2025-12-05 19:34:33.015653+09
0fc2f4fa-49d0-4d8d-9d41-8f52020ec010	152	45	49	65	49	65	45	2025-12-05 19:34:33.015653+09
d6735fb4-cba5-47c2-9449-1a6b94f25199	153	60	62	80	63	80	60	2025-12-05 19:34:33.015653+09
d365434a-d9cb-4576-b834-2bddbbca772b	154	80	82	100	83	100	80	2025-12-05 19:34:33.015653+09
eb1c2250-6bed-400c-a22b-ad1c229bffb0	155	39	52	43	60	50	65	2025-12-05 19:34:33.015653+09
2021874b-ccf1-4db0-a2c0-5247fcee66a8	156	58	64	58	80	65	80	2025-12-05 19:34:33.015653+09
1ba23b10-da75-4768-98f7-4d3188d2e02e	157	78	84	78	109	85	100	2025-12-05 19:34:33.015653+09
0d313db6-1f33-4020-a8b2-3990c296c2c7	158	50	65	64	44	48	43	2025-12-05 19:34:33.015653+09
ae54cf1f-03e4-47d7-8785-705ccded4504	159	65	80	80	59	63	58	2025-12-05 19:34:33.015653+09
f6aeac81-6e7a-4cc6-a6e6-d105a22401b2	160	85	105	100	79	83	78	2025-12-05 19:34:33.015653+09
c5f20165-aa5d-4b12-9800-f7cafe0f3efb	161	35	46	34	35	45	20	2025-12-05 19:34:33.015653+09
4bb47ae7-8e85-4f4e-9e8c-4f2cdcea3e93	162	85	76	64	45	55	90	2025-12-05 19:34:33.015653+09
cf1a6aa1-90cf-4cdf-b3e9-8c90f5f812c9	163	60	30	30	36	56	50	2025-12-05 19:34:33.015653+09
434b17da-bb97-4bf1-bb3b-b5f78cd42b20	164	100	50	50	86	96	70	2025-12-05 19:34:33.015653+09
c487ad9c-3e48-4189-817b-3c228e4dfef1	165	40	20	30	40	80	55	2025-12-05 19:34:33.015653+09
6f34efd4-558c-4409-8083-6fb10693c0c8	166	55	35	50	55	110	85	2025-12-05 19:34:33.015653+09
a9eb1cf2-2d22-4c3a-b191-b480408b2489	167	40	60	40	40	40	30	2025-12-05 19:34:33.015653+09
234ede8d-6781-4d8e-bc6a-0fbca4a1f912	168	70	90	70	60	70	40	2025-12-05 19:34:33.015653+09
2a7d1e5c-80ee-46ea-8c78-a8bf0b11b2bb	169	85	90	80	70	80	130	2025-12-05 19:34:33.015653+09
3f371c3f-fc88-4b69-ad99-4ea40c179b5b	170	75	38	38	56	56	67	2025-12-05 19:34:33.015653+09
5f2e6a27-03e4-49f7-aabc-808bed00e252	171	125	58	58	76	76	67	2025-12-05 19:34:33.015653+09
af8d395d-4637-4f42-8e3a-2ab1b817a070	172	20	40	15	35	35	60	2025-12-05 19:34:33.015653+09
ae43d2cc-4c3c-4ffd-ac9f-75c90f6e90b5	173	50	25	28	45	55	15	2025-12-05 19:34:33.015653+09
b913797e-83c7-4ccf-8e2b-877a87b70f6d	174	90	30	15	40	20	15	2025-12-05 19:34:33.015653+09
5edd500c-ae05-43ef-8847-dd694276886c	175	35	20	65	40	65	20	2025-12-05 19:34:33.015653+09
f650023a-0f7c-4731-96ef-596520e24c71	176	55	40	85	80	105	40	2025-12-05 19:34:33.015653+09
d0fcf23b-afa0-47d2-95b2-c1bdab782532	177	40	50	45	70	45	70	2025-12-05 19:34:33.015653+09
f0b0a930-e072-4a56-9a7b-bcb48955b10c	178	65	75	70	95	70	95	2025-12-05 19:34:33.015653+09
b9008c67-1b9c-40ad-abc8-f71f9cbb2174	179	55	40	40	65	45	35	2025-12-05 19:34:33.015653+09
ed3431c9-5afc-40b0-b87b-c8c0344b1c42	180	70	55	55	80	60	45	2025-12-05 19:34:33.015653+09
8dbf849e-38c4-4789-b8f8-5f900ba630c7	181	90	75	85	115	90	55	2025-12-05 19:34:33.015653+09
f6c365af-39b3-4edf-8cb9-d93b73f468ba	182	75	80	95	90	100	50	2025-12-05 19:34:33.015653+09
88a5aa3e-76db-4994-af18-7fd2ccb2f3ca	183	70	20	50	20	50	40	2025-12-05 19:34:33.015653+09
df032a33-3cd0-4d65-b307-8f249c5fef09	184	100	50	80	60	80	50	2025-12-05 19:34:33.015653+09
86de0f6c-959c-44d4-b2cc-cae454157482	185	70	100	115	30	65	30	2025-12-05 19:34:33.015653+09
c963b52e-091a-40b1-982c-1a731c5e93f6	186	90	75	75	90	100	70	2025-12-05 19:34:33.015653+09
2f6c1b4f-94f5-4252-b83e-34ff3435ee81	187	35	35	40	35	55	50	2025-12-05 19:34:33.015653+09
83b59593-7f48-4622-9040-ced569153270	188	55	45	50	45	65	80	2025-12-05 19:34:33.015653+09
d15eef9c-ba0c-4ced-9a65-1395bf4f3d00	189	75	55	70	55	95	110	2025-12-05 19:34:33.015653+09
34437098-97d9-4f07-8689-60ea4d115b2a	190	55	70	55	40	55	85	2025-12-05 19:34:33.015653+09
72609651-dce8-42cd-80fd-58f6b3d20c4a	191	30	30	30	30	30	30	2025-12-05 19:34:33.015653+09
5a9269d9-fc09-4661-8655-f74d73fc2c8d	192	75	75	55	105	85	30	2025-12-05 19:34:33.015653+09
dce86aef-ffef-44c1-8d8d-7289c8f7b0c2	193	65	65	45	75	45	95	2025-12-05 19:34:33.015653+09
3cd3231a-25e1-4d39-9e64-29c8e6309cdf	194	55	45	45	25	25	15	2025-12-05 19:34:33.015653+09
f1f3d391-0a23-4de5-a112-cc9548b9db14	195	95	85	85	65	65	35	2025-12-05 19:34:33.015653+09
cb3d0f06-d2aa-49cb-9adc-225afcf84768	196	65	65	60	130	95	110	2025-12-05 19:34:33.015653+09
847b3530-7ff0-4e46-aafd-7c01e8171365	197	95	65	110	60	130	65	2025-12-05 19:34:33.015653+09
a0c098de-af73-46ba-9306-5d18b544422c	198	60	85	42	85	42	91	2025-12-05 19:34:33.015653+09
40df4c9d-2cfa-41e8-9765-e6a4efed8f1d	199	95	75	80	100	110	30	2025-12-05 19:34:33.015653+09
cb09a1de-9816-4421-8e73-03fb10cbcafc	200	60	60	60	85	85	85	2025-12-05 19:34:33.015653+09
\.


--
-- Data for Name: spatial_ref_sys; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.spatial_ref_sys (srid, auth_name, auth_srid, srtext, proj4text) FROM stdin;
\.


--
-- Data for Name: friendships; Type: TABLE DATA; Schema: social; Owner: postgres
--

COPY social.friendships (friendship_id, user_id, friend_id, status, created_at, accepted_at) FROM stdin;
\.


--
-- Data for Name: group_members; Type: TABLE DATA; Schema: social; Owner: postgres
--

COPY social.group_members (group_member_id, group_id, user_id, role, joined_at) FROM stdin;
\.


--
-- Data for Name: groups; Type: TABLE DATA; Schema: social; Owner: postgres
--

COPY social.groups (group_id, name, description, image_url, creator_id, is_public, max_members, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: messages; Type: TABLE DATA; Schema: social; Owner: postgres
--

COPY social.messages (message_id, sender_id, receiver_id, content, message_type, is_read, created_at) FROM stdin;
\.


--
-- Data for Name: posts; Type: TABLE DATA; Schema: social; Owner: postgres
--

COPY social.posts (post_id, user_id, content, image_url, latitude, longitude, location_name, post_type, likes_count, comments_count, shares_count, tags, is_public, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: social; Owner: postgres
--

COPY social.users (user_id, username, email, password_hash, avatar_url, bio, level, reputation, pokemon_count, trades_completed, friends_count, team, region, experience, last_active, is_verified, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: trade_history; Type: TABLE DATA; Schema: trading; Owner: postgres
--

COPY trading.trade_history (history_id, trade_id, user_id, action, details, created_at) FROM stdin;
\.


--
-- Data for Name: trade_offers; Type: TABLE DATA; Schema: trading; Owner: postgres
--

COPY trading.trade_offers (offer_id, user_id, pokemon_offer_id, pokemon_wanted_ids, description, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: trades; Type: TABLE DATA; Schema: trading; Owner: postgres
--

COPY trading.trades (trade_id, user_offer_id, user_receive_id, pokemon_offer_id, pokemon_receive_id, status, pokemon_offer_data, pokemon_receive_data, notes, created_at, updated_at, completed_at) FROM stdin;
\.


--
-- Name: system_logs system_logs_pkey; Type: CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.system_logs
    ADD CONSTRAINT system_logs_pkey PRIMARY KEY (log_id);


--
-- Name: system_metrics system_metrics_pkey; Type: CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.system_metrics
    ADD CONSTRAINT system_metrics_pkey PRIMARY KEY (metric_id);


--
-- Name: user_reports user_reports_pkey; Type: CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.user_reports
    ADD CONSTRAINT user_reports_pkey PRIMARY KEY (report_id);


--
-- Name: event_participants event_participants_event_id_user_id_key; Type: CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.event_participants
    ADD CONSTRAINT event_participants_event_id_user_id_key UNIQUE (event_id, user_id);


--
-- Name: event_participants event_participants_pkey; Type: CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.event_participants
    ADD CONSTRAINT event_participants_pkey PRIMARY KEY (participation_id);


--
-- Name: events events_pkey; Type: CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.events
    ADD CONSTRAINT events_pkey PRIMARY KEY (event_id);


--
-- Name: popular_locations popular_locations_pkey; Type: CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.popular_locations
    ADD CONSTRAINT popular_locations_pkey PRIMARY KEY (location_id);


--
-- Name: sightings sightings_pkey; Type: CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.sightings
    ADD CONSTRAINT sightings_pkey PRIMARY KEY (sighting_id);


--
-- Name: moves moves_pkey; Type: CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.moves
    ADD CONSTRAINT moves_pkey PRIMARY KEY (move_id);


--
-- Name: pokemon_moves pokemon_moves_pkey; Type: CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_moves
    ADD CONSTRAINT pokemon_moves_pkey PRIMARY KEY (pokemon_move_id);


--
-- Name: pokemon_moves pokemon_moves_pokemon_id_move_id_learn_method_level_learned_key; Type: CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_moves
    ADD CONSTRAINT pokemon_moves_pokemon_id_move_id_learn_method_level_learned_key UNIQUE (pokemon_id, move_id, learn_method, level_learned);


--
-- Name: pokemon pokemon_pkey; Type: CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon
    ADD CONSTRAINT pokemon_pkey PRIMARY KEY (pokemon_id);


--
-- Name: pokemon_stats pokemon_stats_pkey; Type: CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_stats
    ADD CONSTRAINT pokemon_stats_pkey PRIMARY KEY (stat_id);


--
-- Name: pokemon_stats pokemon_stats_pokemon_id_key; Type: CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_stats
    ADD CONSTRAINT pokemon_stats_pokemon_id_key UNIQUE (pokemon_id);


--
-- Name: friendships friendships_pkey; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.friendships
    ADD CONSTRAINT friendships_pkey PRIMARY KEY (friendship_id);


--
-- Name: friendships friendships_user_id_friend_id_key; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.friendships
    ADD CONSTRAINT friendships_user_id_friend_id_key UNIQUE (user_id, friend_id);


--
-- Name: group_members group_members_group_id_user_id_key; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.group_members
    ADD CONSTRAINT group_members_group_id_user_id_key UNIQUE (group_id, user_id);


--
-- Name: group_members group_members_pkey; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.group_members
    ADD CONSTRAINT group_members_pkey PRIMARY KEY (group_member_id);


--
-- Name: groups groups_pkey; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.groups
    ADD CONSTRAINT groups_pkey PRIMARY KEY (group_id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (message_id);


--
-- Name: posts posts_pkey; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.posts
    ADD CONSTRAINT posts_pkey PRIMARY KEY (post_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: trade_history trade_history_pkey; Type: CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trade_history
    ADD CONSTRAINT trade_history_pkey PRIMARY KEY (history_id);


--
-- Name: trade_offers trade_offers_pkey; Type: CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trade_offers
    ADD CONSTRAINT trade_offers_pkey PRIMARY KEY (offer_id);


--
-- Name: trades trades_pkey; Type: CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trades
    ADD CONSTRAINT trades_pkey PRIMARY KEY (trade_id);


--
-- Name: system_logs system_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.system_logs
    ADD CONSTRAINT system_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id);


--
-- Name: user_reports user_reports_reported_user_id_fkey; Type: FK CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.user_reports
    ADD CONSTRAINT user_reports_reported_user_id_fkey FOREIGN KEY (reported_user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: user_reports user_reports_reporter_id_fkey; Type: FK CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.user_reports
    ADD CONSTRAINT user_reports_reporter_id_fkey FOREIGN KEY (reporter_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: user_reports user_reports_resolved_by_fkey; Type: FK CONSTRAINT; Schema: admin; Owner: postgres
--

ALTER TABLE ONLY admin.user_reports
    ADD CONSTRAINT user_reports_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES social.users(user_id);


--
-- Name: event_participants event_participants_event_id_fkey; Type: FK CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.event_participants
    ADD CONSTRAINT event_participants_event_id_fkey FOREIGN KEY (event_id) REFERENCES geo.events(event_id) ON DELETE CASCADE;


--
-- Name: event_participants event_participants_user_id_fkey; Type: FK CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.event_participants
    ADD CONSTRAINT event_participants_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: events events_organizer_id_fkey; Type: FK CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.events
    ADD CONSTRAINT events_organizer_id_fkey FOREIGN KEY (organizer_id) REFERENCES social.users(user_id);


--
-- Name: sightings sightings_user_id_fkey; Type: FK CONSTRAINT; Schema: geo; Owner: postgres
--

ALTER TABLE ONLY geo.sightings
    ADD CONSTRAINT sightings_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: pokemon_moves pokemon_moves_move_id_fkey; Type: FK CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_moves
    ADD CONSTRAINT pokemon_moves_move_id_fkey FOREIGN KEY (move_id) REFERENCES pokemon.moves(move_id) ON DELETE CASCADE;


--
-- Name: pokemon_moves pokemon_moves_pokemon_id_fkey; Type: FK CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_moves
    ADD CONSTRAINT pokemon_moves_pokemon_id_fkey FOREIGN KEY (pokemon_id) REFERENCES pokemon.pokemon(pokemon_id) ON DELETE CASCADE;


--
-- Name: pokemon_stats pokemon_stats_pokemon_id_fkey; Type: FK CONSTRAINT; Schema: pokemon; Owner: postgres
--

ALTER TABLE ONLY pokemon.pokemon_stats
    ADD CONSTRAINT pokemon_stats_pokemon_id_fkey FOREIGN KEY (pokemon_id) REFERENCES pokemon.pokemon(pokemon_id) ON DELETE CASCADE;


--
-- Name: friendships friendships_friend_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.friendships
    ADD CONSTRAINT friendships_friend_id_fkey FOREIGN KEY (friend_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: friendships friendships_user_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.friendships
    ADD CONSTRAINT friendships_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: group_members group_members_group_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.group_members
    ADD CONSTRAINT group_members_group_id_fkey FOREIGN KEY (group_id) REFERENCES social.groups(group_id) ON DELETE CASCADE;


--
-- Name: group_members group_members_user_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.group_members
    ADD CONSTRAINT group_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: groups groups_creator_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.groups
    ADD CONSTRAINT groups_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: messages messages_receiver_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.messages
    ADD CONSTRAINT messages_receiver_id_fkey FOREIGN KEY (receiver_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: messages messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.messages
    ADD CONSTRAINT messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: posts posts_user_id_fkey; Type: FK CONSTRAINT; Schema: social; Owner: postgres
--

ALTER TABLE ONLY social.posts
    ADD CONSTRAINT posts_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: trade_history trade_history_trade_id_fkey; Type: FK CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trade_history
    ADD CONSTRAINT trade_history_trade_id_fkey FOREIGN KEY (trade_id) REFERENCES trading.trades(trade_id) ON DELETE CASCADE;


--
-- Name: trade_history trade_history_user_id_fkey; Type: FK CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trade_history
    ADD CONSTRAINT trade_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: trade_offers trade_offers_user_id_fkey; Type: FK CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trade_offers
    ADD CONSTRAINT trade_offers_user_id_fkey FOREIGN KEY (user_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: trades trades_user_offer_id_fkey; Type: FK CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trades
    ADD CONSTRAINT trades_user_offer_id_fkey FOREIGN KEY (user_offer_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: trades trades_user_receive_id_fkey; Type: FK CONSTRAINT; Schema: trading; Owner: postgres
--

ALTER TABLE ONLY trading.trades
    ADD CONSTRAINT trades_user_receive_id_fkey FOREIGN KEY (user_receive_id) REFERENCES social.users(user_id) ON DELETE CASCADE;


--
-- Name: SCHEMA admin; Type: ACL; Schema: -; Owner: postgres
--

GRANT ALL ON SCHEMA admin TO pokenetwork;


--
-- Name: SCHEMA geo; Type: ACL; Schema: -; Owner: postgres
--

GRANT ALL ON SCHEMA geo TO pokenetwork;


--
-- Name: SCHEMA pokemon; Type: ACL; Schema: -; Owner: postgres
--

GRANT ALL ON SCHEMA pokemon TO pokenetwork;


--
-- Name: SCHEMA social; Type: ACL; Schema: -; Owner: postgres
--

GRANT ALL ON SCHEMA social TO pokenetwork;


--
-- Name: SCHEMA trading; Type: ACL; Schema: -; Owner: postgres
--

GRANT ALL ON SCHEMA trading TO pokenetwork;


--
-- PostgreSQL database dump complete
--

\unrestrict COMqbfAuZH0IMTf5kcGh98VPqoMLSKyeptI1nlG09suDx0nlrQL7zwcZaVWwmUS

