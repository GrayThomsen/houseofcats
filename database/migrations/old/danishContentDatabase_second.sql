--
-- PostgreSQL database dump
--

\restrict vgwO17tSfLPeDGMfHkYTCSMOl5Tw57EP2cw4DDTV04bA2m1d1TO3ssAsjFG3mP1

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


--
-- Name: set_health_visits_updated_date(); Type: FUNCTION; Schema: public; Owner: houseofcats
--

CREATE FUNCTION public.set_health_visits_updated_date() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_date := CURRENT_DATE;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_health_visits_updated_date() OWNER TO houseofcats;

--
-- Name: validate_rescue_race_change(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_rescue_race_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    old_species_id INT;
    new_species_id INT;
BEGIN
    SELECT fk_species_id
    INTO old_species_id
    FROM races
    WHERE id = OLD.fk_race_id;

    SELECT fk_species_id
    INTO new_species_id
    FROM races
    WHERE id = NEW.fk_race_id;

    IF old_species_id IS DISTINCT FROM new_species_id THEN
        IF EXISTS (
            SELECT 1 FROM rescue_dog
            WHERE fk_rescue_id = OLD.id

            UNION ALL

            SELECT 1 FROM rescue_cat
            WHERE fk_rescue_id = OLD.id

            UNION ALL

            SELECT 1 FROM rescue_fish
            WHERE fk_rescue_id = OLD.id

            UNION ALL

            SELECT 1 FROM rescue_bird
            WHERE fk_rescue_id = OLD.id

            UNION ALL

            SELECT 1 FROM rescue_rodent
            WHERE fk_rescue_id = OLD.id
        ) THEN
            RAISE EXCEPTION
                'Cannot change species while a rescue subtype exists';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.validate_rescue_race_change() OWNER TO postgres;

--
-- Name: validate_rescue_subtype(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_rescue_subtype() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    actual_species VARCHAR(255);
    actual_race_id INT;
BEGIN
    -- Serialize subtype changes with changes to the rescue's race.
    UPDATE rescues
    SET fk_race_id = fk_race_id
    WHERE id = NEW.fk_rescue_id
    RETURNING fk_race_id INTO actual_race_id;

    SELECT s.name
    INTO actual_species
    FROM races AS ra
    JOIN species AS s
        ON s.id = ra.fk_species_id
    WHERE ra.id = actual_race_id;

    IF actual_species IS DISTINCT FROM TG_ARGV[0] THEN
        RAISE EXCEPTION
            'Rescue % belongs to species %, not %',
            NEW.fk_rescue_id,
            actual_species,
            TG_ARGV[0];
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.validate_rescue_subtype() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: addresses; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.addresses (
    id integer NOT NULL,
    street character varying(255) NOT NULL,
    house_number character varying(10) NOT NULL,
    floor character varying(10),
    door character varying(10),
    post_code character(4) NOT NULL,
    city character varying(100) NOT NULL,
    country character(2) NOT NULL
);


ALTER TABLE public.addresses OWNER TO houseofcats;

--
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.addresses ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: adoptions; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.adoptions (
    fk_rescue_id integer NOT NULL,
    fk_customer_id integer NOT NULL,
    start_date date DEFAULT CURRENT_DATE CONSTRAINT adoptions_adoption_date_not_null NOT NULL,
    paid_price numeric(10,2),
    end_date date,
    id integer NOT NULL,
    fk_status_id integer NOT NULL,
    CONSTRAINT adoptions_check CHECK (((end_date IS NULL) OR (end_date > start_date))),
    CONSTRAINT adoptions_paid_price_check CHECK ((paid_price >= (0)::numeric))
);


ALTER TABLE public.adoptions OWNER TO houseofcats;

--
-- Name: adoptions_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.adoptions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.adoptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: blacklist; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.blacklist (
    fk_customer_id integer NOT NULL,
    created_at_date date DEFAULT CURRENT_DATE NOT NULL,
    reason text
);


ALTER TABLE public.blacklist OWNER TO houseofcats;

--
-- Name: customers; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.customers (
    id integer NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    phone_number character varying(16) NOT NULL UNIQUE,
    fk_address_id integer NOT NULL UNIQUE,
    email character varying(255) NOT NULL UNIQUE,
    birthday_date date NOT NULL,
    created_at_date date DEFAULT CURRENT_DATE NOT NULL
);


ALTER TABLE public.customers OWNER TO houseofcats;

--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.customers ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.customers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: health_visits; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.health_visits (
    id integer NOT NULL,
    fk_rescue_id integer NOT NULL,
    created_date date DEFAULT CURRENT_DATE NOT NULL,
    title character varying(255) NOT NULL,
    note text,
    updated_date date DEFAULT CURRENT_DATE NOT NULL
);


ALTER TABLE public.health_visits OWNER TO houseofcats;

--
-- Name: health_visits_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.health_visits ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.health_visits_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: health_visits_vaccines; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.health_visits_vaccines (
    fk_health_visit_id integer NOT NULL,
    fk_vaccine_id integer NOT NULL
);


ALTER TABLE public.health_visits_vaccines OWNER TO houseofcats;

--
-- Name: locations; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.locations (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    fk_address_id integer NOT NULL,
    ean_number character(13),
    cvr_number character(8) NOT NULL,
    phone_number character varying(16) NOT NULL,
    email character varying(255) NOT NULL
);


ALTER TABLE public.locations OWNER TO houseofcats;

--
-- Name: locations_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.locations ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.locations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: races; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.races (
    id integer NOT NULL,
    name character varying(255),
    fk_species_id integer NOT NULL
);


ALTER TABLE public.races OWNER TO houseofcats;

--
-- Name: races_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.races ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.races_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: rescue_bird; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.rescue_bird (
    fk_rescue_id integer NOT NULL,
    outdoor boolean
);


ALTER TABLE public.rescue_bird OWNER TO houseofcats;

--
-- Name: rescue_cat; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.rescue_cat (
    fk_rescue_id integer NOT NULL,
    chipped boolean,
    grooming boolean,
    outdoor boolean
);


ALTER TABLE public.rescue_cat OWNER TO houseofcats;

--
-- Name: rescue_dog; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.rescue_dog (
    fk_rescue_id integer NOT NULL,
    chipped boolean,
    grooming boolean,
    activity_level character varying(50),
    living_space character varying(30)
);


ALTER TABLE public.rescue_dog OWNER TO houseofcats;

--
-- Name: rescue_fish; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.rescue_fish (
    fk_rescue_id integer NOT NULL,
    outdoor boolean
);


ALTER TABLE public.rescue_fish OWNER TO houseofcats;

--
-- Name: rescue_rodent; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.rescue_rodent (
    fk_rescue_id integer NOT NULL,
    chipped boolean,
    grooming boolean,
    outdoor boolean
);


ALTER TABLE public.rescue_rodent OWNER TO houseofcats;

--
-- Name: rescues; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.rescues (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    arrival_date date DEFAULT CURRENT_DATE NOT NULL,
    sex character varying(20) NOT NULL,
    sterile boolean,
    img text,
    price numeric(10,2),
    weight numeric(10,2),
    color text NOT NULL,
    birthday_date date,
    tame boolean,
    child_friendly boolean,
    other_animals boolean,
    fk_dependant_on_other_rescue_id integer,
    fk_race_id integer NOT NULL,
    fk_location_id integer NOT NULL,
    notes text,
    CONSTRAINT rescues_check CHECK ((fk_dependant_on_other_rescue_id <> id))
);


ALTER TABLE public.rescues OWNER TO houseofcats;

--
-- Name: rescues_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.rescues ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rescues_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    "position" character varying(255) NOT NULL
);


ALTER TABLE public.roles OWNER TO houseofcats;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.roles ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: species; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.species (
    id integer NOT NULL,
    name character varying(255) NOT NULL
);


ALTER TABLE public.species OWNER TO houseofcats;

--
-- Name: species_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.species ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.species_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: staff; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.staff (
    id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    phone_number character varying(16),
    fk_role_id integer NOT NULL,
    fk_location_id integer NOT NULL,
    email character varying(255) NOT NULL,
    img text
);


ALTER TABLE public.staff OWNER TO houseofcats;

--
-- Name: staff_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.staff ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.staff_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: staff_locations; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.staff_locations (
    fk_staff_id integer NOT NULL,
    fk_locations_id integer NOT NULL
);


ALTER TABLE public.staff_locations OWNER TO houseofcats;

--
-- Name: staff_roles; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.staff_roles (
    fk_staff_id integer NOT NULL,
    fk_role_id integer NOT NULL,
    salary numeric(10,2) NOT NULL,
    employed_date date DEFAULT CURRENT_DATE NOT NULL,
    employment_end_date date,
    CONSTRAINT staff_roles_check CHECK (((employment_end_date IS NULL) OR (employment_end_date >= employed_date))),
    CONSTRAINT staff_roles_salary_check CHECK ((salary >= (0)::numeric))
);


ALTER TABLE public.staff_roles OWNER TO houseofcats;

--
-- Name: statuses; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.statuses (
    id integer NOT NULL,
    title character varying(50) NOT NULL
);


ALTER TABLE public.statuses OWNER TO houseofcats;

--
-- Name: statuses_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.statuses ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.statuses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vaccines; Type: TABLE; Schema: public; Owner: houseofcats
--

CREATE TABLE public.vaccines (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    made_for_fk_species integer NOT NULL
);


ALTER TABLE public.vaccines OWNER TO houseofcats;

--
-- Name: vaccines_id_seq; Type: SEQUENCE; Schema: public; Owner: houseofcats
--

ALTER TABLE public.vaccines ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.vaccines_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: addresses; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (1, 'Potevænget', '11', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (2, 'Fjerstien', '12', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (3, 'Snudevej', '13', NULL, NULL, '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (4, 'Kløvergangen', '14', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (5, 'Halehaven', '15', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (6, 'Skovpottevej', '16', '2', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (7, 'Solstrålevænget', '17', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (8, 'Måneengen', '18', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (9, 'Dyrevennevej', '19', '2', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (10, 'Engpotevej', '20', 'st', 'mf', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (11, 'Lille Fjervej', '21', '3', 'tv', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (12, 'Sivstien', '22', '2', 'tv', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (13, 'Birkepotevej', '23', '1', 'mf', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (14, 'Havestjernevej', '24', 'st', 'th', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (15, 'Foderstien', '25', 'st', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (16, 'Lærkeengen', '26', 'st', 'th', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (17, 'Kattemyntevej', '27', '1', 'th', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (18, 'Solsikkestien', '28', '2', 'th', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (19, 'Grønne Poter', '29', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (20, 'Havpotevej', '30', 'st', 'tv', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (21, 'Potevænget', '31', '2', 'th', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (22, 'Fjerstien', '32', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (23, 'Snudevej', '33', '3', 'th', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (24, 'Kløvergangen', '34', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (25, 'Halehaven', '35', NULL, NULL, '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (26, 'Skovpottevej', '36', '3', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (27, 'Solstrålevænget', '37', '3', 'tv', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (28, 'Måneengen', '38', '3', 'th', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (29, 'Dyrevennevej', '39', '1', 'th', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (30, 'Engpotevej', '40', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (31, 'Lille Fjervej', '41', '2', 'tv', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (32, 'Sivstien', '42', '3', 'th', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (33, 'Birkepotevej', '43', '1', 'th', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (34, 'Havestjernevej', '44', 'st', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (35, 'Foderstien', '45', '2', 'mf', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (36, 'Lærkeengen', '46', '2', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (37, 'Kattemyntevej', '47', '2', 'tv', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (38, 'Solsikkestien', '48', 'st', 'tv', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (39, 'Grønne Poter', '49', '1', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (40, 'Havpotevej', '50', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (41, 'Potevænget', '51', '3', 'mf', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (42, 'Fjerstien', '52', 'st', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (43, 'Snudevej', '53', '3', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (44, 'Kløvergangen', '54', '1', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (45, 'Halehaven', '55', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (46, 'Skovpottevej', '56', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (47, 'Solstrålevænget', '57', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (48, 'Måneengen', '58', '3', 'tv', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (49, 'Dyrevennevej', '59', '1', 'tv', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (50, 'Engpotevej', '60', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (51, 'Lille Fjervej', '61', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (52, 'Sivstien', '62', '1', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (53, 'Birkepotevej', '63', '1', 'tv', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (54, 'Havestjernevej', '64', '3', 'tv', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (55, 'Foderstien', '65', 'st', 'th', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (56, 'Lærkeengen', '66', '2', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (57, 'Kattemyntevej', '67', 'st', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (58, 'Solsikkestien', '68', 'st', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (59, 'Grønne Poter', '69', '3', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (60, 'Havpotevej', '70', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (61, 'Potevænget', '71', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (62, 'Fjerstien', '72', '3', 'tv', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (63, 'Snudevej', '73', '2', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (64, 'Kløvergangen', '74', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (65, 'Halehaven', '75', '2', 'tv', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (66, 'Skovpottevej', '76', '3', 'th', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (67, 'Solstrålevænget', '77', '3', 'th', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (68, 'Måneengen', '78', 'st', 'th', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (69, 'Dyrevennevej', '79', '1', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (70, 'Engpotevej', '80', 'st', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (71, 'Lille Fjervej', '81', '1', 'mf', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (72, 'Sivstien', '82', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (73, 'Birkepotevej', '83', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (74, 'Havestjernevej', '84', '2', 'th', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (75, 'Foderstien', '85', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (76, 'Lærkeengen', '86', 'st', 'mf', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (77, 'Kattemyntevej', '87', '3', 'tv', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (78, 'Solsikkestien', '88', '1', 'th', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (79, 'Grønne Poter', '89', '2', 'mf', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (80, 'Havpotevej', '90', 'st', 'th', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (81, 'Potevænget', '91', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (82, 'Fjerstien', '92', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (83, 'Snudevej', '93', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (84, 'Kløvergangen', '94', '1', 'mf', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (85, 'Halehaven', '95', 'st', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (86, 'Skovpottevej', '96', NULL, NULL, '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (87, 'Solstrålevænget', '97', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (88, 'Måneengen', '98', 'st', 'mf', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (89, 'Dyrevennevej', '99', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (90, 'Engpotevej', '100', NULL, NULL, '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (91, 'Lille Fjervej', '101', '3', 'th', '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (92, 'Sivstien', '102', '2', 'th', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (93, 'Birkepotevej', '103', '2', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (94, 'Havestjernevej', '104', 'st', 'mf', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (95, 'Foderstien', '105', '2', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (96, 'Lærkeengen', '106', NULL, NULL, '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (97, 'Kattemyntevej', '107', '1', 'tv', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (98, 'Skovpottevej', '16', '2', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (99, 'Dyrevennevej', '19', '2', 'mf', '4000', 'Roskilde', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (100, 'Sivstien', '22', '2', 'tv', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (101, 'Foderstien', '25', 'st', 'mf', '3400', 'Hillerød', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (102, 'Solsikkestien', '28', '2', 'th', '2100', 'København', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (103, 'Potevænget', '31', '2', 'th', '3000', 'Helsingør', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (104, 'Kløvergangen', '34', NULL, NULL, '4600', 'Køge', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (105, 'Solstrålevænget', '37', '3', 'tv', '4600', 'Køge', 'DK');


--
-- Data for Name: adoptions; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (1, 88, '2025-11-08', NULL, '2025-11-20', 1, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (98, 46, '2026-03-25', NULL, '2026-03-28', 2, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (3, 30, '2024-05-12', 0.00, '2024-05-13', 6, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (4, 32, '2025-12-21', NULL, '2025-12-30', 7, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (4, 32, '2025-12-30', 1250.00, '2026-02-03', 8, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (4, 32, '2026-02-03', 0.00, '2026-02-04', 9, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (5, 87, '2025-12-08', NULL, '2025-12-12', 10, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (5, 87, '2025-12-12', 800.00, NULL, 11, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (6, 5, '2025-08-26', NULL, '2025-09-04', 12, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (6, 5, '2025-09-04', 800.00, NULL, 13, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (7, 34, '2024-06-26', NULL, '2024-07-02', 14, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (8, 6, '2024-02-19', NULL, '2024-02-27', 15, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (8, 6, '2024-02-27', 1250.00, '2024-03-29', 16, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (8, 6, '2024-03-29', 0.00, '2024-03-30', 17, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (9, 58, '2026-01-26', NULL, '2026-01-30', 18, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (9, 58, '2026-01-30', 800.00, NULL, 19, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (14, 75, '2026-06-14', NULL, '2026-06-20', 31, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (14, 75, '2026-06-20', 1100.00, NULL, 32, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (15, 76, '2026-04-11', NULL, '2026-04-23', 33, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (16, 85, '2024-01-31', NULL, NULL, 34, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (18, 21, '2026-01-05', NULL, '2026-01-11', 37, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (18, 21, '2026-01-11', 950.00, NULL, 38, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (23, 69, '2026-06-30', NULL, '2026-07-08', 54, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (23, 69, '2026-07-08', 950.00, '2026-08-11', 55, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (23, 69, '2026-08-11', 0.00, '2026-08-12', 56, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (25, 73, '2025-08-02', NULL, '2025-08-06', 59, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (25, 73, '2025-08-06', 800.00, '2025-09-05', 60, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (25, 73, '2025-09-05', 0.00, '2025-09-06', 61, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (26, 19, '2024-10-18', NULL, '2024-10-26', 62, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (26, 19, '2024-10-26', 1100.00, '2024-11-18', 63, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (26, 19, '2024-11-18', 0.00, '2024-11-19', 64, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (28, 35, '2024-09-10', NULL, '2024-09-13', 70, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (28, 35, '2024-09-13', 950.00, '2024-09-27', 71, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (28, 35, '2024-09-27', 0.00, '2024-10-11', 72, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (28, 33, '2024-10-11', NULL, '2024-10-14', 73, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (28, 33, '2024-10-14', 950.00, NULL, 74, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (32, 23, '2025-03-28', NULL, '2025-04-03', 86, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (33, 71, '2025-01-09', NULL, NULL, 87, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (34, 65, '2025-08-03', NULL, '2025-08-08', 88, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (34, 65, '2025-08-08', 800.00, '2025-09-08', 89, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (34, 65, '2025-09-08', 0.00, '2025-09-09', 90, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (35, 64, '2025-02-19', NULL, '2025-02-24', 91, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (39, 5, '2025-11-28', NULL, NULL, 101, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (40, 62, '2026-02-25', NULL, '2026-03-01', 102, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (40, 62, '2026-03-01', 1250.00, NULL, 103, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (43, 89, '2025-05-16', NULL, '2025-05-23', 106, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (43, 89, '2025-05-23', 800.00, NULL, 107, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (47, 67, '2026-05-07', NULL, NULL, 114, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (49, 54, '2024-05-21', NULL, '2024-05-30', 118, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (49, 54, '2024-05-30', 1100.00, '2024-06-16', 119, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (49, 54, '2024-06-16', 0.00, '2024-06-27', 120, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (49, 2, '2024-06-27', NULL, '2024-07-01', 121, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (49, 2, '2024-07-01', 1100.00, NULL, 122, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (51, 34, '2025-07-20', NULL, '2025-07-24', 124, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (51, 34, '2025-07-24', 950.00, NULL, 125, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (54, 24, '2026-05-16', NULL, '2026-05-25', 128, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (54, 24, '2026-05-25', 1100.00, NULL, 129, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (55, 45, '2025-11-27', NULL, '2025-12-03', 130, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (55, 45, '2025-12-03', 950.00, '2025-12-26', 131, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (55, 45, '2025-12-26', 0.00, '2026-01-08', 132, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (55, 88, '2026-01-08', NULL, '2026-01-15', 133, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (55, 88, '2026-01-15', 950.00, NULL, 134, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (57, 33, '2024-12-17', NULL, '2024-12-24', 138, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (57, 33, '2024-12-24', 950.00, '2025-01-28', 139, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (57, 33, '2025-01-28', 0.00, '2025-01-29', 140, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (58, 46, '2025-08-19', NULL, '2025-08-27', 141, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (58, 46, '2025-08-27', 800.00, NULL, 142, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (59, 65, '2025-06-01', NULL, '2025-06-10', 143, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (60, 17, '2025-03-18', NULL, '2025-03-22', 144, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (60, 17, '2025-03-22', 800.00, '2025-04-24', 145, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (60, 17, '2025-04-24', 0.00, '2025-04-25', 146, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (61, 78, '2024-12-24', NULL, '2025-01-01', 147, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (61, 78, '2025-01-01', 800.00, '2025-01-29', 148, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (61, 78, '2025-01-29', 0.00, '2025-02-12', 149, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (61, 56, '2025-02-12', NULL, '2025-02-17', 150, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (61, 56, '2025-02-17', 800.00, NULL, 151, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (62, 6, '2024-03-19', NULL, NULL, 152, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (63, 65, '2025-12-29', NULL, '2026-01-04', 153, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (63, 65, '2026-01-04', 950.00, NULL, 154, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (65, 62, '2025-12-18', NULL, '2025-12-25', 158, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (65, 62, '2025-12-25', 950.00, NULL, 159, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (66, 69, '2026-03-25', NULL, '2026-03-31', 160, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (66, 69, '2026-03-31', 950.00, NULL, 161, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (67, 5, '2024-07-03', NULL, '2024-07-11', 162, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (67, 5, '2024-07-11', 800.00, '2024-07-28', 163, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (67, 5, '2024-07-28', 0.00, '2024-07-29', 164, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (71, 68, '2026-06-21', NULL, '2026-06-30', 171, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (71, 68, '2026-06-30', 650.00, '2026-07-31', 172, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (71, 68, '2026-07-31', 0.00, '2026-08-01', 173, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (72, 56, '2024-05-25', NULL, '2024-06-03', 174, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (72, 56, '2024-06-03', 950.00, NULL, 175, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (73, 11, '2024-02-29', NULL, '2024-03-09', 176, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (73, 11, '2024-03-09', 950.00, '2024-03-28', 177, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (73, 11, '2024-03-28', 0.00, '2024-04-06', 178, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (73, 75, '2024-04-06', NULL, '2024-04-10', 179, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (73, 75, '2024-04-10', 950.00, NULL, 180, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (74, 36, '2024-02-12', NULL, '2024-02-17', 181, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (74, 36, '2024-02-17', 650.00, NULL, 182, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (76, 8, '2025-09-21', NULL, NULL, 185, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (77, 63, '2025-07-29', NULL, '2025-08-04', 186, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (77, 63, '2025-08-04', 650.00, NULL, 187, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (78, 28, '2024-03-21', NULL, '2024-03-26', 188, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (78, 28, '2024-03-26', 1100.00, '2024-04-28', 189, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (78, 28, '2024-04-28', 0.00, '2024-04-29', 190, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (79, 88, '2024-02-09', NULL, '2024-02-12', 191, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (79, 88, '2024-02-12', 1100.00, '2024-02-26', 192, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (79, 88, '2024-02-26', 0.00, '2024-02-27', 193, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (80, 16, '2025-07-21', NULL, '2025-07-30', 194, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (80, 16, '2025-07-30', 800.00, NULL, 195, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (84, 84, '2026-04-08', NULL, '2026-04-12', 204, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (84, 84, '2026-04-12', 650.00, NULL, 205, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (86, 53, '2024-12-31', NULL, '2025-01-05', 207, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (86, 53, '2025-01-05', 950.00, '2025-01-25', 208, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (86, 53, '2025-01-25', 0.00, '2025-01-26', 209, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (87, 28, '2024-05-10', NULL, '2024-05-16', 210, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (87, 28, '2024-05-16', 950.00, '2024-06-09', 211, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (87, 28, '2024-06-09', 0.00, '2024-06-10', 212, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (89, 87, '2024-03-03', NULL, NULL, 215, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (92, 73, '2025-08-20', NULL, '2025-08-26', 221, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (92, 73, '2025-08-26', 950.00, '2025-09-07', 222, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (92, 73, '2025-09-07', 0.00, '2025-09-08', 223, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (93, 5, '2026-04-14', NULL, '2026-04-22', 224, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (93, 5, '2026-04-22', 1250.00, NULL, 225, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (94, 44, '2025-05-04', NULL, '2025-05-07', 226, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (94, 44, '2025-05-07', 650.00, '2025-06-01', 227, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (94, 44, '2025-06-01', 0.00, '2025-06-02', 228, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (95, 39, '2024-12-17', NULL, '2024-12-21', 229, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (95, 39, '2024-12-21', 1100.00, NULL, 230, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (98, 54, '2025-02-10', NULL, '2025-02-17', 235, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (98, 54, '2025-02-17', 800.00, NULL, 236, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (103, 71, '2024-03-26', NULL, '2024-03-29', 242, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (103, 71, '2024-03-29', 1250.00, NULL, 243, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (105, 28, '2026-04-03', NULL, '2026-04-12', 245, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (105, 28, '2026-04-12', 650.00, '2026-04-23', 246, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (105, 28, '2026-04-23', 0.00, '2026-04-24', 247, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (107, 52, '2024-05-04', NULL, '2024-05-11', 253, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (107, 52, '2024-05-11', 800.00, '2024-05-21', 254, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (107, 52, '2024-05-21', 0.00, '2024-05-28', 255, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (107, 25, '2024-05-28', NULL, '2024-06-01', 256, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (107, 25, '2024-06-01', 800.00, NULL, 257, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (110, 31, '2025-03-05', NULL, '2025-03-09', 263, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (110, 31, '2025-03-09', 800.00, '2025-03-26', 264, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (110, 31, '2025-03-26', 0.00, '2025-04-09', 265, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (110, 79, '2025-04-09', NULL, '2025-04-14', 266, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (110, 79, '2025-04-14', 800.00, NULL, 267, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (113, 77, '2026-03-27', NULL, NULL, 271, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (115, 3, '2024-05-21', NULL, '2024-05-25', 274, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (115, 3, '2024-05-25', 650.00, '2024-06-09', 275, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (115, 3, '2024-06-09', 0.00, '2024-06-10', 276, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (118, 81, '2025-09-15', NULL, '2025-09-20', 283, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (118, 81, '2025-09-20', 800.00, '2025-10-16', 284, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (118, 81, '2025-10-16', 0.00, '2025-10-17', 285, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (119, 51, '2024-02-16', NULL, '2024-02-23', 286, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (119, 51, '2024-02-23', 1250.00, '2024-03-13', 287, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (119, 51, '2024-03-13', 0.00, '2024-03-14', 288, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (126, 48, '2025-03-07', NULL, '2025-03-12', 301, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (126, 48, '2025-03-12', 800.00, '2025-04-06', 302, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (126, 48, '2025-04-06', 0.00, '2025-04-13', 303, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (126, 28, '2025-04-13', NULL, '2025-04-19', 304, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (126, 28, '2025-04-19', 800.00, NULL, 305, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (130, 53, '2024-12-11', NULL, '2024-12-14', 310, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (130, 53, '2024-12-14', 950.00, NULL, 311, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (135, 30, '2025-06-06', NULL, NULL, 318, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (137, 90, '2024-08-14', NULL, '2024-08-19', 322, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (137, 90, '2024-08-19', 1100.00, NULL, 323, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (138, 12, '2024-12-29', NULL, '2025-01-06', 324, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (138, 12, '2025-01-06', 1250.00, '2025-02-03', 325, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (138, 12, '2025-02-03', 0.00, '2025-02-04', 326, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (139, 21, '2026-04-04', NULL, '2026-04-13', 327, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (139, 21, '2026-04-13', 650.00, '2026-05-02', 328, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (139, 21, '2026-05-02', 0.00, '2026-05-16', 329, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (139, 43, '2026-05-16', NULL, '2026-05-21', 330, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (139, 43, '2026-05-21', 650.00, NULL, 331, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (140, 5, '2024-05-24', NULL, NULL, 332, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (142, 85, '2026-06-25', NULL, '2026-06-30', 335, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (142, 85, '2026-06-30', 650.00, '2026-07-30', 336, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (142, 85, '2026-07-30', 0.00, '2026-08-10', 337, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (142, 62, '2026-08-10', NULL, '2026-08-14', 338, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (142, 62, '2026-08-14', 650.00, NULL, 339, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (143, 58, '2026-04-05', NULL, '2026-04-19', 340, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (144, 77, '2025-11-05', NULL, '2025-11-08', 341, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (144, 77, '2025-11-08', 1100.00, NULL, 342, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (147, 81, '2025-03-04', NULL, NULL, 346, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (153, 50, '2026-07-24', NULL, '2026-08-01', 357, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (153, 50, '2026-08-01', 950.00, '2026-08-14', 358, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (153, 50, '2026-08-14', 0.00, '2026-08-28', 359, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (153, 10, '2026-08-28', NULL, '2026-08-31', 360, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (153, 10, '2026-08-31', 950.00, NULL, 361, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (155, 80, '2025-10-10', NULL, '2025-10-15', 364, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (155, 80, '2025-10-15', 950.00, NULL, 365, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (156, 10, '2024-04-11', NULL, '2024-04-20', 366, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (156, 10, '2024-04-20', 800.00, NULL, 367, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (157, 42, '2026-07-19', NULL, '2026-07-22', 368, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (157, 42, '2026-07-22', 1100.00, '2026-08-19', 369, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (157, 42, '2026-08-19', 0.00, '2026-09-02', 370, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (157, 8, '2026-09-02', NULL, '2026-09-07', 371, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (157, 8, '2026-09-07', 1100.00, NULL, 372, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (158, 29, '2025-01-19', NULL, '2025-01-31', 373, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (163, 17, '2024-08-28', NULL, '2024-09-05', 388, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (163, 17, '2024-09-05', 1200.00, NULL, 389, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (166, 87, '2024-12-26', NULL, '2024-12-31', 397, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (166, 87, '2024-12-31', 1200.00, '2025-01-23', 398, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (166, 87, '2025-01-23', 0.00, '2025-01-29', 399, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (166, 35, '2025-01-29', NULL, '2025-02-01', 400, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (166, 35, '2025-02-01', 1200.00, NULL, 401, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (169, 74, '2026-01-07', NULL, '2026-01-10', 409, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (170, 39, '2025-03-04', NULL, '2025-03-09', 410, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (170, 39, '2025-03-09', 1200.00, NULL, 411, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (174, 68, '2026-05-17', NULL, '2026-05-23', 422, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (174, 68, '2026-05-23', 1200.00, NULL, 423, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (175, 38, '2026-03-10', NULL, '2026-03-13', 424, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (175, 38, '2026-03-13', 2200.00, NULL, 425, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (178, 6, '2025-05-31', NULL, '2025-06-03', 432, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (178, 6, '2025-06-03', 2500.00, '2025-06-23', 433, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (178, 6, '2025-06-23', 0.00, '2025-06-24', 434, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (179, 39, '2025-01-24', NULL, '2025-01-27', 435, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (179, 39, '2025-01-27', 1200.00, '2025-02-14', 436, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (179, 39, '2025-02-14', 0.00, '2025-02-15', 437, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (180, 70, '2024-03-15', NULL, '2024-03-21', 438, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (180, 70, '2024-03-21', 1800.00, '2024-04-09', 439, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (180, 70, '2024-04-09', 0.00, '2024-04-10', 440, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (181, 50, '2025-07-11', NULL, '2025-07-16', 441, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (181, 50, '2025-07-16', 1800.00, '2025-08-19', 442, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (181, 50, '2025-08-19', 0.00, '2025-08-20', 443, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (183, 71, '2024-08-03', NULL, '2024-08-09', 445, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (183, 71, '2024-08-09', 2500.00, NULL, 446, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (184, 11, '2026-06-26', NULL, '2026-07-05', 447, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (184, 11, '2026-07-05', 2500.00, NULL, 448, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (188, 41, '2024-04-02', NULL, NULL, 454, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (189, 73, '2024-11-23', NULL, '2024-12-08', 455, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (190, 9, '2026-02-02', NULL, '2026-02-05', 456, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (190, 9, '2026-02-05', 2200.00, NULL, 457, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (191, 18, '2025-10-01', NULL, '2025-10-05', 458, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (191, 18, '2025-10-05', 2200.00, NULL, 459, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (192, 52, '2025-09-22', NULL, NULL, 460, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (195, 49, '2025-12-16', NULL, '2025-12-21', 467, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (195, 49, '2025-12-21', 1500.00, '2026-01-07', 468, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (195, 49, '2026-01-07', 0.00, '2026-01-08', 469, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (197, 18, '2025-11-21', NULL, '2025-11-28', 472, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (197, 18, '2025-11-28', 2500.00, NULL, 473, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (199, 76, '2025-06-06', NULL, '2025-06-18', 476, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (201, 29, '2025-12-16', NULL, NULL, 480, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (212, 48, '2026-02-18', NULL, '2026-02-22', 494, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (212, 48, '2026-02-22', 2200.00, NULL, 495, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (214, 12, '2025-07-12', NULL, NULL, 497, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (218, 38, '2026-04-02', NULL, '2026-04-08', 507, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (218, 38, '2026-04-08', 1200.00, '2026-04-23', 508, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (218, 38, '2026-04-23', 0.00, '2026-05-05', 509, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (218, 49, '2026-05-05', NULL, '2026-05-08', 510, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (218, 49, '2026-05-08', 1200.00, NULL, 511, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (219, 11, '2026-05-11', NULL, NULL, 512, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (224, 16, '2024-10-15', NULL, '2024-10-24', 523, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (225, 72, '2026-01-19', NULL, '2026-01-22', 524, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (226, 59, '2024-12-18', NULL, '2024-12-27', 525, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (226, 59, '2024-12-27', 1500.00, '2025-01-26', 526, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (226, 59, '2025-01-26', 0.00, '2025-02-02', 527, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (226, 76, '2025-02-02', NULL, '2025-02-10', 528, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (226, 76, '2025-02-10', 1500.00, NULL, 529, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (229, 63, '2024-09-28', NULL, '2024-10-07', 534, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (229, 63, '2024-10-07', 2200.00, '2024-10-30', 535, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (229, 63, '2024-10-30', 0.00, '2024-10-31', 536, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (231, 85, '2025-04-14', NULL, NULL, 540, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (232, 31, '2024-04-06', NULL, '2024-04-09', 541, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (232, 31, '2024-04-09', 1500.00, '2024-04-19', 542, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (232, 31, '2024-04-19', 0.00, '2024-04-29', 543, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (232, 86, '2024-04-29', NULL, '2024-05-06', 544, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (232, 86, '2024-05-06', 1500.00, NULL, 545, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (234, 61, '2024-12-25', NULL, NULL, 551, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (236, 39, '2024-05-16', NULL, '2024-05-24', 554, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (236, 39, '2024-05-24', 1800.00, '2024-06-17', 555, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (236, 39, '2024-06-17', 0.00, '2024-07-01', 556, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (236, 28, '2024-07-01', NULL, '2024-07-05', 557, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (236, 28, '2024-07-05', 1800.00, NULL, 558, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (238, 80, '2026-06-21', NULL, '2026-06-26', 564, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (238, 80, '2026-06-26', 1200.00, NULL, 565, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (241, 57, '2024-08-09', NULL, '2024-08-14', 571, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (241, 57, '2024-08-14', 1800.00, '2024-09-14', 572, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (241, 57, '2024-09-14', 0.00, '2024-09-22', 573, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (241, 45, '2024-09-22', NULL, '2024-09-27', 574, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (241, 45, '2024-09-27', 1800.00, NULL, 575, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (243, 35, '2024-08-02', NULL, NULL, 579, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (244, 71, '2026-03-30', NULL, '2026-04-02', 580, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (244, 71, '2026-04-02', 1500.00, NULL, 581, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (245, 83, '2024-08-14', NULL, '2024-08-22', 582, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (245, 83, '2024-08-22', 1200.00, '2024-09-07', 583, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (245, 83, '2024-09-07', 0.00, '2024-09-08', 584, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (246, 37, '2025-09-07', NULL, '2025-09-10', 585, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (246, 37, '2025-09-10', 1500.00, NULL, 586, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (247, 4, '2025-07-27', NULL, NULL, 587, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (249, 43, '2025-09-19', NULL, '2025-09-22', 589, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (249, 43, '2025-09-22', 1500.00, NULL, 590, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (250, 57, '2026-03-01', NULL, '2026-03-08', 591, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (250, 57, '2026-03-08', 1500.00, NULL, 592, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (251, 71, '2026-01-13', NULL, '2026-01-21', 593, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (251, 71, '2026-01-21', 1500.00, NULL, 594, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (252, 41, '2024-10-16', NULL, '2024-10-20', 595, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (252, 41, '2024-10-20', 2500.00, NULL, 596, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (253, 85, '2024-05-29', NULL, NULL, 597, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (255, 91, '2025-10-10', NULL, '2025-10-18', 600, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (255, 91, '2025-10-18', 2200.00, NULL, 601, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (256, 87, '2026-06-30', NULL, '2026-07-03', 602, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (256, 87, '2026-07-03', 1200.00, '2026-07-19', 603, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (256, 87, '2026-07-19', 0.00, '2026-08-01', 604, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (256, 5, '2026-08-01', NULL, '2026-08-07', 605, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (256, 5, '2026-08-07', 1200.00, NULL, 606, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (257, 26, '2024-12-19', NULL, NULL, 607, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (258, 68, '2026-04-23', NULL, NULL, 608, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (259, 63, '2025-01-26', NULL, '2025-01-30', 609, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (259, 63, '2025-01-30', 2200.00, '2025-03-04', 610, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (259, 63, '2025-03-04', 0.00, '2025-03-17', 611, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (259, 47, '2025-03-17', NULL, '2025-03-23', 612, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (259, 47, '2025-03-23', 2200.00, NULL, 613, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (265, 1, '2026-07-29', NULL, '2026-08-02', 627, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (265, 1, '2026-08-02', 1200.00, '2026-08-24', 628, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (265, 1, '2026-08-24', 0.00, '2026-08-25', 629, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (267, 27, '2024-06-24', NULL, '2024-07-07', 633, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (270, 21, '2026-05-09', NULL, '2026-05-21', 640, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (271, 24, '2024-03-30', NULL, '2024-04-03', 641, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (271, 24, '2024-04-03', 2500.00, NULL, 642, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (272, 22, '2025-05-30', NULL, '2025-06-04', 643, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (272, 22, '2025-06-04', 1200.00, '2025-07-08', 644, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (272, 22, '2025-07-08', 0.00, '2025-07-09', 645, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (273, 66, '2025-07-17', NULL, '2025-07-21', 646, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (273, 66, '2025-07-21', 2500.00, '2025-08-05', 647, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (273, 66, '2025-08-05', 0.00, '2025-08-10', 648, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (273, 87, '2025-08-10', NULL, '2025-08-17', 649, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (273, 87, '2025-08-17', 2500.00, NULL, 650, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (274, 13, '2025-11-29', NULL, '2025-12-04', 651, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (274, 13, '2025-12-04', 2500.00, '2025-12-19', 652, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (274, 13, '2025-12-19', 0.00, '2025-12-27', 653, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (274, 5, '2025-12-27', NULL, '2025-12-31', 654, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (274, 5, '2025-12-31', 2500.00, NULL, 655, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (277, 7, '2026-07-19', NULL, '2026-07-28', 659, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (279, 14, '2024-09-12', NULL, '2024-09-18', 661, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (279, 14, '2024-09-18', 1500.00, '2024-10-07', 662, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (279, 14, '2024-10-07', 0.00, '2024-10-08', 663, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (280, 46, '2026-01-04', NULL, '2026-01-10', 664, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (280, 46, '2026-01-10', 2200.00, '2026-01-23', 665, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (280, 46, '2026-01-23', 0.00, '2026-01-24', 666, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (281, 46, '2025-05-01', NULL, '2025-05-07', 667, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (281, 46, '2025-05-07', 2500.00, '2025-05-21', 668, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (281, 46, '2025-05-21', 0.00, '2025-05-22', 669, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (282, 27, '2024-08-25', NULL, '2024-08-30', 670, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (282, 27, '2024-08-30', 1800.00, NULL, 671, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (285, 3, '2025-01-01', NULL, NULL, 680, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (286, 89, '2024-01-31', NULL, '2024-02-08', 681, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (286, 89, '2024-02-08', 2200.00, NULL, 682, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (288, 77, '2024-04-11', NULL, NULL, 685, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (290, 70, '2024-03-31', NULL, '2024-04-03', 688, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (290, 70, '2024-04-03', 2500.00, NULL, 689, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (291, 39, '2025-03-02', NULL, '2025-03-06', 690, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (291, 39, '2025-03-06', 2200.00, '2025-03-30', 691, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (291, 39, '2025-03-30', 0.00, '2025-04-11', 692, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (291, 12, '2025-04-11', NULL, '2025-04-16', 693, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (291, 12, '2025-04-16', 2200.00, NULL, 694, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (292, 60, '2024-09-28', NULL, NULL, 695, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (295, 64, '2024-08-06', NULL, '2024-08-11', 699, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (295, 64, '2024-08-11', 1500.00, NULL, 700, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (299, 9, '2024-05-01', NULL, '2024-05-07', 710, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (299, 9, '2024-05-07', 1500.00, NULL, 711, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (303, 91, '2026-05-01', NULL, NULL, 718, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (304, 54, '2024-06-07', NULL, NULL, 719, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (305, 9, '2025-01-08', NULL, '2025-01-11', 720, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (305, 9, '2025-01-11', 100.00, '2025-01-30', 721, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (305, 9, '2025-01-30', 0.00, '2025-01-31', 722, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (306, 57, '2024-12-19', NULL, NULL, 723, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (307, 23, '2024-06-29', NULL, '2024-07-06', 724, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (307, 23, '2024-07-06', 150.00, '2024-08-06', 725, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (307, 23, '2024-08-06', 0.00, '2024-08-07', 726, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (310, 33, '2026-03-15', NULL, '2026-03-24', 734, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (310, 33, '2026-03-24', 250.00, '2026-04-09', 735, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (310, 33, '2026-04-09', 0.00, '2026-04-17', 736, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (310, 11, '2026-04-17', NULL, '2026-04-22', 737, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (310, 11, '2026-04-22', 250.00, NULL, 738, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (311, 25, '2025-12-11', NULL, NULL, 739, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (313, 45, '2024-06-09', NULL, '2024-06-18', 741, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (313, 45, '2024-06-18', 100.00, '2024-07-21', 742, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (313, 45, '2024-07-21', 0.00, '2024-07-22', 743, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (314, 80, '2024-02-15', NULL, '2024-02-18', 744, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (314, 80, '2024-02-18', 150.00, '2024-03-22', 745, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (314, 80, '2024-03-22', 0.00, '2024-03-23', 746, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (315, 13, '2024-03-03', NULL, '2024-03-08', 747, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (315, 13, '2024-03-08', 200.00, '2024-03-30', 748, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (315, 13, '2024-03-30', 0.00, '2024-03-31', 749, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (317, 13, '2024-06-26', NULL, '2024-07-06', 751, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (318, 18, '2025-03-14', NULL, '2025-03-17', 752, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (318, 18, '2025-03-17', 100.00, NULL, 753, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (319, 19, '2026-06-13', NULL, '2026-06-22', 754, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (319, 19, '2026-06-22', 200.00, '2026-07-02', 755, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (319, 19, '2026-07-02', 0.00, '2026-07-08', 756, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (319, 40, '2026-07-08', NULL, '2026-07-14', 757, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (319, 40, '2026-07-14', 200.00, NULL, 758, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (322, 33, '2026-05-29', NULL, '2026-06-01', 762, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (322, 33, '2026-06-01', 200.00, NULL, 763, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (324, 82, '2024-08-24', NULL, NULL, 765, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (325, 85, '2024-05-22', NULL, '2024-06-04', 766, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (331, 31, '2025-08-14', NULL, '2025-08-17', 777, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (331, 31, '2025-08-17', 250.00, '2025-08-28', 778, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (331, 31, '2025-08-28', 0.00, '2025-09-07', 779, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (331, 41, '2025-09-07', NULL, '2025-09-15', 780, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (331, 41, '2025-09-15', 250.00, NULL, 781, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (332, 49, '2024-08-15', NULL, '2024-08-21', 782, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (332, 49, '2024-08-21', 250.00, '2024-09-16', 783, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (332, 49, '2024-09-16', 0.00, '2024-09-27', 784, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (332, 20, '2024-09-27', NULL, '2024-10-01', 785, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (332, 20, '2024-10-01', 250.00, NULL, 786, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (333, 87, '2025-01-31', NULL, NULL, 787, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (334, 15, '2025-03-24', NULL, '2025-03-29', 788, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (334, 15, '2025-03-29', 100.00, '2025-05-03', 789, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (334, 15, '2025-05-03', 0.00, '2025-05-13', 790, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (334, 40, '2025-05-13', NULL, '2025-05-16', 791, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (334, 40, '2025-05-16', 100.00, NULL, 792, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (335, 5, '2025-03-30', NULL, '2025-04-06', 793, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (335, 5, '2025-04-06', 150.00, NULL, 794, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (337, 11, '2026-07-16', NULL, '2026-07-21', 796, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (337, 11, '2026-07-21', 300.00, NULL, 797, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (338, 58, '2026-05-29', NULL, '2026-06-03', 798, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (338, 58, '2026-06-03', 200.00, NULL, 799, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (342, 6, '2024-09-04', NULL, '2024-09-07', 807, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (342, 6, '2024-09-07', 300.00, NULL, 808, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (344, 42, '2024-03-04', NULL, '2024-03-08', 810, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (344, 42, '2024-03-08', 100.00, NULL, 811, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (348, 29, '2026-02-26', NULL, '2026-03-07', 827, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (348, 29, '2026-03-07', 100.00, NULL, 828, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (354, 58, '2026-03-08', NULL, '2026-03-12', 841, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (354, 58, '2026-03-12', 100.00, '2026-04-01', 842, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (354, 58, '2026-04-01', 0.00, '2026-04-07', 843, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (354, 69, '2026-04-07', NULL, '2026-04-12', 844, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (354, 69, '2026-04-12', 100.00, NULL, 845, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (356, 4, '2024-07-10', NULL, '2024-07-14', 848, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (356, 4, '2024-07-14', 250.00, '2024-08-08', 849, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (356, 4, '2024-08-08', 0.00, '2024-08-09', 850, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (358, 72, '2024-08-24', NULL, '2024-08-30', 852, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (358, 72, '2024-08-30', 100.00, NULL, 853, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (360, 38, '2026-06-03', NULL, '2026-06-09', 857, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (360, 38, '2026-06-09', 300.00, '2026-07-02', 858, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (360, 38, '2026-07-02', 0.00, '2026-07-03', 859, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (362, 53, '2024-04-13', NULL, '2024-04-16', 865, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (362, 53, '2024-04-16', 250.00, '2024-05-03', 866, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (362, 53, '2024-05-03', 0.00, '2024-05-04', 867, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (364, 48, '2026-03-01', NULL, '2026-03-05', 870, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (365, 62, '2024-02-16', NULL, '2024-02-23', 871, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (365, 62, '2024-02-23', 250.00, '2024-03-04', 872, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (365, 62, '2024-03-04', 0.00, '2024-03-05', 873, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (367, 80, '2025-08-05', NULL, NULL, 876, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (370, 5, '2026-06-13', NULL, '2026-06-21', 882, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (370, 5, '2026-06-21', 300.00, NULL, 883, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (371, 63, '2024-05-22', NULL, NULL, 884, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (372, 30, '2024-04-03', NULL, '2024-04-11', 885, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (372, 30, '2024-04-11', 100.00, NULL, 886, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (375, 75, '2025-07-06', NULL, NULL, 891, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (379, 89, '2025-08-17', NULL, NULL, 895, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (380, 4, '2024-02-12', NULL, NULL, 896, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (381, 26, '2025-05-05', NULL, '2025-05-09', 897, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (381, 26, '2025-05-09', 150.00, '2025-06-13', 898, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (381, 26, '2025-06-13', 0.00, '2025-06-14', 899, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (383, 11, '2024-12-25', NULL, '2025-01-02', 902, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (383, 11, '2025-01-02', 500.00, NULL, 903, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (384, 15, '2024-06-05', NULL, NULL, 904, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (388, 30, '2024-10-01', NULL, '2024-10-07', 913, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (389, 69, '2024-09-23', NULL, '2024-10-02', 914, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (392, 87, '2025-07-28', NULL, '2025-08-02', 919, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (392, 87, '2025-08-02', 700.00, '2025-08-12', 920, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (392, 87, '2025-08-12', 0.00, '2025-08-13', 921, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (393, 51, '2025-12-14', NULL, '2025-12-21', 922, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (393, 51, '2025-12-21', 500.00, '2026-01-13', 923, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (393, 51, '2026-01-13', 0.00, '2026-01-14', 924, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (394, 44, '2026-07-03', NULL, '2026-07-07', 925, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (394, 44, '2026-07-07', 150.00, NULL, 926, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (396, 81, '2026-06-06', NULL, NULL, 930, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (397, 53, '2024-06-20', NULL, '2024-06-26', 931, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (397, 53, '2024-06-26', 700.00, '2024-07-20', 932, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (397, 53, '2024-07-20', 0.00, '2024-08-02', 933, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (397, 42, '2024-08-02', NULL, '2024-08-07', 934, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (397, 42, '2024-08-07', 700.00, NULL, 935, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (399, 55, '2024-11-24', NULL, '2024-11-30', 939, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (399, 55, '2024-11-30', 250.00, '2024-12-15', 940, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (399, 55, '2024-12-15', 0.00, '2024-12-16', 941, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (400, 6, '2024-12-29', NULL, '2025-01-07', 942, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (400, 6, '2025-01-07', 350.00, '2025-01-29', 943, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (400, 6, '2025-01-29', 0.00, '2025-02-08', 944, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (400, 23, '2025-02-08', NULL, '2025-02-15', 945, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (400, 23, '2025-02-15', 350.00, NULL, 946, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (403, 10, '2024-05-16', NULL, '2024-05-23', 950, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (403, 10, '2024-05-23', 500.00, NULL, 951, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (404, 65, '2025-11-20', NULL, '2025-11-25', 952, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (404, 65, '2025-11-25', 150.00, NULL, 953, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (408, 53, '2024-10-03', NULL, '2024-10-07', 958, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (408, 53, '2024-10-07', 500.00, '2024-11-11', 959, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (408, 53, '2024-11-11', 0.00, '2024-11-24', 960, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (408, 28, '2024-11-24', NULL, '2024-11-30', 961, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (408, 28, '2024-11-30', 500.00, NULL, 962, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (409, 23, '2026-02-01', NULL, '2026-02-04', 963, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (413, 35, '2024-06-22', NULL, '2024-06-29', 971, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (413, 35, '2024-06-29', 700.00, NULL, 972, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (415, 68, '2025-02-27', NULL, '2025-03-08', 975, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (415, 68, '2025-03-08', 700.00, '2025-04-04', 976, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (415, 68, '2025-04-04', 0.00, '2025-04-14', 977, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (415, 83, '2025-04-14', NULL, '2025-04-20', 978, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (415, 83, '2025-04-20', 700.00, NULL, 979, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (418, 56, '2024-04-06', NULL, '2024-04-10', 983, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (418, 56, '2024-04-10', 250.00, '2024-05-09', 984, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (418, 56, '2024-05-09', 0.00, '2024-05-15', 985, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (418, 57, '2024-05-15', NULL, '2024-05-18', 986, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (418, 57, '2024-05-18', 250.00, NULL, 987, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (424, 60, '2026-05-10', NULL, '2026-05-16', 996, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (424, 60, '2026-05-16', 250.00, '2026-06-10', 997, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (424, 60, '2026-06-10', 0.00, '2026-06-11', 998, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (425, 39, '2025-06-11', NULL, NULL, 999, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (426, 18, '2025-01-01', NULL, '2025-01-09', 1000, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (426, 18, '2025-01-09', 150.00, NULL, 1001, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (427, 87, '2024-07-11', NULL, '2024-07-18', 1002, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (428, 20, '2024-04-15', NULL, '2024-04-23', 1003, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (428, 20, '2024-04-23', 700.00, '2024-05-17', 1004, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (428, 20, '2024-05-17', 0.00, '2024-05-18', 1005, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (430, 19, '2026-06-07', NULL, NULL, 1007, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (431, 57, '2025-09-24', NULL, '2025-09-28', 1008, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (431, 57, '2025-09-28', 350.00, '2025-10-23', 1009, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (431, 57, '2025-10-23', 0.00, '2025-10-30', 1010, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (431, 92, '2025-10-30', NULL, '2025-11-03', 1011, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (431, 92, '2025-11-03', 350.00, NULL, 1012, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (432, 53, '2025-03-29', NULL, '2025-04-06', 1013, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (432, 53, '2025-04-06', 500.00, NULL, 1014, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (435, 88, '2025-12-10', NULL, '2025-12-15', 1018, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (435, 88, '2025-12-15', 150.00, '2026-01-12', 1019, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (435, 88, '2026-01-12', 0.00, '2026-01-13', 1020, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (436, 1, '2025-01-11', NULL, NULL, 1021, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (442, 64, '2026-06-20', NULL, '2026-06-28', 1034, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (442, 64, '2026-06-28', 700.00, '2026-07-18', 1035, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (442, 64, '2026-07-18', 0.00, '2026-07-19', 1036, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (443, 46, '2024-12-15', NULL, '2024-12-23', 1037, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (443, 46, '2024-12-23', 700.00, '2025-01-25', 1038, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (443, 46, '2025-01-25', 0.00, '2025-02-05', 1039, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (443, 85, '2025-02-05', NULL, '2025-02-12', 1040, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (443, 85, '2025-02-12', 700.00, NULL, 1041, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (444, 74, '2026-01-28', NULL, '2026-01-31', 1042, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (444, 74, '2026-01-31', 350.00, NULL, 1043, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (446, 36, '2026-05-23', NULL, NULL, 1045, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (449, 88, '2024-04-24', NULL, '2024-04-27', 1049, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (450, 47, '2025-04-25', NULL, '2025-05-01', 1050, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (450, 47, '2025-05-01', 50.00, NULL, 1051, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (454, 50, '2026-04-14', NULL, '2026-04-18', 1058, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (454, 50, '2026-04-18', 75.00, '2026-05-23', 1059, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (454, 50, '2026-05-23', 0.00, '2026-06-06', 1060, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (454, 22, '2026-06-06', NULL, '2026-06-14', 1061, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (454, 22, '2026-06-14', 75.00, NULL, 1062, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (459, 55, '2025-07-11', NULL, '2025-07-15', 1073, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (459, 55, '2025-07-15', 150.00, NULL, 1074, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (461, 50, '2024-11-04', NULL, '2024-11-08', 1076, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (461, 50, '2024-11-08', 150.00, NULL, 1077, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (464, 20, '2025-12-20', NULL, '2025-12-23', 1081, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (464, 20, '2025-12-23', 150.00, '2026-01-16', 1082, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (464, 20, '2026-01-16', 0.00, '2026-01-17', 1083, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (465, 43, '2026-04-19', NULL, '2026-04-22', 1084, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (465, 43, '2026-04-22', 75.00, NULL, 1085, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (470, 34, '2025-01-30', NULL, '2025-02-05', 1096, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (470, 34, '2025-02-05', 100.00, '2025-03-05', 1097, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (470, 34, '2025-03-05', 0.00, '2025-03-06', 1098, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (471, 80, '2024-10-18', NULL, NULL, 1099, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (472, 62, '2025-05-30', NULL, '2025-06-02', 1100, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (472, 62, '2025-06-02', 75.00, '2025-07-02', 1101, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (472, 62, '2025-07-02', 0.00, '2025-07-03', 1102, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (473, 66, '2024-10-27', NULL, '2024-11-04', 1103, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (473, 66, '2024-11-04', 50.00, NULL, 1104, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (475, 57, '2026-02-22', NULL, NULL, 1107, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (476, 9, '2024-04-24', NULL, '2024-05-03', 1108, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (476, 9, '2024-05-03', 150.00, NULL, 1109, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (477, 25, '2024-03-05', NULL, '2024-03-12', 1110, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (477, 25, '2024-03-12', 25.00, NULL, 1111, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (480, 76, '2025-02-10', NULL, NULL, 1118, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (481, 78, '2024-11-01', NULL, '2024-11-06', 1119, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (481, 78, '2024-11-06', 150.00, NULL, 1120, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (482, 76, '2026-06-21', NULL, '2026-06-28', 1121, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (482, 76, '2026-06-28', 25.00, '2026-07-30', 1122, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (482, 76, '2026-07-30', 0.00, '2026-08-13', 1123, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (482, 62, '2026-08-13', NULL, '2026-08-19', 1124, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (482, 62, '2026-08-19', 25.00, NULL, 1125, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (483, 71, '2024-08-25', NULL, NULL, 1126, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (485, 76, '2025-04-20', NULL, '2025-04-23', 1128, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (485, 76, '2025-04-23', 100.00, NULL, 1129, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (486, 42, '2024-04-08', NULL, '2024-04-17', 1130, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (486, 42, '2024-04-17', 75.00, NULL, 1131, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (488, 61, '2024-05-27', NULL, '2024-06-04', 1134, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (488, 61, '2024-06-04', 25.00, NULL, 1135, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (491, 10, '2025-05-28', NULL, '2025-06-06', 1139, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (491, 10, '2025-06-06', 100.00, NULL, 1140, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (495, 79, '2025-09-09', NULL, '2025-09-12', 1151, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (495, 79, '2025-09-12', 150.00, NULL, 1152, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (498, 15, '2026-01-28', NULL, '2026-02-04', 1155, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (498, 15, '2026-02-04', 50.00, '2026-03-02', 1156, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (498, 15, '2026-03-02', 0.00, '2026-03-03', 1157, 9);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (499, 56, '2025-07-22', NULL, '2025-07-28', 1158, 7);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (499, 56, '2025-07-28', 75.00, NULL, 1159, 8);
INSERT INTO public.adoptions OVERRIDING SYSTEM VALUE VALUES (500, 7, '2026-07-09', NULL, NULL, 1160, 7);


--
-- Data for Name: blacklist; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.blacklist VALUES (93, '2025-07-05', 'Gentagne udeblivelser fra aftalte afhentninger.');
INSERT INTO public.blacklist VALUES (94, '2025-07-31', 'Manglende afklaring efter brud på adoptionsaftalen.');
INSERT INTO public.blacklist VALUES (95, '2025-01-25', 'Gentagne udeblivelser fra aftalte afhentninger.');
INSERT INTO public.blacklist VALUES (96, '2025-03-24', 'Oplysningerne i ansøgningen kunne ikke verificeres.');
INSERT INTO public.blacklist VALUES (97, '2026-02-05', 'Manglende afklaring efter brud på adoptionsaftalen.');
INSERT INTO public.blacklist VALUES (98, '2025-02-04', 'Midlertidig administrativ begrænsning.');
INSERT INTO public.blacklist VALUES (99, '2025-02-15', 'Midlertidig administrativ begrænsning.');
INSERT INTO public.blacklist VALUES (100, '2026-01-03', 'Gentagne udeblivelser fra aftalte afhentninger.');


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (1, 'Ada', 'Andersen', '+45 31 10 3001', 6, 'ada.andersen.001@example.test', '1996-04-10', '2023-07-04');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (2, 'Agnes', 'Christensen', '+45 31 10 3002', 7, 'agnes.christensen.002@example.test', '1984-07-20', '2023-07-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (3, 'Aksel', 'Frederiksen', '+45 31 10 3003', 8, 'aksel.frederiksen.003@example.test', '1968-08-21', '2023-03-30');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (4, 'Albert', 'Jensen', '+45 31 10 3004', 9, 'albert.jensen.004@example.test', '1986-12-11', '2022-10-10');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (5, 'Alberte', 'Krogh', '+45 31 10 3005', 10, 'alberte.krogh.005@example.test', '1977-03-18', '2022-12-29');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (6, 'Alfred', 'Møller', '+45 31 10 3006', 11, 'alfred.moeller.006@example.test', '1964-02-20', '2023-01-29');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (7, 'Alma', 'Poulsen', '+45 31 10 3007', 12, 'alma.poulsen.007@example.test', '1956-12-25', '2022-02-03');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (8, 'Amalie', 'Søndergaard', '+45 31 10 3008', 13, 'amalie.soendergaard.008@example.test', '2005-02-15', '2022-06-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (9, 'Amanda', 'Andersen', '+45 31 10 3009', 14, 'amanda.andersen.009@example.test', '1963-09-20', '2022-04-16');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (10, 'Anders', 'Christensen', '+45 31 10 3010', 15, 'anders.christensen.010@example.test', '1961-06-02', '2022-08-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (11, 'Andrea', 'Gregersen', '+45 31 10 3011', 16, 'andrea.gregersen.011@example.test', '1966-10-03', '2022-01-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (12, 'Ane', 'Jessen', '+45 31 10 3012', 17, 'ane.jessen.012@example.test', '1996-12-16', '2022-09-08');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (13, 'Anna', 'Larsen', '+45 31 10 3013', 18, 'anna.larsen.013@example.test', '1992-11-22', '2022-07-25');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (14, 'Anton', 'Møller', '+45 31 10 3014', 19, 'anton.moeller.014@example.test', '1975-11-16', '2022-06-10');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (15, 'Arthur', 'Poulsen', '+45 31 10 3015', 20, 'arthur.poulsen.015@example.test', '1994-11-02', '2022-05-17');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (16, 'Astrid', 'Thomsen', '+45 31 10 3016', 21, 'astrid.thomsen.016@example.test', '2004-02-08', '2023-01-17');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (17, 'August', 'Bach', '+45 31 10 3017', 22, 'august.bach.017@example.test', '1988-01-07', '2022-08-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (18, 'Augusta', 'Christiansen', '+45 31 10 3018', 23, 'augusta.christiansen.018@example.test', '1974-10-14', '2022-10-25');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (19, 'Axel', 'Gregersen', '+45 31 10 3019', 24, 'axel.gregersen.019@example.test', '1975-03-24', '2022-07-08');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (20, 'Bente', 'Jessen', '+45 31 10 3020', 25, 'bente.jessen.020@example.test', '1952-06-02', '2023-08-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (21, 'Bent', 'Laursen', '+45 31 10 3021', 26, 'bent.laursen.021@example.test', '1953-09-04', '2023-06-25');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (22, 'Bertram', 'Nielsen', '+45 31 10 3022', 27, 'bertram.nielsen.022@example.test', '1967-06-12', '2023-03-21');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (23, 'Bettina', 'Rasmussen', '+45 31 10 3023', 28, 'bettina.rasmussen.023@example.test', '1965-05-18', '2023-01-24');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (24, 'Birgit', 'Thomsen', '+45 31 10 3024', 29, 'birgit.thomsen.024@example.test', '1979-06-09', '2023-05-19');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (25, 'Bjørn', 'Bach', '+45 31 10 3025', 30, 'bjoern.bach.025@example.test', '1993-08-02', '2022-07-08');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (26, 'Bo', 'Clausen', '+45 31 10 3026', 31, 'bo.clausen.026@example.test', '1995-04-09', '2023-09-07');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (27, 'Bodil', 'Hansen', '+45 31 10 3027', 32, 'bodil.hansen.027@example.test', '1998-03-20', '2022-10-30');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (28, 'Camilla', 'Jørgensen', '+45 31 10 3028', 33, 'camilla.joergensen.028@example.test', '1977-06-24', '2023-08-19');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (29, 'Caroline', 'Laursen', '+45 31 10 3029', 34, 'caroline.laursen.029@example.test', '1962-04-04', '2023-05-03');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (30, 'Cecilie', 'Nielsen', '+45 31 10 3030', 35, 'cecilie.nielsen.030@example.test', '2003-04-09', '2023-02-05');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (31, 'Christian', 'Ravn', '+45 31 10 3031', 36, 'christian.ravn.031@example.test', '1973-05-22', '2022-11-17');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (32, 'Clara', 'Thorsen', '+45 31 10 3032', 37, 'clara.thorsen.032@example.test', '1994-04-10', '2022-12-17');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (33, 'Dagmar', 'Bech', '+45 31 10 3033', 38, 'dagmar.bech.033@example.test', '1974-10-14', '2022-06-22');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (34, 'Dagny', 'Clausen', '+45 31 10 3034', 39, 'dagny.clausen.034@example.test', '1974-07-09', '2023-01-21');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (35, 'Daniel', 'Hansen', '+45 31 10 3035', 40, 'daniel.hansen.035@example.test', '1975-03-05', '2022-05-06');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (36, 'David', 'Kjær', '+45 31 10 3036', 41, 'david.kjaer.036@example.test', '2002-07-07', '2022-05-14');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (37, 'Ditte', 'Lind', '+45 31 10 3037', 42, 'ditte.lind.037@example.test', '1952-08-11', '2022-08-23');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (38, 'Doris', 'Nørgaard', '+45 31 10 3038', 43, 'doris.noergaard.038@example.test', '1977-10-21', '2022-04-14');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (39, 'Ebba', 'Ravn', '+45 31 10 3039', 44, 'ebba.ravn.039@example.test', '1972-04-12', '2022-04-16');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (40, 'Edith', 'Thorsen', '+45 31 10 3040', 45, 'edith.thorsen.040@example.test', '1988-07-18', '2023-10-05');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (41, 'Egil', 'Berg', '+45 31 10 3041', 46, 'egil.berg.041@example.test', '1990-03-04', '2022-12-06');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (42, 'Elena', 'Dahl', '+45 31 10 3042', 47, 'elena.dahl.042@example.test', '1957-12-16', '2023-02-14');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (43, 'Elias', 'Henriksen', '+45 31 10 3043', 48, 'elias.henriksen.043@example.test', '1951-01-30', '2022-11-13');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (44, 'Ella', 'Kjær', '+45 31 10 3044', 49, 'ella.kjaer.044@example.test', '1962-12-23', '2023-06-06');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (45, 'Emil', 'Lind', '+45 31 10 3045', 50, 'emil.lind.045@example.test', '1971-02-06', '2022-09-01');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (46, 'Emily', 'Olesen', '+45 31 10 3046', 51, 'emily.olesen.046@example.test', '1957-09-28', '2022-08-19');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (47, 'Emma', 'Schmidt', '+45 31 10 3047', 52, 'emma.schmidt.047@example.test', '1998-09-14', '2022-05-07');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (48, 'Erling', 'Toft', '+45 31 10 3048', 53, 'erling.toft.048@example.test', '1989-11-13', '2022-09-01');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (49, 'Ester', 'Berg', '+45 31 10 3049', 54, 'ester.berg.049@example.test', '1986-11-11', '2022-11-14');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (50, 'Felix', 'Dahl', '+45 31 10 3050', 55, 'felix.dahl.050@example.test', '1988-05-13', '2023-08-18');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (51, 'Finn', 'Holm', '+45 31 10 3051', 56, 'finn.holm.051@example.test', '2004-10-24', '2022-12-08');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (52, 'Flemming', 'Knudsen', '+45 31 10 3052', 57, 'flemming.knudsen.052@example.test', '1991-06-07', '2022-08-13');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (53, 'Freja', 'Lund', '+45 31 10 3053', 58, 'freja.lund.053@example.test', '1968-05-02', '2022-12-12');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (54, 'Frida', 'Olesen', '+45 31 10 3054', 59, 'frida.olesen.054@example.test', '1988-08-17', '2023-07-03');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (55, 'Gitte', 'Schmidt', '+45 31 10 3055', 60, 'gitte.schmidt.055@example.test', '1993-11-02', '2023-09-18');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (56, 'Grethe', 'Vestergaard', '+45 31 10 3056', 61, 'grethe.vestergaard.056@example.test', '1956-01-30', '2022-04-11');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (57, 'Gustav', 'Bertelsen', '+45 31 10 3057', 62, 'gustav.bertelsen.057@example.test', '1987-06-08', '2022-09-03');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (58, 'Hanna', 'Damgaard', '+45 31 10 3058', 63, 'hanna.damgaard.058@example.test', '1973-04-03', '2023-04-13');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (59, 'Hans', 'Holm', '+45 31 10 3059', 64, 'hans.holm.059@example.test', '1994-05-28', '2022-10-19');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (60, 'Helene', 'Knudsen', '+45 31 10 3060', 65, 'helene.knudsen.060@example.test', '1957-02-10', '2022-10-23');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (61, 'Helle', 'Madsen', '+45 31 10 3061', 66, 'helle.madsen.061@example.test', '1968-05-03', '2023-09-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (62, 'Henrik', 'Olsen', '+45 31 10 3062', 67, 'henrik.olsen.062@example.test', '1981-05-09', '2022-04-12');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (63, 'Ida', 'Simonsen', '+45 31 10 3063', 68, 'ida.simonsen.063@example.test', '1972-07-11', '2022-05-24');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (64, 'Ingeborg', 'Vestergaard', '+45 31 10 3064', 69, 'ingeborg.vestergaard.064@example.test', '1973-09-03', '2022-03-23');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (65, 'Ingrid', 'Bertelsen', '+45 31 10 3065', 70, 'ingrid.bertelsen.065@example.test', '1957-02-13', '2022-05-26');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (66, 'Isabella', 'Eriksen', '+45 31 10 3066', 71, 'isabella.eriksen.066@example.test', '1973-07-30', '2023-05-05');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (67, 'Ivan', 'Iversen', '+45 31 10 3067', 72, 'ivan.iversen.067@example.test', '1973-12-30', '2022-07-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (68, 'Jakob', 'Koch', '+45 31 10 3068', 73, 'jakob.koch.068@example.test', '1968-10-28', '2023-03-18');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (69, 'Jarl', 'Madsen', '+45 31 10 3069', 74, 'jarl.madsen.069@example.test', '1973-04-10', '2022-01-04');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (70, 'Jasmin', 'Olsen', '+45 31 10 3070', 75, 'jasmin.olsen.070@example.test', '1974-01-14', '2022-11-26');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (71, 'Jens', 'Skov', '+45 31 10 3071', 76, 'jens.skov.071@example.test', '1995-12-25', '2023-10-03');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (72, 'Johanne', 'Winther', '+45 31 10 3072', 77, 'johanne.winther.072@example.test', '1998-05-02', '2023-04-27');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (73, 'Jonas', 'Brandt', '+45 31 10 3073', 78, 'jonas.brandt.073@example.test', '1999-04-08', '2023-07-08');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (74, 'Josefine', 'Eriksen', '+45 31 10 3074', 79, 'josefine.eriksen.074@example.test', '1971-11-07', '2022-12-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (75, 'Julie', 'Iversen', '+45 31 10 3075', 80, 'julie.iversen.075@example.test', '1963-09-12', '2022-04-02');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (76, 'Kaj', 'Kristensen', '+45 31 10 3076', 81, 'kaj.kristensen.076@example.test', '1973-02-13', '2022-03-08');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (77, 'Karen', 'Mikkelsen', '+45 31 10 3077', 82, 'karen.mikkelsen.077@example.test', '1985-07-01', '2022-11-29');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (78, 'Karla', 'Pedersen', '+45 31 10 3078', 83, 'karla.pedersen.078@example.test', '1982-10-03', '2023-06-19');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (79, 'Kasper', 'Skov', '+45 31 10 3079', 84, 'kasper.skov.079@example.test', '1992-11-12', '2022-08-16');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (80, 'Kathrine', 'Winther', '+45 31 10 3080', 85, 'kathrine.winther.080@example.test', '1965-11-29', '2022-08-04');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (81, 'Kim', 'Carlsen', '+45 31 10 3081', 86, 'kim.carlsen.081@example.test', '2005-02-21', '2023-09-27');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (82, 'Kirsten', 'Frandsen', '+45 31 10 3082', 87, 'kirsten.frandsen.082@example.test', '1997-10-26', '2023-06-16');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (83, 'Klara', 'Jakobsen', '+45 31 10 3083', 88, 'klara.jakobsen.083@example.test', '1958-07-14', '2023-04-04');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (84, 'Kristian', 'Kristensen', '+45 31 10 3084', 89, 'kristian.kristensen.084@example.test', '1977-08-26', '2022-10-10');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (85, 'Laura', 'Mikkelsen', '+45 31 10 3085', 90, 'laura.mikkelsen.085@example.test', '1976-04-10', '2022-12-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (86, 'Lene', 'Petersen', '+45 31 10 3086', 91, 'lene.petersen.086@example.test', '1981-09-10', '2022-04-04');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (87, 'Leo', 'Sørensen', '+45 31 10 3087', 92, 'leo.soerensen.087@example.test', '1964-09-01', '2022-05-02');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (88, 'Liva', 'Østergaard', '+45 31 10 3088', 93, 'liva.oestergaard.088@example.test', '1959-02-20', '2023-09-03');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (89, 'Lotte', 'Carlsen', '+45 31 10 3089', 94, 'lotte.carlsen.089@example.test', '1977-05-04', '2022-03-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (90, 'Louise', 'Frandsen', '+45 31 10 3090', 95, 'louise.frandsen.090@example.test', '1977-11-02', '2022-03-15');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (91, 'Mads', 'Jensen', '+45 31 10 3091', 96, 'mads.jensen.091@example.test', '1989-07-03', '2022-06-26');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (92, 'Magnus', 'Krogh', '+45 31 10 3092', 97, 'magnus.krogh.092@example.test', '1984-01-15', '2023-06-04');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (93, 'Malene', 'Mortensen', '+45 31 10 3093', 98, 'malene.mortensen.093@example.test', '2000-09-28', '2022-03-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (94, 'Margrethe', 'Petersen', '+45 31 10 3094', 99, 'margrethe.petersen.094@example.test', '1953-11-21', '2023-06-01');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (95, 'Marie', 'Sørensen', '+45 31 10 3095', 100, 'marie.soerensen.095@example.test', '1962-01-20', '2022-11-19');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (96, 'Mette', 'Andersen', '+45 31 10 3096', 101, 'mette.andersen.096@example.test', '1963-09-01', '2022-01-20');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (97, 'Mikkel', 'Christensen', '+45 31 10 3097', 102, 'mikkel.christensen.097@example.test', '2003-10-23', '2023-03-25');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (98, 'Mille', 'Frederiksen', '+45 31 10 3098', 103, 'mille.frederiksen.098@example.test', '1972-02-23', '2022-07-09');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (99, 'Morten', 'Jensen', '+45 31 10 3099', 104, 'morten.jensen.099@example.test', '1967-12-02', '2023-02-28');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (100, 'Naja', 'Krogh', '+45 31 10 3100', 105, 'naja.krogh.100@example.test', '1992-04-14', '2023-06-25');


--
-- Data for Name: health_visits; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1, 1, '2025-10-10', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-10-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (2, 1, '2025-10-16', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-10-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (7, 3, '2024-03-24', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (8, 3, '2024-03-25', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (9, 3, '2024-03-28', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (10, 3, '2024-03-31', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-04-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (11, 3, '2024-04-09', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-04-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (12, 4, '2025-11-25', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (13, 4, '2025-11-28', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (14, 5, '2025-11-08', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-11-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (15, 5, '2025-11-09', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-11-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (16, 5, '2025-11-27', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (17, 6, '2025-07-29', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (18, 6, '2025-08-02', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (19, 7, '2024-05-30', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (20, 7, '2024-05-31', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-06-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (21, 7, '2024-06-02', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-06-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (22, 7, '2024-06-04', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-06-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (23, 8, '2024-01-21', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-01-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (24, 8, '2024-02-03', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (25, 8, '2024-02-09', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-02-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (26, 8, '2024-02-11', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (27, 9, '2025-12-24', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (28, 9, '2025-12-25', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (29, 9, '2025-12-30', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (43, 14, '2026-05-14', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-05-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (44, 14, '2026-05-23', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (45, 14, '2026-06-01', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (46, 15, '2026-03-10', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (47, 15, '2026-03-24', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (48, 16, '2024-01-04', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-01-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (49, 16, '2024-01-15', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-01-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (55, 18, '2025-12-10', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-12-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (56, 18, '2025-12-12', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (57, 18, '2025-12-22', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-12-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (71, 23, '2026-06-05', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (72, 23, '2026-06-19', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (78, 25, '2025-07-08', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (79, 25, '2025-07-10', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (80, 25, '2025-07-14', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (81, 25, '2025-07-15', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (82, 25, '2025-07-17', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (83, 26, '2024-09-19', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-09-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (84, 26, '2024-09-25', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-09-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (85, 26, '2024-09-26', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-09-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (86, 26, '2024-09-29', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (87, 26, '2024-10-02', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-10-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (92, 28, '2024-08-15', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (93, 28, '2024-08-20', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (105, 32, '2025-02-24', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-02-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (106, 32, '2025-02-25', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-02-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (107, 32, '2025-03-03', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-03-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (108, 32, '2025-03-05', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-03-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (109, 32, '2025-03-14', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-03-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (110, 33, '2024-12-08', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (111, 33, '2024-12-09', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (112, 33, '2024-12-11', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (113, 33, '2024-12-14', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (114, 33, '2024-12-20', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (115, 34, '2025-07-09', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (116, 34, '2025-07-14', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (117, 34, '2025-07-16', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (118, 34, '2025-07-19', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (119, 34, '2025-07-24', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (120, 35, '2025-01-20', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-01-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (121, 35, '2025-01-24', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-01-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (122, 35, '2025-01-25', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-01-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (123, 35, '2025-01-27', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-01-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (124, 35, '2025-02-08', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (136, 39, '2025-10-27', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-10-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (137, 39, '2025-11-07', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (138, 40, '2026-01-30', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-01-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (139, 40, '2026-01-31', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-01-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (140, 40, '2026-02-05', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-02-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (141, 40, '2026-02-08', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (151, 43, '2025-04-18', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (152, 43, '2025-05-02', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-05-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (153, 43, '2025-05-07', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (161, 47, '2026-04-12', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-04-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (162, 47, '2026-04-19', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (163, 47, '2026-04-22', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (164, 47, '2026-04-29', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (169, 49, '2024-04-19', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (170, 49, '2024-04-24', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-04-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (175, 51, '2025-06-18', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-06-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (176, 51, '2025-06-25', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-06-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (177, 51, '2025-06-26', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-06-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (178, 51, '2025-07-03', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (179, 51, '2025-07-05', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-07-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (187, 54, '2026-04-13', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (188, 54, '2026-04-24', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (189, 54, '2026-04-27', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (190, 54, '2026-04-29', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (191, 55, '2025-10-29', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-10-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (192, 55, '2025-11-05', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (193, 55, '2025-11-10', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-11-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (194, 55, '2025-11-19', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-11-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (200, 57, '2024-11-18', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-11-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (201, 57, '2024-11-19', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (202, 57, '2024-11-28', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-11-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (203, 58, '2025-07-19', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (204, 58, '2025-08-04', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-08-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (205, 58, '2025-08-05', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (206, 58, '2025-08-07', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (207, 58, '2025-08-08', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-08-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (208, 59, '2025-05-06', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (209, 59, '2025-05-11', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (210, 60, '2025-02-20', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-02-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (211, 60, '2025-02-21', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (212, 60, '2025-03-06', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-03-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (213, 60, '2025-03-09', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-03-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (214, 61, '2024-11-24', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (215, 61, '2024-11-29', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (216, 61, '2024-12-12', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (217, 61, '2024-12-13', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (218, 62, '2024-02-20', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-02-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (219, 62, '2024-02-26', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-02-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (220, 62, '2024-03-01', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (221, 62, '2024-03-05', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (222, 63, '2025-11-30', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (223, 63, '2025-12-01', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-12-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (224, 63, '2025-12-11', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (225, 63, '2025-12-18', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (226, 63, '2025-12-21', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (229, 65, '2025-11-21', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (230, 65, '2025-11-26', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-11-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (231, 65, '2025-11-29', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (232, 65, '2025-12-08', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (233, 66, '2026-02-20', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-02-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (234, 66, '2026-03-05', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-03-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (235, 66, '2026-03-11', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-03-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (236, 67, '2024-06-06', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-06-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (237, 67, '2024-06-07', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-06-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (238, 67, '2024-06-26', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-06-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (250, 71, '2026-05-20', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-05-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (251, 71, '2026-05-31', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (252, 71, '2026-06-01', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (253, 71, '2026-06-02', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (254, 71, '2026-06-08', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-06-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (255, 72, '2024-04-28', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (256, 72, '2024-05-12', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (257, 72, '2024-05-17', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (258, 72, '2024-05-19', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-05-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (259, 73, '2024-01-29', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-01-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (260, 73, '2024-02-01', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-02-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (261, 73, '2024-02-13', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-02-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (262, 74, '2024-01-12', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-01-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (263, 74, '2024-01-19', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-01-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (267, 76, '2025-08-22', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (268, 76, '2025-08-29', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (269, 76, '2025-09-01', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-09-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (270, 76, '2025-09-09', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-09-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (271, 76, '2025-09-12', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-09-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (272, 77, '2025-07-01', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (273, 77, '2025-07-10', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (274, 77, '2025-07-15', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-07-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (275, 77, '2025-07-17', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (276, 78, '2024-02-23', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (277, 78, '2024-03-03', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (278, 78, '2024-03-08', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (279, 78, '2024-03-10', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (280, 78, '2024-03-15', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (281, 79, '2024-01-07', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-01-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (282, 79, '2024-01-11', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-01-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (283, 79, '2024-01-18', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-01-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (284, 80, '2025-06-24', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-06-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (285, 80, '2025-06-29', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-06-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (286, 80, '2025-07-01', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (287, 80, '2025-07-10', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (288, 80, '2025-07-14', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (300, 84, '2026-03-12', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-03-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (301, 84, '2026-03-16', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (302, 84, '2026-03-25', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (303, 84, '2026-03-30', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (308, 86, '2024-12-03', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (309, 86, '2024-12-05', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (310, 86, '2024-12-11', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (311, 86, '2024-12-14', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (312, 86, '2024-12-21', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (313, 87, '2024-04-13', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (314, 87, '2024-04-26', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (319, 89, '2024-02-02', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (320, 89, '2024-02-15', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (321, 89, '2024-02-16', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (322, 89, '2024-02-18', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (333, 92, '2025-07-21', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (334, 92, '2025-07-30', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-08-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (335, 92, '2025-07-31', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (336, 92, '2025-08-05', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (337, 92, '2025-08-06', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-08-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (338, 93, '2026-03-16', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-03-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (339, 93, '2026-03-19', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (340, 93, '2026-03-22', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-03-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (341, 93, '2026-03-27', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (342, 93, '2026-04-05', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (343, 94, '2025-04-07', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-04-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (344, 94, '2025-04-08', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-04-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (345, 94, '2025-04-13', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-04-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (346, 94, '2025-04-28', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-04-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (347, 95, '2024-11-22', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-11-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (348, 95, '2024-11-24', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-11-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (349, 95, '2024-11-30', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (350, 95, '2024-12-08', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (351, 95, '2024-12-11', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (361, 98, '2025-01-10', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (362, 98, '2025-01-12', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (363, 98, '2025-01-16', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (364, 98, '2025-01-19', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-01-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (365, 98, '2025-01-30', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (379, 103, '2024-02-25', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (380, 103, '2024-03-01', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (381, 103, '2024-03-09', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (382, 103, '2024-03-10', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (383, 103, '2024-03-12', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (389, 105, '2026-03-07', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (390, 105, '2026-03-11', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (391, 105, '2026-03-19', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-03-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (392, 105, '2026-03-26', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (395, 107, '2024-04-07', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-04-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (396, 107, '2024-04-15', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (397, 107, '2024-04-16', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-04-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (398, 107, '2024-04-17', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (399, 107, '2024-04-20', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (406, 110, '2025-02-02', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-02-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (407, 110, '2025-02-14', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-02-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (417, 113, '2026-02-23', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-02-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (418, 113, '2026-02-24', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-02-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (419, 113, '2026-02-25', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-02-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (420, 113, '2026-03-11', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-03-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (423, 115, '2024-04-26', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (424, 115, '2024-05-08', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (434, 118, '2025-08-13', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (435, 118, '2025-08-21', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (436, 119, '2024-01-14', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-01-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (437, 119, '2024-01-20', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-01-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (438, 119, '2024-01-25', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-01-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (439, 119, '2024-01-31', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-01-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (440, 119, '2024-02-04', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (462, 126, '2025-02-05', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-02-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (463, 126, '2025-02-06', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (464, 126, '2025-02-12', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-02-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (475, 130, '2024-11-10', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-11-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (476, 130, '2024-11-16', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-11-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (477, 130, '2024-11-18', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-11-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (478, 130, '2024-11-22', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-11-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (479, 130, '2024-11-23', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-11-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (497, 135, '2025-05-05', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (498, 135, '2025-05-15', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (499, 135, '2025-05-19', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-05-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (500, 135, '2025-05-23', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (501, 135, '2025-05-26', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (506, 137, '2024-07-19', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (507, 137, '2024-07-21', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-07-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (508, 137, '2024-08-05', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (509, 137, '2024-08-08', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (510, 138, '2024-11-29', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (511, 138, '2024-11-30', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-12-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (512, 139, '2026-03-06', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-03-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (513, 139, '2026-03-07', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (514, 139, '2026-03-26', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (515, 140, '2024-04-26', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (516, 140, '2024-05-07', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (517, 140, '2024-05-11', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (518, 140, '2024-05-13', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (524, 142, '2026-05-23', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-05-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (525, 142, '2026-05-29', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (526, 142, '2026-06-01', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (527, 142, '2026-06-09', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (528, 142, '2026-06-13', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-06-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (529, 143, '2026-03-08', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (530, 143, '2026-03-15', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (531, 143, '2026-03-29', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-03-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (532, 144, '2025-10-09', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-10-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (533, 144, '2025-10-20', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-10-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (534, 144, '2025-10-29', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-10-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (539, 147, '2025-02-06', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (540, 147, '2025-02-11', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (541, 147, '2025-02-15', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (559, 153, '2026-06-25', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (560, 153, '2026-06-30', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-06-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (565, 155, '2025-09-11', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-09-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (566, 155, '2025-09-18', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-09-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (567, 155, '2025-09-21', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-09-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (568, 155, '2025-09-26', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-09-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (569, 156, '2024-03-15', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (570, 156, '2024-03-17', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (571, 157, '2026-06-18', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-06-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (572, 157, '2026-06-21', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-06-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (573, 157, '2026-06-26', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (574, 157, '2026-07-05', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-07-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (575, 158, '2024-12-25', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-12-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (576, 158, '2025-01-14', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (594, 163, '2024-07-26', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (595, 163, '2024-07-30', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (596, 163, '2024-08-14', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (602, 166, '2024-11-25', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (603, 166, '2024-12-05', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (604, 166, '2024-12-07', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (605, 166, '2024-12-08', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-12-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (606, 166, '2024-12-15', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-12-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (614, 169, '2025-12-12', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (615, 169, '2025-12-13', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (616, 169, '2025-12-19', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (617, 170, '2025-02-07', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-02-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (618, 170, '2025-02-12', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (619, 170, '2025-02-14', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (620, 170, '2025-02-26', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (621, 170, '2025-02-28', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (631, 174, '2026-04-15', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-04-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (632, 174, '2026-04-21', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-04-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (633, 174, '2026-04-24', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (634, 174, '2026-04-25', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (635, 175, '2026-02-05', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (636, 175, '2026-02-08', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-02-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (637, 175, '2026-02-15', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (646, 178, '2025-05-06', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (647, 178, '2025-05-08', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (648, 178, '2025-05-12', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (649, 178, '2025-05-13', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-05-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (650, 178, '2025-05-15', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (651, 179, '2024-12-23', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (652, 179, '2024-12-25', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (653, 179, '2025-01-03', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (654, 180, '2024-02-11', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-02-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (655, 180, '2024-02-17', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-02-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (656, 180, '2024-02-27', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-02-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (657, 180, '2024-03-03', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (658, 181, '2025-06-13', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-06-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (659, 181, '2025-06-15', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-06-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (660, 181, '2025-06-19', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-06-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (661, 181, '2025-06-27', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-06-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (667, 183, '2024-07-06', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-07-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (668, 183, '2024-07-27', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-07-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (669, 184, '2026-05-28', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (670, 184, '2026-06-05', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (671, 184, '2026-06-08', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-06-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (685, 188, '2024-03-05', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (686, 188, '2024-03-15', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (687, 188, '2024-03-19', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (688, 188, '2024-03-21', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (689, 189, '2024-10-23', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-10-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (690, 189, '2024-10-24', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-10-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (691, 189, '2024-10-25', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-10-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (692, 189, '2024-10-28', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-10-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (693, 189, '2024-11-06', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (694, 190, '2026-01-06', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-01-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (695, 190, '2026-01-09', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2026-01-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (696, 190, '2026-01-25', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-01-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (697, 191, '2025-09-03', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-09-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (698, 191, '2025-09-08', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-09-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (699, 191, '2025-09-24', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-09-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (700, 192, '2025-08-24', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (701, 192, '2025-08-25', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (702, 192, '2025-09-06', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-09-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (703, 192, '2025-09-12', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-09-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (711, 195, '2025-11-14', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (712, 195, '2025-11-18', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (713, 195, '2025-12-04', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-12-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (716, 197, '2025-10-25', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-10-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (717, 197, '2025-11-03', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-11-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (718, 197, '2025-11-12', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-11-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (719, 197, '2025-11-13', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-11-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (722, 199, '2025-05-12', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (723, 199, '2025-05-17', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (724, 199, '2025-05-22', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (725, 199, '2025-05-26', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (729, 201, '2025-11-17', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-11-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (730, 201, '2025-12-03', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-12-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (731, 201, '2025-12-05', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-12-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (764, 212, '2026-01-24', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-01-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (765, 212, '2026-01-30', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-02-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (766, 212, '2026-02-02', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-02-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (767, 212, '2026-02-10', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-02-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (768, 212, '2026-02-13', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-02-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (773, 214, '2025-06-10', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-06-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (774, 214, '2025-06-15', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-06-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (775, 214, '2025-06-26', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-06-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (788, 218, '2026-03-02', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (789, 218, '2026-03-05', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (790, 219, '2026-04-16', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (791, 219, '2026-04-19', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (804, 224, '2024-09-12', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-09-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (805, 224, '2024-09-15', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-09-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (806, 224, '2024-09-16', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-09-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (807, 224, '2024-09-17', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-09-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (808, 224, '2024-10-01', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-10-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (809, 225, '2025-12-25', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (810, 225, '2025-12-28', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-12-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (811, 225, '2025-12-31', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (812, 225, '2026-01-02', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-01-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (813, 225, '2026-01-07', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-01-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (814, 226, '2024-11-20', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (815, 226, '2024-12-04', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (816, 226, '2024-12-09', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (822, 229, '2024-08-28', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-08-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (823, 229, '2024-08-30', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-09-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (824, 229, '2024-09-04', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (830, 231, '2025-03-17', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-03-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (831, 231, '2025-03-29', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (832, 231, '2025-04-05', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-04-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (833, 232, '2024-03-10', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (834, 232, '2024-03-24', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (835, 232, '2024-03-25', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (836, 232, '2024-03-30', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (840, 234, '2024-11-26', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-11-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (841, 234, '2024-12-02', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (844, 236, '2024-04-18', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (845, 236, '2024-04-19', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (848, 238, '2026-05-20', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (849, 238, '2026-05-26', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (859, 241, '2024-07-11', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (860, 241, '2024-07-19', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (865, 243, '2024-07-03', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (866, 243, '2024-07-22', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (867, 244, '2026-02-27', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-02-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (868, 244, '2026-03-06', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-03-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (869, 245, '2024-07-14', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (870, 245, '2024-07-21', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (871, 245, '2024-07-24', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (872, 245, '2024-07-26', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (873, 246, '2025-08-10', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-08-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (874, 246, '2025-08-16', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-08-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (875, 246, '2025-08-17', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-08-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (876, 246, '2025-08-27', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (877, 247, '2025-06-29', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-06-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (878, 247, '2025-07-10', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (881, 249, '2025-08-21', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (882, 249, '2025-09-06', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-09-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (883, 250, '2026-01-29', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-01-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (884, 250, '2026-02-18', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-02-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (885, 251, '2025-12-18', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (886, 251, '2025-12-19', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (887, 251, '2026-01-01', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-01-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (888, 252, '2024-09-17', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (889, 252, '2024-09-19', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-09-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (890, 252, '2024-09-28', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (891, 252, '2024-09-29', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (892, 252, '2024-09-30', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-10-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (893, 253, '2024-04-26', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (894, 253, '2024-04-27', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (895, 253, '2024-04-29', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (896, 253, '2024-05-13', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (897, 253, '2024-05-17', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (902, 255, '2025-09-14', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-09-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (903, 255, '2025-09-22', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-09-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (904, 255, '2025-10-03', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-10-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (905, 256, '2026-05-31', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (906, 256, '2026-06-04', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-06-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (907, 256, '2026-06-13', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (908, 256, '2026-06-14', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (909, 256, '2026-06-17', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (910, 257, '2024-11-16', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-11-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (911, 257, '2024-11-24', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-11-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (912, 258, '2026-03-22', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (913, 258, '2026-03-29', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-03-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (914, 258, '2026-03-31', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-03-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (915, 258, '2026-04-02', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-04-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (916, 258, '2026-04-03', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (917, 259, '2024-12-28', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (918, 259, '2024-12-31', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (942, 265, '2026-06-29', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (943, 265, '2026-06-30', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-07-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (944, 265, '2026-07-05', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-07-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (945, 265, '2026-07-06', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-07-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (946, 265, '2026-07-20', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-07-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (949, 267, '2024-05-23', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-05-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (950, 267, '2024-05-24', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-05-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (951, 267, '2024-06-04', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-06-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (952, 267, '2024-06-06', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-06-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (960, 270, '2026-04-06', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (961, 270, '2026-04-12', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (962, 270, '2026-04-20', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (963, 270, '2026-04-24', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (964, 271, '2024-02-27', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-02-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (965, 271, '2024-03-01', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (966, 271, '2024-03-14', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (967, 271, '2024-03-15', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (968, 271, '2024-03-19', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (969, 272, '2025-05-02', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-05-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (970, 272, '2025-05-07', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (971, 272, '2025-05-08', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (972, 272, '2025-05-10', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (973, 272, '2025-05-21', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (974, 273, '2025-06-14', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-06-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (975, 273, '2025-06-18', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-06-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (976, 273, '2025-07-01', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (977, 274, '2025-10-27', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-10-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (978, 274, '2025-11-02', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (979, 274, '2025-11-03', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-11-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (980, 274, '2025-11-10', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-11-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (989, 277, '2026-06-18', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (990, 277, '2026-06-21', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (991, 277, '2026-06-26', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-06-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (992, 277, '2026-06-29', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-06-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (993, 277, '2026-07-09', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-07-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (997, 279, '2024-08-13', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-08-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (998, 279, '2024-08-19', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (999, 279, '2024-08-27', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-08-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1000, 280, '2025-12-07', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1001, 280, '2025-12-11', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1002, 280, '2025-12-16', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1003, 280, '2025-12-26', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-12-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1004, 280, '2025-12-27', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-12-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1005, 281, '2025-03-31', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-04-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1006, 281, '2025-04-05', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-04-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1007, 281, '2025-04-07', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-04-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1008, 281, '2025-04-08', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-04-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1009, 281, '2025-04-12', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-04-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1010, 282, '2024-07-23', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1011, 282, '2024-08-09', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-08-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1021, 285, '2024-12-03', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1022, 285, '2024-12-04', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1023, 285, '2024-12-15', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1024, 285, '2024-12-21', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1025, 285, '2024-12-24', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1026, 286, '2024-01-05', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-01-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1027, 286, '2024-01-11', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-01-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1028, 286, '2024-01-13', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-01-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1029, 286, '2024-01-17', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-01-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1035, 288, '2024-03-14', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1036, 288, '2024-03-17', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1037, 288, '2024-03-21', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1038, 288, '2024-03-26', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1042, 290, '2024-03-03', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1043, 290, '2024-03-07', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1044, 290, '2024-03-10', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1045, 290, '2024-03-20', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1046, 291, '2025-02-01', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-02-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1047, 291, '2025-02-09', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1048, 292, '2024-08-27', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-08-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1049, 292, '2024-09-03', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-09-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1058, 295, '2024-07-09', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1059, 295, '2024-07-20', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-07-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1060, 295, '2024-07-25', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-07-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1061, 295, '2024-07-27', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-07-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1062, 295, '2024-07-29', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-07-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1075, 299, '2024-03-29', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1076, 299, '2024-04-03', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1077, 299, '2024-04-18', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1078, 299, '2024-04-19', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-04-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1090, 303, '2026-04-03', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-04-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1091, 303, '2026-04-08', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-04-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1092, 303, '2026-04-21', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1093, 304, '2024-05-12', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-05-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1094, 304, '2024-05-19', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-05-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1095, 304, '2024-05-20', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-05-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1096, 304, '2024-05-28', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1097, 305, '2024-12-12', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1098, 305, '2024-12-14', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-12-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1099, 305, '2024-12-20', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1100, 306, '2024-11-18', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-11-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1101, 306, '2024-12-06', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1102, 307, '2024-05-29', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1103, 307, '2024-06-03', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-06-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1104, 307, '2024-06-04', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-06-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1105, 307, '2024-06-06', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-06-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1111, 310, '2026-02-18', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-02-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1112, 310, '2026-02-19', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-02-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1113, 310, '2026-03-11', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-03-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1114, 311, '2025-11-09', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1115, 311, '2025-11-11', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-11-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1116, 311, '2025-11-24', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2025-11-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1117, 311, '2025-11-28', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-11-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1122, 313, '2024-05-08', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1123, 313, '2024-05-10', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1124, 313, '2024-05-14', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-05-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1125, 313, '2024-05-22', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1126, 313, '2024-05-23', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1127, 314, '2024-01-19', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-01-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1128, 314, '2024-02-02', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-02-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1129, 314, '2024-02-08', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1130, 315, '2024-02-06', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1131, 315, '2024-02-25', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-02-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1132, 315, '2024-02-26', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-02-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1135, 317, '2024-06-01', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-06-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1136, 317, '2024-06-09', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-06-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1137, 317, '2024-06-12', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-06-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1138, 318, '2025-02-14', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-02-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1139, 318, '2025-03-01', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-03-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1140, 319, '2026-05-16', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1141, 319, '2026-06-01', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1149, 322, '2026-05-01', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-05-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1150, 322, '2026-05-07', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1155, 324, '2024-07-26', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-07-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1156, 324, '2024-07-30', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-07-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1157, 324, '2024-08-16', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1158, 325, '2024-04-25', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-04-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1159, 325, '2024-05-01', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1160, 325, '2024-05-07', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1173, 331, '2025-07-15', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1174, 331, '2025-07-18', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1175, 331, '2025-07-30', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1176, 331, '2025-08-01', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1177, 332, '2024-07-18', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-07-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1178, 332, '2024-07-20', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-07-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1179, 332, '2024-07-23', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-07-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1180, 332, '2024-07-28', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-07-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1181, 332, '2024-08-03', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1182, 333, '2025-01-01', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-01-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1183, 333, '2025-01-15', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1184, 334, '2025-02-22', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-02-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1185, 334, '2025-03-05', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-03-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1186, 334, '2025-03-07', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-03-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1187, 334, '2025-03-10', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-03-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1188, 335, '2025-03-05', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-03-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1189, 335, '2025-03-13', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-03-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1190, 335, '2025-03-17', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1191, 335, '2025-03-19', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1192, 335, '2025-03-23', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-03-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1198, 337, '2026-06-14', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1199, 337, '2026-06-22', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-06-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1200, 337, '2026-07-01', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-07-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1201, 338, '2026-05-03', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-05-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1202, 338, '2026-05-05', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-05-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1203, 338, '2026-05-21', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1214, 342, '2024-08-03', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-08-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1215, 342, '2024-08-07', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1216, 342, '2024-08-11', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1217, 342, '2024-08-19', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-08-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1222, 344, '2024-02-05', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-02-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1223, 344, '2024-02-17', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1224, 344, '2024-02-19', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1225, 344, '2024-02-20', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1237, 348, '2026-02-01', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1238, 348, '2026-02-04', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1239, 348, '2026-02-05', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1240, 348, '2026-02-06', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-02-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1241, 348, '2026-02-11', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1263, 354, '2026-02-05', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1264, 354, '2026-02-08', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-02-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1265, 354, '2026-02-09', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-02-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1266, 354, '2026-02-17', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1267, 354, '2026-02-26', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-02-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1271, 356, '2024-06-15', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-06-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1272, 356, '2024-06-23', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-06-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1273, 356, '2024-06-28', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-06-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1279, 358, '2024-07-22', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-07-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1280, 358, '2024-08-04', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1281, 358, '2024-08-07', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-08-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1282, 358, '2024-08-09', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-08-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1283, 358, '2024-08-10', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-08-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1289, 360, '2026-05-08', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1290, 360, '2026-05-09', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-05-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1291, 360, '2026-05-13', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-05-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1292, 360, '2026-05-27', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1293, 360, '2026-05-28', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-05-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1297, 362, '2024-03-15', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1298, 362, '2024-03-23', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1299, 362, '2024-03-31', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-04-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1300, 362, '2024-04-02', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1301, 362, '2024-04-05', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1305, 364, '2026-02-01', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-02-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1306, 364, '2026-02-09', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1307, 364, '2026-02-16', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1308, 365, '2024-01-19', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-01-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1309, 365, '2024-01-20', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-01-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1310, 365, '2024-01-24', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-01-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1311, 365, '2024-02-01', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1312, 365, '2024-02-03', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-02-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1318, 367, '2025-07-08', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-07-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1319, 367, '2025-07-19', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-07-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1320, 367, '2025-07-20', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1321, 367, '2025-07-21', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1329, 370, '2026-05-18', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1330, 370, '2026-05-25', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1331, 370, '2026-05-30', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1332, 370, '2026-06-02', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1333, 370, '2026-06-03', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1334, 371, '2024-04-21', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1335, 371, '2024-05-04', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-05-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1336, 372, '2024-03-03', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1337, 372, '2024-03-04', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1338, 372, '2024-03-13', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1339, 372, '2024-03-16', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1340, 372, '2024-03-22', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1349, 375, '2025-06-03', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-06-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1350, 375, '2025-06-08', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-06-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1358, 379, '2025-07-23', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-07-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1359, 379, '2025-08-09', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-08-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1360, 380, '2024-01-13', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-01-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1361, 380, '2024-01-17', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-01-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1362, 380, '2024-01-26', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-01-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1363, 380, '2024-02-01', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-02-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1364, 380, '2024-02-03', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1365, 381, '2025-04-09', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1366, 381, '2025-04-16', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-04-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1367, 381, '2025-04-30', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1371, 383, '2024-11-24', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-11-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1372, 383, '2024-12-10', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1373, 384, '2024-05-03', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-05-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1374, 384, '2024-05-23', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-05-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1390, 388, '2024-08-31', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-09-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1391, 388, '2024-09-03', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-09-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1392, 388, '2024-09-15', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-09-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1393, 389, '2024-08-28', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1394, 389, '2024-09-07', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-09-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1400, 392, '2025-06-28', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-06-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1401, 392, '2025-07-02', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-07-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1402, 392, '2025-07-07', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1403, 392, '2025-07-08', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-07-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1404, 392, '2025-07-15', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1405, 393, '2025-11-14', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1406, 393, '2025-11-21', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1407, 393, '2025-11-29', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1408, 393, '2025-12-01', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-12-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1409, 394, '2026-05-31', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1410, 394, '2026-06-02', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1411, 394, '2026-06-04', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1412, 394, '2026-06-07', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-06-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1413, 394, '2026-06-14', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-06-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1419, 396, '2026-05-04', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1420, 396, '2026-05-09', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1421, 396, '2026-05-10', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1422, 396, '2026-05-12', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-05-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1423, 396, '2026-05-23', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-05-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1424, 397, '2024-05-19', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1425, 397, '2024-06-05', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2024-06-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1428, 399, '2024-10-27', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-10-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1429, 399, '2024-11-07', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-11-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1430, 399, '2024-11-10', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-11-10');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1431, 400, '2024-11-28', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1432, 400, '2024-12-05', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1441, 403, '2024-04-15', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-04-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1442, 403, '2024-04-18', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-04-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1443, 403, '2024-04-22', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-04-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1444, 403, '2024-05-04', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1445, 403, '2024-05-05', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-05-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1446, 404, '2025-10-18', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-10-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1447, 404, '2025-10-21', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-10-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1448, 404, '2025-10-27', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-10-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1449, 404, '2025-10-31', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-10-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1450, 404, '2025-11-06', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1460, 408, '2024-09-05', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1461, 408, '2024-09-11', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-09-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1462, 408, '2024-09-24', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-09-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1463, 409, '2026-01-04', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-01-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1464, 409, '2026-01-12', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-01-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1465, 409, '2026-01-15', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-01-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1466, 409, '2026-01-17', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-01-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1467, 409, '2026-01-21', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-01-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1478, 413, '2024-05-26', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1479, 413, '2024-06-14', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-06-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1485, 415, '2025-01-27', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-01-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1486, 415, '2025-02-01', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-02-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1494, 418, '2024-03-07', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1495, 418, '2024-03-27', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1514, 424, '2026-04-09', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1515, 424, '2026-04-19', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1516, 424, '2026-04-29', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1517, 425, '2025-05-11', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1518, 425, '2025-05-26', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1519, 425, '2025-05-28', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1520, 426, '2024-12-03', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1521, 426, '2024-12-04', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1522, 426, '2024-12-14', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-12-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1523, 427, '2024-06-12', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-06-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1524, 427, '2024-06-13', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-06-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1525, 427, '2024-06-22', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-06-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1526, 427, '2024-06-27', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-06-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1527, 428, '2024-03-21', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-21');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1528, 428, '2024-03-29', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1529, 428, '2024-03-31', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1530, 428, '2024-04-03', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-04-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1531, 428, '2024-04-05', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1534, 430, '2026-05-11', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1535, 430, '2026-05-13', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2026-05-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1536, 430, '2026-05-26', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1537, 430, '2026-05-29', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-05-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1538, 431, '2025-08-22', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1539, 431, '2025-08-25', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1540, 431, '2025-09-05', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-09-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1541, 431, '2025-09-07', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-09-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1542, 432, '2025-02-27', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1543, 432, '2025-03-04', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1544, 432, '2025-03-08', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1545, 432, '2025-03-17', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-03-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1555, 435, '2025-11-12', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-11-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1556, 435, '2025-11-25', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-11-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1557, 435, '2025-11-30', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1558, 435, '2025-12-01', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1559, 436, '2024-12-16', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1560, 436, '2024-12-25', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-12-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1561, 436, '2024-12-28', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-12-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1562, 436, '2024-12-31', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1580, 442, '2026-05-25', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-05-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1581, 442, '2026-06-15', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1582, 443, '2024-11-15', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1583, 443, '2024-11-28', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-11-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1584, 443, '2024-11-29', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-11-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1585, 443, '2024-11-30', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2024-12-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1586, 444, '2025-12-28', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-12-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1587, 444, '2026-01-04', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-01-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1588, 444, '2026-01-08', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-01-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1589, 444, '2026-01-10', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-01-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1592, 446, '2026-04-25', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-04-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1593, 446, '2026-05-12', 'Opfølgningsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1602, 449, '2024-03-24', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1603, 449, '2024-03-30', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1604, 449, '2024-03-31', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1605, 449, '2024-04-02', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-04-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1606, 450, '2025-03-31', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1607, 450, '2025-04-06', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1608, 450, '2025-04-08', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1609, 450, '2025-04-09', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1610, 450, '2025-04-11', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1619, 454, '2026-03-15', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-03-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1620, 454, '2026-03-16', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-03-16');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1621, 454, '2026-03-19', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1622, 454, '2026-03-27', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-03-27');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1623, 454, '2026-04-01', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1635, 459, '2025-06-11', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-06-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1636, 459, '2025-06-22', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-06-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1637, 459, '2025-06-29', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1638, 459, '2025-07-02', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-07-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1643, 461, '2024-10-10', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-10-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1644, 461, '2024-10-14', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-10-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1645, 461, '2024-10-15', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-10-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1646, 461, '2024-10-31', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-10-31');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1652, 464, '2025-11-17', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1653, 464, '2025-11-20', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-11-20');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1654, 464, '2025-12-05', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-12-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1655, 465, '2026-03-19', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-03-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1656, 465, '2026-03-29', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-03-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1657, 465, '2026-03-31', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1658, 465, '2026-04-02', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1659, 465, '2026-04-03', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-04-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1676, 470, '2024-12-30', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-12-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1677, 470, '2025-01-02', 'Forebyggende helbredsundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-01-04');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1678, 470, '2025-01-08', 'Almindeligt sundhedstjek', 'Dyrets generelle tilstand er registreret i journalen.', '2025-01-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1679, 470, '2025-01-13', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-01-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1680, 470, '2025-01-17', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-01-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1681, 471, '2024-09-15', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-09-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1682, 471, '2024-09-29', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-09-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1683, 471, '2024-10-04', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-10-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1684, 472, '2025-04-27', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-04-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1685, 472, '2025-04-29', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-04-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1686, 472, '2025-05-03', 'Opfølgningsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-05-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1687, 472, '2025-05-13', 'Forebyggende helbredsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-05-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1688, 473, '2024-10-02', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-10-02');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1689, 473, '2024-10-09', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-10-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1693, 475, '2026-01-24', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2026-01-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1694, 475, '2026-02-01', 'Forebyggende helbredsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-02-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1695, 475, '2026-02-12', 'Vægtkontrol', 'Dyrets generelle tilstand er registreret i journalen.', '2026-02-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1696, 476, '2024-03-22', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1697, 476, '2024-03-26', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-03-26');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1698, 476, '2024-03-27', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-03-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1699, 476, '2024-04-03', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-04-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1700, 477, '2024-02-09', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1701, 477, '2024-02-13', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-13');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1702, 477, '2024-02-18', 'Gennemgang af ernæring', 'Dyrets generelle tilstand er registreret i journalen.', '2024-02-18');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1703, 477, '2024-02-25', 'Forebyggende helbredsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-02-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1704, 477, '2024-02-29', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-02-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1715, 480, '2025-01-15', 'Indlæggelsesundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2025-01-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1716, 480, '2025-02-05', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-02-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1717, 481, '2024-10-05', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-10-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1718, 481, '2024-10-07', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-10-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1719, 481, '2024-10-17', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-10-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1720, 482, '2026-05-26', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-05-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1721, 482, '2026-06-02', 'Vægtkontrol', 'Plejeoplysningerne er gennemgået med internatets personale.', '2026-06-03');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1722, 483, '2024-07-23', 'Indlæggelsesundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2024-07-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1723, 483, '2024-07-25', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-07-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1724, 483, '2024-08-05', 'Forebyggende helbredsundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-08-05');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1725, 483, '2024-08-09', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2024-08-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1729, 485, '2025-03-23', 'Indlæggelsesundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1730, 485, '2025-03-28', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-03-28');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1731, 485, '2025-03-29', 'Opfølgningsundersøgelse', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-03-29');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1732, 486, '2024-03-06', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-03-06');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1733, 486, '2024-03-08', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2024-03-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1734, 486, '2024-03-23', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-03-23');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1739, 488, '2024-04-25', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2024-04-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1740, 488, '2024-05-08', 'Opfølgningsundersøgelse', 'Dyrets generelle tilstand er registreret i journalen.', '2024-05-09');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1750, 491, '2025-04-25', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-04-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1751, 491, '2025-04-30', 'Almindeligt sundhedstjek', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-05-01');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1752, 491, '2025-05-11', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1753, 491, '2025-05-12', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-05-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1754, 491, '2025-05-16', 'Vægtkontrol', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-05-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1765, 495, '2025-08-07', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-08-07');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1766, 495, '2025-08-13', 'Opfølgningsundersøgelse', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-08-14');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1767, 495, '2025-08-17', 'Gennemgang af ernæring', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2025-08-17');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1768, 495, '2025-08-24', 'Gennemgang af ernæring', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-08-24');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1778, 498, '2025-12-30', 'Indlæggelsesundersøgelse', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-12-30');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1779, 498, '2026-01-07', 'Gennemgang af ernæring', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2026-01-08');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1780, 498, '2026-01-12', 'Vægtkontrol', 'Opfølgningen er gennemført, og en overvågningsplan er registreret.', '2026-01-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1781, 499, '2025-06-19', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2025-06-19');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1782, 499, '2025-06-22', 'Almindeligt sundhedstjek', 'Den rutinemæssige undersøgelse er gennemført uden bemærkninger.', '2025-06-22');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1783, 499, '2025-06-23', 'Gennemgang af ernæring', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-06-25');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1784, 499, '2025-07-10', 'Almindeligt sundhedstjek', 'Plejeoplysningerne er gennemgået med internatets personale.', '2025-07-11');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1785, 500, '2026-06-12', 'Indlæggelsesundersøgelse', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-12');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1786, 500, '2026-06-15', 'Vægtkontrol', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-15');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1787, 500, '2026-06-23', 'Almindeligt sundhedstjek', 'Vægtudviklingen og foderrutinen er gennemgået.', '2026-06-24');


--
-- Data for Name: health_visits_vaccines; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.health_visits_vaccines VALUES (2, 5);
INSERT INTO public.health_visits_vaccines VALUES (2, 7);
INSERT INTO public.health_visits_vaccines VALUES (8, 5);
INSERT INTO public.health_visits_vaccines VALUES (8, 7);
INSERT INTO public.health_visits_vaccines VALUES (24, 6);
INSERT INTO public.health_visits_vaccines VALUES (24, 5);
INSERT INTO public.health_visits_vaccines VALUES (24, 7);
INSERT INTO public.health_visits_vaccines VALUES (28, 8);
INSERT INTO public.health_visits_vaccines VALUES (28, 5);
INSERT INTO public.health_visits_vaccines VALUES (44, 5);
INSERT INTO public.health_visits_vaccines VALUES (44, 8);
INSERT INTO public.health_visits_vaccines VALUES (47, 8);
INSERT INTO public.health_visits_vaccines VALUES (49, 6);
INSERT INTO public.health_visits_vaccines VALUES (49, 7);
INSERT INTO public.health_visits_vaccines VALUES (56, 6);
INSERT INTO public.health_visits_vaccines VALUES (56, 5);
INSERT INTO public.health_visits_vaccines VALUES (56, 7);
INSERT INTO public.health_visits_vaccines VALUES (72, 7);
INSERT INTO public.health_visits_vaccines VALUES (72, 5);
INSERT INTO public.health_visits_vaccines VALUES (72, 6);
INSERT INTO public.health_visits_vaccines VALUES (84, 7);
INSERT INTO public.health_visits_vaccines VALUES (84, 8);
INSERT INTO public.health_visits_vaccines VALUES (93, 6);
INSERT INTO public.health_visits_vaccines VALUES (93, 7);
INSERT INTO public.health_visits_vaccines VALUES (93, 8);
INSERT INTO public.health_visits_vaccines VALUES (106, 6);
INSERT INTO public.health_visits_vaccines VALUES (111, 8);
INSERT INTO public.health_visits_vaccines VALUES (116, 8);
INSERT INTO public.health_visits_vaccines VALUES (116, 7);
INSERT INTO public.health_visits_vaccines VALUES (116, 6);
INSERT INTO public.health_visits_vaccines VALUES (121, 7);
INSERT INTO public.health_visits_vaccines VALUES (121, 5);
INSERT INTO public.health_visits_vaccines VALUES (121, 8);
INSERT INTO public.health_visits_vaccines VALUES (137, 7);
INSERT INTO public.health_visits_vaccines VALUES (137, 8);
INSERT INTO public.health_visits_vaccines VALUES (139, 5);
INSERT INTO public.health_visits_vaccines VALUES (152, 7);
INSERT INTO public.health_visits_vaccines VALUES (152, 6);
INSERT INTO public.health_visits_vaccines VALUES (170, 5);
INSERT INTO public.health_visits_vaccines VALUES (176, 7);
INSERT INTO public.health_visits_vaccines VALUES (188, 7);
INSERT INTO public.health_visits_vaccines VALUES (188, 6);
INSERT INTO public.health_visits_vaccines VALUES (201, 6);
INSERT INTO public.health_visits_vaccines VALUES (201, 8);
INSERT INTO public.health_visits_vaccines VALUES (201, 5);
INSERT INTO public.health_visits_vaccines VALUES (204, 6);
INSERT INTO public.health_visits_vaccines VALUES (204, 7);
INSERT INTO public.health_visits_vaccines VALUES (209, 6);
INSERT INTO public.health_visits_vaccines VALUES (209, 5);
INSERT INTO public.health_visits_vaccines VALUES (209, 8);
INSERT INTO public.health_visits_vaccines VALUES (211, 5);
INSERT INTO public.health_visits_vaccines VALUES (215, 5);
INSERT INTO public.health_visits_vaccines VALUES (223, 8);
INSERT INTO public.health_visits_vaccines VALUES (223, 6);
INSERT INTO public.health_visits_vaccines VALUES (234, 6);
INSERT INTO public.health_visits_vaccines VALUES (234, 8);
INSERT INTO public.health_visits_vaccines VALUES (237, 8);
INSERT INTO public.health_visits_vaccines VALUES (256, 6);
INSERT INTO public.health_visits_vaccines VALUES (256, 8);
INSERT INTO public.health_visits_vaccines VALUES (256, 5);
INSERT INTO public.health_visits_vaccines VALUES (260, 8);
INSERT INTO public.health_visits_vaccines VALUES (263, 5);
INSERT INTO public.health_visits_vaccines VALUES (268, 6);
INSERT INTO public.health_visits_vaccines VALUES (268, 7);
INSERT INTO public.health_visits_vaccines VALUES (268, 8);
INSERT INTO public.health_visits_vaccines VALUES (273, 7);
INSERT INTO public.health_visits_vaccines VALUES (273, 5);
INSERT INTO public.health_visits_vaccines VALUES (285, 8);
INSERT INTO public.health_visits_vaccines VALUES (285, 7);
INSERT INTO public.health_visits_vaccines VALUES (301, 8);
INSERT INTO public.health_visits_vaccines VALUES (309, 8);
INSERT INTO public.health_visits_vaccines VALUES (320, 8);
INSERT INTO public.health_visits_vaccines VALUES (339, 6);
INSERT INTO public.health_visits_vaccines VALUES (344, 6);
INSERT INTO public.health_visits_vaccines VALUES (348, 7);
INSERT INTO public.health_visits_vaccines VALUES (348, 5);
INSERT INTO public.health_visits_vaccines VALUES (348, 8);
INSERT INTO public.health_visits_vaccines VALUES (380, 8);
INSERT INTO public.health_visits_vaccines VALUES (380, 7);
INSERT INTO public.health_visits_vaccines VALUES (390, 6);
INSERT INTO public.health_visits_vaccines VALUES (396, 6);
INSERT INTO public.health_visits_vaccines VALUES (407, 5);
INSERT INTO public.health_visits_vaccines VALUES (407, 7);
INSERT INTO public.health_visits_vaccines VALUES (407, 8);
INSERT INTO public.health_visits_vaccines VALUES (418, 7);
INSERT INTO public.health_visits_vaccines VALUES (437, 8);
INSERT INTO public.health_visits_vaccines VALUES (437, 5);
INSERT INTO public.health_visits_vaccines VALUES (463, 5);
INSERT INTO public.health_visits_vaccines VALUES (463, 6);
INSERT INTO public.health_visits_vaccines VALUES (476, 5);
INSERT INTO public.health_visits_vaccines VALUES (476, 6);
INSERT INTO public.health_visits_vaccines VALUES (476, 8);
INSERT INTO public.health_visits_vaccines VALUES (498, 8);
INSERT INTO public.health_visits_vaccines VALUES (498, 7);
INSERT INTO public.health_visits_vaccines VALUES (498, 5);
INSERT INTO public.health_visits_vaccines VALUES (511, 8);
INSERT INTO public.health_visits_vaccines VALUES (511, 6);
INSERT INTO public.health_visits_vaccines VALUES (513, 6);
INSERT INTO public.health_visits_vaccines VALUES (513, 5);
INSERT INTO public.health_visits_vaccines VALUES (513, 8);
INSERT INTO public.health_visits_vaccines VALUES (516, 8);
INSERT INTO public.health_visits_vaccines VALUES (525, 8);
INSERT INTO public.health_visits_vaccines VALUES (525, 6);
INSERT INTO public.health_visits_vaccines VALUES (530, 8);
INSERT INTO public.health_visits_vaccines VALUES (530, 5);
INSERT INTO public.health_visits_vaccines VALUES (533, 8);
INSERT INTO public.health_visits_vaccines VALUES (540, 7);
INSERT INTO public.health_visits_vaccines VALUES (560, 7);
INSERT INTO public.health_visits_vaccines VALUES (566, 6);
INSERT INTO public.health_visits_vaccines VALUES (566, 8);
INSERT INTO public.health_visits_vaccines VALUES (570, 5);
INSERT INTO public.health_visits_vaccines VALUES (576, 8);
INSERT INTO public.health_visits_vaccines VALUES (576, 6);
INSERT INTO public.health_visits_vaccines VALUES (595, 3);
INSERT INTO public.health_visits_vaccines VALUES (595, 1);
INSERT INTO public.health_visits_vaccines VALUES (595, 2);
INSERT INTO public.health_visits_vaccines VALUES (603, 3);
INSERT INTO public.health_visits_vaccines VALUES (603, 2);
INSERT INTO public.health_visits_vaccines VALUES (618, 2);
INSERT INTO public.health_visits_vaccines VALUES (636, 3);
INSERT INTO public.health_visits_vaccines VALUES (659, 2);
INSERT INTO public.health_visits_vaccines VALUES (659, 4);
INSERT INTO public.health_visits_vaccines VALUES (670, 3);
INSERT INTO public.health_visits_vaccines VALUES (690, 4);
INSERT INTO public.health_visits_vaccines VALUES (690, 2);
INSERT INTO public.health_visits_vaccines VALUES (690, 1);
INSERT INTO public.health_visits_vaccines VALUES (695, 1);
INSERT INTO public.health_visits_vaccines VALUES (695, 3);
INSERT INTO public.health_visits_vaccines VALUES (698, 2);
INSERT INTO public.health_visits_vaccines VALUES (701, 4);
INSERT INTO public.health_visits_vaccines VALUES (723, 3);
INSERT INTO public.health_visits_vaccines VALUES (730, 3);
INSERT INTO public.health_visits_vaccines VALUES (730, 1);
INSERT INTO public.health_visits_vaccines VALUES (730, 4);
INSERT INTO public.health_visits_vaccines VALUES (765, 4);
INSERT INTO public.health_visits_vaccines VALUES (765, 1);
INSERT INTO public.health_visits_vaccines VALUES (774, 4);
INSERT INTO public.health_visits_vaccines VALUES (774, 3);
INSERT INTO public.health_visits_vaccines VALUES (774, 1);
INSERT INTO public.health_visits_vaccines VALUES (791, 4);
INSERT INTO public.health_visits_vaccines VALUES (791, 1);
INSERT INTO public.health_visits_vaccines VALUES (791, 2);
INSERT INTO public.health_visits_vaccines VALUES (805, 3);
INSERT INTO public.health_visits_vaccines VALUES (831, 4);
INSERT INTO public.health_visits_vaccines VALUES (845, 4);
INSERT INTO public.health_visits_vaccines VALUES (845, 1);
INSERT INTO public.health_visits_vaccines VALUES (849, 4);
INSERT INTO public.health_visits_vaccines VALUES (849, 2);
INSERT INTO public.health_visits_vaccines VALUES (860, 1);
INSERT INTO public.health_visits_vaccines VALUES (860, 2);
INSERT INTO public.health_visits_vaccines VALUES (866, 3);
INSERT INTO public.health_visits_vaccines VALUES (868, 4);
INSERT INTO public.health_visits_vaccines VALUES (868, 1);
INSERT INTO public.health_visits_vaccines VALUES (870, 2);
INSERT INTO public.health_visits_vaccines VALUES (870, 4);
INSERT INTO public.health_visits_vaccines VALUES (870, 1);
INSERT INTO public.health_visits_vaccines VALUES (874, 1);
INSERT INTO public.health_visits_vaccines VALUES (874, 3);
INSERT INTO public.health_visits_vaccines VALUES (882, 3);
INSERT INTO public.health_visits_vaccines VALUES (882, 2);
INSERT INTO public.health_visits_vaccines VALUES (889, 4);
INSERT INTO public.health_visits_vaccines VALUES (894, 2);
INSERT INTO public.health_visits_vaccines VALUES (894, 1);
INSERT INTO public.health_visits_vaccines VALUES (906, 1);
INSERT INTO public.health_visits_vaccines VALUES (906, 2);
INSERT INTO public.health_visits_vaccines VALUES (911, 4);
INSERT INTO public.health_visits_vaccines VALUES (911, 3);
INSERT INTO public.health_visits_vaccines VALUES (911, 2);
INSERT INTO public.health_visits_vaccines VALUES (913, 4);
INSERT INTO public.health_visits_vaccines VALUES (913, 2);
INSERT INTO public.health_visits_vaccines VALUES (913, 1);
INSERT INTO public.health_visits_vaccines VALUES (943, 2);
INSERT INTO public.health_visits_vaccines VALUES (943, 1);
INSERT INTO public.health_visits_vaccines VALUES (950, 4);
INSERT INTO public.health_visits_vaccines VALUES (950, 2);
INSERT INTO public.health_visits_vaccines VALUES (950, 1);
INSERT INTO public.health_visits_vaccines VALUES (961, 2);
INSERT INTO public.health_visits_vaccines VALUES (961, 3);
INSERT INTO public.health_visits_vaccines VALUES (970, 4);
INSERT INTO public.health_visits_vaccines VALUES (970, 3);
INSERT INTO public.health_visits_vaccines VALUES (970, 2);
INSERT INTO public.health_visits_vaccines VALUES (990, 2);
INSERT INTO public.health_visits_vaccines VALUES (990, 4);
INSERT INTO public.health_visits_vaccines VALUES (998, 4);
INSERT INTO public.health_visits_vaccines VALUES (998, 1);
INSERT INTO public.health_visits_vaccines VALUES (998, 3);
INSERT INTO public.health_visits_vaccines VALUES (1006, 4);
INSERT INTO public.health_visits_vaccines VALUES (1006, 1);
INSERT INTO public.health_visits_vaccines VALUES (1011, 2);
INSERT INTO public.health_visits_vaccines VALUES (1022, 3);
INSERT INTO public.health_visits_vaccines VALUES (1022, 1);
INSERT INTO public.health_visits_vaccines VALUES (1027, 4);
INSERT INTO public.health_visits_vaccines VALUES (1027, 1);
INSERT INTO public.health_visits_vaccines VALUES (1036, 2);
INSERT INTO public.health_visits_vaccines VALUES (1047, 4);
INSERT INTO public.health_visits_vaccines VALUES (1047, 3);
INSERT INTO public.health_visits_vaccines VALUES (1047, 2);
INSERT INTO public.health_visits_vaccines VALUES (1049, 4);
INSERT INTO public.health_visits_vaccines VALUES (1049, 1);
INSERT INTO public.health_visits_vaccines VALUES (1049, 3);
INSERT INTO public.health_visits_vaccines VALUES (1059, 1);
INSERT INTO public.health_visits_vaccines VALUES (1059, 2);
INSERT INTO public.health_visits_vaccines VALUES (1076, 3);
INSERT INTO public.health_visits_vaccines VALUES (1391, 9);
INSERT INTO public.health_visits_vaccines VALUES (1394, 9);
INSERT INTO public.health_visits_vaccines VALUES (1420, 9);
INSERT INTO public.health_visits_vaccines VALUES (1432, 9);
INSERT INTO public.health_visits_vaccines VALUES (1442, 9);
INSERT INTO public.health_visits_vaccines VALUES (1447, 9);
INSERT INTO public.health_visits_vaccines VALUES (1461, 9);
INSERT INTO public.health_visits_vaccines VALUES (1486, 9);
INSERT INTO public.health_visits_vaccines VALUES (1518, 9);
INSERT INTO public.health_visits_vaccines VALUES (1535, 10);
INSERT INTO public.health_visits_vaccines VALUES (1543, 9);
INSERT INTO public.health_visits_vaccines VALUES (1560, 9);
INSERT INTO public.health_visits_vaccines VALUES (1581, 9);
INSERT INTO public.health_visits_vaccines VALUES (1583, 9);


--
-- Data for Name: locations; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (1, 'House of Cats Helsingør', 1, '5790001000004', '41000001', '+45 49 21 10 01', 'helsingoer@houseofcats.example.test');
INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (2, 'House of Cats København', 2, '5790001000011', '41000138', '+45 49 21 10 02', 'koebenhavn@houseofcats.example.test');
INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (3, 'House of Cats Hillerød', 3, '5790001000028', '41000275', '+45 49 21 10 03', 'hilleroed@houseofcats.example.test');
INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (4, 'House of Cats Roskilde', 4, '5790001000035', '41000412', '+45 49 21 10 04', 'roskilde@houseofcats.example.test');
INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (5, 'House of Cats Køge', 5, '5790001000042', '41000549', '+45 49 21 10 05', 'koege@houseofcats.example.test');


--
-- Data for Name: races; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (1, 'Ukendt', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (2, 'Ukendt', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (3, 'Ukendt', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (4, 'Ukendt', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (5, 'Ukendt', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (6, 'Almindelig korthårskat', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (7, 'Almindelig langhårskat', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (8, 'Maine Coon', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (9, 'Britisk korthårskat', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (10, 'Ragdoll', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (11, 'Norsk skovkat', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (12, 'Siameser', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (13, 'Perser', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (14, 'Bengalkat', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (15, 'Blandet race', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (16, 'Labrador retriever', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (17, 'Golden retriever', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (18, 'Schæfer', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (19, 'Border collie', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (20, 'Gravhund', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (21, 'Fransk bulldog', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (22, 'Beagle', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (23, 'Cocker spaniel', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (24, 'Jack Russell-terrier', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (25, 'Puddel', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (26, 'Dansk-svensk gårdhund', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (27, 'Blandet race', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (28, 'Marsvin', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (29, 'Syrisk hamster', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (30, 'Dværghamster', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (31, 'Tamrotte', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (32, 'Tammus', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (33, 'Ørkenrotte', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (34, 'Chinchilla', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (35, 'Degu', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (36, 'Undulat', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (37, 'Nymfeparakit', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (38, 'Kanariefugl', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (39, 'Dværgpapegøje', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (40, 'Zebrafinke', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (41, 'Tam due', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (42, 'Grå jaco', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (43, 'Guldfisk', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (44, 'Guppy', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (45, 'Kampfisk', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (46, 'Platy', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (47, 'Molly', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (48, 'Neontetra', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (49, 'Pansermalle', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (50, 'Sebrafisk', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (51, 'Koi-karpe', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (52, 'Belgisk kæmpe', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (53, 'Dværgvædder', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (54, 'Blandet kaninrace', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (55, 'Løvehovedkanin', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (56, 'Mini rex', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (57, 'Nederlandsk dværgkanin', 5);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (58, 'Ukendt', 11);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (59, 'Ukendt', 12);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (60, 'Ukendt', 13);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (61, 'Ukendt', 14);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (62, 'Ukendt', 15);


--
-- Data for Name: rescue_bird; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.rescue_bird VALUES (381, true);
INSERT INTO public.rescue_bird VALUES (383, false);
INSERT INTO public.rescue_bird VALUES (384, true);
INSERT INTO public.rescue_bird VALUES (388, false);
INSERT INTO public.rescue_bird VALUES (389, true);
INSERT INTO public.rescue_bird VALUES (392, true);
INSERT INTO public.rescue_bird VALUES (393, false);
INSERT INTO public.rescue_bird VALUES (394, true);
INSERT INTO public.rescue_bird VALUES (396, false);
INSERT INTO public.rescue_bird VALUES (397, false);
INSERT INTO public.rescue_bird VALUES (399, true);
INSERT INTO public.rescue_bird VALUES (400, true);
INSERT INTO public.rescue_bird VALUES (403, false);
INSERT INTO public.rescue_bird VALUES (404, true);
INSERT INTO public.rescue_bird VALUES (408, true);
INSERT INTO public.rescue_bird VALUES (409, true);
INSERT INTO public.rescue_bird VALUES (413, false);
INSERT INTO public.rescue_bird VALUES (415, true);
INSERT INTO public.rescue_bird VALUES (418, true);
INSERT INTO public.rescue_bird VALUES (424, true);
INSERT INTO public.rescue_bird VALUES (425, true);
INSERT INTO public.rescue_bird VALUES (426, false);
INSERT INTO public.rescue_bird VALUES (427, false);
INSERT INTO public.rescue_bird VALUES (428, true);
INSERT INTO public.rescue_bird VALUES (430, true);
INSERT INTO public.rescue_bird VALUES (431, true);
INSERT INTO public.rescue_bird VALUES (432, true);
INSERT INTO public.rescue_bird VALUES (435, false);
INSERT INTO public.rescue_bird VALUES (436, false);
INSERT INTO public.rescue_bird VALUES (442, false);
INSERT INTO public.rescue_bird VALUES (443, true);
INSERT INTO public.rescue_bird VALUES (444, false);


--
-- Data for Name: rescue_cat; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.rescue_cat VALUES (1, NULL, true, true);
INSERT INTO public.rescue_cat VALUES (3, true, true, true);
INSERT INTO public.rescue_cat VALUES (4, true, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (5, true, false, false);
INSERT INTO public.rescue_cat VALUES (6, NULL, false, false);
INSERT INTO public.rescue_cat VALUES (7, true, false, false);
INSERT INTO public.rescue_cat VALUES (8, false, NULL, false);
INSERT INTO public.rescue_cat VALUES (9, false, NULL, true);
INSERT INTO public.rescue_cat VALUES (14, true, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (15, true, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (16, NULL, false, true);
INSERT INTO public.rescue_cat VALUES (18, false, true, NULL);
INSERT INTO public.rescue_cat VALUES (23, true, false, NULL);
INSERT INTO public.rescue_cat VALUES (25, true, true, false);
INSERT INTO public.rescue_cat VALUES (26, true, false, NULL);
INSERT INTO public.rescue_cat VALUES (28, false, true, NULL);
INSERT INTO public.rescue_cat VALUES (32, false, true, NULL);
INSERT INTO public.rescue_cat VALUES (33, false, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (34, NULL, NULL, false);
INSERT INTO public.rescue_cat VALUES (35, NULL, false, false);
INSERT INTO public.rescue_cat VALUES (39, NULL, true, true);
INSERT INTO public.rescue_cat VALUES (40, true, NULL, false);
INSERT INTO public.rescue_cat VALUES (43, NULL, true, true);
INSERT INTO public.rescue_cat VALUES (47, true, NULL, true);
INSERT INTO public.rescue_cat VALUES (49, true, true, false);
INSERT INTO public.rescue_cat VALUES (51, NULL, true, true);
INSERT INTO public.rescue_cat VALUES (54, true, NULL, false);
INSERT INTO public.rescue_cat VALUES (55, false, false, NULL);
INSERT INTO public.rescue_cat VALUES (57, true, true, false);
INSERT INTO public.rescue_cat VALUES (58, NULL, NULL, true);
INSERT INTO public.rescue_cat VALUES (59, true, false, NULL);
INSERT INTO public.rescue_cat VALUES (60, NULL, false, false);
INSERT INTO public.rescue_cat VALUES (61, true, NULL, true);
INSERT INTO public.rescue_cat VALUES (62, false, false, NULL);
INSERT INTO public.rescue_cat VALUES (63, true, true, true);
INSERT INTO public.rescue_cat VALUES (65, false, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (66, false, false, true);
INSERT INTO public.rescue_cat VALUES (67, false, true, false);
INSERT INTO public.rescue_cat VALUES (71, NULL, NULL, false);
INSERT INTO public.rescue_cat VALUES (72, NULL, true, NULL);
INSERT INTO public.rescue_cat VALUES (73, true, true, NULL);
INSERT INTO public.rescue_cat VALUES (74, NULL, true, NULL);
INSERT INTO public.rescue_cat VALUES (76, true, false, false);
INSERT INTO public.rescue_cat VALUES (77, true, NULL, false);
INSERT INTO public.rescue_cat VALUES (78, false, true, NULL);
INSERT INTO public.rescue_cat VALUES (79, true, true, NULL);
INSERT INTO public.rescue_cat VALUES (80, true, true, NULL);
INSERT INTO public.rescue_cat VALUES (84, false, NULL, true);
INSERT INTO public.rescue_cat VALUES (86, true, true, false);
INSERT INTO public.rescue_cat VALUES (87, false, NULL, false);
INSERT INTO public.rescue_cat VALUES (89, false, true, false);
INSERT INTO public.rescue_cat VALUES (92, true, true, true);
INSERT INTO public.rescue_cat VALUES (93, NULL, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (94, NULL, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (95, false, true, NULL);
INSERT INTO public.rescue_cat VALUES (98, NULL, true, true);
INSERT INTO public.rescue_cat VALUES (103, false, false, false);
INSERT INTO public.rescue_cat VALUES (105, false, NULL, true);
INSERT INTO public.rescue_cat VALUES (107, NULL, true, NULL);
INSERT INTO public.rescue_cat VALUES (110, true, NULL, false);
INSERT INTO public.rescue_cat VALUES (113, false, false, NULL);
INSERT INTO public.rescue_cat VALUES (115, NULL, true, false);
INSERT INTO public.rescue_cat VALUES (118, false, false, true);
INSERT INTO public.rescue_cat VALUES (119, true, NULL, false);
INSERT INTO public.rescue_cat VALUES (126, true, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (130, NULL, false, false);
INSERT INTO public.rescue_cat VALUES (135, true, true, false);
INSERT INTO public.rescue_cat VALUES (137, NULL, false, false);
INSERT INTO public.rescue_cat VALUES (138, true, false, NULL);
INSERT INTO public.rescue_cat VALUES (139, false, true, true);
INSERT INTO public.rescue_cat VALUES (140, NULL, false, NULL);
INSERT INTO public.rescue_cat VALUES (142, NULL, false, NULL);
INSERT INTO public.rescue_cat VALUES (143, true, NULL, NULL);
INSERT INTO public.rescue_cat VALUES (144, false, false, NULL);
INSERT INTO public.rescue_cat VALUES (147, false, NULL, false);
INSERT INTO public.rescue_cat VALUES (153, true, false, true);
INSERT INTO public.rescue_cat VALUES (155, false, true, NULL);
INSERT INTO public.rescue_cat VALUES (156, true, NULL, true);
INSERT INTO public.rescue_cat VALUES (157, true, true, true);
INSERT INTO public.rescue_cat VALUES (158, NULL, false, true);


--
-- Data for Name: rescue_dog; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.rescue_dog VALUES (163, false, false, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (166, NULL, true, 'moderat', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (169, true, true, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (170, false, true, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (174, true, false, 'højt', 'hus');
INSERT INTO public.rescue_dog VALUES (175, true, true, 'moderat', 'hus med have');
INSERT INTO public.rescue_dog VALUES (178, false, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (179, true, false, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (180, NULL, true, 'moderat', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (181, true, true, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (183, true, false, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (184, true, true, 'moderat', 'hus med have');
INSERT INTO public.rescue_dog VALUES (188, NULL, false, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (189, true, true, 'moderat', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (190, NULL, true, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (191, NULL, true, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (192, false, true, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (195, true, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (197, NULL, true, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (199, true, true, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (201, NULL, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (212, true, true, 'højt', 'hus');
INSERT INTO public.rescue_dog VALUES (214, false, true, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (218, true, false, 'moderat', 'hus med have');
INSERT INTO public.rescue_dog VALUES (219, NULL, true, 'højt', 'hus');
INSERT INTO public.rescue_dog VALUES (224, true, false, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (225, false, true, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (226, NULL, true, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (229, NULL, false, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (231, true, true, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (232, false, false, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (234, false, true, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (236, true, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (238, false, true, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (241, false, true, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (243, true, false, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (244, true, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (245, false, true, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (246, false, false, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (247, true, true, 'højt', 'hus');
INSERT INTO public.rescue_dog VALUES (249, false, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (250, true, true, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (251, false, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (252, NULL, true, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (253, NULL, true, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (255, NULL, true, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (256, true, false, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (257, NULL, true, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (258, NULL, false, 'moderat', 'hus med have');
INSERT INTO public.rescue_dog VALUES (259, false, false, 'højt', 'hus');
INSERT INTO public.rescue_dog VALUES (265, NULL, false, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (267, false, true, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (270, false, false, 'moderat', 'hus med have');
INSERT INTO public.rescue_dog VALUES (271, NULL, false, 'moderat', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (272, false, false, 'moderat', 'hus');
INSERT INTO public.rescue_dog VALUES (273, false, true, 'moderat', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (274, true, true, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (277, false, false, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (279, true, false, 'højt', 'hus');
INSERT INTO public.rescue_dog VALUES (280, true, false, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (281, true, false, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (282, false, false, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (285, NULL, false, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (286, false, true, 'højt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (288, true, true, 'højt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (290, false, true, 'lavt', 'hus');
INSERT INTO public.rescue_dog VALUES (291, NULL, true, 'moderat', 'hus med have');
INSERT INTO public.rescue_dog VALUES (292, true, false, 'lavt', 'lejlighed');
INSERT INTO public.rescue_dog VALUES (295, NULL, true, 'lavt', 'hus med have');
INSERT INTO public.rescue_dog VALUES (299, true, true, 'moderat', 'hus med have');


--
-- Data for Name: rescue_fish; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.rescue_fish VALUES (446  , false);
INSERT INTO public.rescue_fish VALUES (449, false);
INSERT INTO public.rescue_fish VALUES (450, false);
INSERT INTO public.rescue_fish VALUES (454, false);
INSERT INTO public.rescue_fish VALUES (459, false);
INSERT INTO public.rescue_fish VALUES (461, true);
INSERT INTO public.rescue_fish VALUES (464, false);
INSERT INTO public.rescue_fish VALUES (465, false);
INSERT INTO public.rescue_fish VALUES (470, false);
INSERT INTO public.rescue_fish VALUES (471, true);
INSERT INTO public.rescue_fish VALUES (472, false);
INSERT INTO public.rescue_fish VALUES (473, true);
INSERT INTO public.rescue_fish VALUES (475, false);
INSERT INTO public.rescue_fish VALUES (476, false);
INSERT INTO public.rescue_fish VALUES (477, false);
INSERT INTO public.rescue_fish VALUES (480, false);
INSERT INTO public.rescue_fish VALUES (481, false);
INSERT INTO public.rescue_fish VALUES (482, true);
INSERT INTO public.rescue_fish VALUES (483, false);
INSERT INTO public.rescue_fish VALUES (485, true);
INSERT INTO public.rescue_fish VALUES (486, false);
INSERT INTO public.rescue_fish VALUES (488, false);
INSERT INTO public.rescue_fish VALUES (491, true);
INSERT INTO public.rescue_fish VALUES (495, false);
INSERT INTO public.rescue_fish VALUES (498, false);
INSERT INTO public.rescue_fish VALUES (499, true);
INSERT INTO public.rescue_fish VALUES (500, false);


--
-- Data for Name: rescue_rodent; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.rescue_rodent VALUES (303, NULL, true, true);
INSERT INTO public.rescue_rodent VALUES (304, NULL, NULL, true);
INSERT INTO public.rescue_rodent VALUES (305, NULL, true, NULL);
INSERT INTO public.rescue_rodent VALUES (306, false, true, NULL);
INSERT INTO public.rescue_rodent VALUES (307, false, true, NULL);
INSERT INTO public.rescue_rodent VALUES (310, NULL, true, true);
INSERT INTO public.rescue_rodent VALUES (311, NULL, false, true);
INSERT INTO public.rescue_rodent VALUES (313, false, NULL, NULL);
INSERT INTO public.rescue_rodent VALUES (314, NULL, false, false);
INSERT INTO public.rescue_rodent VALUES (315, false, NULL, NULL);
INSERT INTO public.rescue_rodent VALUES (317, false, NULL, false);
INSERT INTO public.rescue_rodent VALUES (318, NULL, true, true);
INSERT INTO public.rescue_rodent VALUES (319, NULL, false, true);
INSERT INTO public.rescue_rodent VALUES (322, NULL, true, NULL);
INSERT INTO public.rescue_rodent VALUES (324, false, false, NULL);
INSERT INTO public.rescue_rodent VALUES (325, false, false, NULL);
INSERT INTO public.rescue_rodent VALUES (331, NULL, true, true);
INSERT INTO public.rescue_rodent VALUES (332, false, NULL, true);
INSERT INTO public.rescue_rodent VALUES (333, NULL, NULL, true);
INSERT INTO public.rescue_rodent VALUES (334, NULL, true, NULL);
INSERT INTO public.rescue_rodent VALUES (335, false, true, NULL);
INSERT INTO public.rescue_rodent VALUES (337, false, false, false);
INSERT INTO public.rescue_rodent VALUES (338, false, true, false);
INSERT INTO public.rescue_rodent VALUES (342, NULL, true, NULL);
INSERT INTO public.rescue_rodent VALUES (344, NULL, NULL, false);
INSERT INTO public.rescue_rodent VALUES (348, NULL, NULL, NULL);
INSERT INTO public.rescue_rodent VALUES (354, false, true, true);
INSERT INTO public.rescue_rodent VALUES (356, false, false, true);
INSERT INTO public.rescue_rodent VALUES (358, NULL, false, NULL);
INSERT INTO public.rescue_rodent VALUES (360, NULL, false, NULL);
INSERT INTO public.rescue_rodent VALUES (362, NULL, true, NULL);
INSERT INTO public.rescue_rodent VALUES (364, NULL, true, NULL);
INSERT INTO public.rescue_rodent VALUES (365, NULL, true, false);
INSERT INTO public.rescue_rodent VALUES (367, false, true, NULL);
INSERT INTO public.rescue_rodent VALUES (370, false, true, NULL);
INSERT INTO public.rescue_rodent VALUES (371, false, NULL, false);
INSERT INTO public.rescue_rodent VALUES (372, NULL, NULL, false);
INSERT INTO public.rescue_rodent VALUES (375, NULL, NULL, true);
INSERT INTO public.rescue_rodent VALUES (379, false, false, true);
INSERT INTO public.rescue_rodent VALUES (380, NULL, NULL, true);


--
-- Data for Name: rescues; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (163, 'Hannibal', '2024-07-26', 'Han', NULL, NULL, 1200.00, 11.46, 'Trefarvet', '2022-11-30', NULL, NULL, NULL, NULL, 17, 1, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (166, 'Matilde', '2024-11-25', 'Hun', false, NULL, 1200.00, 37.01, 'Cremefarvet', NULL, true, NULL, true, NULL, 20, 3, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (169, 'Mimose', '2025-12-12', 'Hun', false, NULL, 1200.00, 39.28, 'Cremefarvet', '2024-01-24', NULL, false, true, NULL, 1, 3, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (170, 'Uffe', '2025-02-07', 'Han', NULL, NULL, 1200.00, 10.51, 'Sort og tanfarvet', '2020-02-02', false, true, true, NULL, 21, 4, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (174, 'Cleo', '2026-04-15', 'Hun', false, NULL, 1200.00, 22.27, 'Brun', NULL, false, true, NULL, NULL, 26, 3, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (175, 'Lurifax', '2026-02-05', 'Han', NULL, NULL, 2200.00, 18.03, 'Cremefarvet', '2024-09-02', true, NULL, NULL, NULL, 24, 3, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (178, 'Lærke', '2025-05-06', 'Hun', true, NULL, 2500.00, 25.09, 'Hvid og brun', '2022-10-18', false, NULL, NULL, NULL, 27, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (179, 'Flora', '2024-12-23', 'Hun', false, NULL, 1200.00, 34.49, 'Brun', '2017-06-16', false, NULL, true, NULL, 20, 3, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (180, 'Zenia', '2024-02-11', 'Hun', true, NULL, 1800.00, 27.41, 'Sort og tanfarvet', '2015-01-14', false, NULL, true, NULL, 17, 2, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (181, 'Buster', '2025-06-13', 'Han', NULL, NULL, 1800.00, 37.94, 'Trefarvet', NULL, true, true, NULL, NULL, 26, 2, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (183, 'Nougat', '2024-07-06', 'Han', NULL, NULL, 2500.00, 19.14, 'Cremefarvet', '2015-09-15', true, true, true, NULL, 18, 4, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (184, 'Baloo', '2026-05-28', 'Han', true, NULL, 2500.00, 10.41, 'Grå', '2019-01-02', true, true, NULL, NULL, 24, 1, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (188, 'Timotej', '2024-03-05', 'Hun', true, NULL, 2500.00, 11.40, 'Gylden', '2019-03-22', true, false, false, NULL, 26, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (189, 'Ida', '2024-10-23', 'Hun', NULL, NULL, 1200.00, 6.33, 'Gylden', '2020-04-29', NULL, false, true, NULL, 26, 5, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (190, 'Mælkebøtte', '2026-01-06', 'Hun', true, NULL, 2200.00, 24.62, 'Gylden', '2016-07-18', true, true, true, NULL, 23, 5, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (191, 'Rabalder', '2025-09-03', 'Han', NULL, NULL, 2200.00, 30.00, 'Gylden', NULL, true, NULL, NULL, NULL, 16, 4, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (192, 'Kløver', '2025-08-24', 'Hun', NULL, NULL, 1200.00, 35.77, 'Trefarvet', NULL, NULL, true, false, NULL, 20, 5, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (195, 'Nohr', '2025-11-14', 'Han', false, NULL, 1500.00, 5.76, 'Gylden', '2022-07-25', true, false, true, NULL, 16, 3, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (197, 'Tessa', '2025-10-25', 'Hun', NULL, NULL, 2500.00, 9.95, 'Sort og tanfarvet', '2022-12-21', true, false, NULL, NULL, 24, 3, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (199, 'Primula', '2025-05-12', 'Hun', false, NULL, 1200.00, 7.94, 'Gylden', '2021-02-26', NULL, true, true, NULL, 16, 4, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (201, 'Pelle', '2025-11-17', 'Han', false, NULL, 1500.00, 22.28, 'Sort og tanfarvet', '2023-07-02', true, true, NULL, NULL, 22, 4, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (212, 'Dexter', '2026-01-24', 'Han', true, NULL, 2200.00, 8.51, 'Sort og tanfarvet', '2023-12-02', NULL, NULL, NULL, NULL, 19, 1, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (214, 'Nero', '2025-06-10', 'Han', false, NULL, 1200.00, 4.24, 'Gylden', NULL, false, true, false, NULL, 22, 5, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (218, 'Pippi', '2026-03-02', 'Hun', true, NULL, 1200.00, 30.31, 'Hvid og brun', '2025-09-29', true, NULL, NULL, NULL, 26, 1, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (219, 'Misty', '2026-04-16', 'Hun', false, NULL, 1500.00, 24.76, 'Hvid og brun', '2025-09-13', true, true, false, NULL, 20, 4, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (224, 'Blåbær', '2024-09-12', 'Han', NULL, NULL, 1500.00, 18.04, 'Hvid og brun', '2022-05-30', true, NULL, NULL, NULL, 26, 3, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (225, 'Skadi', '2025-12-25', 'Hun', true, NULL, 2200.00, 35.80, 'Gylden', '2019-04-23', true, true, NULL, NULL, 20, 4, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (226, 'Malte', '2024-11-20', 'Han', true, NULL, 1500.00, 39.84, 'Gylden', '2018-07-04', true, false, true, NULL, 21, 1, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (229, 'Amanda', '2024-08-28', 'Hun', true, NULL, 2200.00, 36.71, 'Gylden', '2023-05-07', false, false, NULL, NULL, 24, 5, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (231, 'Tintin', '2025-03-17', 'Han', false, NULL, 2200.00, 38.26, 'Grå', '2022-09-09', NULL, true, false, NULL, 16, 2, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (232, 'Plet', '2024-03-10', 'Han', false, NULL, 1500.00, 30.80, 'Sort og tanfarvet', '2023-09-05', true, true, true, NULL, 27, 2, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (234, 'Ingolf', '2024-11-26', 'Han', false, NULL, 2500.00, 17.25, 'Grå', '2016-12-19', false, true, true, NULL, 21, 1, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (236, 'Sylvia', '2024-04-18', 'Hun', false, NULL, 1800.00, 8.21, 'Hvid og brun', '2018-10-11', NULL, NULL, false, NULL, 20, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (238, 'Coco', '2026-05-20', 'Hun', false, NULL, 1200.00, 8.67, 'Brun', '2024-11-16', true, NULL, true, NULL, 18, 3, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (241, 'Nellike', '2024-07-11', 'Hun', true, NULL, 1800.00, 21.01, 'Cremefarvet', '2023-12-21', true, NULL, NULL, NULL, 19, 4, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (243, 'Molly', '2024-07-03', 'Hun', true, NULL, 1200.00, 24.87, 'Cremefarvet', '2020-08-24', NULL, false, false, NULL, 26, 3, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (244, 'Nusse', '2026-02-27', 'Han', NULL, NULL, 1500.00, 19.08, 'Sort', '2019-11-17', true, false, false, NULL, 22, 2, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (245, 'Viola', '2024-07-14', 'Hun', true, NULL, 1200.00, 11.46, 'Sort og tanfarvet', NULL, true, true, false, NULL, 16, 4, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (246, 'Pernille', '2025-08-10', 'Hun', false, NULL, 1500.00, 25.61, 'Hvid og brun', '2018-10-17', false, false, true, NULL, 23, 2, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (247, 'Mango', '2025-06-29', 'Han', false, NULL, 1800.00, 16.58, 'Hvid og brun', '2024-08-01', true, false, true, NULL, 20, 2, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (249, 'Ambrosius', '2025-08-21', 'Han', true, NULL, 1500.00, 15.59, 'Sort', '2020-10-14', NULL, true, true, NULL, 24, 5, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (250, 'Gråben', '2026-01-29', 'Han', false, NULL, 1500.00, 17.29, 'Sort og tanfarvet', '2016-03-26', true, false, true, NULL, 20, 3, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (251, 'Ørvar', '2025-12-18', 'Han', false, NULL, 1500.00, 14.12, 'Trefarvet', '2021-08-21', NULL, NULL, false, NULL, 24, 5, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (252, 'Krumme', '2024-09-17', 'Hun', true, NULL, 2500.00, 36.63, 'Gylden', '2018-04-10', true, false, true, NULL, 19, 1, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (253, 'Juno', '2024-04-26', 'Hun', true, NULL, 2500.00, 13.01, 'Trefarvet', '2018-07-16', true, NULL, false, NULL, 22, 5, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (255, 'Quintus', '2025-09-14', 'Han', true, NULL, 2200.00, 40.86, 'Trefarvet', '2024-01-01', true, NULL, true, NULL, 1, 4, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (256, 'Pondus', '2026-05-31', 'Han', true, NULL, 1200.00, 7.35, 'Hvid og brun', NULL, true, true, NULL, NULL, 25, 2, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (257, 'Kirsebær', '2024-11-16', 'Hun', true, NULL, 1500.00, 6.46, 'Cremefarvet', NULL, true, NULL, NULL, NULL, 17, 5, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (258, 'Siri', '2026-03-22', 'Hun', NULL, NULL, 1500.00, 34.87, 'Grå', '2019-03-12', false, true, true, NULL, 25, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (259, 'Dagmar', '2024-12-28', 'Hun', true, NULL, 2200.00, 35.26, 'Gylden', '2021-06-27', false, NULL, true, NULL, 17, 2, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (265, 'Sasha', '2026-06-29', 'Hun', NULL, NULL, 1200.00, 31.98, 'Hvid og brun', '2023-10-18', false, true, false, NULL, 1, 5, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (267, 'Elvira', '2024-05-23', 'Hun', NULL, NULL, 1500.00, 6.85, 'Cremefarvet', '2015-05-13', NULL, false, false, NULL, 22, 5, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (270, 'Bella', '2026-04-06', 'Hun', NULL, NULL, 1500.00, 11.88, 'Hvid og brun', '2025-05-05', true, true, NULL, NULL, 24, 1, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (271, 'Solbær', '2024-02-27', 'Hun', true, NULL, 2500.00, 25.31, 'Grå', '2020-11-28', true, NULL, false, NULL, 21, 3, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (272, 'Simba', '2025-05-02', 'Han', true, NULL, 1200.00, 27.87, 'Cremefarvet', NULL, true, NULL, true, NULL, 21, 4, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (273, 'Figaro', '2025-06-14', 'Han', NULL, NULL, 2500.00, 35.24, 'Sort', '2022-04-05', true, false, NULL, NULL, 25, 1, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (274, 'Bongo', '2025-10-27', 'Han', true, NULL, 2500.00, 40.59, 'Gylden', '2017-03-04', true, NULL, NULL, NULL, 22, 1, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (277, 'Kanel', '2026-06-18', 'Han', true, NULL, 1800.00, 31.55, 'Cremefarvet', '2026-02-06', NULL, true, NULL, NULL, 23, 2, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (279, 'Vigga', '2024-08-13', 'Hun', false, NULL, 1500.00, 36.91, 'Hvid og brun', '2021-12-01', false, NULL, false, NULL, 20, 5, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (280, 'Tulle', '2025-12-07', 'Hun', NULL, NULL, 2200.00, 38.39, 'Sort', '2024-08-28', true, false, false, NULL, 24, 4, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (281, 'Sukkertop', '2025-03-31', 'Hun', true, NULL, 2500.00, 34.45, 'Brun', NULL, true, false, NULL, NULL, 1, 2, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (282, 'Gulliver', '2024-07-23', 'Han', true, NULL, 1800.00, 37.47, 'Gylden', NULL, NULL, false, true, NULL, 23, 3, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (285, 'Pixie', '2024-12-03', 'Hun', true, NULL, 1200.00, 25.81, 'Grå', '2024-04-01', false, true, false, NULL, 23, 5, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (286, 'Snoopy', '2024-01-05', 'Han', true, NULL, 2200.00, 31.07, 'Grå', '2023-01-11', false, false, true, NULL, 24, 1, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (288, 'Ragna', '2024-03-14', 'Hun', true, NULL, 2500.00, 22.23, 'Gylden', '2015-09-02', true, NULL, false, NULL, 21, 1, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (290, 'Bertram', '2024-03-03', 'Han', NULL, NULL, 2500.00, 35.37, 'Cremefarvet', NULL, false, NULL, NULL, NULL, 23, 5, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (291, 'Tora', '2025-02-01', 'Hun', true, NULL, 2200.00, 11.12, 'Cremefarvet', '2018-08-22', true, NULL, NULL, NULL, 18, 4, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (292, 'Pirat', '2024-08-27', 'Han', true, NULL, 1500.00, 19.26, 'Cremefarvet', '2023-01-17', true, true, NULL, NULL, 16, 3, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (295, 'Rosmarin', '2024-07-09', 'Hun', NULL, NULL, 1500.00, 36.08, 'Gylden', '2015-07-23', true, false, true, NULL, 27, 3, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (299, 'Gimli', '2024-03-29', 'Han', NULL, NULL, 1500.00, 21.83, 'Cremefarvet', '2019-10-21', NULL, false, true, NULL, 18, 1, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (3, 'Blomst', '2024-03-24', 'Hun', NULL, NULL, 650.00, 2.52, 'Sort og hvid', NULL, true, false, false, NULL, 13, 1, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (5, 'Tyge', '2025-11-08', 'Han', true, NULL, 800.00, 5.49, 'Cremefarvet', '2023-05-05', NULL, NULL, false, NULL, 6, 4, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (6, 'Torden', '2025-07-29', 'Han', false, NULL, 800.00, 2.43, 'Hvid', '2016-01-15', false, true, true, NULL, 14, 4, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (7, 'Rugbrød', '2024-05-30', 'Han', false, NULL, 650.00, 2.64, 'Rød', '2018-04-20', true, true, true, NULL, 6, 1, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (8, 'Safran', '2024-01-21', 'Han', NULL, NULL, 1250.00, 2.52, 'Brunstribet', '2023-03-22', false, false, false, NULL, 12, 3, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (9, 'Nete', '2025-12-24', 'Hun', NULL, NULL, 800.00, 2.88, 'Skjoldet', '2024-09-04', true, false, NULL, NULL, 6, 1, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (14, 'Chili', '2026-05-14', 'Hun', true, NULL, 1100.00, 7.29, 'Sort og hvid', '2024-08-21', false, NULL, NULL, NULL, 8, 4, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (15, 'Felix', '2026-03-10', 'Han', true, NULL, 1250.00, 3.28, 'Rød', '2024-04-09', NULL, true, NULL, NULL, 2, 3, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (18, 'Salomon', '2025-12-10', 'Han', false, NULL, 950.00, 2.43, 'Hvid', NULL, true, true, NULL, NULL, 2, 4, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (23, 'Bastian', '2026-06-05', 'Han', true, NULL, 950.00, 2.80, 'Sort og hvid', '2016-08-31', true, true, true, NULL, 12, 5, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (25, 'Humle', '2025-07-08', 'Han', true, NULL, 800.00, 2.48, 'Gråstribet', '2023-05-08', false, true, false, NULL, 9, 4, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (26, 'Saga', '2024-09-19', 'Hun', false, NULL, 1100.00, 7.42, 'Gråstribet', '2019-10-27', true, true, true, NULL, 6, 1, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (28, 'Brumle', '2024-08-15', 'Han', false, NULL, 950.00, 6.49, 'Skjoldet', '2022-01-20', true, true, false, NULL, 8, 5, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (32, 'Njord', '2025-02-24', 'Han', true, NULL, 800.00, 4.78, 'Cremefarvet', '2019-06-05', true, false, false, NULL, 2, 4, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (33, 'Oliver', '2024-12-08', 'Han', NULL, NULL, 1100.00, 3.03, 'Brunstribet', NULL, true, false, true, NULL, 10, 2, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (34, 'Gandalf', '2025-07-09', 'Han', false, NULL, 800.00, 3.69, 'Gråstribet', '2024-02-02', NULL, true, true, NULL, 11, 4, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (35, 'Eddie', '2025-01-20', 'Han', NULL, NULL, 1100.00, 5.79, 'Rød', '2018-08-27', true, true, true, NULL, 9, 4, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (39, 'Vitus', '2025-10-27', 'Han', true, NULL, 950.00, 2.55, 'Brunstribet', '2020-08-02', NULL, true, NULL, NULL, 8, 3, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (40, 'Tjalfe', '2026-01-30', 'Han', NULL, NULL, 1250.00, 7.32, 'Hvid', NULL, false, NULL, true, NULL, 7, 4, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (43, 'Skipper', '2025-04-18', 'Han', true, NULL, 800.00, 6.59, 'Skjoldet', '2021-06-09', true, false, false, NULL, 13, 1, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (47, 'Ægir', '2026-04-12', 'Han', false, NULL, 1250.00, 7.13, 'Hvid', '2022-12-28', true, false, NULL, NULL, 14, 2, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (49, 'Jarl', '2024-04-19', 'Han', true, NULL, 1100.00, 7.28, 'Gråstribet', '2017-08-19', true, NULL, NULL, NULL, 8, 5, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (51, 'Tiger', '2025-06-18', 'Han', true, NULL, 950.00, 4.29, 'Rød', '2019-09-09', true, NULL, false, NULL, 14, 4, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (54, 'Mogens', '2026-04-13', 'Han', true, NULL, 1100.00, 6.15, 'Gråstribet', '2018-02-02', true, true, true, NULL, 6, 5, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (55, 'Bobo', '2025-10-29', 'Han', true, NULL, 950.00, 3.16, 'Brunstribet', '2021-09-29', false, true, true, NULL, 10, 1, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (57, 'Kiwi', '2024-11-18', 'Han', true, NULL, 950.00, 6.44, 'Sort og hvid', NULL, NULL, true, false, NULL, 2, 2, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (58, 'Gry', '2025-07-19', 'Hun', NULL, NULL, 800.00, 4.11, 'Sort og hvid', '2024-08-24', true, NULL, NULL, NULL, 7, 4, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (60, 'Rune', '2025-02-20', 'Han', NULL, NULL, 800.00, 7.01, 'Skjoldet', NULL, NULL, false, false, NULL, 10, 2, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (61, 'Ønske', '2024-11-24', 'Hun', true, NULL, 800.00, 2.60, 'Gråstribet', NULL, false, true, true, NULL, 12, 4, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (62, 'Agnete', '2024-02-20', 'Hun', true, NULL, 1100.00, 3.21, 'Sort og hvid', '2022-07-29', false, NULL, NULL, NULL, 11, 4, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (63, 'Alma', '2025-11-30', 'Hun', NULL, NULL, 950.00, 5.64, 'Gråstribet', '2025-05-12', NULL, NULL, true, NULL, 12, 2, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (65, 'Snefrid', '2025-11-21', 'Hun', true, NULL, 950.00, 6.36, 'Cremefarvet', '2020-02-05', NULL, NULL, NULL, NULL, 12, 1, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (66, 'Nappo', '2026-02-20', 'Han', true, NULL, 950.00, 7.09, 'Brunstribet', '2017-02-28', true, NULL, false, NULL, 10, 1, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (67, 'Bellis', '2024-06-06', 'Hun', true, NULL, 800.00, 3.66, 'Hvid', '2023-12-03', true, false, false, NULL, 14, 5, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (71, 'Smilla', '2026-05-20', 'Hun', NULL, NULL, 650.00, 3.53, 'Gråstribet', '2021-12-10', true, true, false, NULL, 12, 4, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (72, 'Sigurd', '2024-04-28', 'Han', true, NULL, 950.00, 4.89, 'Brunstribet', '2014-07-16', true, true, true, NULL, 7, 3, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (73, 'Karla', '2024-01-29', 'Hun', false, NULL, 950.00, 6.63, 'Cremefarvet', '2017-12-16', true, true, NULL, NULL, 15, 4, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (74, 'Melisse', '2024-01-12', 'Hun', true, NULL, 650.00, 3.41, 'Sort', '2022-10-08', NULL, NULL, NULL, NULL, 14, 1, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (76, 'Storm', '2025-08-22', 'Han', true, NULL, 800.00, 6.90, 'Gråstribet', '2015-10-15', false, true, true, NULL, 15, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (77, 'Maja', '2025-07-01', 'Hun', false, NULL, 650.00, 5.74, 'Sort og hvid', '2023-02-19', true, NULL, true, NULL, 6, 4, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (78, 'Dryp', '2024-02-23', 'Hun', NULL, NULL, 1100.00, 4.32, 'Skjoldet', NULL, false, false, false, NULL, 8, 1, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (80, 'Fennikel', '2025-06-24', 'Hun', true, NULL, 800.00, 5.38, 'Hvid', '2020-12-07', true, true, true, NULL, 7, 2, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (84, 'Charlie', '2026-03-12', 'Han', true, NULL, 650.00, 7.08, 'Skjoldet', '2023-03-02', false, false, false, NULL, 12, 4, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (86, 'Solveig', '2024-12-03', 'Hun', NULL, NULL, 950.00, 4.45, 'Brunstribet', '2017-04-22', true, true, false, NULL, 10, 3, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (87, 'Vilda', '2024-04-13', 'Hun', false, NULL, 950.00, 3.89, 'Cremefarvet', '2018-04-05', false, NULL, false, NULL, 9, 1, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (89, 'Pjevs', '2024-02-02', 'Han', NULL, NULL, 1100.00, 4.95, 'Gråstribet', NULL, true, NULL, NULL, NULL, 2, 4, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (92, 'Moses', '2025-07-21', 'Han', false, NULL, 950.00, 7.11, 'Cremefarvet', '2015-12-29', true, false, false, NULL, 14, 2, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (93, 'Tyra', '2026-03-16', 'Hun', true, NULL, 1250.00, 6.74, 'Hvid', '2019-01-30', NULL, false, NULL, NULL, 8, 4, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (94, 'Pebber', '2025-04-07', 'Han', true, NULL, 650.00, 7.03, 'Sort', '2022-08-12', true, true, NULL, NULL, 15, 5, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (95, 'Egon', '2024-11-22', 'Han', false, NULL, 1100.00, 5.37, 'Sort og hvid', '2014-12-21', true, true, true, NULL, 8, 5, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (98, 'Liva', '2025-01-10', 'Hun', NULL, NULL, 800.00, 5.77, 'Brunstribet', '2023-10-09', true, NULL, false, NULL, 7, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (103, 'Vega', '2024-02-25', 'Hun', false, NULL, 1250.00, 4.21, 'Brunstribet', '2014-09-01', true, true, true, NULL, 6, 1, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (105, 'Merlin', '2026-03-07', 'Han', true, NULL, 650.00, 7.46, 'Gråstribet', '2021-12-09', true, true, true, NULL, 13, 2, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (107, 'Jasmin', '2024-04-07', 'Hun', true, NULL, 800.00, 4.72, 'Skjoldet', '2022-05-09', NULL, true, false, NULL, 7, 2, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (110, 'Dis', '2025-02-02', 'Hun', false, NULL, 800.00, 2.56, 'Brunstribet', '2024-04-21', true, true, false, NULL, 12, 4, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (113, 'Tusindfryd', '2026-02-23', 'Hun', true, NULL, 650.00, 5.78, 'Sort', '2024-10-09', true, true, true, NULL, 11, 3, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (115, 'Waldo', '2024-04-26', 'Han', false, NULL, 650.00, 5.17, 'Gråstribet', '2019-06-17', false, true, NULL, NULL, 11, 2, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (118, 'Fyrtøj', '2025-08-13', 'Han', false, NULL, 800.00, 5.80, 'Skjoldet', '2022-09-16', false, NULL, NULL, NULL, 2, 1, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (119, 'Thyra', '2024-01-14', 'Hun', true, NULL, 1250.00, 4.92, 'Brunstribet', '2016-07-21', false, false, NULL, NULL, 6, 4, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (126, 'Barnaby', '2025-02-05', 'Han', false, NULL, 800.00, 6.22, 'Rød', '2024-01-01', NULL, true, false, NULL, 2, 1, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (130, 'Tarzan', '2024-11-10', 'Han', NULL, NULL, 950.00, 3.95, 'Sort', '2016-02-16', true, false, true, NULL, 11, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (135, 'Fanny', '2025-05-05', 'Hun', NULL, NULL, 650.00, 6.15, 'Sort', '2018-11-03', true, NULL, NULL, NULL, 12, 3, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (137, 'Vera', '2024-07-19', 'Hun', true, NULL, 1100.00, 3.59, 'Cremefarvet', '2014-09-20', true, NULL, true, NULL, 11, 3, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (138, 'Spot', '2024-11-29', 'Han', true, NULL, 1250.00, 4.94, 'Brunstribet', NULL, true, true, false, NULL, 7, 3, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (139, 'Orion', '2026-03-06', 'Han', true, NULL, 650.00, 6.29, 'Gråstribet', '2017-02-18', true, NULL, false, NULL, 11, 4, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (140, 'Kaspar', '2024-04-26', 'Han', true, NULL, 950.00, 6.36, 'Sort', '2021-02-05', true, true, true, NULL, 12, 2, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (142, 'Isolde', '2026-05-23', 'Hun', NULL, NULL, 650.00, 2.82, 'Hvid', '2017-11-02', NULL, true, true, NULL, 7, 5, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (143, 'Prikken', '2026-03-08', 'Hun', false, NULL, 950.00, 2.87, 'Brunstribet', '2024-10-12', NULL, NULL, false, NULL, 13, 4, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (144, 'Gudrun', '2025-10-09', 'Hun', false, NULL, 1100.00, 3.50, 'Skjoldet', '2024-04-13', false, NULL, NULL, NULL, 11, 4, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (147, 'Theis', '2025-02-06', 'Han', true, NULL, 1250.00, 6.45, 'Gråstribet', '2019-07-26', true, NULL, NULL, NULL, 8, 5, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (153, 'Vaks', '2026-06-25', 'Han', NULL, NULL, 950.00, 3.15, 'Brunstribet', '2024-03-12', false, NULL, NULL, NULL, 15, 1, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (155, 'Honning', '2025-09-11', 'Hun', NULL, NULL, 950.00, 6.47, 'Gråstribet', '2016-10-07', true, NULL, false, NULL, 15, 4, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (156, 'Kiki', '2024-03-15', 'Hun', false, NULL, 800.00, 6.78, 'Sort og hvid', '2022-01-21', true, false, NULL, NULL, 14, 5, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (157, 'Brombær', '2026-06-18', 'Hun', true, NULL, 1100.00, 7.40, 'Rød', '2022-03-18', true, NULL, true, NULL, 10, 1, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (158, 'Paprika', '2024-12-25', 'Hun', true, NULL, 1250.00, 5.07, 'Hvid', '2015-12-17', true, NULL, true, NULL, 15, 1, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (305, 'Pia', '2024-12-12', 'Hun', NULL, NULL, 100.00, 0.06, 'Hvid', '2023-03-09', true, NULL, true, NULL, 30, 5, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (306, 'Akvarel', '2024-11-18', 'Hun', NULL, NULL, 200.00, 0.45, 'Gylden', '2023-07-14', true, true, true, NULL, 31, 2, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (310, 'Filur', '2026-02-18', 'Han', NULL, NULL, 250.00, 0.21, 'Agouti', '2025-05-26', true, NULL, true, NULL, 35, 3, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (311, 'Jeppe', '2025-11-09', 'Han', NULL, NULL, 300.00, 0.25, 'Gylden', '2023-06-06', NULL, true, false, NULL, 35, 3, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (313, 'Milo', '2024-05-08', 'Han', NULL, NULL, 100.00, 0.75, 'Hvid', '2023-03-20', NULL, NULL, NULL, NULL, 34, 4, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (314, 'Rollon', '2024-01-19', 'Han', NULL, NULL, 150.00, 0.04, 'Brun', '2022-05-26', true, true, NULL, NULL, 30, 5, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (315, 'Frode', '2024-02-06', 'Han', NULL, NULL, 200.00, 0.16, 'Gylden', '2021-07-19', true, true, NULL, NULL, 5, 3, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (317, 'Krudt', '2024-06-01', 'Han', NULL, NULL, 100.00, 0.49, 'Brun', '2023-05-29', true, true, true, NULL, 34, 4, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (318, 'Hera', '2025-02-14', 'Hun', NULL, NULL, 100.00, 0.71, 'Gylden', '2022-12-19', true, true, false, NULL, 34, 1, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (319, 'Bettina', '2026-05-16', 'Hun', NULL, NULL, 200.00, 0.19, 'Gylden', '2025-01-12', NULL, false, NULL, NULL, 29, 4, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (322, 'Huggin', '2026-05-01', 'Han', NULL, NULL, 200.00, 0.04, 'Grå', '2024-08-16', true, NULL, true, NULL, 30, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (324, 'Kompas', '2024-07-26', 'Han', NULL, NULL, 200.00, 0.05, 'Brun', '2024-04-06', true, false, false, NULL, 30, 3, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (331, 'Tobias', '2025-07-15', 'Han', NULL, NULL, 250.00, 1.11, 'Agouti', NULL, NULL, NULL, true, NULL, 28, 4, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (332, 'Aurora', '2024-07-18', 'Hun', NULL, NULL, 250.00, 0.49, 'Gylden', NULL, NULL, NULL, true, NULL, 34, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (333, 'Bølle', '2025-01-01', 'Han', NULL, NULL, 150.00, 0.19, 'Gylden', NULL, NULL, NULL, false, NULL, 35, 5, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (334, 'Mufle', '2025-02-22', 'Han', NULL, NULL, 100.00, 0.06, 'Hvid', '2023-09-29', false, false, true, NULL, 30, 5, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (335, 'Mira', '2025-03-05', 'Hun', NULL, NULL, 150.00, 0.09, 'Agouti', '2024-03-23', true, false, false, NULL, 33, 5, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (337, 'Fauna', '2026-06-14', 'Hun', NULL, NULL, 300.00, 0.09, 'Gylden', '2025-02-27', NULL, true, NULL, NULL, 33, 3, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (338, 'Anton', '2026-05-03', 'Han', NULL, NULL, 200.00, 0.66, 'Hvid', '2024-05-15', NULL, NULL, true, NULL, 5, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (342, 'Gunhild', '2024-08-03', 'Hun', NULL, NULL, 300.00, 0.04, 'Hvid', '2023-02-24', true, true, false, NULL, 30, 5, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (344, 'Basilikum', '2024-02-05', 'Han', NULL, NULL, 100.00, 0.21, 'Grå', '2022-02-05', true, false, false, NULL, 5, 2, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (348, 'Jonna', '2026-02-01', 'Hun', NULL, NULL, 100.00, 0.17, 'Gylden', '2025-03-29', true, false, NULL, NULL, 29, 5, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (354, 'Skovmær', '2026-02-05', 'Hun', NULL, NULL, 100.00, 0.25, 'Agouti', '2025-01-14', false, false, false, NULL, 35, 4, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (356, 'Sylvester', '2024-06-15', 'Han', NULL, NULL, 250.00, 0.56, 'Brun', '2024-02-12', true, true, true, NULL, 31, 2, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (358, 'Pingo', '2024-07-22', 'Han', NULL, NULL, 100.00, 0.07, 'Gylden', '2023-05-30', true, NULL, true, NULL, 33, 1, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (362, 'Fenris', '2024-03-15', 'Han', NULL, NULL, 250.00, 0.34, 'Grå', '2022-05-24', true, false, false, NULL, 5, 4, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (364, 'Gerda', '2026-02-01', 'Hun', NULL, NULL, 150.00, 0.06, 'Gylden', '2024-03-28', true, true, false, NULL, 30, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (365, 'Ingrid', '2024-01-19', 'Hun', NULL, NULL, 250.00, 0.04, 'Gylden', '2022-05-24', true, false, false, NULL, 32, 3, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (367, 'Estrid', '2025-07-08', 'Hun', NULL, NULL, 150.00, 0.98, 'Agouti', '2024-05-05', true, false, NULL, NULL, 28, 3, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (370, 'Lakrima', '2026-05-18', 'Hun', NULL, NULL, 300.00, 0.71, 'Agouti', '2025-10-17', true, true, false, NULL, 5, 4, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (371, 'Vimmer', '2024-04-21', 'Han', NULL, NULL, 300.00, 0.90, 'Sort og hvid', '2022-02-01', NULL, false, true, NULL, 28, 2, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (372, 'Gizmo', '2024-03-03', 'Han', NULL, NULL, 100.00, 0.05, 'Brun', '2022-10-19', true, false, false, NULL, 30, 1, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (375, 'Rabarber', '2025-06-03', 'Hun', NULL, NULL, 200.00, 0.09, 'Hvid', '2024-12-18', true, false, true, NULL, 29, 5, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (379, 'Idun', '2025-07-23', 'Hun', NULL, NULL, 300.00, 0.81, 'Grå', '2024-06-05', NULL, NULL, false, NULL, 28, 4, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (380, 'Minna', '2024-01-13', 'Hun', NULL, NULL, 100.00, 0.19, 'Agouti', '2021-08-14', false, true, false, NULL, 35, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (383, 'Flints', '2024-11-24', 'Han', NULL, NULL, 500.00, 0.44, 'Grå', '2023-02-09', NULL, NULL, NULL, NULL, 42, 5, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (388, 'Fidibus', '2024-08-31', 'Han', NULL, NULL, 150.00, 0.12, 'Gul', '2020-08-28', false, false, NULL, NULL, 42, 5, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (389, 'Ranunkel', '2024-08-28', 'Hun', NULL, NULL, 250.00, 0.24, 'Blå og hvid', '2018-10-31', true, NULL, false, NULL, 37, 2, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (393, 'Nille', '2025-11-14', 'Hun', NULL, NULL, 500.00, 0.53, 'Flerfarvet', '2024-06-01', true, NULL, true, NULL, 40, 3, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (394, 'Åse', '2026-05-31', 'Hun', NULL, NULL, 150.00, 0.21, 'Gul', '2024-03-25', NULL, false, NULL, NULL, 4, 4, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (396, 'Ronja', '2026-05-04', 'Hun', NULL, NULL, 150.00, 0.53, 'Blå og hvid', '2025-04-26', true, false, true, NULL, 42, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (397, 'Hilde', '2024-05-19', 'Hun', NULL, NULL, 700.00, 0.14, 'Gul', '2014-10-12', false, true, NULL, NULL, 38, 2, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (399, 'Grum', '2024-10-27', 'Han', NULL, NULL, 250.00, 0.21, 'Flerfarvet', '2024-01-28', true, false, true, NULL, 38, 1, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (400, 'Linse', '2024-11-28', 'Hun', NULL, NULL, 350.00, 0.33, 'Gul', '2023-03-31', false, NULL, NULL, NULL, 37, 3, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (403, 'Birk', '2024-04-15', 'Han', NULL, NULL, 500.00, 0.08, 'Blå og hvid', '2014-07-16', NULL, true, false, NULL, 42, 3, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (404, 'Fnuggi', '2025-10-18', 'Hun', NULL, NULL, 150.00, 0.34, 'Grå', '2019-07-13', true, true, true, NULL, 39, 2, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (408, 'Hugo', '2024-09-05', 'Han', NULL, NULL, 500.00, 0.06, 'Blå og hvid', NULL, true, false, false, NULL, 37, 3, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (413, 'Lavendel', '2024-05-26', 'Hun', NULL, NULL, 700.00, 0.54, 'Grøn og gul', '2021-10-20', true, false, true, NULL, 38, 3, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (415, 'Kajus', '2025-01-27', 'Han', NULL, NULL, 700.00, 0.07, 'Flerfarvet', '2020-03-14', true, NULL, true, NULL, 39, 1, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (418, 'Romeo', '2024-03-07', 'Han', NULL, NULL, 250.00, 0.33, 'Flerfarvet', '2014-09-15', true, false, NULL, NULL, 4, 5, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (424, 'Sultan', '2026-04-09', 'Han', NULL, NULL, 250.00, 0.14, 'Gul', '2022-02-25', true, false, NULL, NULL, 41, 5, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (426, 'Yrsan', '2024-12-03', 'Han', NULL, NULL, 150.00, 0.05, 'Flerfarvet', '2022-05-24', NULL, NULL, NULL, NULL, 39, 3, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (427, 'Pjuske', '2024-06-12', 'Han', NULL, NULL, 150.00, 0.04, 'Blå og hvid', '2019-02-10', false, true, true, NULL, 41, 1, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (428, 'Musling', '2024-03-21', 'Hun', NULL, NULL, 700.00, 0.35, 'Flerfarvet', '2014-11-16', NULL, NULL, NULL, NULL, 4, 2, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (430, 'Hedda', '2026-05-11', 'Hun', NULL, NULL, 150.00, 0.33, 'Blå og hvid', '2025-08-18', true, NULL, NULL, NULL, 41, 2, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (431, 'Pandora', '2025-08-22', 'Hun', NULL, NULL, 350.00, 0.34, 'Blå og hvid', '2019-07-11', true, NULL, false, NULL, 37, 3, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (432, 'Oskar', '2025-02-27', 'Han', NULL, NULL, 500.00, 0.33, 'Hvid', '2019-09-16', true, true, NULL, NULL, 37, 2, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (435, 'Pudding', '2025-11-12', 'Han', NULL, NULL, 150.00, 0.48, 'Grøn og gul', NULL, false, NULL, NULL, NULL, 4, 5, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (436, 'Sif', '2024-12-16', 'Hun', NULL, NULL, 150.00, 0.29, 'Grå', '2023-05-24', true, false, false, NULL, 42, 2, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (442, 'Ulla', '2026-05-25', 'Hun', NULL, NULL, 700.00, 0.35, 'Gul', '2016-08-24', NULL, NULL, false, NULL, 42, 5, 'Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (443, 'Silke', '2024-11-15', 'Hun', NULL, NULL, 700.00, 0.25, 'Hvid', '2023-03-26', true, NULL, NULL, NULL, 39, 3, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (444, 'Vibe', '2025-12-28', 'Hun', NULL, NULL, 350.00, 0.46, 'Grå', '2017-01-30', true, NULL, true, NULL, 4, 4, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (446, 'Sture', '2026-04-25', 'Han', NULL, NULL, 25.00, 0.31, 'Sølvgrå', NULL, NULL, NULL, NULL, NULL, 44, 4, 'Kan godt lide faste gåture og små træningsøvelser.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (449, 'Lava', '2024-03-24', 'Hun', NULL, NULL, 150.00, 0.25, 'Orange', '2022-10-30', NULL, NULL, NULL, NULL, 47, 1, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (450, 'Sniffer', '2025-03-31', 'Han', NULL, NULL, 50.00, 0.35, 'Blå', '2024-06-20', NULL, NULL, NULL, NULL, 47, 1, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (454, 'Fie', '2026-03-15', 'Hun', NULL, NULL, 75.00, 0.38, 'Orange', '2024-01-15', NULL, NULL, NULL, NULL, 48, 1, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (459, 'Åge', '2025-06-11', 'Han', NULL, NULL, 150.00, 0.15, 'Rødbrun', '2023-10-15', NULL, NULL, NULL, NULL, 44, 2, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (461, 'Luna', '2024-10-10', 'Hun', NULL, NULL, 150.00, 0.14, 'Orange', '2022-12-23', NULL, NULL, NULL, NULL, 43, 5, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (464, 'Zeus', '2025-11-17', 'Han', NULL, NULL, 150.00, 0.06, 'Sort', '2025-03-19', NULL, NULL, NULL, NULL, 50, 4, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (465, 'Sokrates', '2026-03-19', 'Han', NULL, NULL, 75.00, 0.15, 'Rødbrun', '2023-12-26', NULL, NULL, NULL, NULL, 50, 3, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (470, 'Pil', '2024-12-30', 'Hun', NULL, NULL, 100.00, 0.05, 'Gylden og hvid', '2022-10-27', NULL, NULL, NULL, NULL, 46, 4, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (471, 'Æble', '2024-09-15', 'Hun', NULL, NULL, 75.00, 0.21, 'Sort', '2023-10-10', NULL, NULL, NULL, NULL, 51, 2, 'Har brug for en rolig introduktion til nye mennesker.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (472, 'Embla', '2025-04-27', 'Hun', NULL, NULL, 75.00, 0.04, 'Orange', '2024-06-02', NULL, NULL, NULL, NULL, 3, 2, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (473, 'Kirke', '2024-10-02', 'Hun', NULL, NULL, 50.00, 0.38, 'Sort', '2023-02-16', NULL, NULL, NULL, NULL, 43, 3, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (475, 'Østers', '2026-01-24', 'Hun', NULL, NULL, 25.00, 0.55, 'Flerfarvet', '2025-10-04', NULL, NULL, NULL, NULL, 3, 2, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (476, 'Porter', '2024-03-22', 'Han', NULL, NULL, 150.00, 0.52, 'Flerfarvet', '2021-12-16', NULL, NULL, NULL, NULL, 49, 3, 'Har en mild adfærd og følger gerne personalet tæt.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (477, 'Gorm', '2024-02-09', 'Han', NULL, NULL, 25.00, 0.15, 'Blå', '2022-03-31', NULL, NULL, NULL, NULL, 44, 3, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (480, 'Mynte', '2025-01-15', 'Han', NULL, NULL, 100.00, 0.47, 'Rødbrun', '2023-10-23', NULL, NULL, NULL, NULL, 50, 4, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (481, 'Fryd', '2024-10-05', 'Hun', NULL, NULL, 150.00, 0.43, 'Rødbrun', '2023-01-17', NULL, NULL, NULL, NULL, 45, 2, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (482, 'Fjalar', '2026-05-26', 'Han', NULL, NULL, 25.00, 0.05, 'Flerfarvet', '2025-03-04', NULL, NULL, NULL, NULL, 51, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (483, 'Bianca', '2024-07-23', 'Hun', NULL, NULL, 75.00, 0.57, 'Rødbrun', NULL, NULL, NULL, NULL, NULL, 44, 1, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (485, 'Mikkel', '2025-03-23', 'Han', NULL, NULL, 100.00, 0.07, 'Rødbrun', '2024-05-22', NULL, NULL, NULL, NULL, 51, 5, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (486, 'Cassiopeia', '2024-03-06', 'Hun', NULL, NULL, 75.00, 0.05, 'Gylden og hvid', NULL, NULL, NULL, NULL, NULL, 48, 2, 'Foderpræferencer og måltidstider blev registreret ved ankomsten.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (488, 'Dahlia', '2024-04-25', 'Hun', NULL, NULL, 25.00, 0.16, 'Sølvgrå', '2022-10-14', NULL, NULL, NULL, NULL, 48, 4, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (491, 'Jupiter', '2025-04-25', 'Han', NULL, NULL, 100.00, 0.31, 'Flerfarvet', NULL, NULL, NULL, NULL, NULL, 43, 4, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (495, 'Rufus', '2025-08-07', 'Han', NULL, NULL, 150.00, 0.24, 'Gylden og hvid', NULL, NULL, NULL, NULL, NULL, 3, 4, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (498, 'Marimba', '2025-12-30', 'Hun', NULL, NULL, 50.00, 0.16, 'Blå', '2025-04-17', NULL, NULL, NULL, NULL, 47, 3, 'Trives bedst i rolige omgivelser med faste rammer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (499, 'Frej', '2025-06-19', 'Han', NULL, NULL, 75.00, 0.03, 'Sort', '2024-09-19', NULL, NULL, NULL, NULL, 51, 5, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (500, 'Knud', '2026-06-12', 'Han', NULL, NULL, 25.00, 0.59, 'Gylden og hvid', '2023-12-24', NULL, NULL, NULL, NULL, 48, 2, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (1, 'Sjover', '2025-10-10', 'Han', false, NULL, 950.00, 6.87, 'Sort', '2023-02-05', true, true, NULL, 3, 14, 1, 'Er ved at falde til i internatets daglige rutiner.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (4, 'Guffe', '2025-11-25', 'Han', true, NULL, 1250.00, 3.21, 'Sort og hvid', '2016-03-12', NULL, NULL, false, 7, 13, 1, 'Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (16, 'Sværd', '2024-01-04', 'Hun', true, NULL, 1250.00, 5.40, 'Sort og hvid', '2021-11-12', true, false, NULL, 26, 15, 1, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (59, 'Magnus', '2025-05-06', 'Han', true, NULL, 950.00, 5.88, 'Hvid', '2022-09-12', true, false, NULL, 78, 2, 1, 'Har gjort tydelige fremskridt i håndtering og socialisering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (79, 'Pletfri', '2024-01-07', 'Han', false, NULL, 1100.00, 4.52, 'Skjoldet', '2018-08-22', false, NULL, true, 87, 12, 1, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (303, 'Eskild', '2026-04-03', 'Han', NULL, NULL, 150.00, 0.12, 'Hvid', '2024-09-03', true, false, NULL, 306, 29, 2, 'Der er registreret særlige behov vedrørende fodring.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (325, 'Tulipan', '2024-04-25', 'Hun', NULL, NULL, 300.00, 0.54, 'Hvid', '2022-05-11', true, false, true, 356, 34, 2, 'Følges løbende af internatets dyrepassere.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (360, 'Rasmus', '2026-05-08', 'Han', NULL, NULL, 300.00, 0.95, 'Hvid', '2024-11-18', false, NULL, NULL, 371, 28, 2, 'Søger aktivt kontakt og reagerer godt på belønning.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (304, 'Bolette', '2024-05-12', 'Hun', NULL, NULL, 250.00, 0.47, 'Grå', '2021-11-19', false, NULL, true, 305, 31, 5, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (307, 'Gaia', '2024-05-29', 'Hun', NULL, NULL, 150.00, 0.19, 'Brun', '2023-09-18', true, false, false, 314, 29, 5, 'Reagerer positivt på en forudsigelig hverdag.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (381, 'Yrsa', '2025-04-09', 'Hun', NULL, NULL, 150.00, 0.36, 'Gul', '2023-07-01', false, true, true, 388, 36, 5, 'Bliver gradvist mere tryg ved daglig kontakt med plejen.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (409, 'Tumling', '2026-01-04', 'Han', NULL, NULL, 350.00, 0.11, 'Hvid', '2020-04-19', true, true, true, 424, 36, 5, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (425, 'Valnød', '2025-05-11', 'Han', NULL, NULL, 700.00, 0.33, 'Flerfarvet', '2022-11-07', false, NULL, false, 435, 39, 5, 'Ønsker en ejer, der har tid til omsorg og aktivering.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (384, 'Dolly', '2024-05-03', 'Hun', NULL, NULL, 700.00, 0.45, 'Grå', '2015-05-05', true, NULL, false, 389, 37, 2, 'Viser god trivsel, når dagligdagen er rolig og genkendelig.');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (392, 'Kvast', '2025-06-28', 'Han', NULL, NULL, 700.00, 0.35, 'Hvid', '2015-08-07', true, NULL, NULL, 428, 38, 2, 'Søger aktivt kontakt og reagerer godt på belønning.');


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (1, 'Internatleder', 'Ledelse');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (2, 'Dyrepasser', 'Dyrepleje');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (3, 'Dyrlæge', 'Veterinærpleje');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (4, 'Veterinærsygeplejerske', 'Veterinærpleje');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (5, 'Adoptionskoordinator', 'Administration');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (6, 'Frivillig', 'Drift');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (7, 'Receptionist', 'Administration');
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (8, 'Driftsassistent', 'Drift');


--
-- Data for Name: species; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (1, 'hund');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (2, 'kat');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (3, 'fisk');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (4, 'fugl');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (5, 'gnaver');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (11, 'slange');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (12, 'frø');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (13, 'skildpadde');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (14, 'firben');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (15, 'edderkop');


--
-- Data for Name: staff; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (1, 'Ane', 'Damgaard', '+45 41 20 2001', 1, 1, 'ane.damgaard@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (2, 'Anna', 'Hansen', '+45 41 20 2002', 1, 2, 'anna.hansen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (3, 'Anton', 'Jensen', '+45 41 20 2003', 1, 3, 'anton.jensen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (4, 'Astrid', 'Koch', '+45 41 20 2004', 1, 4, 'astrid.koch@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (5, 'Bjørn', 'Lind', '+45 41 20 2005', 1, 5, 'bjoern.lind@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (6, 'Camilla', 'Møller', '+45 41 20 2006', 3, 1, 'camilla.moeller@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (7, 'Caroline', 'Pedersen', '+45 41 20 2007', 7, 2, 'caroline.pedersen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (8, 'Christian', 'Schmidt', '+45 41 20 2008', 2, 3, 'christian.schmidt@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (9, 'Clara', 'Thomsen', '+45 41 20 2009', 2, 4, 'clara.thomsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (10, 'Daniel', 'Østergaard', '+45 41 20 2010', 2, 5, 'daniel.oestergaard@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (11, 'Ditte', 'Bertelsen', '+45 41 20 2011', 5, 1, 'ditte.bertelsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (12, 'Dorte', 'Clausen', '+45 41 20 2012', 4, 2, 'dorte.clausen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (13, 'Elias', 'Frederiksen', '+45 41 20 2013', 2, 3, 'elias.frederiksen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (14, 'Emil', 'Iversen', '+45 41 20 2014', 6, 4, 'emil.iversen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (15, 'Frederik', 'Kjær', '+45 41 20 2015', 8, 5, 'frederik.kjaer@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (16, 'Freja', 'Larsen', '+45 41 20 2016', 5, 1, 'freja.larsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (17, 'Gustav', 'Mikkelsen', '+45 41 20 2017', 4, 2, 'gustav.mikkelsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (18, 'Helene', 'Olesen', '+45 41 20 2018', 4, 3, 'helene.olesen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (19, 'Henrik', 'Rasmussen', '+45 41 20 2019', 2, 4, 'henrik.rasmussen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (20, 'Hjalte', 'Sørensen', '+45 41 20 2020', 5, 5, 'hjalte.soerensen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (21, 'Ida', 'Vestergaard', '+45 41 20 2021', 6, 1, 'ida.vestergaard@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (22, 'Ingrid', 'Bech', '+45 41 20 2022', 3, 2, 'ingrid.bech@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (23, 'Ivan', 'Christensen', '+45 41 20 2023', 5, 3, 'ivan.christensen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (24, 'Jakob', 'Eriksen', '+45 41 20 2024', 7, 4, 'jakob.eriksen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (25, 'Karen', 'Henriksen', '+45 41 20 2025', 7, 5, 'karen.henriksen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (26, 'Kirsten', 'Jessen', '+45 41 20 2026', 3, 1, 'kirsten.jessen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (27, 'Lasse', 'Kristensen', '+45 41 20 2027', 3, 2, 'lasse.kristensen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (28, 'Laura', 'Lund', '+45 41 20 2028', 5, 3, 'laura.lund@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (29, 'Lene', 'Nielsen', '+45 41 20 2029', 6, 4, 'lene.nielsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (30, 'Magnus', 'Petersen', '+45 41 20 2030', 5, 5, 'magnus.petersen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (31, 'Malene', 'Simonsen', '+45 41 20 2031', 2, 1, 'malene.simonsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (32, 'Mathilde', 'Thorsen', '+45 41 20 2032', 2, 2, 'mathilde.thorsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (33, 'Mikkel', 'Andersen', '+45 41 20 2033', 3, 3, 'mikkel.andersen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (34, 'Nanna', 'Brandt', '+45 41 20 2034', 5, 4, 'nanna.brandt@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (35, 'Nikolaj', 'Dahl', '+45 41 20 2035', 6, 5, 'nikolaj.dahl@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (36, 'Pernille', 'Gregersen', '+45 41 20 2036', 2, 1, 'pernille.gregersen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (37, 'Rasmus', 'Jakobsen', '+45 41 20 2037', 7, 2, 'rasmus.jakobsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (38, 'Signe', 'Knudsen', '+45 41 20 2038', 7, 3, 'signe.knudsen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (39, 'Søren', 'Laursen', '+45 41 20 2039', 6, 4, 'soeren.laursen@houseofcats.example.test', NULL);
INSERT INTO public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) OVERRIDING SYSTEM VALUE VALUES (40, 'Tobias', 'Mortensen', '+45 41 20 2040', 6, 5, 'tobias.mortensen@houseofcats.example.test', NULL);


--
-- Data for Name: staff_locations; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.staff_locations VALUES (1, 1);
INSERT INTO public.staff_locations VALUES (2, 2);
INSERT INTO public.staff_locations VALUES (3, 3);
INSERT INTO public.staff_locations VALUES (4, 4);
INSERT INTO public.staff_locations VALUES (5, 5);
INSERT INTO public.staff_locations VALUES (5, 1);
INSERT INTO public.staff_locations VALUES (6, 1);
INSERT INTO public.staff_locations VALUES (7, 2);
INSERT INTO public.staff_locations VALUES (8, 3);
INSERT INTO public.staff_locations VALUES (9, 4);
INSERT INTO public.staff_locations VALUES (10, 5);
INSERT INTO public.staff_locations VALUES (10, 1);
INSERT INTO public.staff_locations VALUES (11, 1);
INSERT INTO public.staff_locations VALUES (12, 2);
INSERT INTO public.staff_locations VALUES (13, 3);
INSERT INTO public.staff_locations VALUES (14, 4);
INSERT INTO public.staff_locations VALUES (15, 5);
INSERT INTO public.staff_locations VALUES (15, 1);
INSERT INTO public.staff_locations VALUES (16, 1);
INSERT INTO public.staff_locations VALUES (17, 2);
INSERT INTO public.staff_locations VALUES (18, 3);
INSERT INTO public.staff_locations VALUES (19, 4);
INSERT INTO public.staff_locations VALUES (20, 5);
INSERT INTO public.staff_locations VALUES (20, 1);
INSERT INTO public.staff_locations VALUES (21, 1);
INSERT INTO public.staff_locations VALUES (22, 2);
INSERT INTO public.staff_locations VALUES (23, 3);
INSERT INTO public.staff_locations VALUES (24, 4);
INSERT INTO public.staff_locations VALUES (25, 5);
INSERT INTO public.staff_locations VALUES (25, 1);
INSERT INTO public.staff_locations VALUES (26, 1);
INSERT INTO public.staff_locations VALUES (27, 2);
INSERT INTO public.staff_locations VALUES (28, 3);
INSERT INTO public.staff_locations VALUES (29, 4);
INSERT INTO public.staff_locations VALUES (30, 5);
INSERT INTO public.staff_locations VALUES (30, 1);
INSERT INTO public.staff_locations VALUES (31, 1);
INSERT INTO public.staff_locations VALUES (32, 2);
INSERT INTO public.staff_locations VALUES (33, 3);
INSERT INTO public.staff_locations VALUES (34, 4);
INSERT INTO public.staff_locations VALUES (35, 5);
INSERT INTO public.staff_locations VALUES (35, 1);
INSERT INTO public.staff_locations VALUES (36, 1);
INSERT INTO public.staff_locations VALUES (37, 2);
INSERT INTO public.staff_locations VALUES (38, 3);
INSERT INTO public.staff_locations VALUES (39, 4);
INSERT INTO public.staff_locations VALUES (40, 5);
INSERT INTO public.staff_locations VALUES (40, 1);


--
-- Data for Name: staff_roles; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.staff_roles VALUES (1, 1, 42600.00, '2025-11-17', NULL);
INSERT INTO public.staff_roles VALUES (2, 1, 44300.00, '2021-11-07', NULL);
INSERT INTO public.staff_roles VALUES (3, 1, 44800.00, '2024-02-04', NULL);
INSERT INTO public.staff_roles VALUES (4, 1, 43600.00, '2025-03-20', NULL);
INSERT INTO public.staff_roles VALUES (5, 1, 43600.00, '2021-04-06', NULL);
INSERT INTO public.staff_roles VALUES (6, 3, 50700.00, '2025-10-13', NULL);
INSERT INTO public.staff_roles VALUES (7, 7, 25900.00, '2023-08-14', NULL);
INSERT INTO public.staff_roles VALUES (8, 2, 28200.00, '2025-11-07', NULL);
INSERT INTO public.staff_roles VALUES (8, 6, 0.00, '2025-12-07', NULL);
INSERT INTO public.staff_roles VALUES (9, 2, 26100.00, '2023-01-07', NULL);
INSERT INTO public.staff_roles VALUES (10, 2, 27300.00, '2025-06-24', NULL);
INSERT INTO public.staff_roles VALUES (11, 5, 31400.00, '2024-09-03', NULL);
INSERT INTO public.staff_roles VALUES (12, 4, 32600.00, '2024-02-12', NULL);
INSERT INTO public.staff_roles VALUES (13, 2, 28000.00, '2023-08-19', NULL);
INSERT INTO public.staff_roles VALUES (14, 6, 0.00, '2023-07-28', NULL);
INSERT INTO public.staff_roles VALUES (15, 8, 28600.00, '2021-05-03', NULL);
INSERT INTO public.staff_roles VALUES (16, 5, 31100.00, '2024-02-01', NULL);
INSERT INTO public.staff_roles VALUES (16, 6, 0.00, '2024-03-02', NULL);
INSERT INTO public.staff_roles VALUES (17, 4, 31000.00, '2021-09-28', NULL);
INSERT INTO public.staff_roles VALUES (18, 4, 33700.00, '2023-02-21', NULL);
INSERT INTO public.staff_roles VALUES (19, 2, 29000.00, '2025-09-26', NULL);
INSERT INTO public.staff_roles VALUES (20, 5, 30600.00, '2022-10-09', NULL);
INSERT INTO public.staff_roles VALUES (21, 6, 0.00, '2023-04-14', NULL);
INSERT INTO public.staff_roles VALUES (22, 3, 47100.00, '2023-08-26', NULL);
INSERT INTO public.staff_roles VALUES (23, 5, 29000.00, '2022-08-10', NULL);
INSERT INTO public.staff_roles VALUES (24, 7, 27100.00, '2021-10-06', NULL);
INSERT INTO public.staff_roles VALUES (24, 6, 0.00, '2021-11-05', NULL);
INSERT INTO public.staff_roles VALUES (25, 7, 26300.00, '2024-08-26', NULL);
INSERT INTO public.staff_roles VALUES (26, 3, 48700.00, '2024-01-29', NULL);
INSERT INTO public.staff_roles VALUES (27, 3, 49900.00, '2025-02-14', NULL);
INSERT INTO public.staff_roles VALUES (28, 5, 32500.00, '2022-02-20', NULL);
INSERT INTO public.staff_roles VALUES (29, 6, 0.00, '2022-03-08', NULL);
INSERT INTO public.staff_roles VALUES (30, 5, 30500.00, '2022-06-30', NULL);
INSERT INTO public.staff_roles VALUES (31, 2, 29700.00, '2025-01-30', NULL);
INSERT INTO public.staff_roles VALUES (32, 2, 27300.00, '2025-09-13', NULL);
INSERT INTO public.staff_roles VALUES (32, 6, 0.00, '2025-10-13', NULL);
INSERT INTO public.staff_roles VALUES (33, 3, 48800.00, '2025-06-27', NULL);
INSERT INTO public.staff_roles VALUES (34, 5, 31800.00, '2024-06-11', NULL);
INSERT INTO public.staff_roles VALUES (35, 6, 0.00, '2021-03-28', NULL);
INSERT INTO public.staff_roles VALUES (36, 2, 27400.00, '2023-07-31', NULL);
INSERT INTO public.staff_roles VALUES (37, 7, 28800.00, '2021-04-07', NULL);
INSERT INTO public.staff_roles VALUES (38, 7, 28100.00, '2023-06-17', NULL);
INSERT INTO public.staff_roles VALUES (39, 6, 0.00, '2022-03-26', NULL);
INSERT INTO public.staff_roles VALUES (40, 6, 0.00, '2021-09-15', NULL);


--
-- Data for Name: statuses; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (7, 'registreret');
INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (8, 'adopteret');
INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (9, 'returneret');


--
-- Data for Name: vaccines; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (1, 'Hundesyge', 1);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (2, 'Parvovirus hos hunde', 1);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (3, 'Adenovirus hos hunde', 1);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (4, 'Leptospirose', 1);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (5, 'Kattepest', 2);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (6, 'Herpesvirus hos katte', 2);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (7, 'Calicivirus hos katte', 2);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (8, 'Leukæmivirus hos katte', 2);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (9, 'Polyomavirus hos fugle', 4);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (10, 'Newcastle-syge', 4);


--
-- Name: addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.addresses_id_seq', 105, true);


--
-- Name: adoptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.adoptions_id_seq', 1160, true);


--
-- Name: customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.customers_id_seq', 100, true);


--
-- Name: health_visits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.health_visits_id_seq', 1787, true);


--
-- Name: locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.locations_id_seq', 5, true);


--
-- Name: races_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.races_id_seq', 62, true);


--
-- Name: rescues_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.rescues_id_seq', 500, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.roles_id_seq', 8, true);


--
-- Name: species_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.species_id_seq', 16, true);


--
-- Name: staff_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.staff_id_seq', 40, true);


--
-- Name: statuses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.statuses_id_seq', 12, true);


--
-- Name: vaccines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: houseofcats
--

SELECT pg_catalog.setval('public.vaccines_id_seq', 10, true);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: adoptions adoptions_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_pkey PRIMARY KEY (id);


--
-- Name: blacklist blacklist_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.blacklist
    ADD CONSTRAINT blacklist_pkey PRIMARY KEY (fk_customer_id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: adoptions excl_adoptions_overlapping; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT excl_adoptions_overlapping EXCLUDE USING gist (fk_rescue_id WITH =, daterange(start_date, end_date, '[)'::text) WITH &&) WHERE ((fk_status_id = 8));


--
-- Name: health_visits health_visits_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.health_visits
    ADD CONSTRAINT health_visits_pkey PRIMARY KEY (id);


--
-- Name: health_visits_vaccines health_visits_vaccines_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.health_visits_vaccines
    ADD CONSTRAINT health_visits_vaccines_pkey PRIMARY KEY (fk_health_visit_id, fk_vaccine_id);


--
-- Name: locations locations_fk_address_id_key; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT locations_fk_address_id_key UNIQUE (fk_address_id);


--
-- Name: locations locations_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT locations_pkey PRIMARY KEY (id);


--
-- Name: races races_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.races
    ADD CONSTRAINT races_pkey PRIMARY KEY (id);


--
-- Name: rescue_bird rescue_bird_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_bird
    ADD CONSTRAINT rescue_bird_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_cat rescue_cat_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_cat
    ADD CONSTRAINT rescue_cat_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_dog rescue_dog_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_dog
    ADD CONSTRAINT rescue_dog_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_fish rescue_fish_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_fish
    ADD CONSTRAINT rescue_fish_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_rodent rescue_rodent_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_rodent
    ADD CONSTRAINT rescue_rodent_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescues rescues_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: species species_name_key; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.species
    ADD CONSTRAINT species_name_key UNIQUE (name);


--
-- Name: species species_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.species
    ADD CONSTRAINT species_pkey PRIMARY KEY (id);


--
-- Name: staff_locations staff_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff_locations
    ADD CONSTRAINT staff_locations_pkey PRIMARY KEY (fk_staff_id, fk_locations_id);


--
-- Name: staff staff_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_pkey PRIMARY KEY (id);


--
-- Name: staff_roles staff_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_pkey PRIMARY KEY (fk_staff_id, fk_role_id, employed_date);


--
-- Name: statuses statuses_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.statuses
    ADD CONSTRAINT statuses_pkey PRIMARY KEY (id);


--
-- Name: statuses statuses_title_key; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.statuses
    ADD CONSTRAINT statuses_title_key UNIQUE (title);


--
-- Name: races uq_races_name_species; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.races
    ADD CONSTRAINT uq_races_name_species UNIQUE (name, fk_species_id);


--
-- Name: vaccines vaccines_pkey; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.vaccines
    ADD CONSTRAINT vaccines_pkey PRIMARY KEY (id);


--
-- Name: health_visits trg_health_visits_updated_date; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER trg_health_visits_updated_date BEFORE UPDATE ON public.health_visits FOR EACH ROW EXECUTE FUNCTION public.set_health_visits_updated_date();


--
-- Name: rescue_bird validate_rescue_bird; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER validate_rescue_bird BEFORE INSERT OR UPDATE OF fk_rescue_id ON public.rescue_bird FOR EACH ROW EXECUTE FUNCTION public.validate_rescue_subtype('fugl');


--
-- Name: rescue_cat validate_rescue_cat; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER validate_rescue_cat BEFORE INSERT OR UPDATE OF fk_rescue_id ON public.rescue_cat FOR EACH ROW EXECUTE FUNCTION public.validate_rescue_subtype('kat');


--
-- Name: rescue_dog validate_rescue_dog; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER validate_rescue_dog BEFORE INSERT OR UPDATE OF fk_rescue_id ON public.rescue_dog FOR EACH ROW EXECUTE FUNCTION public.validate_rescue_subtype('hund');


--
-- Name: rescue_fish validate_rescue_fish; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER validate_rescue_fish BEFORE INSERT OR UPDATE OF fk_rescue_id ON public.rescue_fish FOR EACH ROW EXECUTE FUNCTION public.validate_rescue_subtype('fisk');


--
-- Name: rescues validate_rescue_race_change; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER validate_rescue_race_change BEFORE UPDATE OF fk_race_id ON public.rescues FOR EACH ROW WHEN ((old.fk_race_id IS DISTINCT FROM new.fk_race_id)) EXECUTE FUNCTION public.validate_rescue_race_change();


--
-- Name: rescue_rodent validate_rescue_rodent; Type: TRIGGER; Schema: public; Owner: houseofcats
--

CREATE TRIGGER validate_rescue_rodent BEFORE INSERT OR UPDATE OF fk_rescue_id ON public.rescue_rodent FOR EACH ROW EXECUTE FUNCTION public.validate_rescue_subtype('gnaver');


--
-- Name: adoptions adoptions_fk_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_fk_customer_id_fkey FOREIGN KEY (fk_customer_id) REFERENCES public.customers(id);


--
-- Name: adoptions adoptions_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id);


--
-- Name: adoptions adoptions_fk_status_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_fk_status_id_fkey FOREIGN KEY (fk_status_id) REFERENCES public.statuses(id);


--
-- Name: blacklist blacklist_fk_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.blacklist
    ADD CONSTRAINT blacklist_fk_customer_id_fkey FOREIGN KEY (fk_customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: customers customers_fk_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_fk_address_id_fkey FOREIGN KEY (fk_address_id) REFERENCES public.addresses(id);


--
-- Name: rescues fk_rescues_location; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT fk_rescues_location FOREIGN KEY (fk_location_id) REFERENCES public.locations(id);


--
-- Name: health_visits health_visits_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.health_visits
    ADD CONSTRAINT health_visits_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id);


--
-- Name: health_visits_vaccines health_visits_vaccines_fk_health_visit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.health_visits_vaccines
    ADD CONSTRAINT health_visits_vaccines_fk_health_visit_id_fkey FOREIGN KEY (fk_health_visit_id) REFERENCES public.health_visits(id) ON DELETE CASCADE;


--
-- Name: health_visits_vaccines health_visits_vaccines_fk_vaccine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.health_visits_vaccines
    ADD CONSTRAINT health_visits_vaccines_fk_vaccine_id_fkey FOREIGN KEY (fk_vaccine_id) REFERENCES public.vaccines(id);


--
-- Name: locations locations_fk_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT locations_fk_address_id_fkey FOREIGN KEY (fk_address_id) REFERENCES public.addresses(id);


--
-- Name: races races_fk_species_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.races
    ADD CONSTRAINT races_fk_species_id_fkey FOREIGN KEY (fk_species_id) REFERENCES public.species(id);


--
-- Name: rescue_bird rescue_bird_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_bird
    ADD CONSTRAINT rescue_bird_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_cat rescue_cat_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_cat
    ADD CONSTRAINT rescue_cat_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_dog rescue_dog_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_dog
    ADD CONSTRAINT rescue_dog_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_fish rescue_fish_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_fish
    ADD CONSTRAINT rescue_fish_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_rodent rescue_rodent_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescue_rodent
    ADD CONSTRAINT rescue_rodent_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescues rescues_fk_dependant_on_other_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_fk_dependant_on_other_rescue_id_fkey FOREIGN KEY (fk_dependant_on_other_rescue_id) REFERENCES public.rescues(id) ON DELETE SET NULL;


--
-- Name: rescues rescues_fk_race_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_fk_race_id_fkey FOREIGN KEY (fk_race_id) REFERENCES public.races(id);


--
-- Name: staff staff_fk_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_fk_location_id_fkey FOREIGN KEY (fk_location_id) REFERENCES public.locations(id);


--
-- Name: staff_locations staff_locations_fk_locations_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff_locations
    ADD CONSTRAINT staff_locations_fk_locations_id_fkey FOREIGN KEY (fk_locations_id) REFERENCES public.locations(id) ON DELETE CASCADE;


--
-- Name: staff_locations staff_locations_fk_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff_locations
    ADD CONSTRAINT staff_locations_fk_staff_id_fkey FOREIGN KEY (fk_staff_id) REFERENCES public.staff(id) ON DELETE CASCADE;


--
-- Name: staff_roles staff_roles_fk_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_fk_role_id_fkey FOREIGN KEY (fk_role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: staff_roles staff_roles_fk_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_fk_staff_id_fkey FOREIGN KEY (fk_staff_id) REFERENCES public.staff(id) ON DELETE CASCADE;


--
-- Name: vaccines vaccines_made_for_fk_species_fkey; Type: FK CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.vaccines
    ADD CONSTRAINT vaccines_made_for_fk_species_fkey FOREIGN KEY (made_for_fk_species) REFERENCES public.species(id);


--
-- PostgreSQL database dump complete
--

\unrestrict vgwO17tSfLPeDGMfHkYTCSMOl5Tw57EP2cw4DDTV04bA2m1d1TO3ssAsjFG3mP1

