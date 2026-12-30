--
-- PostgreSQL database dump
--

\restrict LYnpkgUapPouXMaG6hMNBEiqc9KDYcEroxMkLRXl9ngCNpdtzuUZJuZADmPBATh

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
    phone_number character varying(16) NOT NULL,
    fk_address_id integer NOT NULL,
    email character varying(255) NOT NULL,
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

COPY public.addresses (id, street, house_number, floor, door, post_code, city, country) FROM stdin;
1	Potevænget	11	\N	\N	3000	Helsingør	DK
2	Fjerstien	12	\N	\N	2100	København	DK
3	Snudevej	13	\N	\N	3400	Hillerød	DK
4	Kløvergangen	14	\N	\N	4000	Roskilde	DK
5	Halehaven	15	\N	\N	4600	Køge	DK
6	Skovpottevej	16	2	mf	4000	Roskilde	DK
7	Solstrålevænget	17	\N	\N	4600	Køge	DK
8	Måneengen	18	\N	\N	2100	København	DK
9	Dyrevennevej	19	2	mf	4000	Roskilde	DK
10	Engpotevej	20	st	mf	4600	Køge	DK
11	Lille Fjervej	21	3	tv	4000	Roskilde	DK
12	Sivstien	22	2	tv	2100	København	DK
13	Birkepotevej	23	1	mf	4600	Køge	DK
14	Havestjernevej	24	st	th	2100	København	DK
15	Foderstien	25	st	mf	3400	Hillerød	DK
16	Lærkeengen	26	st	th	3400	Hillerød	DK
17	Kattemyntevej	27	1	th	2100	København	DK
18	Solsikkestien	28	2	th	2100	København	DK
19	Grønne Poter	29	\N	\N	2100	København	DK
20	Havpotevej	30	st	tv	4600	Køge	DK
21	Potevænget	31	2	th	3000	Helsingør	DK
22	Fjerstien	32	\N	\N	4600	Køge	DK
23	Snudevej	33	3	th	4600	Køge	DK
24	Kløvergangen	34	\N	\N	4600	Køge	DK
25	Halehaven	35	\N	\N	3400	Hillerød	DK
26	Skovpottevej	36	3	mf	3000	Helsingør	DK
27	Solstrålevænget	37	3	tv	4600	Køge	DK
28	Måneengen	38	3	th	4600	Køge	DK
29	Dyrevennevej	39	1	th	3000	Helsingør	DK
30	Engpotevej	40	\N	\N	3000	Helsingør	DK
31	Lille Fjervej	41	2	tv	3400	Hillerød	DK
32	Sivstien	42	3	th	3000	Helsingør	DK
33	Birkepotevej	43	1	th	4600	Køge	DK
34	Havestjernevej	44	st	mf	3400	Hillerød	DK
35	Foderstien	45	2	mf	2100	København	DK
36	Lærkeengen	46	2	mf	3000	Helsingør	DK
37	Kattemyntevej	47	2	tv	4600	Køge	DK
38	Solsikkestien	48	st	tv	3000	Helsingør	DK
39	Grønne Poter	49	1	mf	3000	Helsingør	DK
40	Havpotevej	50	\N	\N	3000	Helsingør	DK
41	Potevænget	51	3	mf	4600	Køge	DK
42	Fjerstien	52	st	mf	4000	Roskilde	DK
43	Snudevej	53	3	mf	3000	Helsingør	DK
44	Kløvergangen	54	1	mf	3000	Helsingør	DK
45	Halehaven	55	\N	\N	3000	Helsingør	DK
46	Skovpottevej	56	\N	\N	4000	Roskilde	DK
47	Solstrålevænget	57	\N	\N	3000	Helsingør	DK
48	Måneengen	58	3	tv	3000	Helsingør	DK
49	Dyrevennevej	59	1	tv	4600	Køge	DK
50	Engpotevej	60	\N	\N	4000	Roskilde	DK
51	Lille Fjervej	61	\N	\N	2100	København	DK
52	Sivstien	62	1	mf	3400	Hillerød	DK
53	Birkepotevej	63	1	tv	4000	Roskilde	DK
54	Havestjernevej	64	3	tv	2100	København	DK
55	Foderstien	65	st	th	3400	Hillerød	DK
56	Lærkeengen	66	2	mf	3400	Hillerød	DK
57	Kattemyntevej	67	st	mf	3000	Helsingør	DK
58	Solsikkestien	68	st	mf	3000	Helsingør	DK
59	Grønne Poter	69	3	mf	4000	Roskilde	DK
60	Havpotevej	70	\N	\N	4600	Køge	DK
61	Potevænget	71	\N	\N	4000	Roskilde	DK
62	Fjerstien	72	3	tv	3400	Hillerød	DK
63	Snudevej	73	2	mf	4000	Roskilde	DK
64	Kløvergangen	74	\N	\N	4000	Roskilde	DK
65	Halehaven	75	2	tv	4000	Roskilde	DK
66	Skovpottevej	76	3	th	2100	København	DK
67	Solstrålevænget	77	3	th	3000	Helsingør	DK
68	Måneengen	78	st	th	4600	Køge	DK
69	Dyrevennevej	79	1	mf	3000	Helsingør	DK
70	Engpotevej	80	st	mf	3400	Hillerød	DK
71	Lille Fjervej	81	1	mf	2100	København	DK
72	Sivstien	82	\N	\N	2100	København	DK
73	Birkepotevej	83	\N	\N	4000	Roskilde	DK
74	Havestjernevej	84	2	th	3400	Hillerød	DK
75	Foderstien	85	\N	\N	4000	Roskilde	DK
76	Lærkeengen	86	st	mf	4600	Køge	DK
77	Kattemyntevej	87	3	tv	2100	København	DK
78	Solsikkestien	88	1	th	4600	Køge	DK
79	Grønne Poter	89	2	mf	4600	Køge	DK
80	Havpotevej	90	st	th	3000	Helsingør	DK
81	Potevænget	91	\N	\N	4600	Køge	DK
82	Fjerstien	92	\N	\N	3000	Helsingør	DK
83	Snudevej	93	\N	\N	2100	København	DK
84	Kløvergangen	94	1	mf	4600	Køge	DK
85	Halehaven	95	st	mf	3000	Helsingør	DK
86	Skovpottevej	96	\N	\N	4000	Roskilde	DK
87	Solstrålevænget	97	\N	\N	4600	Køge	DK
88	Måneengen	98	st	mf	2100	København	DK
89	Dyrevennevej	99	\N	\N	3000	Helsingør	DK
90	Engpotevej	100	\N	\N	2100	København	DK
91	Lille Fjervej	101	3	th	4600	Køge	DK
92	Sivstien	102	2	th	3400	Hillerød	DK
93	Birkepotevej	103	2	mf	3000	Helsingør	DK
94	Havestjernevej	104	st	mf	3000	Helsingør	DK
95	Foderstien	105	2	mf	3400	Hillerød	DK
96	Lærkeengen	106	\N	\N	3000	Helsingør	DK
97	Kattemyntevej	107	1	tv	3000	Helsingør	DK
98	Skovpottevej	16	2	mf	4000	Roskilde	DK
99	Dyrevennevej	19	2	mf	4000	Roskilde	DK
100	Sivstien	22	2	tv	2100	København	DK
101	Foderstien	25	st	mf	3400	Hillerød	DK
102	Solsikkestien	28	2	th	2100	København	DK
103	Potevænget	31	2	th	3000	Helsingør	DK
104	Kløvergangen	34	\N	\N	4600	Køge	DK
105	Solstrålevænget	37	3	tv	4600	Køge	DK
\.


--
-- Data for Name: adoptions; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.adoptions (fk_rescue_id, fk_customer_id, start_date, paid_price, end_date, id, fk_status_id) FROM stdin;
1	88	2025-11-08	\N	2025-11-20	1	7
98	46	2026-03-25	\N	2026-03-28	2	7
3	30	2024-05-12	0.00	2024-05-13	6	9
4	32	2025-12-21	\N	2025-12-30	7	7
4	32	2025-12-30	1250.00	2026-02-03	8	8
4	32	2026-02-03	0.00	2026-02-04	9	9
5	87	2025-12-08	\N	2025-12-12	10	7
5	87	2025-12-12	800.00	\N	11	8
6	5	2025-08-26	\N	2025-09-04	12	7
6	5	2025-09-04	800.00	\N	13	8
7	34	2024-06-26	\N	2024-07-02	14	7
8	6	2024-02-19	\N	2024-02-27	15	7
8	6	2024-02-27	1250.00	2024-03-29	16	8
8	6	2024-03-29	0.00	2024-03-30	17	9
9	58	2026-01-26	\N	2026-01-30	18	7
9	58	2026-01-30	800.00	\N	19	8
14	75	2026-06-14	\N	2026-06-20	31	7
14	75	2026-06-20	1100.00	\N	32	8
15	76	2026-04-11	\N	2026-04-23	33	7
16	85	2024-01-31	\N	\N	34	7
18	21	2026-01-05	\N	2026-01-11	37	7
18	21	2026-01-11	950.00	\N	38	8
23	69	2026-06-30	\N	2026-07-08	54	7
23	69	2026-07-08	950.00	2026-08-11	55	8
23	69	2026-08-11	0.00	2026-08-12	56	9
25	73	2025-08-02	\N	2025-08-06	59	7
25	73	2025-08-06	800.00	2025-09-05	60	8
25	73	2025-09-05	0.00	2025-09-06	61	9
26	19	2024-10-18	\N	2024-10-26	62	7
26	19	2024-10-26	1100.00	2024-11-18	63	8
26	19	2024-11-18	0.00	2024-11-19	64	9
28	35	2024-09-10	\N	2024-09-13	70	7
28	35	2024-09-13	950.00	2024-09-27	71	8
28	35	2024-09-27	0.00	2024-10-11	72	9
28	33	2024-10-11	\N	2024-10-14	73	7
28	33	2024-10-14	950.00	\N	74	8
32	23	2025-03-28	\N	2025-04-03	86	7
33	71	2025-01-09	\N	\N	87	7
34	65	2025-08-03	\N	2025-08-08	88	7
34	65	2025-08-08	800.00	2025-09-08	89	8
34	65	2025-09-08	0.00	2025-09-09	90	9
35	64	2025-02-19	\N	2025-02-24	91	7
39	5	2025-11-28	\N	\N	101	7
40	62	2026-02-25	\N	2026-03-01	102	7
40	62	2026-03-01	1250.00	\N	103	8
43	89	2025-05-16	\N	2025-05-23	106	7
43	89	2025-05-23	800.00	\N	107	8
47	67	2026-05-07	\N	\N	114	7
49	54	2024-05-21	\N	2024-05-30	118	7
49	54	2024-05-30	1100.00	2024-06-16	119	8
49	54	2024-06-16	0.00	2024-06-27	120	9
49	2	2024-06-27	\N	2024-07-01	121	7
49	2	2024-07-01	1100.00	\N	122	8
51	34	2025-07-20	\N	2025-07-24	124	7
51	34	2025-07-24	950.00	\N	125	8
54	24	2026-05-16	\N	2026-05-25	128	7
54	24	2026-05-25	1100.00	\N	129	8
55	45	2025-11-27	\N	2025-12-03	130	7
55	45	2025-12-03	950.00	2025-12-26	131	8
55	45	2025-12-26	0.00	2026-01-08	132	9
55	88	2026-01-08	\N	2026-01-15	133	7
55	88	2026-01-15	950.00	\N	134	8
57	33	2024-12-17	\N	2024-12-24	138	7
57	33	2024-12-24	950.00	2025-01-28	139	8
57	33	2025-01-28	0.00	2025-01-29	140	9
58	46	2025-08-19	\N	2025-08-27	141	7
58	46	2025-08-27	800.00	\N	142	8
59	65	2025-06-01	\N	2025-06-10	143	7
60	17	2025-03-18	\N	2025-03-22	144	7
60	17	2025-03-22	800.00	2025-04-24	145	8
60	17	2025-04-24	0.00	2025-04-25	146	9
61	78	2024-12-24	\N	2025-01-01	147	7
61	78	2025-01-01	800.00	2025-01-29	148	8
61	78	2025-01-29	0.00	2025-02-12	149	9
61	56	2025-02-12	\N	2025-02-17	150	7
61	56	2025-02-17	800.00	\N	151	8
62	6	2024-03-19	\N	\N	152	7
63	65	2025-12-29	\N	2026-01-04	153	7
63	65	2026-01-04	950.00	\N	154	8
65	62	2025-12-18	\N	2025-12-25	158	7
65	62	2025-12-25	950.00	\N	159	8
66	69	2026-03-25	\N	2026-03-31	160	7
66	69	2026-03-31	950.00	\N	161	8
67	5	2024-07-03	\N	2024-07-11	162	7
67	5	2024-07-11	800.00	2024-07-28	163	8
67	5	2024-07-28	0.00	2024-07-29	164	9
71	68	2026-06-21	\N	2026-06-30	171	7
71	68	2026-06-30	650.00	2026-07-31	172	8
71	68	2026-07-31	0.00	2026-08-01	173	9
72	56	2024-05-25	\N	2024-06-03	174	7
72	56	2024-06-03	950.00	\N	175	8
73	11	2024-02-29	\N	2024-03-09	176	7
73	11	2024-03-09	950.00	2024-03-28	177	8
73	11	2024-03-28	0.00	2024-04-06	178	9
73	75	2024-04-06	\N	2024-04-10	179	7
73	75	2024-04-10	950.00	\N	180	8
74	36	2024-02-12	\N	2024-02-17	181	7
74	36	2024-02-17	650.00	\N	182	8
76	8	2025-09-21	\N	\N	185	7
77	63	2025-07-29	\N	2025-08-04	186	7
77	63	2025-08-04	650.00	\N	187	8
78	28	2024-03-21	\N	2024-03-26	188	7
78	28	2024-03-26	1100.00	2024-04-28	189	8
78	28	2024-04-28	0.00	2024-04-29	190	9
79	88	2024-02-09	\N	2024-02-12	191	7
79	88	2024-02-12	1100.00	2024-02-26	192	8
79	88	2024-02-26	0.00	2024-02-27	193	9
80	16	2025-07-21	\N	2025-07-30	194	7
80	16	2025-07-30	800.00	\N	195	8
84	84	2026-04-08	\N	2026-04-12	204	7
84	84	2026-04-12	650.00	\N	205	8
86	53	2024-12-31	\N	2025-01-05	207	7
86	53	2025-01-05	950.00	2025-01-25	208	8
86	53	2025-01-25	0.00	2025-01-26	209	9
87	28	2024-05-10	\N	2024-05-16	210	7
87	28	2024-05-16	950.00	2024-06-09	211	8
87	28	2024-06-09	0.00	2024-06-10	212	9
89	87	2024-03-03	\N	\N	215	7
92	73	2025-08-20	\N	2025-08-26	221	7
92	73	2025-08-26	950.00	2025-09-07	222	8
92	73	2025-09-07	0.00	2025-09-08	223	9
93	5	2026-04-14	\N	2026-04-22	224	7
93	5	2026-04-22	1250.00	\N	225	8
94	44	2025-05-04	\N	2025-05-07	226	7
94	44	2025-05-07	650.00	2025-06-01	227	8
94	44	2025-06-01	0.00	2025-06-02	228	9
95	39	2024-12-17	\N	2024-12-21	229	7
95	39	2024-12-21	1100.00	\N	230	8
98	54	2025-02-10	\N	2025-02-17	235	7
98	54	2025-02-17	800.00	\N	236	8
103	71	2024-03-26	\N	2024-03-29	242	7
103	71	2024-03-29	1250.00	\N	243	8
105	28	2026-04-03	\N	2026-04-12	245	7
105	28	2026-04-12	650.00	2026-04-23	246	8
105	28	2026-04-23	0.00	2026-04-24	247	9
107	52	2024-05-04	\N	2024-05-11	253	7
107	52	2024-05-11	800.00	2024-05-21	254	8
107	52	2024-05-21	0.00	2024-05-28	255	9
107	25	2024-05-28	\N	2024-06-01	256	7
107	25	2024-06-01	800.00	\N	257	8
110	31	2025-03-05	\N	2025-03-09	263	7
110	31	2025-03-09	800.00	2025-03-26	264	8
110	31	2025-03-26	0.00	2025-04-09	265	9
110	79	2025-04-09	\N	2025-04-14	266	7
110	79	2025-04-14	800.00	\N	267	8
113	77	2026-03-27	\N	\N	271	7
115	3	2024-05-21	\N	2024-05-25	274	7
115	3	2024-05-25	650.00	2024-06-09	275	8
115	3	2024-06-09	0.00	2024-06-10	276	9
118	81	2025-09-15	\N	2025-09-20	283	7
118	81	2025-09-20	800.00	2025-10-16	284	8
118	81	2025-10-16	0.00	2025-10-17	285	9
119	51	2024-02-16	\N	2024-02-23	286	7
119	51	2024-02-23	1250.00	2024-03-13	287	8
119	51	2024-03-13	0.00	2024-03-14	288	9
126	48	2025-03-07	\N	2025-03-12	301	7
126	48	2025-03-12	800.00	2025-04-06	302	8
126	48	2025-04-06	0.00	2025-04-13	303	9
126	28	2025-04-13	\N	2025-04-19	304	7
126	28	2025-04-19	800.00	\N	305	8
130	53	2024-12-11	\N	2024-12-14	310	7
130	53	2024-12-14	950.00	\N	311	8
135	30	2025-06-06	\N	\N	318	7
137	90	2024-08-14	\N	2024-08-19	322	7
137	90	2024-08-19	1100.00	\N	323	8
138	12	2024-12-29	\N	2025-01-06	324	7
138	12	2025-01-06	1250.00	2025-02-03	325	8
138	12	2025-02-03	0.00	2025-02-04	326	9
139	21	2026-04-04	\N	2026-04-13	327	7
139	21	2026-04-13	650.00	2026-05-02	328	8
139	21	2026-05-02	0.00	2026-05-16	329	9
139	43	2026-05-16	\N	2026-05-21	330	7
139	43	2026-05-21	650.00	\N	331	8
140	5	2024-05-24	\N	\N	332	7
142	85	2026-06-25	\N	2026-06-30	335	7
142	85	2026-06-30	650.00	2026-07-30	336	8
142	85	2026-07-30	0.00	2026-08-10	337	9
142	62	2026-08-10	\N	2026-08-14	338	7
142	62	2026-08-14	650.00	\N	339	8
143	58	2026-04-05	\N	2026-04-19	340	7
144	77	2025-11-05	\N	2025-11-08	341	7
144	77	2025-11-08	1100.00	\N	342	8
147	81	2025-03-04	\N	\N	346	7
153	50	2026-07-24	\N	2026-08-01	357	7
153	50	2026-08-01	950.00	2026-08-14	358	8
153	50	2026-08-14	0.00	2026-08-28	359	9
153	10	2026-08-28	\N	2026-08-31	360	7
153	10	2026-08-31	950.00	\N	361	8
155	80	2025-10-10	\N	2025-10-15	364	7
155	80	2025-10-15	950.00	\N	365	8
156	10	2024-04-11	\N	2024-04-20	366	7
156	10	2024-04-20	800.00	\N	367	8
157	42	2026-07-19	\N	2026-07-22	368	7
157	42	2026-07-22	1100.00	2026-08-19	369	8
157	42	2026-08-19	0.00	2026-09-02	370	9
157	8	2026-09-02	\N	2026-09-07	371	7
157	8	2026-09-07	1100.00	\N	372	8
158	29	2025-01-19	\N	2025-01-31	373	7
163	17	2024-08-28	\N	2024-09-05	388	7
163	17	2024-09-05	1200.00	\N	389	8
166	87	2024-12-26	\N	2024-12-31	397	7
166	87	2024-12-31	1200.00	2025-01-23	398	8
166	87	2025-01-23	0.00	2025-01-29	399	9
166	35	2025-01-29	\N	2025-02-01	400	7
166	35	2025-02-01	1200.00	\N	401	8
169	74	2026-01-07	\N	2026-01-10	409	7
170	39	2025-03-04	\N	2025-03-09	410	7
170	39	2025-03-09	1200.00	\N	411	8
174	68	2026-05-17	\N	2026-05-23	422	7
174	68	2026-05-23	1200.00	\N	423	8
175	38	2026-03-10	\N	2026-03-13	424	7
175	38	2026-03-13	2200.00	\N	425	8
178	6	2025-05-31	\N	2025-06-03	432	7
178	6	2025-06-03	2500.00	2025-06-23	433	8
178	6	2025-06-23	0.00	2025-06-24	434	9
179	39	2025-01-24	\N	2025-01-27	435	7
179	39	2025-01-27	1200.00	2025-02-14	436	8
179	39	2025-02-14	0.00	2025-02-15	437	9
180	70	2024-03-15	\N	2024-03-21	438	7
180	70	2024-03-21	1800.00	2024-04-09	439	8
180	70	2024-04-09	0.00	2024-04-10	440	9
181	50	2025-07-11	\N	2025-07-16	441	7
181	50	2025-07-16	1800.00	2025-08-19	442	8
181	50	2025-08-19	0.00	2025-08-20	443	9
183	71	2024-08-03	\N	2024-08-09	445	7
183	71	2024-08-09	2500.00	\N	446	8
184	11	2026-06-26	\N	2026-07-05	447	7
184	11	2026-07-05	2500.00	\N	448	8
188	41	2024-04-02	\N	\N	454	7
189	73	2024-11-23	\N	2024-12-08	455	7
190	9	2026-02-02	\N	2026-02-05	456	7
190	9	2026-02-05	2200.00	\N	457	8
191	18	2025-10-01	\N	2025-10-05	458	7
191	18	2025-10-05	2200.00	\N	459	8
192	52	2025-09-22	\N	\N	460	7
195	49	2025-12-16	\N	2025-12-21	467	7
195	49	2025-12-21	1500.00	2026-01-07	468	8
195	49	2026-01-07	0.00	2026-01-08	469	9
197	18	2025-11-21	\N	2025-11-28	472	7
197	18	2025-11-28	2500.00	\N	473	8
199	76	2025-06-06	\N	2025-06-18	476	7
201	29	2025-12-16	\N	\N	480	7
212	48	2026-02-18	\N	2026-02-22	494	7
212	48	2026-02-22	2200.00	\N	495	8
214	12	2025-07-12	\N	\N	497	7
218	38	2026-04-02	\N	2026-04-08	507	7
218	38	2026-04-08	1200.00	2026-04-23	508	8
218	38	2026-04-23	0.00	2026-05-05	509	9
218	49	2026-05-05	\N	2026-05-08	510	7
218	49	2026-05-08	1200.00	\N	511	8
219	11	2026-05-11	\N	\N	512	7
224	16	2024-10-15	\N	2024-10-24	523	7
225	72	2026-01-19	\N	2026-01-22	524	7
226	59	2024-12-18	\N	2024-12-27	525	7
226	59	2024-12-27	1500.00	2025-01-26	526	8
226	59	2025-01-26	0.00	2025-02-02	527	9
226	76	2025-02-02	\N	2025-02-10	528	7
226	76	2025-02-10	1500.00	\N	529	8
229	63	2024-09-28	\N	2024-10-07	534	7
229	63	2024-10-07	2200.00	2024-10-30	535	8
229	63	2024-10-30	0.00	2024-10-31	536	9
231	85	2025-04-14	\N	\N	540	7
232	31	2024-04-06	\N	2024-04-09	541	7
232	31	2024-04-09	1500.00	2024-04-19	542	8
232	31	2024-04-19	0.00	2024-04-29	543	9
232	86	2024-04-29	\N	2024-05-06	544	7
232	86	2024-05-06	1500.00	\N	545	8
234	61	2024-12-25	\N	\N	551	7
236	39	2024-05-16	\N	2024-05-24	554	7
236	39	2024-05-24	1800.00	2024-06-17	555	8
236	39	2024-06-17	0.00	2024-07-01	556	9
236	28	2024-07-01	\N	2024-07-05	557	7
236	28	2024-07-05	1800.00	\N	558	8
238	80	2026-06-21	\N	2026-06-26	564	7
238	80	2026-06-26	1200.00	\N	565	8
241	57	2024-08-09	\N	2024-08-14	571	7
241	57	2024-08-14	1800.00	2024-09-14	572	8
241	57	2024-09-14	0.00	2024-09-22	573	9
241	45	2024-09-22	\N	2024-09-27	574	7
241	45	2024-09-27	1800.00	\N	575	8
243	35	2024-08-02	\N	\N	579	7
244	71	2026-03-30	\N	2026-04-02	580	7
244	71	2026-04-02	1500.00	\N	581	8
245	83	2024-08-14	\N	2024-08-22	582	7
245	83	2024-08-22	1200.00	2024-09-07	583	8
245	83	2024-09-07	0.00	2024-09-08	584	9
246	37	2025-09-07	\N	2025-09-10	585	7
246	37	2025-09-10	1500.00	\N	586	8
247	4	2025-07-27	\N	\N	587	7
249	43	2025-09-19	\N	2025-09-22	589	7
249	43	2025-09-22	1500.00	\N	590	8
250	57	2026-03-01	\N	2026-03-08	591	7
250	57	2026-03-08	1500.00	\N	592	8
251	71	2026-01-13	\N	2026-01-21	593	7
251	71	2026-01-21	1500.00	\N	594	8
252	41	2024-10-16	\N	2024-10-20	595	7
252	41	2024-10-20	2500.00	\N	596	8
253	85	2024-05-29	\N	\N	597	7
255	91	2025-10-10	\N	2025-10-18	600	7
255	91	2025-10-18	2200.00	\N	601	8
256	87	2026-06-30	\N	2026-07-03	602	7
256	87	2026-07-03	1200.00	2026-07-19	603	8
256	87	2026-07-19	0.00	2026-08-01	604	9
256	5	2026-08-01	\N	2026-08-07	605	7
256	5	2026-08-07	1200.00	\N	606	8
257	26	2024-12-19	\N	\N	607	7
258	68	2026-04-23	\N	\N	608	7
259	63	2025-01-26	\N	2025-01-30	609	7
259	63	2025-01-30	2200.00	2025-03-04	610	8
259	63	2025-03-04	0.00	2025-03-17	611	9
259	47	2025-03-17	\N	2025-03-23	612	7
259	47	2025-03-23	2200.00	\N	613	8
265	1	2026-07-29	\N	2026-08-02	627	7
265	1	2026-08-02	1200.00	2026-08-24	628	8
265	1	2026-08-24	0.00	2026-08-25	629	9
267	27	2024-06-24	\N	2024-07-07	633	7
270	21	2026-05-09	\N	2026-05-21	640	7
271	24	2024-03-30	\N	2024-04-03	641	7
271	24	2024-04-03	2500.00	\N	642	8
272	22	2025-05-30	\N	2025-06-04	643	7
272	22	2025-06-04	1200.00	2025-07-08	644	8
272	22	2025-07-08	0.00	2025-07-09	645	9
273	66	2025-07-17	\N	2025-07-21	646	7
273	66	2025-07-21	2500.00	2025-08-05	647	8
273	66	2025-08-05	0.00	2025-08-10	648	9
273	87	2025-08-10	\N	2025-08-17	649	7
273	87	2025-08-17	2500.00	\N	650	8
274	13	2025-11-29	\N	2025-12-04	651	7
274	13	2025-12-04	2500.00	2025-12-19	652	8
274	13	2025-12-19	0.00	2025-12-27	653	9
274	5	2025-12-27	\N	2025-12-31	654	7
274	5	2025-12-31	2500.00	\N	655	8
277	7	2026-07-19	\N	2026-07-28	659	7
279	14	2024-09-12	\N	2024-09-18	661	7
279	14	2024-09-18	1500.00	2024-10-07	662	8
279	14	2024-10-07	0.00	2024-10-08	663	9
280	46	2026-01-04	\N	2026-01-10	664	7
280	46	2026-01-10	2200.00	2026-01-23	665	8
280	46	2026-01-23	0.00	2026-01-24	666	9
281	46	2025-05-01	\N	2025-05-07	667	7
281	46	2025-05-07	2500.00	2025-05-21	668	8
281	46	2025-05-21	0.00	2025-05-22	669	9
282	27	2024-08-25	\N	2024-08-30	670	7
282	27	2024-08-30	1800.00	\N	671	8
285	3	2025-01-01	\N	\N	680	7
286	89	2024-01-31	\N	2024-02-08	681	7
286	89	2024-02-08	2200.00	\N	682	8
288	77	2024-04-11	\N	\N	685	7
290	70	2024-03-31	\N	2024-04-03	688	7
290	70	2024-04-03	2500.00	\N	689	8
291	39	2025-03-02	\N	2025-03-06	690	7
291	39	2025-03-06	2200.00	2025-03-30	691	8
291	39	2025-03-30	0.00	2025-04-11	692	9
291	12	2025-04-11	\N	2025-04-16	693	7
291	12	2025-04-16	2200.00	\N	694	8
292	60	2024-09-28	\N	\N	695	7
295	64	2024-08-06	\N	2024-08-11	699	7
295	64	2024-08-11	1500.00	\N	700	8
299	9	2024-05-01	\N	2024-05-07	710	7
299	9	2024-05-07	1500.00	\N	711	8
303	91	2026-05-01	\N	\N	718	7
304	54	2024-06-07	\N	\N	719	7
305	9	2025-01-08	\N	2025-01-11	720	7
305	9	2025-01-11	100.00	2025-01-30	721	8
305	9	2025-01-30	0.00	2025-01-31	722	9
306	57	2024-12-19	\N	\N	723	7
307	23	2024-06-29	\N	2024-07-06	724	7
307	23	2024-07-06	150.00	2024-08-06	725	8
307	23	2024-08-06	0.00	2024-08-07	726	9
310	33	2026-03-15	\N	2026-03-24	734	7
310	33	2026-03-24	250.00	2026-04-09	735	8
310	33	2026-04-09	0.00	2026-04-17	736	9
310	11	2026-04-17	\N	2026-04-22	737	7
310	11	2026-04-22	250.00	\N	738	8
311	25	2025-12-11	\N	\N	739	7
313	45	2024-06-09	\N	2024-06-18	741	7
313	45	2024-06-18	100.00	2024-07-21	742	8
313	45	2024-07-21	0.00	2024-07-22	743	9
314	80	2024-02-15	\N	2024-02-18	744	7
314	80	2024-02-18	150.00	2024-03-22	745	8
314	80	2024-03-22	0.00	2024-03-23	746	9
315	13	2024-03-03	\N	2024-03-08	747	7
315	13	2024-03-08	200.00	2024-03-30	748	8
315	13	2024-03-30	0.00	2024-03-31	749	9
317	13	2024-06-26	\N	2024-07-06	751	7
318	18	2025-03-14	\N	2025-03-17	752	7
318	18	2025-03-17	100.00	\N	753	8
319	19	2026-06-13	\N	2026-06-22	754	7
319	19	2026-06-22	200.00	2026-07-02	755	8
319	19	2026-07-02	0.00	2026-07-08	756	9
319	40	2026-07-08	\N	2026-07-14	757	7
319	40	2026-07-14	200.00	\N	758	8
322	33	2026-05-29	\N	2026-06-01	762	7
322	33	2026-06-01	200.00	\N	763	8
324	82	2024-08-24	\N	\N	765	7
325	85	2024-05-22	\N	2024-06-04	766	7
331	31	2025-08-14	\N	2025-08-17	777	7
331	31	2025-08-17	250.00	2025-08-28	778	8
331	31	2025-08-28	0.00	2025-09-07	779	9
331	41	2025-09-07	\N	2025-09-15	780	7
331	41	2025-09-15	250.00	\N	781	8
332	49	2024-08-15	\N	2024-08-21	782	7
332	49	2024-08-21	250.00	2024-09-16	783	8
332	49	2024-09-16	0.00	2024-09-27	784	9
332	20	2024-09-27	\N	2024-10-01	785	7
332	20	2024-10-01	250.00	\N	786	8
333	87	2025-01-31	\N	\N	787	7
334	15	2025-03-24	\N	2025-03-29	788	7
334	15	2025-03-29	100.00	2025-05-03	789	8
334	15	2025-05-03	0.00	2025-05-13	790	9
334	40	2025-05-13	\N	2025-05-16	791	7
334	40	2025-05-16	100.00	\N	792	8
335	5	2025-03-30	\N	2025-04-06	793	7
335	5	2025-04-06	150.00	\N	794	8
337	11	2026-07-16	\N	2026-07-21	796	7
337	11	2026-07-21	300.00	\N	797	8
338	58	2026-05-29	\N	2026-06-03	798	7
338	58	2026-06-03	200.00	\N	799	8
342	6	2024-09-04	\N	2024-09-07	807	7
342	6	2024-09-07	300.00	\N	808	8
344	42	2024-03-04	\N	2024-03-08	810	7
344	42	2024-03-08	100.00	\N	811	8
348	29	2026-02-26	\N	2026-03-07	827	7
348	29	2026-03-07	100.00	\N	828	8
354	58	2026-03-08	\N	2026-03-12	841	7
354	58	2026-03-12	100.00	2026-04-01	842	8
354	58	2026-04-01	0.00	2026-04-07	843	9
354	69	2026-04-07	\N	2026-04-12	844	7
354	69	2026-04-12	100.00	\N	845	8
356	4	2024-07-10	\N	2024-07-14	848	7
356	4	2024-07-14	250.00	2024-08-08	849	8
356	4	2024-08-08	0.00	2024-08-09	850	9
358	72	2024-08-24	\N	2024-08-30	852	7
358	72	2024-08-30	100.00	\N	853	8
360	38	2026-06-03	\N	2026-06-09	857	7
360	38	2026-06-09	300.00	2026-07-02	858	8
360	38	2026-07-02	0.00	2026-07-03	859	9
362	53	2024-04-13	\N	2024-04-16	865	7
362	53	2024-04-16	250.00	2024-05-03	866	8
362	53	2024-05-03	0.00	2024-05-04	867	9
364	48	2026-03-01	\N	2026-03-05	870	7
365	62	2024-02-16	\N	2024-02-23	871	7
365	62	2024-02-23	250.00	2024-03-04	872	8
365	62	2024-03-04	0.00	2024-03-05	873	9
367	80	2025-08-05	\N	\N	876	7
370	5	2026-06-13	\N	2026-06-21	882	7
370	5	2026-06-21	300.00	\N	883	8
371	63	2024-05-22	\N	\N	884	7
372	30	2024-04-03	\N	2024-04-11	885	7
372	30	2024-04-11	100.00	\N	886	8
375	75	2025-07-06	\N	\N	891	7
379	89	2025-08-17	\N	\N	895	7
380	4	2024-02-12	\N	\N	896	7
381	26	2025-05-05	\N	2025-05-09	897	7
381	26	2025-05-09	150.00	2025-06-13	898	8
381	26	2025-06-13	0.00	2025-06-14	899	9
383	11	2024-12-25	\N	2025-01-02	902	7
383	11	2025-01-02	500.00	\N	903	8
384	15	2024-06-05	\N	\N	904	7
388	30	2024-10-01	\N	2024-10-07	913	7
389	69	2024-09-23	\N	2024-10-02	914	7
392	87	2025-07-28	\N	2025-08-02	919	7
392	87	2025-08-02	700.00	2025-08-12	920	8
392	87	2025-08-12	0.00	2025-08-13	921	9
393	51	2025-12-14	\N	2025-12-21	922	7
393	51	2025-12-21	500.00	2026-01-13	923	8
393	51	2026-01-13	0.00	2026-01-14	924	9
394	44	2026-07-03	\N	2026-07-07	925	7
394	44	2026-07-07	150.00	\N	926	8
396	81	2026-06-06	\N	\N	930	7
397	53	2024-06-20	\N	2024-06-26	931	7
397	53	2024-06-26	700.00	2024-07-20	932	8
397	53	2024-07-20	0.00	2024-08-02	933	9
397	42	2024-08-02	\N	2024-08-07	934	7
397	42	2024-08-07	700.00	\N	935	8
399	55	2024-11-24	\N	2024-11-30	939	7
399	55	2024-11-30	250.00	2024-12-15	940	8
399	55	2024-12-15	0.00	2024-12-16	941	9
400	6	2024-12-29	\N	2025-01-07	942	7
400	6	2025-01-07	350.00	2025-01-29	943	8
400	6	2025-01-29	0.00	2025-02-08	944	9
400	23	2025-02-08	\N	2025-02-15	945	7
400	23	2025-02-15	350.00	\N	946	8
403	10	2024-05-16	\N	2024-05-23	950	7
403	10	2024-05-23	500.00	\N	951	8
404	65	2025-11-20	\N	2025-11-25	952	7
404	65	2025-11-25	150.00	\N	953	8
408	53	2024-10-03	\N	2024-10-07	958	7
408	53	2024-10-07	500.00	2024-11-11	959	8
408	53	2024-11-11	0.00	2024-11-24	960	9
408	28	2024-11-24	\N	2024-11-30	961	7
408	28	2024-11-30	500.00	\N	962	8
409	23	2026-02-01	\N	2026-02-04	963	7
413	35	2024-06-22	\N	2024-06-29	971	7
413	35	2024-06-29	700.00	\N	972	8
415	68	2025-02-27	\N	2025-03-08	975	7
415	68	2025-03-08	700.00	2025-04-04	976	8
415	68	2025-04-04	0.00	2025-04-14	977	9
415	83	2025-04-14	\N	2025-04-20	978	7
415	83	2025-04-20	700.00	\N	979	8
418	56	2024-04-06	\N	2024-04-10	983	7
418	56	2024-04-10	250.00	2024-05-09	984	8
418	56	2024-05-09	0.00	2024-05-15	985	9
418	57	2024-05-15	\N	2024-05-18	986	7
418	57	2024-05-18	250.00	\N	987	8
424	60	2026-05-10	\N	2026-05-16	996	7
424	60	2026-05-16	250.00	2026-06-10	997	8
424	60	2026-06-10	0.00	2026-06-11	998	9
425	39	2025-06-11	\N	\N	999	7
426	18	2025-01-01	\N	2025-01-09	1000	7
426	18	2025-01-09	150.00	\N	1001	8
427	87	2024-07-11	\N	2024-07-18	1002	7
428	20	2024-04-15	\N	2024-04-23	1003	7
428	20	2024-04-23	700.00	2024-05-17	1004	8
428	20	2024-05-17	0.00	2024-05-18	1005	9
430	19	2026-06-07	\N	\N	1007	7
431	57	2025-09-24	\N	2025-09-28	1008	7
431	57	2025-09-28	350.00	2025-10-23	1009	8
431	57	2025-10-23	0.00	2025-10-30	1010	9
431	92	2025-10-30	\N	2025-11-03	1011	7
431	92	2025-11-03	350.00	\N	1012	8
432	53	2025-03-29	\N	2025-04-06	1013	7
432	53	2025-04-06	500.00	\N	1014	8
435	88	2025-12-10	\N	2025-12-15	1018	7
435	88	2025-12-15	150.00	2026-01-12	1019	8
435	88	2026-01-12	0.00	2026-01-13	1020	9
436	1	2025-01-11	\N	\N	1021	7
442	64	2026-06-20	\N	2026-06-28	1034	7
442	64	2026-06-28	700.00	2026-07-18	1035	8
442	64	2026-07-18	0.00	2026-07-19	1036	9
443	46	2024-12-15	\N	2024-12-23	1037	7
443	46	2024-12-23	700.00	2025-01-25	1038	8
443	46	2025-01-25	0.00	2025-02-05	1039	9
443	85	2025-02-05	\N	2025-02-12	1040	7
443	85	2025-02-12	700.00	\N	1041	8
444	74	2026-01-28	\N	2026-01-31	1042	7
444	74	2026-01-31	350.00	\N	1043	8
446	36	2026-05-23	\N	\N	1045	7
449	88	2024-04-24	\N	2024-04-27	1049	7
450	47	2025-04-25	\N	2025-05-01	1050	7
450	47	2025-05-01	50.00	\N	1051	8
454	50	2026-04-14	\N	2026-04-18	1058	7
454	50	2026-04-18	75.00	2026-05-23	1059	8
454	50	2026-05-23	0.00	2026-06-06	1060	9
454	22	2026-06-06	\N	2026-06-14	1061	7
454	22	2026-06-14	75.00	\N	1062	8
459	55	2025-07-11	\N	2025-07-15	1073	7
459	55	2025-07-15	150.00	\N	1074	8
461	50	2024-11-04	\N	2024-11-08	1076	7
461	50	2024-11-08	150.00	\N	1077	8
464	20	2025-12-20	\N	2025-12-23	1081	7
464	20	2025-12-23	150.00	2026-01-16	1082	8
464	20	2026-01-16	0.00	2026-01-17	1083	9
465	43	2026-04-19	\N	2026-04-22	1084	7
465	43	2026-04-22	75.00	\N	1085	8
470	34	2025-01-30	\N	2025-02-05	1096	7
470	34	2025-02-05	100.00	2025-03-05	1097	8
470	34	2025-03-05	0.00	2025-03-06	1098	9
471	80	2024-10-18	\N	\N	1099	7
472	62	2025-05-30	\N	2025-06-02	1100	7
472	62	2025-06-02	75.00	2025-07-02	1101	8
472	62	2025-07-02	0.00	2025-07-03	1102	9
473	66	2024-10-27	\N	2024-11-04	1103	7
473	66	2024-11-04	50.00	\N	1104	8
475	57	2026-02-22	\N	\N	1107	7
476	9	2024-04-24	\N	2024-05-03	1108	7
476	9	2024-05-03	150.00	\N	1109	8
477	25	2024-03-05	\N	2024-03-12	1110	7
477	25	2024-03-12	25.00	\N	1111	8
480	76	2025-02-10	\N	\N	1118	7
481	78	2024-11-01	\N	2024-11-06	1119	7
481	78	2024-11-06	150.00	\N	1120	8
482	76	2026-06-21	\N	2026-06-28	1121	7
482	76	2026-06-28	25.00	2026-07-30	1122	8
482	76	2026-07-30	0.00	2026-08-13	1123	9
482	62	2026-08-13	\N	2026-08-19	1124	7
482	62	2026-08-19	25.00	\N	1125	8
483	71	2024-08-25	\N	\N	1126	7
485	76	2025-04-20	\N	2025-04-23	1128	7
485	76	2025-04-23	100.00	\N	1129	8
486	42	2024-04-08	\N	2024-04-17	1130	7
486	42	2024-04-17	75.00	\N	1131	8
488	61	2024-05-27	\N	2024-06-04	1134	7
488	61	2024-06-04	25.00	\N	1135	8
491	10	2025-05-28	\N	2025-06-06	1139	7
491	10	2025-06-06	100.00	\N	1140	8
495	79	2025-09-09	\N	2025-09-12	1151	7
495	79	2025-09-12	150.00	\N	1152	8
498	15	2026-01-28	\N	2026-02-04	1155	7
498	15	2026-02-04	50.00	2026-03-02	1156	8
498	15	2026-03-02	0.00	2026-03-03	1157	9
499	56	2025-07-22	\N	2025-07-28	1158	7
499	56	2025-07-28	75.00	\N	1159	8
500	7	2026-07-09	\N	\N	1160	7
\.


--
-- Data for Name: blacklist; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.blacklist (fk_customer_id, created_at_date, reason) FROM stdin;
93	2025-07-05	Gentagne udeblivelser fra aftalte afhentninger.
94	2025-07-31	Manglende afklaring efter brud på adoptionsaftalen.
95	2025-01-25	Gentagne udeblivelser fra aftalte afhentninger.
96	2025-03-24	Oplysningerne i ansøgningen kunne ikke verificeres.
97	2026-02-05	Manglende afklaring efter brud på adoptionsaftalen.
98	2025-02-04	Midlertidig administrativ begrænsning.
99	2025-02-15	Midlertidig administrativ begrænsning.
100	2026-01-03	Gentagne udeblivelser fra aftalte afhentninger.
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.customers (id, first_name, last_name, phone_number, fk_address_id, email, birthday_date, created_at_date) FROM stdin;
1	Ada	Andersen	+45 31 10 3001	6	ada.andersen.001@example.test	1996-04-10	2023-07-04
2	Agnes	Christensen	+45 31 10 3002	7	agnes.christensen.002@example.test	1984-07-20	2023-07-20
3	Aksel	Frederiksen	+45 31 10 3003	8	aksel.frederiksen.003@example.test	1968-08-21	2023-03-30
4	Albert	Jensen	+45 31 10 3004	9	albert.jensen.004@example.test	1986-12-11	2022-10-10
5	Alberte	Krogh	+45 31 10 3005	10	alberte.krogh.005@example.test	1977-03-18	2022-12-29
6	Alfred	Møller	+45 31 10 3006	11	alfred.moeller.006@example.test	1964-02-20	2023-01-29
7	Alma	Poulsen	+45 31 10 3007	12	alma.poulsen.007@example.test	1956-12-25	2022-02-03
8	Amalie	Søndergaard	+45 31 10 3008	13	amalie.soendergaard.008@example.test	2005-02-15	2022-06-20
9	Amanda	Andersen	+45 31 10 3009	14	amanda.andersen.009@example.test	1963-09-20	2022-04-16
10	Anders	Christensen	+45 31 10 3010	15	anders.christensen.010@example.test	1961-06-02	2022-08-20
11	Andrea	Gregersen	+45 31 10 3011	16	andrea.gregersen.011@example.test	1966-10-03	2022-01-15
12	Ane	Jessen	+45 31 10 3012	17	ane.jessen.012@example.test	1996-12-16	2022-09-08
13	Anna	Larsen	+45 31 10 3013	18	anna.larsen.013@example.test	1992-11-22	2022-07-25
14	Anton	Møller	+45 31 10 3014	19	anton.moeller.014@example.test	1975-11-16	2022-06-10
15	Arthur	Poulsen	+45 31 10 3015	20	arthur.poulsen.015@example.test	1994-11-02	2022-05-17
16	Astrid	Thomsen	+45 31 10 3016	21	astrid.thomsen.016@example.test	2004-02-08	2023-01-17
17	August	Bach	+45 31 10 3017	22	august.bach.017@example.test	1988-01-07	2022-08-20
18	Augusta	Christiansen	+45 31 10 3018	23	augusta.christiansen.018@example.test	1974-10-14	2022-10-25
19	Axel	Gregersen	+45 31 10 3019	24	axel.gregersen.019@example.test	1975-03-24	2022-07-08
20	Bente	Jessen	+45 31 10 3020	25	bente.jessen.020@example.test	1952-06-02	2023-08-15
21	Bent	Laursen	+45 31 10 3021	26	bent.laursen.021@example.test	1953-09-04	2023-06-25
22	Bertram	Nielsen	+45 31 10 3022	27	bertram.nielsen.022@example.test	1967-06-12	2023-03-21
23	Bettina	Rasmussen	+45 31 10 3023	28	bettina.rasmussen.023@example.test	1965-05-18	2023-01-24
24	Birgit	Thomsen	+45 31 10 3024	29	birgit.thomsen.024@example.test	1979-06-09	2023-05-19
25	Bjørn	Bach	+45 31 10 3025	30	bjoern.bach.025@example.test	1993-08-02	2022-07-08
26	Bo	Clausen	+45 31 10 3026	31	bo.clausen.026@example.test	1995-04-09	2023-09-07
27	Bodil	Hansen	+45 31 10 3027	32	bodil.hansen.027@example.test	1998-03-20	2022-10-30
28	Camilla	Jørgensen	+45 31 10 3028	33	camilla.joergensen.028@example.test	1977-06-24	2023-08-19
29	Caroline	Laursen	+45 31 10 3029	34	caroline.laursen.029@example.test	1962-04-04	2023-05-03
30	Cecilie	Nielsen	+45 31 10 3030	35	cecilie.nielsen.030@example.test	2003-04-09	2023-02-05
31	Christian	Ravn	+45 31 10 3031	36	christian.ravn.031@example.test	1973-05-22	2022-11-17
32	Clara	Thorsen	+45 31 10 3032	37	clara.thorsen.032@example.test	1994-04-10	2022-12-17
33	Dagmar	Bech	+45 31 10 3033	38	dagmar.bech.033@example.test	1974-10-14	2022-06-22
34	Dagny	Clausen	+45 31 10 3034	39	dagny.clausen.034@example.test	1974-07-09	2023-01-21
35	Daniel	Hansen	+45 31 10 3035	40	daniel.hansen.035@example.test	1975-03-05	2022-05-06
36	David	Kjær	+45 31 10 3036	41	david.kjaer.036@example.test	2002-07-07	2022-05-14
37	Ditte	Lind	+45 31 10 3037	42	ditte.lind.037@example.test	1952-08-11	2022-08-23
38	Doris	Nørgaard	+45 31 10 3038	43	doris.noergaard.038@example.test	1977-10-21	2022-04-14
39	Ebba	Ravn	+45 31 10 3039	44	ebba.ravn.039@example.test	1972-04-12	2022-04-16
40	Edith	Thorsen	+45 31 10 3040	45	edith.thorsen.040@example.test	1988-07-18	2023-10-05
41	Egil	Berg	+45 31 10 3041	46	egil.berg.041@example.test	1990-03-04	2022-12-06
42	Elena	Dahl	+45 31 10 3042	47	elena.dahl.042@example.test	1957-12-16	2023-02-14
43	Elias	Henriksen	+45 31 10 3043	48	elias.henriksen.043@example.test	1951-01-30	2022-11-13
44	Ella	Kjær	+45 31 10 3044	49	ella.kjaer.044@example.test	1962-12-23	2023-06-06
45	Emil	Lind	+45 31 10 3045	50	emil.lind.045@example.test	1971-02-06	2022-09-01
46	Emily	Olesen	+45 31 10 3046	51	emily.olesen.046@example.test	1957-09-28	2022-08-19
47	Emma	Schmidt	+45 31 10 3047	52	emma.schmidt.047@example.test	1998-09-14	2022-05-07
48	Erling	Toft	+45 31 10 3048	53	erling.toft.048@example.test	1989-11-13	2022-09-01
49	Ester	Berg	+45 31 10 3049	54	ester.berg.049@example.test	1986-11-11	2022-11-14
50	Felix	Dahl	+45 31 10 3050	55	felix.dahl.050@example.test	1988-05-13	2023-08-18
51	Finn	Holm	+45 31 10 3051	56	finn.holm.051@example.test	2004-10-24	2022-12-08
52	Flemming	Knudsen	+45 31 10 3052	57	flemming.knudsen.052@example.test	1991-06-07	2022-08-13
53	Freja	Lund	+45 31 10 3053	58	freja.lund.053@example.test	1968-05-02	2022-12-12
54	Frida	Olesen	+45 31 10 3054	59	frida.olesen.054@example.test	1988-08-17	2023-07-03
55	Gitte	Schmidt	+45 31 10 3055	60	gitte.schmidt.055@example.test	1993-11-02	2023-09-18
56	Grethe	Vestergaard	+45 31 10 3056	61	grethe.vestergaard.056@example.test	1956-01-30	2022-04-11
57	Gustav	Bertelsen	+45 31 10 3057	62	gustav.bertelsen.057@example.test	1987-06-08	2022-09-03
58	Hanna	Damgaard	+45 31 10 3058	63	hanna.damgaard.058@example.test	1973-04-03	2023-04-13
59	Hans	Holm	+45 31 10 3059	64	hans.holm.059@example.test	1994-05-28	2022-10-19
60	Helene	Knudsen	+45 31 10 3060	65	helene.knudsen.060@example.test	1957-02-10	2022-10-23
61	Helle	Madsen	+45 31 10 3061	66	helle.madsen.061@example.test	1968-05-03	2023-09-15
62	Henrik	Olsen	+45 31 10 3062	67	henrik.olsen.062@example.test	1981-05-09	2022-04-12
63	Ida	Simonsen	+45 31 10 3063	68	ida.simonsen.063@example.test	1972-07-11	2022-05-24
64	Ingeborg	Vestergaard	+45 31 10 3064	69	ingeborg.vestergaard.064@example.test	1973-09-03	2022-03-23
65	Ingrid	Bertelsen	+45 31 10 3065	70	ingrid.bertelsen.065@example.test	1957-02-13	2022-05-26
66	Isabella	Eriksen	+45 31 10 3066	71	isabella.eriksen.066@example.test	1973-07-30	2023-05-05
67	Ivan	Iversen	+45 31 10 3067	72	ivan.iversen.067@example.test	1973-12-30	2022-07-15
68	Jakob	Koch	+45 31 10 3068	73	jakob.koch.068@example.test	1968-10-28	2023-03-18
69	Jarl	Madsen	+45 31 10 3069	74	jarl.madsen.069@example.test	1973-04-10	2022-01-04
70	Jasmin	Olsen	+45 31 10 3070	75	jasmin.olsen.070@example.test	1974-01-14	2022-11-26
71	Jens	Skov	+45 31 10 3071	76	jens.skov.071@example.test	1995-12-25	2023-10-03
72	Johanne	Winther	+45 31 10 3072	77	johanne.winther.072@example.test	1998-05-02	2023-04-27
73	Jonas	Brandt	+45 31 10 3073	78	jonas.brandt.073@example.test	1999-04-08	2023-07-08
74	Josefine	Eriksen	+45 31 10 3074	79	josefine.eriksen.074@example.test	1971-11-07	2022-12-20
75	Julie	Iversen	+45 31 10 3075	80	julie.iversen.075@example.test	1963-09-12	2022-04-02
76	Kaj	Kristensen	+45 31 10 3076	81	kaj.kristensen.076@example.test	1973-02-13	2022-03-08
77	Karen	Mikkelsen	+45 31 10 3077	82	karen.mikkelsen.077@example.test	1985-07-01	2022-11-29
78	Karla	Pedersen	+45 31 10 3078	83	karla.pedersen.078@example.test	1982-10-03	2023-06-19
79	Kasper	Skov	+45 31 10 3079	84	kasper.skov.079@example.test	1992-11-12	2022-08-16
80	Kathrine	Winther	+45 31 10 3080	85	kathrine.winther.080@example.test	1965-11-29	2022-08-04
81	Kim	Carlsen	+45 31 10 3081	86	kim.carlsen.081@example.test	2005-02-21	2023-09-27
82	Kirsten	Frandsen	+45 31 10 3082	87	kirsten.frandsen.082@example.test	1997-10-26	2023-06-16
83	Klara	Jakobsen	+45 31 10 3083	88	klara.jakobsen.083@example.test	1958-07-14	2023-04-04
84	Kristian	Kristensen	+45 31 10 3084	89	kristian.kristensen.084@example.test	1977-08-26	2022-10-10
85	Laura	Mikkelsen	+45 31 10 3085	90	laura.mikkelsen.085@example.test	1976-04-10	2022-12-15
86	Lene	Petersen	+45 31 10 3086	91	lene.petersen.086@example.test	1981-09-10	2022-04-04
87	Leo	Sørensen	+45 31 10 3087	92	leo.soerensen.087@example.test	1964-09-01	2022-05-02
88	Liva	Østergaard	+45 31 10 3088	93	liva.oestergaard.088@example.test	1959-02-20	2023-09-03
89	Lotte	Carlsen	+45 31 10 3089	94	lotte.carlsen.089@example.test	1977-05-04	2022-03-15
90	Louise	Frandsen	+45 31 10 3090	95	louise.frandsen.090@example.test	1977-11-02	2022-03-15
91	Mads	Jensen	+45 31 10 3091	96	mads.jensen.091@example.test	1989-07-03	2022-06-26
92	Magnus	Krogh	+45 31 10 3092	97	magnus.krogh.092@example.test	1984-01-15	2023-06-04
93	Malene	Mortensen	+45 31 10 3093	98	malene.mortensen.093@example.test	2000-09-28	2022-03-20
94	Margrethe	Petersen	+45 31 10 3094	99	margrethe.petersen.094@example.test	1953-11-21	2023-06-01
95	Marie	Sørensen	+45 31 10 3095	100	marie.soerensen.095@example.test	1962-01-20	2022-11-19
96	Mette	Andersen	+45 31 10 3096	101	mette.andersen.096@example.test	1963-09-01	2022-01-20
97	Mikkel	Christensen	+45 31 10 3097	102	mikkel.christensen.097@example.test	2003-10-23	2023-03-25
98	Mille	Frederiksen	+45 31 10 3098	103	mille.frederiksen.098@example.test	1972-02-23	2022-07-09
99	Morten	Jensen	+45 31 10 3099	104	morten.jensen.099@example.test	1967-12-02	2023-02-28
100	Naja	Krogh	+45 31 10 3100	105	naja.krogh.100@example.test	1992-04-14	2023-06-25
\.


--
-- Data for Name: health_visits; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.health_visits (id, fk_rescue_id, created_date, title, note, updated_date) FROM stdin;
1	1	2025-10-10	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-10-10
2	1	2025-10-16	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-10-18
7	3	2024-03-24	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-26
8	3	2024-03-25	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-27
9	3	2024-03-28	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-28
10	3	2024-03-31	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-04-02
11	3	2024-04-09	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-04-10
12	4	2025-11-25	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-25
13	4	2025-11-28	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-28
14	5	2025-11-08	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-11-10
15	5	2025-11-09	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-11-10
16	5	2025-11-27	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-27
17	6	2025-07-29	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-29
18	6	2025-08-02	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-02
19	7	2024-05-30	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-05-30
20	7	2024-05-31	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-06-01
21	7	2024-06-02	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-06-02
22	7	2024-06-04	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-06-04
23	8	2024-01-21	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-01-21
24	8	2024-02-03	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-03
25	8	2024-02-09	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-02-11
26	8	2024-02-11	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-11
27	9	2025-12-24	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-12-24
28	9	2025-12-25	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-26
29	9	2025-12-30	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-12-30
43	14	2026-05-14	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-05-16
44	14	2026-05-23	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-23
45	14	2026-06-01	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-01
46	15	2026-03-10	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-10
47	15	2026-03-24	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-24
48	16	2024-01-04	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-01-04
49	16	2024-01-15	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-01-15
55	18	2025-12-10	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-12-11
56	18	2025-12-12	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-13
57	18	2025-12-22	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-12-23
71	23	2026-06-05	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-06-07
72	23	2026-06-19	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-21
78	25	2025-07-08	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-10
79	25	2025-07-10	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-10
80	25	2025-07-14	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-14
81	25	2025-07-15	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-15
82	25	2025-07-17	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-18
83	26	2024-09-19	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-09-19
84	26	2024-09-25	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-09-26
85	26	2024-09-26	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-09-26
86	26	2024-09-29	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-29
87	26	2024-10-02	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-10-02
92	28	2024-08-15	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-08-15
93	28	2024-08-20	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-08-20
105	32	2025-02-24	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-02-26
106	32	2025-02-25	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-02-25
107	32	2025-03-03	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-03-03
108	32	2025-03-05	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-03-06
109	32	2025-03-14	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-03-14
110	33	2024-12-08	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-08
111	33	2024-12-09	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-09
112	33	2024-12-11	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-11
113	33	2024-12-14	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-12-16
114	33	2024-12-20	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-12-22
115	34	2025-07-09	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-11
116	34	2025-07-14	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-14
117	34	2025-07-16	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-16
118	34	2025-07-19	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-19
119	34	2025-07-24	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-24
120	35	2025-01-20	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-01-21
121	35	2025-01-24	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-01-26
122	35	2025-01-25	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-01-25
123	35	2025-01-27	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-01-27
124	35	2025-02-08	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-09
136	39	2025-10-27	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-10-29
137	39	2025-11-07	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-07
138	40	2026-01-30	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-01-30
139	40	2026-01-31	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-01-31
140	40	2026-02-05	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-02-07
141	40	2026-02-08	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2026-02-09
151	43	2025-04-18	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-18
152	43	2025-05-02	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-05-04
153	43	2025-05-07	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-05-08
161	47	2026-04-12	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-04-12
162	47	2026-04-19	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-19
163	47	2026-04-22	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-04-22
164	47	2026-04-29	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-01
169	49	2024-04-19	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-19
170	49	2024-04-24	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-04-26
175	51	2025-06-18	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-06-18
176	51	2025-06-25	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-06-27
177	51	2025-06-26	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-06-26
178	51	2025-07-03	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-05
179	51	2025-07-05	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-07-05
187	54	2026-04-13	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-04-13
188	54	2026-04-24	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-24
189	54	2026-04-27	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-27
190	54	2026-04-29	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-29
191	55	2025-10-29	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-10-30
192	55	2025-11-05	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-05
193	55	2025-11-10	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-11-10
194	55	2025-11-19	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-11-19
200	57	2024-11-18	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-11-18
201	57	2024-11-19	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-19
202	57	2024-11-28	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-11-30
203	58	2025-07-19	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-21
204	58	2025-08-04	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-08-04
205	58	2025-08-05	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-05
206	58	2025-08-07	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-07
207	58	2025-08-08	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2025-08-09
208	59	2025-05-06	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-05-08
209	59	2025-05-11	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-11
210	60	2025-02-20	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-02-20
211	60	2025-02-21	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-02-23
212	60	2025-03-06	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-03-08
213	60	2025-03-09	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-03-09
214	61	2024-11-24	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-24
215	61	2024-11-29	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-30
216	61	2024-12-12	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-12-12
217	61	2024-12-13	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-14
218	62	2024-02-20	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-02-20
219	62	2024-02-26	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-02-26
220	62	2024-03-01	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-01
221	62	2024-03-05	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-05
222	63	2025-11-30	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-30
223	63	2025-12-01	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-12-02
224	63	2025-12-11	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-11
225	63	2025-12-18	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-18
226	63	2025-12-21	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-21
229	65	2025-11-21	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-21
230	65	2025-11-26	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-11-27
231	65	2025-11-29	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-29
232	65	2025-12-08	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-12-08
233	66	2026-02-20	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-02-20
234	66	2026-03-05	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-03-05
235	66	2026-03-11	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-03-11
236	67	2024-06-06	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-06-06
237	67	2024-06-07	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-06-07
238	67	2024-06-26	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-06-28
250	71	2026-05-20	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-05-20
251	71	2026-05-31	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-31
252	71	2026-06-01	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-03
253	71	2026-06-02	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-04
254	71	2026-06-08	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-06-08
255	72	2024-04-28	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-28
256	72	2024-05-12	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2024-05-12
257	72	2024-05-17	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-17
258	72	2024-05-19	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-05-19
259	73	2024-01-29	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-01-29
260	73	2024-02-01	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-02-03
261	73	2024-02-13	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-02-13
262	74	2024-01-12	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-01-12
263	74	2024-01-19	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-01-20
267	76	2025-08-22	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-23
268	76	2025-08-29	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-31
269	76	2025-09-01	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-09-03
270	76	2025-09-09	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-09-11
271	76	2025-09-12	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-09-12
272	77	2025-07-01	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-01
273	77	2025-07-10	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-11
274	77	2025-07-15	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-07-15
275	77	2025-07-17	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-19
276	78	2024-02-23	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-24
277	78	2024-03-03	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-03-05
278	78	2024-03-08	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-03-10
279	78	2024-03-10	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-10
280	78	2024-03-15	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-03-15
281	79	2024-01-07	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-01-08
282	79	2024-01-11	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-01-13
283	79	2024-01-18	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-01-18
284	80	2025-06-24	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-06-24
285	80	2025-06-29	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-06-30
286	80	2025-07-01	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-01
287	80	2025-07-10	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-10
288	80	2025-07-14	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-14
300	84	2026-03-12	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-03-12
301	84	2026-03-16	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-17
302	84	2026-03-25	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-25
303	84	2026-03-30	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-30
308	86	2024-12-03	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-03
309	86	2024-12-05	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-05
310	86	2024-12-11	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-12
311	86	2024-12-14	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-15
312	86	2024-12-21	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-12-21
313	87	2024-04-13	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-13
314	87	2024-04-26	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-26
319	89	2024-02-02	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-04
320	89	2024-02-15	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-17
321	89	2024-02-16	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-18
322	89	2024-02-18	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-18
333	92	2025-07-21	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-21
334	92	2025-07-30	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-08-01
335	92	2025-07-31	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-02
336	92	2025-08-05	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-05
337	92	2025-08-06	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-08-08
338	93	2026-03-16	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-03-16
339	93	2026-03-19	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-21
340	93	2026-03-22	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-03-22
341	93	2026-03-27	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-29
342	93	2026-04-05	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-05
343	94	2025-04-07	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-04-09
344	94	2025-04-08	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-04-10
345	94	2025-04-13	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-04-13
346	94	2025-04-28	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-04-29
347	95	2024-11-22	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-11-22
348	95	2024-11-24	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-11-26
349	95	2024-11-30	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-02
350	95	2024-12-08	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-08
351	95	2024-12-11	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-11
361	98	2025-01-10	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-10
362	98	2025-01-12	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-12
363	98	2025-01-16	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-16
364	98	2025-01-19	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-01-19
365	98	2025-01-30	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-30
379	103	2024-02-25	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-25
380	103	2024-03-01	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-01
381	103	2024-03-09	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-09
382	103	2024-03-10	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-11
383	103	2024-03-12	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-14
389	105	2026-03-07	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-07
390	105	2026-03-11	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-03-11
391	105	2026-03-19	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-03-20
392	105	2026-03-26	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-26
395	107	2024-04-07	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-04-07
396	107	2024-04-15	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-15
397	107	2024-04-16	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-04-16
398	107	2024-04-17	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-18
399	107	2024-04-20	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-20
406	110	2025-02-02	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-02-04
407	110	2025-02-14	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-02-15
417	113	2026-02-23	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-02-23
418	113	2026-02-24	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-02-25
419	113	2026-02-25	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-02-25
420	113	2026-03-11	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-03-13
423	115	2024-04-26	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-26
424	115	2024-05-08	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-05-08
434	118	2025-08-13	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-14
435	118	2025-08-21	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-21
436	119	2024-01-14	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-01-14
437	119	2024-01-20	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-01-20
438	119	2024-01-25	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-01-26
439	119	2024-01-31	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-01-31
440	119	2024-02-04	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-05
462	126	2025-02-05	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-02-06
463	126	2025-02-06	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-02-06
464	126	2025-02-12	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-02-12
475	130	2024-11-10	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-11-10
476	130	2024-11-16	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-11-16
477	130	2024-11-18	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-11-20
478	130	2024-11-22	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-11-22
479	130	2024-11-23	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-11-23
497	135	2025-05-05	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-05
498	135	2025-05-15	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-16
499	135	2025-05-19	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-05-19
500	135	2025-05-23	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-23
501	135	2025-05-26	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-26
506	137	2024-07-19	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-19
507	137	2024-07-21	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-07-21
508	137	2024-08-05	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-05
509	137	2024-08-08	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-08-08
510	138	2024-11-29	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-01
511	138	2024-11-30	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-12-02
512	139	2026-03-06	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-03-08
513	139	2026-03-07	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2026-03-07
514	139	2026-03-26	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-28
515	140	2024-04-26	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-26
516	140	2024-05-07	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-05-08
517	140	2024-05-11	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-05-13
518	140	2024-05-13	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-15
524	142	2026-05-23	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-05-24
525	142	2026-05-29	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-30
526	142	2026-06-01	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-02
527	142	2026-06-09	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-11
528	142	2026-06-13	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-06-14
529	143	2026-03-08	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-09
530	143	2026-03-15	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-17
531	143	2026-03-29	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-03-29
532	144	2025-10-09	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-10-10
533	144	2025-10-20	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-10-21
534	144	2025-10-29	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-10-29
539	147	2025-02-06	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-08
540	147	2025-02-11	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-02-12
541	147	2025-02-15	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-16
559	153	2026-06-25	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-27
560	153	2026-06-30	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-06-30
565	155	2025-09-11	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-09-11
566	155	2025-09-18	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-09-18
567	155	2025-09-21	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-09-23
568	155	2025-09-26	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-09-26
569	156	2024-03-15	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-17
570	156	2024-03-17	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-18
571	157	2026-06-18	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-06-20
572	157	2026-06-21	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-06-22
573	157	2026-06-26	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-26
574	157	2026-07-05	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-07-07
575	158	2024-12-25	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-12-25
576	158	2025-01-14	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-14
594	163	2024-07-26	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-26
595	163	2024-07-30	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-31
596	163	2024-08-14	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-08-14
602	166	2024-11-25	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-25
603	166	2024-12-05	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-12-05
604	166	2024-12-07	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-12-09
605	166	2024-12-08	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-12-10
606	166	2024-12-15	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-12-17
614	169	2025-12-12	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-12
615	169	2025-12-13	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-13
616	169	2025-12-19	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-12-19
617	170	2025-02-07	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-02-07
618	170	2025-02-12	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-02-14
619	170	2025-02-14	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-02-16
620	170	2025-02-26	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-02-27
621	170	2025-02-28	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-28
631	174	2026-04-15	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-04-15
632	174	2026-04-21	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-04-22
633	174	2026-04-24	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2026-04-26
634	174	2026-04-25	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-25
635	175	2026-02-05	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-02-05
636	175	2026-02-08	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-02-08
637	175	2026-02-15	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2026-02-15
646	178	2025-05-06	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-07
647	178	2025-05-08	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-05-08
648	178	2025-05-12	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-05-12
649	178	2025-05-13	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-05-13
650	178	2025-05-15	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-15
651	179	2024-12-23	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-24
652	179	2024-12-25	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-27
653	179	2025-01-03	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-03
654	180	2024-02-11	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-02-11
655	180	2024-02-17	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-02-17
656	180	2024-02-27	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-02-29
657	180	2024-03-03	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-03-03
658	181	2025-06-13	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-06-13
659	181	2025-06-15	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-06-15
660	181	2025-06-19	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-06-20
661	181	2025-06-27	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-06-29
667	183	2024-07-06	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-07-06
668	183	2024-07-27	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-07-27
669	184	2026-05-28	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-29
670	184	2026-06-05	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-06
671	184	2026-06-08	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-06-09
685	188	2024-03-05	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-07
686	188	2024-03-15	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-15
687	188	2024-03-19	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-21
688	188	2024-03-21	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-21
689	189	2024-10-23	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-10-25
690	189	2024-10-24	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-10-26
691	189	2024-10-25	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-10-26
692	189	2024-10-28	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-10-28
693	189	2024-11-06	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-06
694	190	2026-01-06	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-01-06
695	190	2026-01-09	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2026-01-10
696	190	2026-01-25	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-01-26
697	191	2025-09-03	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-09-04
698	191	2025-09-08	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-09-08
699	191	2025-09-24	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-09-24
700	192	2025-08-24	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-24
701	192	2025-08-25	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-25
702	192	2025-09-06	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-09-06
703	192	2025-09-12	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-09-14
711	195	2025-11-14	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-16
712	195	2025-11-18	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-18
713	195	2025-12-04	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2025-12-04
716	197	2025-10-25	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-10-25
717	197	2025-11-03	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-11-05
718	197	2025-11-12	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-11-12
719	197	2025-11-13	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-11-14
722	199	2025-05-12	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-12
723	199	2025-05-17	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-19
724	199	2025-05-22	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-05-22
725	199	2025-05-26	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-05-28
729	201	2025-11-17	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-11-17
730	201	2025-12-03	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-12-04
731	201	2025-12-05	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-12-06
764	212	2026-01-24	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-01-26
765	212	2026-01-30	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2026-02-01
766	212	2026-02-02	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-02-02
767	212	2026-02-10	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2026-02-11
768	212	2026-02-13	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2026-02-13
773	214	2025-06-10	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-06-11
774	214	2025-06-15	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-06-16
775	214	2025-06-26	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-06-26
788	218	2026-03-02	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-02
789	218	2026-03-05	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2026-03-06
790	219	2026-04-16	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-16
791	219	2026-04-19	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-19
804	224	2024-09-12	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-09-12
805	224	2024-09-15	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-09-15
806	224	2024-09-16	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-09-16
807	224	2024-09-17	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-09-17
808	224	2024-10-01	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-10-01
809	225	2025-12-25	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-27
810	225	2025-12-28	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2025-12-28
811	225	2025-12-31	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-31
812	225	2026-01-02	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2026-01-02
813	225	2026-01-07	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-01-08
814	226	2024-11-20	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-20
815	226	2024-12-04	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-05
816	226	2024-12-09	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-09
822	229	2024-08-28	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-08-28
823	229	2024-08-30	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-09-01
824	229	2024-09-04	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-04
830	231	2025-03-17	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-03-17
831	231	2025-03-29	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-29
832	231	2025-04-05	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-04-05
833	232	2024-03-10	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-12
834	232	2024-03-24	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-26
835	232	2024-03-25	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-25
836	232	2024-03-30	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-30
840	234	2024-11-26	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-11-28
841	234	2024-12-02	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-02
844	236	2024-04-18	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-18
845	236	2024-04-19	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-19
848	238	2026-05-20	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-22
849	238	2026-05-26	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-27
859	241	2024-07-11	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-12
860	241	2024-07-19	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-19
865	243	2024-07-03	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-03
866	243	2024-07-22	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-07-22
867	244	2026-02-27	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-02-27
868	244	2026-03-06	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-03-08
869	245	2024-07-14	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-14
870	245	2024-07-21	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-21
871	245	2024-07-24	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-24
872	245	2024-07-26	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-28
873	246	2025-08-10	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-08-10
874	246	2025-08-16	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2025-08-17
875	246	2025-08-17	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-08-17
876	246	2025-08-27	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-27
877	247	2025-06-29	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-06-29
878	247	2025-07-10	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-11
1198	337	2026-06-14	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-06-14
881	249	2025-08-21	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-21
882	249	2025-09-06	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-09-08
883	250	2026-01-29	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-01-31
884	250	2026-02-18	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2026-02-18
885	251	2025-12-18	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-18
886	251	2025-12-19	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-19
887	251	2026-01-01	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2026-01-01
888	252	2024-09-17	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-19
889	252	2024-09-19	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-09-20
890	252	2024-09-28	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-28
891	252	2024-09-29	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-29
892	252	2024-09-30	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-10-02
893	253	2024-04-26	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-26
894	253	2024-04-27	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-27
895	253	2024-04-29	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-29
896	253	2024-05-13	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-13
897	253	2024-05-17	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-19
902	255	2025-09-14	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-09-14
903	255	2025-09-22	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-09-24
904	255	2025-10-03	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-10-03
905	256	2026-05-31	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-02
906	256	2026-06-04	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-06-04
907	256	2026-06-13	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-13
908	256	2026-06-14	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-06-15
909	256	2026-06-17	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-17
910	257	2024-11-16	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-11-16
911	257	2024-11-24	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-11-26
912	258	2026-03-22	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-23
913	258	2026-03-29	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-03-29
914	258	2026-03-31	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2026-03-31
915	258	2026-04-02	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-04-02
916	258	2026-04-03	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-04-03
917	259	2024-12-28	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-28
918	259	2024-12-31	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-31
942	265	2026-06-29	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-29
943	265	2026-06-30	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-07-01
944	265	2026-07-05	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-07-05
945	265	2026-07-06	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2026-07-08
946	265	2026-07-20	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-07-20
949	267	2024-05-23	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-05-23
950	267	2024-05-24	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-05-24
951	267	2024-06-04	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-06-04
952	267	2024-06-06	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-06-07
960	270	2026-04-06	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-04-06
961	270	2026-04-12	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-14
962	270	2026-04-20	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-20
963	270	2026-04-24	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-04-24
964	271	2024-02-27	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-02-27
965	271	2024-03-01	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-01
966	271	2024-03-14	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-14
967	271	2024-03-15	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-15
968	271	2024-03-19	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-19
969	272	2025-05-02	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-05-02
970	272	2025-05-07	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-05-08
971	272	2025-05-08	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-09
972	272	2025-05-10	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-11
973	272	2025-05-21	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-23
974	273	2025-06-14	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-06-15
975	273	2025-06-18	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-06-18
976	273	2025-07-01	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-01
977	274	2025-10-27	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-10-28
978	274	2025-11-02	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-04
979	274	2025-11-03	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2025-11-03
980	274	2025-11-10	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-11-11
989	277	2026-06-18	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-18
990	277	2026-06-21	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2026-06-21
991	277	2026-06-26	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-06-26
992	277	2026-06-29	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-06-29
993	277	2026-07-09	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2026-07-11
997	279	2024-08-13	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-08-13
998	279	2024-08-19	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-21
999	279	2024-08-27	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-08-28
1000	280	2025-12-07	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-08
1001	280	2025-12-11	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-12-13
1002	280	2025-12-16	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-12-16
1003	280	2025-12-26	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2025-12-26
1004	280	2025-12-27	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2025-12-27
1005	281	2025-03-31	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-04-01
1006	281	2025-04-05	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-04-05
1007	281	2025-04-07	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-04-07
1008	281	2025-04-08	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-04-08
1009	281	2025-04-12	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-04-14
1010	282	2024-07-23	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-23
1011	282	2024-08-09	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-08-09
1021	285	2024-12-03	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-05
1022	285	2024-12-04	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-04
1023	285	2024-12-15	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-17
1024	285	2024-12-21	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-21
1025	285	2024-12-24	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-24
1026	286	2024-01-05	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-01-05
1027	286	2024-01-11	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-01-11
1028	286	2024-01-13	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-01-13
1029	286	2024-01-17	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-01-17
1035	288	2024-03-14	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-14
1036	288	2024-03-17	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-19
1037	288	2024-03-21	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-21
1038	288	2024-03-26	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-26
1042	290	2024-03-03	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-05
1043	290	2024-03-07	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-07
1044	290	2024-03-10	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-10
1045	290	2024-03-20	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-21
1046	291	2025-02-01	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-02-01
1047	291	2025-02-09	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-09
1048	292	2024-08-27	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-08-29
1049	292	2024-09-03	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-09-03
1058	295	2024-07-09	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-09
1059	295	2024-07-20	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-07-22
1060	295	2024-07-25	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-07-25
1061	295	2024-07-27	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-07-27
1062	295	2024-07-29	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-07-30
1075	299	2024-03-29	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-29
1076	299	2024-04-03	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-03
1077	299	2024-04-18	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-04-18
1078	299	2024-04-19	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-04-19
1090	303	2026-04-03	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-04-05
1091	303	2026-04-08	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-04-10
1092	303	2026-04-21	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-21
1093	304	2024-05-12	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-05-13
1094	304	2024-05-19	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-05-21
1095	304	2024-05-20	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-05-22
1096	304	2024-05-28	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-05-28
1097	305	2024-12-12	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-12
1098	305	2024-12-14	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-12-14
1099	305	2024-12-20	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-12-21
1100	306	2024-11-18	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-11-19
1101	306	2024-12-06	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-06
1102	307	2024-05-29	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-30
1103	307	2024-06-03	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-06-05
1104	307	2024-06-04	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-06-04
1105	307	2024-06-06	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-06-06
1111	310	2026-02-18	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-02-18
1112	310	2026-02-19	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-02-21
1113	310	2026-03-11	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-03-11
1114	311	2025-11-09	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-09
1115	311	2025-11-11	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-11-13
1116	311	2025-11-24	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2025-11-24
1117	311	2025-11-28	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-11-28
1122	313	2024-05-08	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-08
1123	313	2024-05-10	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-11
1124	313	2024-05-14	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-05-15
1125	313	2024-05-22	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-22
1126	313	2024-05-23	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-23
1127	314	2024-01-19	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-01-21
1128	314	2024-02-02	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-02-02
1129	314	2024-02-08	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-08
1130	315	2024-02-06	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-06
1131	315	2024-02-25	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-02-27
1132	315	2024-02-26	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-02-28
1135	317	2024-06-01	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-06-03
1136	317	2024-06-09	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-06-09
1137	317	2024-06-12	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-06-12
1138	318	2025-02-14	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-02-16
1139	318	2025-03-01	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-03-01
1140	319	2026-05-16	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-16
1141	319	2026-06-01	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-01
1149	322	2026-05-01	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-05-02
1150	322	2026-05-07	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-08
1155	324	2024-07-26	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-07-26
1156	324	2024-07-30	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-07-30
1157	324	2024-08-16	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-18
1158	325	2024-04-25	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-04-25
1159	325	2024-05-01	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-02
1160	325	2024-05-07	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-05-08
1173	331	2025-07-15	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-15
1174	331	2025-07-18	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-18
1175	331	2025-07-30	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-30
1176	331	2025-08-01	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-01
1177	332	2024-07-18	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-07-18
1178	332	2024-07-20	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-07-20
1179	332	2024-07-23	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-07-25
1180	332	2024-07-28	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-07-30
1181	332	2024-08-03	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-03
1182	333	2025-01-01	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-01-02
1183	333	2025-01-15	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-15
1184	334	2025-02-22	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-02-22
1185	334	2025-03-05	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2025-03-05
1186	334	2025-03-07	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-03-09
1187	334	2025-03-10	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-03-10
1188	335	2025-03-05	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-03-05
1189	335	2025-03-13	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-03-14
1190	335	2025-03-17	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-19
1191	335	2025-03-19	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-19
1192	335	2025-03-23	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-03-24
1199	337	2026-06-22	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-06-23
1200	337	2026-07-01	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-07-01
1201	338	2026-05-03	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-05-03
1202	338	2026-05-05	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-05-06
1203	338	2026-05-21	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-21
1214	342	2024-08-03	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-08-03
1215	342	2024-08-07	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-08-07
1216	342	2024-08-11	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-08-11
1217	342	2024-08-19	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-08-20
1222	344	2024-02-05	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-02-07
1223	344	2024-02-17	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-17
1224	344	2024-02-19	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-19
1225	344	2024-02-20	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-22
1237	348	2026-02-01	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-02-02
1238	348	2026-02-04	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2026-02-04
1239	348	2026-02-05	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-02-06
1240	348	2026-02-06	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-02-07
1241	348	2026-02-11	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-02-12
1263	354	2026-02-05	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-02-06
1264	354	2026-02-08	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-02-08
1265	354	2026-02-09	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-02-10
1266	354	2026-02-17	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2026-02-17
1267	354	2026-02-26	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-02-26
1271	356	2024-06-15	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-06-16
1272	356	2024-06-23	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-06-25
1273	356	2024-06-28	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-06-29
1279	358	2024-07-22	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-07-24
1280	358	2024-08-04	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-04
1281	358	2024-08-07	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-08-07
1282	358	2024-08-09	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-08-09
1283	358	2024-08-10	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-08-11
1289	360	2026-05-08	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-08
1290	360	2026-05-09	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-05-09
1291	360	2026-05-13	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2026-05-13
1292	360	2026-05-27	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-27
1293	360	2026-05-28	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2026-05-28
1297	362	2024-03-15	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-15
1298	362	2024-03-23	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-23
1299	362	2024-03-31	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-04-01
1300	362	2024-04-02	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-02
1301	362	2024-04-05	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-06
1305	364	2026-02-01	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-02-02
1306	364	2026-02-09	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-02-11
1307	364	2026-02-16	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-02-16
1308	365	2024-01-19	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-01-19
1309	365	2024-01-20	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-01-20
1310	365	2024-01-24	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-01-24
1311	365	2024-02-01	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-02
1312	365	2024-02-03	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-02-04
1318	367	2025-07-08	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-07-10
1319	367	2025-07-19	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-07-19
1320	367	2025-07-20	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-20
1321	367	2025-07-21	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-21
1329	370	2026-05-18	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-18
1330	370	2026-05-25	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-25
1331	370	2026-05-30	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-30
1332	370	2026-06-02	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2026-06-02
1333	370	2026-06-03	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2026-06-03
1334	371	2024-04-21	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-23
1335	371	2024-05-04	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2024-05-04
1336	372	2024-03-03	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-03
1337	372	2024-03-04	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-04
1338	372	2024-03-13	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-03-14
1339	372	2024-03-16	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-16
1340	372	2024-03-22	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-03-23
1349	375	2025-06-03	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-06-03
1350	375	2025-06-08	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-06-10
1358	379	2025-07-23	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-07-23
1359	379	2025-08-09	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-08-09
1360	380	2024-01-13	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-01-13
1361	380	2024-01-17	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-01-17
1362	380	2024-01-26	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-01-27
1363	380	2024-02-01	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-02-01
1364	380	2024-02-03	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-05
1365	381	2025-04-09	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-09
1366	381	2025-04-16	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-04-16
1367	381	2025-04-30	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-01
1371	383	2024-11-24	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-11-26
1372	383	2024-12-10	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-10
1373	384	2024-05-03	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-05-03
1374	384	2024-05-23	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-05-23
1390	388	2024-08-31	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-09-01
1391	388	2024-09-03	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-09-03
1392	388	2024-09-15	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-09-16
1393	389	2024-08-28	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-29
1394	389	2024-09-07	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-09-07
1400	392	2025-06-28	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-06-28
1401	392	2025-07-02	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-07-02
1402	392	2025-07-07	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-07
1403	392	2025-07-08	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-07-08
1404	392	2025-07-15	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-15
1405	393	2025-11-14	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-14
1406	393	2025-11-21	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-21
1407	393	2025-11-29	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-01
1408	393	2025-12-01	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-12-01
1409	394	2026-05-31	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-31
1410	394	2026-06-02	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-02
1411	394	2026-06-04	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-05
1412	394	2026-06-07	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-06-07
1413	394	2026-06-14	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-06-14
1419	396	2026-05-04	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-05
1420	396	2026-05-09	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-11
1421	396	2026-05-10	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-05-12
1422	396	2026-05-12	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-05-14
1423	396	2026-05-23	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-05-25
1424	397	2024-05-19	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-05-19
1425	397	2024-06-05	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2024-06-05
1428	399	2024-10-27	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-10-27
1429	399	2024-11-07	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-11-08
1430	399	2024-11-10	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-11-10
1431	400	2024-11-28	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-28
1432	400	2024-12-05	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-05
1441	403	2024-04-15	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-04-15
1442	403	2024-04-18	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-04-18
1443	403	2024-04-22	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-04-24
1444	403	2024-05-04	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-05-04
1445	403	2024-05-05	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-05-05
1446	404	2025-10-18	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-10-18
1447	404	2025-10-21	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-10-21
1448	404	2025-10-27	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-10-28
1449	404	2025-10-31	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2025-10-31
1450	404	2025-11-06	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-07
1460	408	2024-09-05	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-05
1461	408	2024-09-11	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-09-11
1462	408	2024-09-24	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-09-24
1463	409	2026-01-04	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-01-04
1464	409	2026-01-12	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-01-13
1465	409	2026-01-15	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-01-15
1466	409	2026-01-17	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-01-19
1467	409	2026-01-21	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-01-21
1478	413	2024-05-26	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-05-26
1479	413	2024-06-14	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-06-14
1485	415	2025-01-27	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-01-27
1486	415	2025-02-01	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-02-02
1494	418	2024-03-07	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-07
1495	418	2024-03-27	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-03-27
1514	424	2026-04-09	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-09
1515	424	2026-04-19	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-19
1516	424	2026-04-29	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-29
1517	425	2025-05-11	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-05-11
1518	425	2025-05-26	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-26
1519	425	2025-05-28	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-30
1520	426	2024-12-03	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-12-05
1521	426	2024-12-04	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-12-04
1522	426	2024-12-14	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-12-14
1523	427	2024-06-12	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-06-12
1524	427	2024-06-13	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-06-13
1525	427	2024-06-22	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-06-24
1526	427	2024-06-27	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-06-27
1527	428	2024-03-21	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-21
1528	428	2024-03-29	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-30
1529	428	2024-03-31	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-31
1530	428	2024-04-03	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2024-04-04
1531	428	2024-04-05	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-05
1534	430	2026-05-11	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-05-12
1535	430	2026-05-13	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2026-05-14
1536	430	2026-05-26	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-28
1537	430	2026-05-29	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-05-29
1538	431	2025-08-22	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-24
1539	431	2025-08-25	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-25
1540	431	2025-09-05	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-09-05
1541	431	2025-09-07	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-09-07
1542	432	2025-02-27	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-27
1543	432	2025-03-04	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-04
1544	432	2025-03-08	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-09
1545	432	2025-03-17	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2025-03-17
1555	435	2025-11-12	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-11-12
1556	435	2025-11-25	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-11-25
1557	435	2025-11-30	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2025-12-02
1558	435	2025-12-01	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-12-01
1559	436	2024-12-16	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-17
1560	436	2024-12-25	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-12-27
1561	436	2024-12-28	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-12-29
1562	436	2024-12-31	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-12-31
1580	442	2026-05-25	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-05-25
1581	442	2026-06-15	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-16
1582	443	2024-11-15	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-15
1583	443	2024-11-28	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-11-30
1584	443	2024-11-29	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-11-29
1585	443	2024-11-30	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2024-12-01
1586	444	2025-12-28	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-12-28
1587	444	2026-01-04	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2026-01-05
1588	444	2026-01-08	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-01-08
1589	444	2026-01-10	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-01-12
1592	446	2026-04-25	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-04-25
1593	446	2026-05-12	Opfølgningsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-05-12
1602	449	2024-03-24	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-24
1603	449	2024-03-30	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-03-31
1604	449	2024-03-31	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-01
1605	449	2024-04-02	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-04-03
1606	450	2025-03-31	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-31
1607	450	2025-04-06	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-07
1608	450	2025-04-08	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-08
1609	450	2025-04-09	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-09
1610	450	2025-04-11	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-12
1619	454	2026-03-15	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-03-17
1620	454	2026-03-16	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2026-03-16
1621	454	2026-03-19	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-19
1622	454	2026-03-27	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-03-27
1623	454	2026-04-01	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-01
1635	459	2025-06-11	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-06-11
1636	459	2025-06-22	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-06-22
1637	459	2025-06-29	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-01
1638	459	2025-07-02	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-07-02
1643	461	2024-10-10	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-10-12
1644	461	2024-10-14	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-10-14
1645	461	2024-10-15	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2024-10-15
1646	461	2024-10-31	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2024-10-31
1652	464	2025-11-17	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-17
1653	464	2025-11-20	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-11-20
1654	464	2025-12-05	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-12-05
1655	465	2026-03-19	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-03-19
1656	465	2026-03-29	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2026-03-30
1657	465	2026-03-31	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-02
1658	465	2026-04-02	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-03
1659	465	2026-04-03	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-04-03
1676	470	2024-12-30	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-12-30
1677	470	2025-01-02	Forebyggende helbredsundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-01-04
1678	470	2025-01-08	Almindeligt sundhedstjek	Dyrets generelle tilstand er registreret i journalen.	2025-01-08
1679	470	2025-01-13	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2025-01-13
1680	470	2025-01-17	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-01-17
1681	471	2024-09-15	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-09-15
1682	471	2024-09-29	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-09-29
1683	471	2024-10-04	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2024-10-06
1684	472	2025-04-27	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-04-29
1685	472	2025-04-29	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-04-29
1686	472	2025-05-03	Opfølgningsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-05-05
1687	472	2025-05-13	Forebyggende helbredsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-05-13
1688	473	2024-10-02	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-10-02
1689	473	2024-10-09	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2024-10-09
1693	475	2026-01-24	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2026-01-26
1694	475	2026-02-01	Forebyggende helbredsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-02-01
1695	475	2026-02-12	Vægtkontrol	Dyrets generelle tilstand er registreret i journalen.	2026-02-12
1696	476	2024-03-22	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-24
1697	476	2024-03-26	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-03-26
1698	476	2024-03-27	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-03-28
1699	476	2024-04-03	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-04-03
1700	477	2024-02-09	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-09
1701	477	2024-02-13	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-13
1702	477	2024-02-18	Gennemgang af ernæring	Dyrets generelle tilstand er registreret i journalen.	2024-02-18
1703	477	2024-02-25	Forebyggende helbredsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-02-25
1704	477	2024-02-29	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-02-29
1715	480	2025-01-15	Indlæggelsesundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2025-01-15
1716	480	2025-02-05	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-02-07
1717	481	2024-10-05	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2024-10-06
1718	481	2024-10-07	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2024-10-08
1719	481	2024-10-17	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-10-17
1720	482	2026-05-26	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-05-28
1721	482	2026-06-02	Vægtkontrol	Plejeoplysningerne er gennemgået med internatets personale.	2026-06-03
1722	483	2024-07-23	Indlæggelsesundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2024-07-25
1723	483	2024-07-25	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-07-25
1724	483	2024-08-05	Forebyggende helbredsundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-08-05
1725	483	2024-08-09	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2024-08-09
1729	485	2025-03-23	Indlæggelsesundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-23
1730	485	2025-03-28	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-03-28
1731	485	2025-03-29	Opfølgningsundersøgelse	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-03-29
1732	486	2024-03-06	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-03-06
1733	486	2024-03-08	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2024-03-08
1734	486	2024-03-23	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-03-23
1739	488	2024-04-25	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2024-04-25
1740	488	2024-05-08	Opfølgningsundersøgelse	Dyrets generelle tilstand er registreret i journalen.	2024-05-09
1750	491	2025-04-25	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-04-25
1751	491	2025-04-30	Almindeligt sundhedstjek	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-05-01
1752	491	2025-05-11	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-11
1753	491	2025-05-12	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-05-12
1754	491	2025-05-16	Vægtkontrol	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-05-17
1765	495	2025-08-07	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-08-07
1766	495	2025-08-13	Opfølgningsundersøgelse	Plejeoplysningerne er gennemgået med internatets personale.	2025-08-14
1767	495	2025-08-17	Gennemgang af ernæring	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2025-08-17
1768	495	2025-08-24	Gennemgang af ernæring	Vægtudviklingen og foderrutinen er gennemgået.	2025-08-24
1778	498	2025-12-30	Indlæggelsesundersøgelse	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-12-30
1779	498	2026-01-07	Gennemgang af ernæring	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2026-01-08
1780	498	2026-01-12	Vægtkontrol	Opfølgningen er gennemført, og en overvågningsplan er registreret.	2026-01-12
1781	499	2025-06-19	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2025-06-19
1782	499	2025-06-22	Almindeligt sundhedstjek	Den rutinemæssige undersøgelse er gennemført uden bemærkninger.	2025-06-22
1783	499	2025-06-23	Gennemgang af ernæring	Plejeoplysningerne er gennemgået med internatets personale.	2025-06-25
1784	499	2025-07-10	Almindeligt sundhedstjek	Plejeoplysningerne er gennemgået med internatets personale.	2025-07-11
1785	500	2026-06-12	Indlæggelsesundersøgelse	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-12
1786	500	2026-06-15	Vægtkontrol	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-15
1787	500	2026-06-23	Almindeligt sundhedstjek	Vægtudviklingen og foderrutinen er gennemgået.	2026-06-24
\.


--
-- Data for Name: health_visits_vaccines; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.health_visits_vaccines (fk_health_visit_id, fk_vaccine_id) FROM stdin;
2	5
2	7
8	5
8	7
24	6
24	5
24	7
28	8
28	5
44	5
44	8
47	8
49	6
49	7
56	6
56	5
56	7
72	7
72	5
72	6
84	7
84	8
93	6
93	7
93	8
106	6
111	8
116	8
116	7
116	6
121	7
121	5
121	8
137	7
137	8
139	5
152	7
152	6
170	5
176	7
188	7
188	6
201	6
201	8
201	5
204	6
204	7
209	6
209	5
209	8
211	5
215	5
223	8
223	6
234	6
234	8
237	8
256	6
256	8
256	5
260	8
263	5
268	6
268	7
268	8
273	7
273	5
285	8
285	7
301	8
309	8
320	8
339	6
344	6
348	7
348	5
348	8
380	8
380	7
390	6
396	6
407	5
407	7
407	8
418	7
437	8
437	5
463	5
463	6
476	5
476	6
476	8
498	8
498	7
498	5
511	8
511	6
513	6
513	5
513	8
516	8
525	8
525	6
530	8
530	5
533	8
540	7
560	7
566	6
566	8
570	5
576	8
576	6
595	3
595	1
595	2
603	3
603	2
618	2
636	3
659	2
659	4
670	3
690	4
690	2
690	1
695	1
695	3
698	2
701	4
723	3
730	3
730	1
730	4
765	4
765	1
774	4
774	3
774	1
791	4
791	1
791	2
805	3
831	4
845	4
845	1
849	4
849	2
860	1
860	2
866	3
868	4
868	1
870	2
870	4
870	1
874	1
874	3
882	3
882	2
889	4
894	2
894	1
906	1
906	2
911	4
911	3
911	2
913	4
913	2
913	1
943	2
943	1
950	4
950	2
950	1
961	2
961	3
970	4
970	3
970	2
990	2
990	4
998	4
998	1
998	3
1006	4
1006	1
1011	2
1022	3
1022	1
1027	4
1027	1
1036	2
1047	4
1047	3
1047	2
1049	4
1049	1
1049	3
1059	1
1059	2
1076	3
1391	9
1394	9
1420	9
1432	9
1442	9
1447	9
1461	9
1486	9
1518	9
1535	10
1543	9
1560	9
1581	9
1583	9
\.


--
-- Data for Name: locations; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.locations (id, name, fk_address_id, ean_number, cvr_number, phone_number, email) FROM stdin;
1	House of Cats Helsingør	1	5790001000004	41000001	+45 49 21 10 01	helsingoer@houseofcats.example.test
2	House of Cats København	2	5790001000011	41000138	+45 49 21 10 02	koebenhavn@houseofcats.example.test
3	House of Cats Hillerød	3	5790001000028	41000275	+45 49 21 10 03	hilleroed@houseofcats.example.test
4	House of Cats Roskilde	4	5790001000035	41000412	+45 49 21 10 04	roskilde@houseofcats.example.test
5	House of Cats Køge	5	5790001000042	41000549	+45 49 21 10 05	koege@houseofcats.example.test
\.


--
-- Data for Name: races; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.races (id, name, fk_species_id) FROM stdin;
1	Ukendt	1
2	Ukendt	2
3	Ukendt	3
4	Ukendt	4
5	Ukendt	5
6	Almindelig korthårskat	2
7	Almindelig langhårskat	2
8	Maine Coon	2
9	Britisk korthårskat	2
10	Ragdoll	2
11	Norsk skovkat	2
12	Siameser	2
13	Perser	2
14	Bengalkat	2
15	Blandet race	2
16	Labrador retriever	1
17	Golden retriever	1
18	Schæfer	1
19	Border collie	1
20	Gravhund	1
21	Fransk bulldog	1
22	Beagle	1
23	Cocker spaniel	1
24	Jack Russell-terrier	1
25	Puddel	1
26	Dansk-svensk gårdhund	1
27	Blandet race	1
28	Marsvin	5
29	Syrisk hamster	5
30	Dværghamster	5
31	Tamrotte	5
32	Tammus	5
33	Ørkenrotte	5
34	Chinchilla	5
35	Degu	5
36	Undulat	4
37	Nymfeparakit	4
38	Kanariefugl	4
39	Dværgpapegøje	4
40	Zebrafinke	4
41	Tam due	4
42	Grå jaco	4
43	Guldfisk	3
44	Guppy	3
45	Kampfisk	3
46	Platy	3
47	Molly	3
48	Neontetra	3
49	Pansermalle	3
50	Sebrafisk	3
51	Koi-karpe	3
52	Belgisk kæmpe	5
53	Dværgvædder	5
54	Blandet kaninrace	5
55	Løvehovedkanin	5
56	Mini rex	5
57	Nederlandsk dværgkanin	5
58	Ukendt	11
59	Ukendt	12
60	Ukendt	13
61	Ukendt	14
62	Ukendt	15
\.


--
-- Data for Name: rescue_bird; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.rescue_bird (fk_rescue_id, outdoor) FROM stdin;
381	t
383	f
384	t
388	f
389	t
392	t
393	f
394	t
396	f
397	f
399	t
400	t
403	f
404	t
408	t
409	t
413	f
415	t
418	t
424	t
425	t
426	f
427	f
428	t
430	t
431	t
432	t
435	f
436	f
442	f
443	t
444	f
\.


--
-- Data for Name: rescue_cat; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.rescue_cat (fk_rescue_id, chipped, grooming, outdoor) FROM stdin;
1	\N	t	t
3	t	t	t
4	t	\N	\N
5	t	f	f
6	\N	f	f
7	t	f	f
8	f	\N	f
9	f	\N	t
14	t	\N	\N
15	t	\N	\N
16	\N	f	t
18	f	t	\N
23	t	f	\N
25	t	t	f
26	t	f	\N
28	f	t	\N
32	f	t	\N
33	f	\N	\N
34	\N	\N	f
35	\N	f	f
39	\N	t	t
40	t	\N	f
43	\N	t	t
47	t	\N	t
49	t	t	f
51	\N	t	t
54	t	\N	f
55	f	f	\N
57	t	t	f
58	\N	\N	t
59	t	f	\N
60	\N	f	f
61	t	\N	t
62	f	f	\N
63	t	t	t
65	f	\N	\N
66	f	f	t
67	f	t	f
71	\N	\N	f
72	\N	t	\N
73	t	t	\N
74	\N	t	\N
76	t	f	f
77	t	\N	f
78	f	t	\N
79	t	t	\N
80	t	t	\N
84	f	\N	t
86	t	t	f
87	f	\N	f
89	f	t	f
92	t	t	t
93	\N	\N	\N
94	\N	\N	\N
95	f	t	\N
98	\N	t	t
103	f	f	f
105	f	\N	t
107	\N	t	\N
110	t	\N	f
113	f	f	\N
115	\N	t	f
118	f	f	t
119	t	\N	f
126	t	\N	\N
130	\N	f	f
135	t	t	f
137	\N	f	f
138	t	f	\N
139	f	t	t
140	\N	f	\N
142	\N	f	\N
143	t	\N	\N
144	f	f	\N
147	f	\N	f
153	t	f	t
155	f	t	\N
156	t	\N	t
157	t	t	t
158	\N	f	t
\.


--
-- Data for Name: rescue_dog; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.rescue_dog (fk_rescue_id, chipped, grooming, activity_level, living_space) FROM stdin;
163	f	f	lavt	hus med have
166	\N	t	moderat	lejlighed
169	t	t	moderat	hus
170	f	t	højt	lejlighed
174	t	f	højt	hus
175	t	t	moderat	hus med have
178	f	f	moderat	hus
179	t	f	højt	lejlighed
180	\N	t	moderat	lejlighed
181	t	t	moderat	hus
183	t	f	lavt	hus med have
184	t	t	moderat	hus med have
188	\N	f	lavt	hus
189	t	t	moderat	lejlighed
190	\N	t	lavt	hus med have
191	\N	t	højt	lejlighed
192	f	t	lavt	lejlighed
195	t	f	moderat	hus
197	\N	t	lavt	lejlighed
199	t	t	lavt	lejlighed
201	\N	f	moderat	hus
212	t	t	højt	hus
214	f	t	højt	hus med have
218	t	f	moderat	hus med have
219	\N	t	højt	hus
224	t	f	lavt	hus med have
225	f	t	højt	lejlighed
226	\N	t	højt	hus med have
229	\N	f	højt	hus med have
231	t	t	højt	hus med have
232	f	f	højt	hus med have
234	f	t	lavt	lejlighed
236	t	f	moderat	hus
238	f	t	lavt	hus
241	f	t	lavt	hus med have
243	t	f	højt	lejlighed
244	t	f	moderat	hus
245	f	t	lavt	hus med have
246	f	f	højt	lejlighed
247	t	t	højt	hus
249	f	f	moderat	hus
250	t	t	moderat	hus
251	f	f	moderat	hus
252	\N	t	moderat	hus
253	\N	t	lavt	lejlighed
255	\N	t	højt	lejlighed
256	t	f	lavt	hus
257	\N	t	lavt	hus
258	\N	f	moderat	hus med have
259	f	f	højt	hus
265	\N	f	højt	hus med have
267	f	t	lavt	lejlighed
270	f	f	moderat	hus med have
271	\N	f	moderat	lejlighed
272	f	f	moderat	hus
273	f	t	moderat	lejlighed
274	t	t	højt	hus med have
277	f	f	lavt	lejlighed
279	t	f	højt	hus
280	t	f	lavt	hus
281	t	f	lavt	hus med have
282	f	f	lavt	hus
285	\N	f	højt	hus med have
286	f	t	højt	hus med have
288	t	t	højt	lejlighed
290	f	t	lavt	hus
291	\N	t	moderat	hus med have
292	t	f	lavt	lejlighed
295	\N	t	lavt	hus med have
299	t	t	moderat	hus med have
\.


--
-- Data for Name: rescue_fish; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.rescue_fish (fk_rescue_id, outdoor) FROM stdin;
446	f
449	f
450	f
454	f
459	f
461	t
464	f
465	f
470	f
471	t
472	f
473	t
475	f
476	f
477	f
480	f
481	f
482	t
483	f
485	t
486	f
488	f
491	t
495	f
498	f
499	t
500	f
\.


--
-- Data for Name: rescue_rodent; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.rescue_rodent (fk_rescue_id, chipped, grooming, outdoor) FROM stdin;
303	\N	t	t
304	\N	\N	t
305	\N	t	\N
306	f	t	\N
307	f	t	\N
310	\N	t	t
311	\N	f	t
313	f	\N	\N
314	\N	f	f
315	f	\N	\N
317	f	\N	f
318	\N	t	t
319	\N	f	t
322	\N	t	\N
324	f	f	\N
325	f	f	\N
331	\N	t	t
332	f	\N	t
333	\N	\N	t
334	\N	t	\N
335	f	t	\N
337	f	f	f
338	f	t	f
342	\N	t	\N
344	\N	\N	f
348	\N	\N	\N
354	f	t	t
356	f	f	t
358	\N	f	\N
360	\N	f	\N
362	\N	t	\N
364	\N	t	\N
365	\N	t	f
367	f	t	\N
370	f	t	\N
371	f	\N	f
372	\N	\N	f
375	\N	\N	t
379	f	f	t
380	\N	\N	t
\.


--
-- Data for Name: rescues; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.rescues (id, name, arrival_date, sex, sterile, img, price, weight, color, birthday_date, tame, child_friendly, other_animals, fk_dependant_on_other_rescue_id, fk_race_id, fk_location_id, notes) FROM stdin;
163	Hannibal	2024-07-26	Han	\N	\N	1200.00	11.46	Trefarvet	2022-11-30	\N	\N	\N	\N	17	1	Reagerer positivt på en forudsigelig hverdag.
166	Matilde	2024-11-25	Hun	f	\N	1200.00	37.01	Cremefarvet	\N	t	\N	t	\N	20	3	Foderpræferencer og måltidstider blev registreret ved ankomsten.
169	Mimose	2025-12-12	Hun	f	\N	1200.00	39.28	Cremefarvet	2024-01-24	\N	f	t	\N	1	3	Ønsker en ejer, der har tid til omsorg og aktivering.
170	Uffe	2025-02-07	Han	\N	\N	1200.00	10.51	Sort og tanfarvet	2020-02-02	f	t	t	\N	21	4	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
174	Cleo	2026-04-15	Hun	f	\N	1200.00	22.27	Brun	\N	f	t	\N	\N	26	3	Kan godt lide faste gåture og små træningsøvelser.
175	Lurifax	2026-02-05	Han	\N	\N	2200.00	18.03	Cremefarvet	2024-09-02	t	\N	\N	\N	24	3	Der er registreret særlige behov vedrørende fodring.
178	Lærke	2025-05-06	Hun	t	\N	2500.00	25.09	Hvid og brun	2022-10-18	f	\N	\N	\N	27	3	Trives bedst i rolige omgivelser med faste rammer.
179	Flora	2024-12-23	Hun	f	\N	1200.00	34.49	Brun	2017-06-16	f	\N	t	\N	20	3	Reagerer positivt på en forudsigelig hverdag.
180	Zenia	2024-02-11	Hun	t	\N	1800.00	27.41	Sort og tanfarvet	2015-01-14	f	\N	t	\N	17	2	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
181	Buster	2025-06-13	Han	\N	\N	1800.00	37.94	Trefarvet	\N	t	t	\N	\N	26	2	Følges løbende af internatets dyrepassere.
183	Nougat	2024-07-06	Han	\N	\N	2500.00	19.14	Cremefarvet	2015-09-15	t	t	t	\N	18	4	Har brug for en rolig introduktion til nye mennesker.
184	Baloo	2026-05-28	Han	t	\N	2500.00	10.41	Grå	2019-01-02	t	t	\N	\N	24	1	Søger aktivt kontakt og reagerer godt på belønning.
188	Timotej	2024-03-05	Hun	t	\N	2500.00	11.40	Gylden	2019-03-22	t	f	f	\N	26	4	Har en mild adfærd og følger gerne personalet tæt.
189	Ida	2024-10-23	Hun	\N	\N	1200.00	6.33	Gylden	2020-04-29	\N	f	t	\N	26	5	Bliver gradvist mere tryg ved daglig kontakt med plejen.
190	Mælkebøtte	2026-01-06	Hun	t	\N	2200.00	24.62	Gylden	2016-07-18	t	t	t	\N	23	5	Kan godt lide faste gåture og små træningsøvelser.
191	Rabalder	2025-09-03	Han	\N	\N	2200.00	30.00	Gylden	\N	t	\N	\N	\N	16	4	Der er registreret særlige behov vedrørende fodring.
192	Kløver	2025-08-24	Hun	\N	\N	1200.00	35.77	Trefarvet	\N	\N	t	f	\N	20	5	Viser god trivsel, når dagligdagen er rolig og genkendelig.
195	Nohr	2025-11-14	Han	f	\N	1500.00	5.76	Gylden	2022-07-25	t	f	t	\N	16	3	Reagerer positivt på en forudsigelig hverdag.
197	Tessa	2025-10-25	Hun	\N	\N	2500.00	9.95	Sort og tanfarvet	2022-12-21	t	f	\N	\N	24	3	Følges løbende af internatets dyrepassere.
199	Primula	2025-05-12	Hun	f	\N	1200.00	7.94	Gylden	2021-02-26	\N	t	t	\N	16	4	Har brug for en rolig introduktion til nye mennesker.
201	Pelle	2025-11-17	Han	f	\N	1500.00	22.28	Sort og tanfarvet	2023-07-02	t	t	\N	\N	22	4	Ønsker en ejer, der har tid til omsorg og aktivering.
212	Dexter	2026-01-24	Han	t	\N	2200.00	8.51	Sort og tanfarvet	2023-12-02	\N	\N	\N	\N	19	1	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
214	Nero	2025-06-10	Han	f	\N	1200.00	4.24	Gylden	\N	f	t	f	\N	22	5	Foderpræferencer og måltidstider blev registreret ved ankomsten.
218	Pippi	2026-03-02	Hun	t	\N	1200.00	30.31	Hvid og brun	2025-09-29	t	\N	\N	\N	26	1	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
219	Misty	2026-04-16	Hun	f	\N	1500.00	24.76	Hvid og brun	2025-09-13	t	t	f	\N	20	4	Har gjort tydelige fremskridt i håndtering og socialisering.
224	Blåbær	2024-09-12	Han	\N	\N	1500.00	18.04	Hvid og brun	2022-05-30	t	\N	\N	\N	26	3	Viser god trivsel, når dagligdagen er rolig og genkendelig.
225	Skadi	2025-12-25	Hun	t	\N	2200.00	35.80	Gylden	2019-04-23	t	t	\N	\N	20	4	Er ved at falde til i internatets daglige rutiner.
226	Malte	2024-11-20	Han	t	\N	1500.00	39.84	Gylden	2018-07-04	t	f	t	\N	21	1	Trives bedst i rolige omgivelser med faste rammer.
229	Amanda	2024-08-28	Hun	t	\N	2200.00	36.71	Gylden	2023-05-07	f	f	\N	\N	24	5	Følges løbende af internatets dyrepassere.
231	Tintin	2025-03-17	Han	f	\N	2200.00	38.26	Grå	2022-09-09	\N	t	f	\N	16	2	Har brug for en rolig introduktion til nye mennesker.
232	Plet	2024-03-10	Han	f	\N	1500.00	30.80	Sort og tanfarvet	2023-09-05	t	t	t	\N	27	2	Søger aktivt kontakt og reagerer godt på belønning.
234	Ingolf	2024-11-26	Han	f	\N	2500.00	17.25	Grå	2016-12-19	f	t	t	\N	21	1	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
236	Sylvia	2024-04-18	Hun	f	\N	1800.00	8.21	Hvid og brun	2018-10-11	\N	\N	f	\N	20	4	Har en mild adfærd og følger gerne personalet tæt.
238	Coco	2026-05-20	Hun	f	\N	1200.00	8.67	Brun	2024-11-16	t	\N	t	\N	18	3	Kan godt lide faste gåture og små træningsøvelser.
241	Nellike	2024-07-11	Hun	t	\N	1800.00	21.01	Cremefarvet	2023-12-21	t	\N	\N	\N	19	4	Er ved at falde til i internatets daglige rutiner.
243	Molly	2024-07-03	Hun	t	\N	1200.00	24.87	Cremefarvet	2020-08-24	\N	f	f	\N	26	3	Reagerer positivt på en forudsigelig hverdag.
244	Nusse	2026-02-27	Han	\N	\N	1500.00	19.08	Sort	2019-11-17	t	f	f	\N	22	2	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
245	Viola	2024-07-14	Hun	t	\N	1200.00	11.46	Sort og tanfarvet	\N	t	t	f	\N	16	4	Følges løbende af internatets dyrepassere.
246	Pernille	2025-08-10	Hun	f	\N	1500.00	25.61	Hvid og brun	2018-10-17	f	f	t	\N	23	2	Foderpræferencer og måltidstider blev registreret ved ankomsten.
247	Mango	2025-06-29	Han	f	\N	1800.00	16.58	Hvid og brun	2024-08-01	t	f	t	\N	20	2	Har brug for en rolig introduktion til nye mennesker.
249	Ambrosius	2025-08-21	Han	t	\N	1500.00	15.59	Sort	2020-10-14	\N	t	t	\N	24	5	Ønsker en ejer, der har tid til omsorg og aktivering.
250	Gråben	2026-01-29	Han	f	\N	1500.00	17.29	Sort og tanfarvet	2016-03-26	t	f	t	\N	20	3	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
251	Ørvar	2025-12-18	Han	f	\N	1500.00	14.12	Trefarvet	2021-08-21	\N	\N	f	\N	24	5	Har gjort tydelige fremskridt i håndtering og socialisering.
252	Krumme	2024-09-17	Hun	t	\N	2500.00	36.63	Gylden	2018-04-10	t	f	t	\N	19	1	Har en mild adfærd og følger gerne personalet tæt.
253	Juno	2024-04-26	Hun	t	\N	2500.00	13.01	Trefarvet	2018-07-16	t	\N	f	\N	22	5	Bliver gradvist mere tryg ved daglig kontakt med plejen.
255	Quintus	2025-09-14	Han	t	\N	2200.00	40.86	Trefarvet	2024-01-01	t	\N	t	\N	1	4	Der er registreret særlige behov vedrørende fodring.
256	Pondus	2026-05-31	Han	t	\N	1200.00	7.35	Hvid og brun	\N	t	t	\N	\N	25	2	Viser god trivsel, når dagligdagen er rolig og genkendelig.
257	Kirsebær	2024-11-16	Hun	t	\N	1500.00	6.46	Cremefarvet	\N	t	\N	\N	\N	17	5	Er ved at falde til i internatets daglige rutiner.
258	Siri	2026-03-22	Hun	\N	\N	1500.00	34.87	Grå	2019-03-12	f	t	t	\N	25	3	Trives bedst i rolige omgivelser med faste rammer.
259	Dagmar	2024-12-28	Hun	t	\N	2200.00	35.26	Gylden	2021-06-27	f	\N	t	\N	17	2	Reagerer positivt på en forudsigelig hverdag.
265	Sasha	2026-06-29	Hun	\N	\N	1200.00	31.98	Hvid og brun	2023-10-18	f	t	f	\N	1	5	Ønsker en ejer, der har tid til omsorg og aktivering.
267	Elvira	2024-05-23	Hun	\N	\N	1500.00	6.85	Cremefarvet	2015-05-13	\N	f	f	\N	22	5	Har gjort tydelige fremskridt i håndtering og socialisering.
270	Bella	2026-04-06	Hun	\N	\N	1500.00	11.88	Hvid og brun	2025-05-05	t	t	\N	\N	24	1	Kan godt lide faste gåture og små træningsøvelser.
271	Solbær	2024-02-27	Hun	t	\N	2500.00	25.31	Grå	2020-11-28	t	\N	f	\N	21	3	Der er registreret særlige behov vedrørende fodring.
272	Simba	2025-05-02	Han	t	\N	1200.00	27.87	Cremefarvet	\N	t	\N	t	\N	21	4	Viser god trivsel, når dagligdagen er rolig og genkendelig.
273	Figaro	2025-06-14	Han	\N	\N	2500.00	35.24	Sort	2022-04-05	t	f	\N	\N	25	1	Er ved at falde til i internatets daglige rutiner.
274	Bongo	2025-10-27	Han	t	\N	2500.00	40.59	Gylden	2017-03-04	t	\N	\N	\N	22	1	Trives bedst i rolige omgivelser med faste rammer.
277	Kanel	2026-06-18	Han	t	\N	1800.00	31.55	Cremefarvet	2026-02-06	\N	t	\N	\N	23	2	Følges løbende af internatets dyrepassere.
279	Vigga	2024-08-13	Hun	f	\N	1500.00	36.91	Hvid og brun	2021-12-01	f	\N	f	\N	20	5	Har brug for en rolig introduktion til nye mennesker.
280	Tulle	2025-12-07	Hun	\N	\N	2200.00	38.39	Sort	2024-08-28	t	f	f	\N	24	4	Søger aktivt kontakt og reagerer godt på belønning.
281	Sukkertop	2025-03-31	Hun	t	\N	2500.00	34.45	Brun	\N	t	f	\N	\N	1	2	Ønsker en ejer, der har tid til omsorg og aktivering.
282	Gulliver	2024-07-23	Han	t	\N	1800.00	37.47	Gylden	\N	\N	f	t	\N	23	3	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
285	Pixie	2024-12-03	Hun	t	\N	1200.00	25.81	Grå	2024-04-01	f	t	f	\N	23	5	Bliver gradvist mere tryg ved daglig kontakt med plejen.
286	Snoopy	2024-01-05	Han	t	\N	2200.00	31.07	Grå	2023-01-11	f	f	t	\N	24	1	Kan godt lide faste gåture og små træningsøvelser.
288	Ragna	2024-03-14	Hun	t	\N	2500.00	22.23	Gylden	2015-09-02	t	\N	f	\N	21	1	Viser god trivsel, når dagligdagen er rolig og genkendelig.
290	Bertram	2024-03-03	Han	\N	\N	2500.00	35.37	Cremefarvet	\N	f	\N	\N	\N	23	5	Trives bedst i rolige omgivelser med faste rammer.
291	Tora	2025-02-01	Hun	t	\N	2200.00	11.12	Cremefarvet	2018-08-22	t	\N	\N	\N	18	4	Reagerer positivt på en forudsigelig hverdag.
292	Pirat	2024-08-27	Han	t	\N	1500.00	19.26	Cremefarvet	2023-01-17	t	t	\N	\N	16	3	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
295	Rosmarin	2024-07-09	Hun	\N	\N	1500.00	36.08	Gylden	2015-07-23	t	f	t	\N	27	3	Har brug for en rolig introduktion til nye mennesker.
299	Gimli	2024-03-29	Han	\N	\N	1500.00	21.83	Cremefarvet	2019-10-21	\N	f	t	\N	18	1	Har gjort tydelige fremskridt i håndtering og socialisering.
3	Blomst	2024-03-24	Hun	\N	\N	650.00	2.52	Sort og hvid	\N	t	f	f	\N	13	1	Reagerer positivt på en forudsigelig hverdag.
5	Tyge	2025-11-08	Han	t	\N	800.00	5.49	Cremefarvet	2023-05-05	\N	\N	f	\N	6	4	Følges løbende af internatets dyrepassere.
6	Torden	2025-07-29	Han	f	\N	800.00	2.43	Hvid	2016-01-15	f	t	t	\N	14	4	Foderpræferencer og måltidstider blev registreret ved ankomsten.
7	Rugbrød	2024-05-30	Han	f	\N	650.00	2.64	Rød	2018-04-20	t	t	t	\N	6	1	Har brug for en rolig introduktion til nye mennesker.
8	Safran	2024-01-21	Han	\N	\N	1250.00	2.52	Brunstribet	2023-03-22	f	f	f	\N	12	3	Søger aktivt kontakt og reagerer godt på belønning.
9	Nete	2025-12-24	Hun	\N	\N	800.00	2.88	Skjoldet	2024-09-04	t	f	\N	\N	6	1	Ønsker en ejer, der har tid til omsorg og aktivering.
14	Chili	2026-05-14	Hun	t	\N	1100.00	7.29	Sort og hvid	2024-08-21	f	\N	\N	\N	8	4	Kan godt lide faste gåture og små træningsøvelser.
15	Felix	2026-03-10	Han	t	\N	1250.00	3.28	Rød	2024-04-09	\N	t	\N	\N	2	3	Der er registreret særlige behov vedrørende fodring.
18	Salomon	2025-12-10	Han	f	\N	950.00	2.43	Hvid	\N	t	t	\N	\N	2	4	Trives bedst i rolige omgivelser med faste rammer.
23	Bastian	2026-06-05	Han	t	\N	950.00	2.80	Sort og hvid	2016-08-31	t	t	t	\N	12	5	Har brug for en rolig introduktion til nye mennesker.
25	Humle	2025-07-08	Han	t	\N	800.00	2.48	Gråstribet	2023-05-08	f	t	f	\N	9	4	Ønsker en ejer, der har tid til omsorg og aktivering.
26	Saga	2024-09-19	Hun	f	\N	1100.00	7.42	Gråstribet	2019-10-27	t	t	t	\N	6	1	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
28	Brumle	2024-08-15	Han	f	\N	950.00	6.49	Skjoldet	2022-01-20	t	t	f	\N	8	5	Har en mild adfærd og følger gerne personalet tæt.
32	Njord	2025-02-24	Han	t	\N	800.00	4.78	Cremefarvet	2019-06-05	t	f	f	\N	2	4	Viser god trivsel, når dagligdagen er rolig og genkendelig.
33	Oliver	2024-12-08	Han	\N	\N	1100.00	3.03	Brunstribet	\N	t	f	t	\N	10	2	Er ved at falde til i internatets daglige rutiner.
34	Gandalf	2025-07-09	Han	f	\N	800.00	3.69	Gråstribet	2024-02-02	\N	t	t	\N	11	4	Trives bedst i rolige omgivelser med faste rammer.
35	Eddie	2025-01-20	Han	\N	\N	1100.00	5.79	Rød	2018-08-27	t	t	t	\N	9	4	Reagerer positivt på en forudsigelig hverdag.
39	Vitus	2025-10-27	Han	t	\N	950.00	2.55	Brunstribet	2020-08-02	\N	t	\N	\N	8	3	Har brug for en rolig introduktion til nye mennesker.
40	Tjalfe	2026-01-30	Han	\N	\N	1250.00	7.32	Hvid	\N	f	\N	t	\N	7	4	Søger aktivt kontakt og reagerer godt på belønning.
43	Skipper	2025-04-18	Han	t	\N	800.00	6.59	Skjoldet	2021-06-09	t	f	f	\N	13	1	Har gjort tydelige fremskridt i håndtering og socialisering.
47	Ægir	2026-04-12	Han	f	\N	1250.00	7.13	Hvid	2022-12-28	t	f	\N	\N	14	2	Der er registreret særlige behov vedrørende fodring.
49	Jarl	2024-04-19	Han	t	\N	1100.00	7.28	Gråstribet	2017-08-19	t	\N	\N	\N	8	5	Er ved at falde til i internatets daglige rutiner.
51	Tiger	2025-06-18	Han	t	\N	950.00	4.29	Rød	2019-09-09	t	\N	f	\N	14	4	Reagerer positivt på en forudsigelig hverdag.
54	Mogens	2026-04-13	Han	t	\N	1100.00	6.15	Gråstribet	2018-02-02	t	t	t	\N	6	5	Foderpræferencer og måltidstider blev registreret ved ankomsten.
55	Bobo	2025-10-29	Han	t	\N	950.00	3.16	Brunstribet	2021-09-29	f	t	t	\N	10	1	Har brug for en rolig introduktion til nye mennesker.
57	Kiwi	2024-11-18	Han	t	\N	950.00	6.44	Sort og hvid	\N	\N	t	f	\N	2	2	Ønsker en ejer, der har tid til omsorg og aktivering.
58	Gry	2025-07-19	Hun	\N	\N	800.00	4.11	Sort og hvid	2024-08-24	t	\N	\N	\N	7	4	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
60	Rune	2025-02-20	Han	\N	\N	800.00	7.01	Skjoldet	\N	\N	f	f	\N	10	2	Har en mild adfærd og følger gerne personalet tæt.
61	Ønske	2024-11-24	Hun	t	\N	800.00	2.60	Gråstribet	\N	f	t	t	\N	12	4	Bliver gradvist mere tryg ved daglig kontakt med plejen.
62	Agnete	2024-02-20	Hun	t	\N	1100.00	3.21	Sort og hvid	2022-07-29	f	\N	\N	\N	11	4	Kan godt lide faste gåture og små træningsøvelser.
63	Alma	2025-11-30	Hun	\N	\N	950.00	5.64	Gråstribet	2025-05-12	\N	\N	t	\N	12	2	Der er registreret særlige behov vedrørende fodring.
65	Snefrid	2025-11-21	Hun	t	\N	950.00	6.36	Cremefarvet	2020-02-05	\N	\N	\N	\N	12	1	Er ved at falde til i internatets daglige rutiner.
66	Nappo	2026-02-20	Han	t	\N	950.00	7.09	Brunstribet	2017-02-28	t	\N	f	\N	10	1	Trives bedst i rolige omgivelser med faste rammer.
67	Bellis	2024-06-06	Hun	t	\N	800.00	3.66	Hvid	2023-12-03	t	f	f	\N	14	5	Reagerer positivt på en forudsigelig hverdag.
71	Smilla	2026-05-20	Hun	\N	\N	650.00	3.53	Gråstribet	2021-12-10	t	t	f	\N	12	4	Har brug for en rolig introduktion til nye mennesker.
72	Sigurd	2024-04-28	Han	t	\N	950.00	4.89	Brunstribet	2014-07-16	t	t	t	\N	7	3	Søger aktivt kontakt og reagerer godt på belønning.
73	Karla	2024-01-29	Hun	f	\N	950.00	6.63	Cremefarvet	2017-12-16	t	t	\N	\N	15	4	Ønsker en ejer, der har tid til omsorg og aktivering.
74	Melisse	2024-01-12	Hun	t	\N	650.00	3.41	Sort	2022-10-08	\N	\N	\N	\N	14	1	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
76	Storm	2025-08-22	Han	t	\N	800.00	6.90	Gråstribet	2015-10-15	f	t	t	\N	15	4	Har en mild adfærd og følger gerne personalet tæt.
77	Maja	2025-07-01	Hun	f	\N	650.00	5.74	Sort og hvid	2023-02-19	t	\N	t	\N	6	4	Bliver gradvist mere tryg ved daglig kontakt med plejen.
78	Dryp	2024-02-23	Hun	\N	\N	1100.00	4.32	Skjoldet	\N	f	f	f	\N	8	1	Kan godt lide faste gåture og små træningsøvelser.
80	Fennikel	2025-06-24	Hun	t	\N	800.00	5.38	Hvid	2020-12-07	t	t	t	\N	7	2	Viser god trivsel, når dagligdagen er rolig og genkendelig.
84	Charlie	2026-03-12	Han	t	\N	650.00	7.08	Skjoldet	2023-03-02	f	f	f	\N	12	4	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
86	Solveig	2024-12-03	Hun	\N	\N	950.00	4.45	Brunstribet	2017-04-22	t	t	f	\N	10	3	Foderpræferencer og måltidstider blev registreret ved ankomsten.
87	Vilda	2024-04-13	Hun	f	\N	950.00	3.89	Cremefarvet	2018-04-05	f	\N	f	\N	9	1	Har brug for en rolig introduktion til nye mennesker.
89	Pjevs	2024-02-02	Han	\N	\N	1100.00	4.95	Gråstribet	\N	t	\N	\N	\N	2	4	Ønsker en ejer, der har tid til omsorg og aktivering.
92	Moses	2025-07-21	Han	f	\N	950.00	7.11	Cremefarvet	2015-12-29	t	f	f	\N	14	2	Har en mild adfærd og følger gerne personalet tæt.
93	Tyra	2026-03-16	Hun	t	\N	1250.00	6.74	Hvid	2019-01-30	\N	f	\N	\N	8	4	Bliver gradvist mere tryg ved daglig kontakt med plejen.
94	Pebber	2025-04-07	Han	t	\N	650.00	7.03	Sort	2022-08-12	t	t	\N	\N	15	5	Kan godt lide faste gåture og små træningsøvelser.
95	Egon	2024-11-22	Han	f	\N	1100.00	5.37	Sort og hvid	2014-12-21	t	t	t	\N	8	5	Der er registreret særlige behov vedrørende fodring.
98	Liva	2025-01-10	Hun	\N	\N	800.00	5.77	Brunstribet	2023-10-09	t	\N	f	\N	7	3	Trives bedst i rolige omgivelser med faste rammer.
103	Vega	2024-02-25	Hun	f	\N	1250.00	4.21	Brunstribet	2014-09-01	t	t	t	\N	6	1	Har brug for en rolig introduktion til nye mennesker.
105	Merlin	2026-03-07	Han	t	\N	650.00	7.46	Gråstribet	2021-12-09	t	t	t	\N	13	2	Ønsker en ejer, der har tid til omsorg og aktivering.
107	Jasmin	2024-04-07	Hun	t	\N	800.00	4.72	Skjoldet	2022-05-09	\N	t	f	\N	7	2	Har gjort tydelige fremskridt i håndtering og socialisering.
110	Dis	2025-02-02	Hun	f	\N	800.00	2.56	Brunstribet	2024-04-21	t	t	f	\N	12	4	Kan godt lide faste gåture og små træningsøvelser.
113	Tusindfryd	2026-02-23	Hun	t	\N	650.00	5.78	Sort	2024-10-09	t	t	t	\N	11	3	Er ved at falde til i internatets daglige rutiner.
115	Waldo	2024-04-26	Han	f	\N	650.00	5.17	Gråstribet	2019-06-17	f	t	\N	\N	11	2	Reagerer positivt på en forudsigelig hverdag.
118	Fyrtøj	2025-08-13	Han	f	\N	800.00	5.80	Skjoldet	2022-09-16	f	\N	\N	\N	2	1	Foderpræferencer og måltidstider blev registreret ved ankomsten.
119	Thyra	2024-01-14	Hun	t	\N	1250.00	4.92	Brunstribet	2016-07-21	f	f	\N	\N	6	4	Har brug for en rolig introduktion til nye mennesker.
126	Barnaby	2025-02-05	Han	f	\N	800.00	6.22	Rød	2024-01-01	\N	t	f	\N	2	1	Kan godt lide faste gåture og små træningsøvelser.
130	Tarzan	2024-11-10	Han	\N	\N	950.00	3.95	Sort	2016-02-16	t	f	t	\N	11	3	Trives bedst i rolige omgivelser med faste rammer.
135	Fanny	2025-05-05	Hun	\N	\N	650.00	6.15	Sort	2018-11-03	t	\N	\N	\N	12	3	Har brug for en rolig introduktion til nye mennesker.
137	Vera	2024-07-19	Hun	t	\N	1100.00	3.59	Cremefarvet	2014-09-20	t	\N	t	\N	11	3	Ønsker en ejer, der har tid til omsorg og aktivering.
138	Spot	2024-11-29	Han	t	\N	1250.00	4.94	Brunstribet	\N	t	t	f	\N	7	3	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
139	Orion	2026-03-06	Han	t	\N	650.00	6.29	Gråstribet	2017-02-18	t	\N	f	\N	11	4	Har gjort tydelige fremskridt i håndtering og socialisering.
140	Kaspar	2024-04-26	Han	t	\N	950.00	6.36	Sort	2021-02-05	t	t	t	\N	12	2	Har en mild adfærd og følger gerne personalet tæt.
142	Isolde	2026-05-23	Hun	\N	\N	650.00	2.82	Hvid	2017-11-02	\N	t	t	\N	7	5	Kan godt lide faste gåture og små træningsøvelser.
143	Prikken	2026-03-08	Hun	f	\N	950.00	2.87	Brunstribet	2024-10-12	\N	\N	f	\N	13	4	Der er registreret særlige behov vedrørende fodring.
144	Gudrun	2025-10-09	Hun	f	\N	1100.00	3.50	Skjoldet	2024-04-13	f	\N	\N	\N	11	4	Viser god trivsel, når dagligdagen er rolig og genkendelig.
147	Theis	2025-02-06	Han	t	\N	1250.00	6.45	Gråstribet	2019-07-26	t	\N	\N	\N	8	5	Reagerer positivt på en forudsigelig hverdag.
153	Vaks	2026-06-25	Han	\N	\N	950.00	3.15	Brunstribet	2024-03-12	f	\N	\N	\N	15	1	Ønsker en ejer, der har tid til omsorg og aktivering.
155	Honning	2025-09-11	Hun	\N	\N	950.00	6.47	Gråstribet	2016-10-07	t	\N	f	\N	15	4	Har gjort tydelige fremskridt i håndtering og socialisering.
156	Kiki	2024-03-15	Hun	f	\N	800.00	6.78	Sort og hvid	2022-01-21	t	f	\N	\N	14	5	Har en mild adfærd og følger gerne personalet tæt.
157	Brombær	2026-06-18	Hun	t	\N	1100.00	7.40	Rød	2022-03-18	t	\N	t	\N	10	1	Bliver gradvist mere tryg ved daglig kontakt med plejen.
158	Paprika	2024-12-25	Hun	t	\N	1250.00	5.07	Hvid	2015-12-17	t	\N	t	\N	15	1	Kan godt lide faste gåture og små træningsøvelser.
305	Pia	2024-12-12	Hun	\N	\N	100.00	0.06	Hvid	2023-03-09	t	\N	t	\N	30	5	Er ved at falde til i internatets daglige rutiner.
306	Akvarel	2024-11-18	Hun	\N	\N	200.00	0.45	Gylden	2023-07-14	t	t	t	\N	31	2	Trives bedst i rolige omgivelser med faste rammer.
310	Filur	2026-02-18	Han	\N	\N	250.00	0.21	Agouti	2025-05-26	t	\N	t	\N	35	3	Foderpræferencer og måltidstider blev registreret ved ankomsten.
311	Jeppe	2025-11-09	Han	\N	\N	300.00	0.25	Gylden	2023-06-06	\N	t	f	\N	35	3	Har brug for en rolig introduktion til nye mennesker.
313	Milo	2024-05-08	Han	\N	\N	100.00	0.75	Hvid	2023-03-20	\N	\N	\N	\N	34	4	Ønsker en ejer, der har tid til omsorg og aktivering.
314	Rollon	2024-01-19	Han	\N	\N	150.00	0.04	Brun	2022-05-26	t	t	\N	\N	30	5	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
315	Frode	2024-02-06	Han	\N	\N	200.00	0.16	Gylden	2021-07-19	t	t	\N	\N	5	3	Har gjort tydelige fremskridt i håndtering og socialisering.
317	Krudt	2024-06-01	Han	\N	\N	100.00	0.49	Brun	2023-05-29	t	t	t	\N	34	4	Bliver gradvist mere tryg ved daglig kontakt med plejen.
318	Hera	2025-02-14	Hun	\N	\N	100.00	0.71	Gylden	2022-12-19	t	t	f	\N	34	1	Kan godt lide faste gåture og små træningsøvelser.
319	Bettina	2026-05-16	Hun	\N	\N	200.00	0.19	Gylden	2025-01-12	\N	f	\N	\N	29	4	Der er registreret særlige behov vedrørende fodring.
322	Huggin	2026-05-01	Han	\N	\N	200.00	0.04	Grå	2024-08-16	t	\N	t	\N	30	3	Trives bedst i rolige omgivelser med faste rammer.
324	Kompas	2024-07-26	Han	\N	\N	200.00	0.05	Brun	2024-04-06	t	f	f	\N	30	3	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
331	Tobias	2025-07-15	Han	\N	\N	250.00	1.11	Agouti	\N	\N	\N	t	\N	28	4	Har gjort tydelige fremskridt i håndtering og socialisering.
332	Aurora	2024-07-18	Hun	\N	\N	250.00	0.49	Gylden	\N	\N	\N	t	\N	34	4	Har en mild adfærd og følger gerne personalet tæt.
333	Bølle	2025-01-01	Han	\N	\N	150.00	0.19	Gylden	\N	\N	\N	f	\N	35	5	Bliver gradvist mere tryg ved daglig kontakt med plejen.
334	Mufle	2025-02-22	Han	\N	\N	100.00	0.06	Hvid	2023-09-29	f	f	t	\N	30	5	Kan godt lide faste gåture og små træningsøvelser.
335	Mira	2025-03-05	Hun	\N	\N	150.00	0.09	Agouti	2024-03-23	t	f	f	\N	33	5	Der er registreret særlige behov vedrørende fodring.
337	Fauna	2026-06-14	Hun	\N	\N	300.00	0.09	Gylden	2025-02-27	\N	t	\N	\N	33	3	Er ved at falde til i internatets daglige rutiner.
338	Anton	2026-05-03	Han	\N	\N	200.00	0.66	Hvid	2024-05-15	\N	\N	t	\N	5	3	Trives bedst i rolige omgivelser med faste rammer.
342	Gunhild	2024-08-03	Hun	\N	\N	300.00	0.04	Hvid	2023-02-24	t	t	f	\N	30	5	Foderpræferencer og måltidstider blev registreret ved ankomsten.
344	Basilikum	2024-02-05	Han	\N	\N	100.00	0.21	Grå	2022-02-05	t	f	f	\N	5	2	Søger aktivt kontakt og reagerer godt på belønning.
348	Jonna	2026-02-01	Hun	\N	\N	100.00	0.17	Gylden	2025-03-29	t	f	\N	\N	29	5	Har en mild adfærd og følger gerne personalet tæt.
354	Skovmær	2026-02-05	Hun	\N	\N	100.00	0.25	Agouti	2025-01-14	f	f	f	\N	35	4	Trives bedst i rolige omgivelser med faste rammer.
356	Sylvester	2024-06-15	Han	\N	\N	250.00	0.56	Brun	2024-02-12	t	t	t	\N	31	2	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
358	Pingo	2024-07-22	Han	\N	\N	100.00	0.07	Gylden	2023-05-30	t	\N	t	\N	33	1	Foderpræferencer og måltidstider blev registreret ved ankomsten.
362	Fenris	2024-03-15	Han	\N	\N	250.00	0.34	Grå	2022-05-24	t	f	f	\N	5	4	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
364	Gerda	2026-02-01	Hun	\N	\N	150.00	0.06	Gylden	2024-03-28	t	t	f	\N	30	4	Har en mild adfærd og følger gerne personalet tæt.
365	Ingrid	2024-01-19	Hun	\N	\N	250.00	0.04	Gylden	2022-05-24	t	f	f	\N	32	3	Bliver gradvist mere tryg ved daglig kontakt med plejen.
367	Estrid	2025-07-08	Hun	\N	\N	150.00	0.98	Agouti	2024-05-05	t	f	\N	\N	28	3	Der er registreret særlige behov vedrørende fodring.
370	Lakrima	2026-05-18	Hun	\N	\N	300.00	0.71	Agouti	2025-10-17	t	t	f	\N	5	4	Trives bedst i rolige omgivelser med faste rammer.
371	Vimmer	2024-04-21	Han	\N	\N	300.00	0.90	Sort og hvid	2022-02-01	\N	f	t	\N	28	2	Reagerer positivt på en forudsigelig hverdag.
372	Gizmo	2024-03-03	Han	\N	\N	100.00	0.05	Brun	2022-10-19	t	f	f	\N	30	1	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
375	Rabarber	2025-06-03	Hun	\N	\N	200.00	0.09	Hvid	2024-12-18	t	f	t	\N	29	5	Har brug for en rolig introduktion til nye mennesker.
379	Idun	2025-07-23	Hun	\N	\N	300.00	0.81	Grå	2024-06-05	\N	\N	f	\N	28	4	Har gjort tydelige fremskridt i håndtering og socialisering.
380	Minna	2024-01-13	Hun	\N	\N	100.00	0.19	Agouti	2021-08-14	f	t	f	\N	35	4	Har en mild adfærd og følger gerne personalet tæt.
383	Flints	2024-11-24	Han	\N	\N	500.00	0.44	Grå	2023-02-09	\N	\N	\N	\N	42	5	Der er registreret særlige behov vedrørende fodring.
388	Fidibus	2024-08-31	Han	\N	\N	150.00	0.12	Gul	2020-08-28	f	f	\N	\N	42	5	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
389	Ranunkel	2024-08-28	Hun	\N	\N	250.00	0.24	Blå og hvid	2018-10-31	t	\N	f	\N	37	2	Følges løbende af internatets dyrepassere.
393	Nille	2025-11-14	Hun	\N	\N	500.00	0.53	Flerfarvet	2024-06-01	t	\N	t	\N	40	3	Ønsker en ejer, der har tid til omsorg og aktivering.
394	Åse	2026-05-31	Hun	\N	\N	150.00	0.21	Gul	2024-03-25	\N	f	\N	\N	4	4	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
396	Ronja	2026-05-04	Hun	\N	\N	150.00	0.53	Blå og hvid	2025-04-26	t	f	t	\N	42	4	Har en mild adfærd og følger gerne personalet tæt.
397	Hilde	2024-05-19	Hun	\N	\N	700.00	0.14	Gul	2014-10-12	f	t	\N	\N	38	2	Bliver gradvist mere tryg ved daglig kontakt med plejen.
399	Grum	2024-10-27	Han	\N	\N	250.00	0.21	Flerfarvet	2024-01-28	t	f	t	\N	38	1	Der er registreret særlige behov vedrørende fodring.
400	Linse	2024-11-28	Hun	\N	\N	350.00	0.33	Gul	2023-03-31	f	\N	\N	\N	37	3	Viser god trivsel, når dagligdagen er rolig og genkendelig.
403	Birk	2024-04-15	Han	\N	\N	500.00	0.08	Blå og hvid	2014-07-16	\N	t	f	\N	42	3	Reagerer positivt på en forudsigelig hverdag.
404	Fnuggi	2025-10-18	Hun	\N	\N	150.00	0.34	Grå	2019-07-13	t	t	t	\N	39	2	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
408	Hugo	2024-09-05	Han	\N	\N	500.00	0.06	Blå og hvid	\N	t	f	f	\N	37	3	Søger aktivt kontakt og reagerer godt på belønning.
413	Lavendel	2024-05-26	Hun	\N	\N	700.00	0.54	Grøn og gul	2021-10-20	t	f	t	\N	38	3	Bliver gradvist mere tryg ved daglig kontakt med plejen.
415	Kajus	2025-01-27	Han	\N	\N	700.00	0.07	Flerfarvet	2020-03-14	t	\N	t	\N	39	1	Der er registreret særlige behov vedrørende fodring.
418	Romeo	2024-03-07	Han	\N	\N	250.00	0.33	Flerfarvet	2014-09-15	t	f	\N	\N	4	5	Trives bedst i rolige omgivelser med faste rammer.
424	Sultan	2026-04-09	Han	\N	\N	250.00	0.14	Gul	2022-02-25	t	f	\N	\N	41	5	Søger aktivt kontakt og reagerer godt på belønning.
426	Yrsan	2024-12-03	Han	\N	\N	150.00	0.05	Flerfarvet	2022-05-24	\N	\N	\N	\N	39	3	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
427	Pjuske	2024-06-12	Han	\N	\N	150.00	0.04	Blå og hvid	2019-02-10	f	t	t	\N	41	1	Har gjort tydelige fremskridt i håndtering og socialisering.
428	Musling	2024-03-21	Hun	\N	\N	700.00	0.35	Flerfarvet	2014-11-16	\N	\N	\N	\N	4	2	Har en mild adfærd og følger gerne personalet tæt.
430	Hedda	2026-05-11	Hun	\N	\N	150.00	0.33	Blå og hvid	2025-08-18	t	\N	\N	\N	41	2	Kan godt lide faste gåture og små træningsøvelser.
431	Pandora	2025-08-22	Hun	\N	\N	350.00	0.34	Blå og hvid	2019-07-11	t	\N	f	\N	37	3	Der er registreret særlige behov vedrørende fodring.
432	Oskar	2025-02-27	Han	\N	\N	500.00	0.33	Hvid	2019-09-16	t	t	\N	\N	37	2	Viser god trivsel, når dagligdagen er rolig og genkendelig.
435	Pudding	2025-11-12	Han	\N	\N	150.00	0.48	Grøn og gul	\N	f	\N	\N	\N	4	5	Reagerer positivt på en forudsigelig hverdag.
436	Sif	2024-12-16	Hun	\N	\N	150.00	0.29	Grå	2023-05-24	t	f	f	\N	42	2	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
442	Ulla	2026-05-25	Hun	\N	\N	700.00	0.35	Gul	2016-08-24	\N	\N	f	\N	42	5	Er nysgerrig, men har brug for trygge tilbagetrækningsmuligheder.
443	Silke	2024-11-15	Hun	\N	\N	700.00	0.25	Hvid	2023-03-26	t	\N	\N	\N	39	3	Har gjort tydelige fremskridt i håndtering og socialisering.
444	Vibe	2025-12-28	Hun	\N	\N	350.00	0.46	Grå	2017-01-30	t	\N	t	\N	4	4	Har en mild adfærd og følger gerne personalet tæt.
446	Sture	2026-04-25	Han	\N	\N	25.00	0.31	Sølvgrå	\N	\N	\N	\N	\N	44	4	Kan godt lide faste gåture og små træningsøvelser.
449	Lava	2024-03-24	Hun	\N	\N	150.00	0.25	Orange	2022-10-30	\N	\N	\N	\N	47	1	Er ved at falde til i internatets daglige rutiner.
450	Sniffer	2025-03-31	Han	\N	\N	50.00	0.35	Blå	2024-06-20	\N	\N	\N	\N	47	1	Trives bedst i rolige omgivelser med faste rammer.
454	Fie	2026-03-15	Hun	\N	\N	75.00	0.38	Orange	2024-01-15	\N	\N	\N	\N	48	1	Foderpræferencer og måltidstider blev registreret ved ankomsten.
459	Åge	2025-06-11	Han	\N	\N	150.00	0.15	Rødbrun	2023-10-15	\N	\N	\N	\N	44	2	Har gjort tydelige fremskridt i håndtering og socialisering.
461	Luna	2024-10-10	Hun	\N	\N	150.00	0.14	Orange	2022-12-23	\N	\N	\N	\N	43	5	Bliver gradvist mere tryg ved daglig kontakt med plejen.
464	Zeus	2025-11-17	Han	\N	\N	150.00	0.06	Sort	2025-03-19	\N	\N	\N	\N	50	4	Viser god trivsel, når dagligdagen er rolig og genkendelig.
465	Sokrates	2026-03-19	Han	\N	\N	75.00	0.15	Rødbrun	2023-12-26	\N	\N	\N	\N	50	3	Er ved at falde til i internatets daglige rutiner.
470	Pil	2024-12-30	Hun	\N	\N	100.00	0.05	Gylden og hvid	2022-10-27	\N	\N	\N	\N	46	4	Foderpræferencer og måltidstider blev registreret ved ankomsten.
471	Æble	2024-09-15	Hun	\N	\N	75.00	0.21	Sort	2023-10-10	\N	\N	\N	\N	51	2	Har brug for en rolig introduktion til nye mennesker.
472	Embla	2025-04-27	Hun	\N	\N	75.00	0.04	Orange	2024-06-02	\N	\N	\N	\N	3	2	Søger aktivt kontakt og reagerer godt på belønning.
473	Kirke	2024-10-02	Hun	\N	\N	50.00	0.38	Sort	2023-02-16	\N	\N	\N	\N	43	3	Ønsker en ejer, der har tid til omsorg og aktivering.
475	Østers	2026-01-24	Hun	\N	\N	25.00	0.55	Flerfarvet	2025-10-04	\N	\N	\N	\N	3	2	Har gjort tydelige fremskridt i håndtering og socialisering.
476	Porter	2024-03-22	Han	\N	\N	150.00	0.52	Flerfarvet	2021-12-16	\N	\N	\N	\N	49	3	Har en mild adfærd og følger gerne personalet tæt.
477	Gorm	2024-02-09	Han	\N	\N	25.00	0.15	Blå	2022-03-31	\N	\N	\N	\N	44	3	Bliver gradvist mere tryg ved daglig kontakt med plejen.
480	Mynte	2025-01-15	Han	\N	\N	100.00	0.47	Rødbrun	2023-10-23	\N	\N	\N	\N	50	4	Viser god trivsel, når dagligdagen er rolig og genkendelig.
481	Fryd	2024-10-05	Hun	\N	\N	150.00	0.43	Rødbrun	2023-01-17	\N	\N	\N	\N	45	2	Er ved at falde til i internatets daglige rutiner.
482	Fjalar	2026-05-26	Han	\N	\N	25.00	0.05	Flerfarvet	2025-03-04	\N	\N	\N	\N	51	3	Trives bedst i rolige omgivelser med faste rammer.
483	Bianca	2024-07-23	Hun	\N	\N	75.00	0.57	Rødbrun	\N	\N	\N	\N	\N	44	1	Reagerer positivt på en forudsigelig hverdag.
485	Mikkel	2025-03-23	Han	\N	\N	100.00	0.07	Rødbrun	2024-05-22	\N	\N	\N	\N	51	5	Følges løbende af internatets dyrepassere.
486	Cassiopeia	2024-03-06	Hun	\N	\N	75.00	0.05	Gylden og hvid	\N	\N	\N	\N	\N	48	2	Foderpræferencer og måltidstider blev registreret ved ankomsten.
488	Dahlia	2024-04-25	Hun	\N	\N	25.00	0.16	Sølvgrå	2022-10-14	\N	\N	\N	\N	48	4	Søger aktivt kontakt og reagerer godt på belønning.
491	Jupiter	2025-04-25	Han	\N	\N	100.00	0.31	Flerfarvet	\N	\N	\N	\N	\N	43	4	Har gjort tydelige fremskridt i håndtering og socialisering.
495	Rufus	2025-08-07	Han	\N	\N	150.00	0.24	Gylden og hvid	\N	\N	\N	\N	\N	3	4	Der er registreret særlige behov vedrørende fodring.
498	Marimba	2025-12-30	Hun	\N	\N	50.00	0.16	Blå	2025-04-17	\N	\N	\N	\N	47	3	Trives bedst i rolige omgivelser med faste rammer.
499	Frej	2025-06-19	Han	\N	\N	75.00	0.03	Sort	2024-09-19	\N	\N	\N	\N	51	5	Reagerer positivt på en forudsigelig hverdag.
500	Knud	2026-06-12	Han	\N	\N	25.00	0.59	Gylden og hvid	2023-12-24	\N	\N	\N	\N	48	2	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
1	Sjover	2025-10-10	Han	f	\N	950.00	6.87	Sort	2023-02-05	t	t	\N	3	14	1	Er ved at falde til i internatets daglige rutiner.
4	Guffe	2025-11-25	Han	t	\N	1250.00	3.21	Sort og hvid	2016-03-12	\N	\N	f	7	13	1	Oplysningerne om dyrets baggrund er modtaget fra tidligere ejer.
16	Sværd	2024-01-04	Hun	t	\N	1250.00	5.40	Sort og hvid	2021-11-12	t	f	\N	26	15	1	Viser god trivsel, når dagligdagen er rolig og genkendelig.
59	Magnus	2025-05-06	Han	t	\N	950.00	5.88	Hvid	2022-09-12	t	f	\N	78	2	1	Har gjort tydelige fremskridt i håndtering og socialisering.
79	Pletfri	2024-01-07	Han	f	\N	1100.00	4.52	Skjoldet	2018-08-22	f	\N	t	87	12	1	Der er registreret særlige behov vedrørende fodring.
303	Eskild	2026-04-03	Han	\N	\N	150.00	0.12	Hvid	2024-09-03	t	f	\N	306	29	2	Der er registreret særlige behov vedrørende fodring.
325	Tulipan	2024-04-25	Hun	\N	\N	300.00	0.54	Hvid	2022-05-11	t	f	t	356	34	2	Følges løbende af internatets dyrepassere.
360	Rasmus	2026-05-08	Han	\N	\N	300.00	0.95	Hvid	2024-11-18	f	\N	\N	371	28	2	Søger aktivt kontakt og reagerer godt på belønning.
304	Bolette	2024-05-12	Hun	\N	\N	250.00	0.47	Grå	2021-11-19	f	\N	t	305	31	5	Viser god trivsel, når dagligdagen er rolig og genkendelig.
307	Gaia	2024-05-29	Hun	\N	\N	150.00	0.19	Brun	2023-09-18	t	f	f	314	29	5	Reagerer positivt på en forudsigelig hverdag.
381	Yrsa	2025-04-09	Hun	\N	\N	150.00	0.36	Gul	2023-07-01	f	t	t	388	36	5	Bliver gradvist mere tryg ved daglig kontakt med plejen.
409	Tumling	2026-01-04	Han	\N	\N	350.00	0.11	Hvid	2020-04-19	t	t	t	424	36	5	Ønsker en ejer, der har tid til omsorg og aktivering.
425	Valnød	2025-05-11	Han	\N	\N	700.00	0.33	Flerfarvet	2022-11-07	f	\N	f	435	39	5	Ønsker en ejer, der har tid til omsorg og aktivering.
384	Dolly	2024-05-03	Hun	\N	\N	700.00	0.45	Grå	2015-05-05	t	\N	f	389	37	2	Viser god trivsel, når dagligdagen er rolig og genkendelig.
392	Kvast	2025-06-28	Han	\N	\N	700.00	0.35	Hvid	2015-08-07	t	\N	\N	428	38	2	Søger aktivt kontakt og reagerer godt på belønning.
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.roles (id, title, "position") FROM stdin;
1	Internatleder	Ledelse
2	Dyrepasser	Dyrepleje
3	Dyrlæge	Veterinærpleje
4	Veterinærsygeplejerske	Veterinærpleje
5	Adoptionskoordinator	Administration
6	Frivillig	Drift
7	Receptionist	Administration
8	Driftsassistent	Drift
\.


--
-- Data for Name: species; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.species (id, name) FROM stdin;
1	hund
2	kat
3	fisk
4	fugl
5	gnaver
11	slange
12	frø
13	skildpadde
14	firben
15	edderkop
\.


--
-- Data for Name: staff; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.staff (id, first_name, last_name, phone_number, fk_role_id, fk_location_id, email, img) FROM stdin;
1	Ane	Damgaard	+45 41 20 2001	1	1	ane.damgaard@houseofcats.example.test	\N
2	Anna	Hansen	+45 41 20 2002	1	2	anna.hansen@houseofcats.example.test	\N
3	Anton	Jensen	+45 41 20 2003	1	3	anton.jensen@houseofcats.example.test	\N
4	Astrid	Koch	+45 41 20 2004	1	4	astrid.koch@houseofcats.example.test	\N
5	Bjørn	Lind	+45 41 20 2005	1	5	bjoern.lind@houseofcats.example.test	\N
6	Camilla	Møller	+45 41 20 2006	3	1	camilla.moeller@houseofcats.example.test	\N
7	Caroline	Pedersen	+45 41 20 2007	7	2	caroline.pedersen@houseofcats.example.test	\N
8	Christian	Schmidt	+45 41 20 2008	2	3	christian.schmidt@houseofcats.example.test	\N
9	Clara	Thomsen	+45 41 20 2009	2	4	clara.thomsen@houseofcats.example.test	\N
10	Daniel	Østergaard	+45 41 20 2010	2	5	daniel.oestergaard@houseofcats.example.test	\N
11	Ditte	Bertelsen	+45 41 20 2011	5	1	ditte.bertelsen@houseofcats.example.test	\N
12	Dorte	Clausen	+45 41 20 2012	4	2	dorte.clausen@houseofcats.example.test	\N
13	Elias	Frederiksen	+45 41 20 2013	2	3	elias.frederiksen@houseofcats.example.test	\N
14	Emil	Iversen	+45 41 20 2014	6	4	emil.iversen@houseofcats.example.test	\N
15	Frederik	Kjær	+45 41 20 2015	8	5	frederik.kjaer@houseofcats.example.test	\N
16	Freja	Larsen	+45 41 20 2016	5	1	freja.larsen@houseofcats.example.test	\N
17	Gustav	Mikkelsen	+45 41 20 2017	4	2	gustav.mikkelsen@houseofcats.example.test	\N
18	Helene	Olesen	+45 41 20 2018	4	3	helene.olesen@houseofcats.example.test	\N
19	Henrik	Rasmussen	+45 41 20 2019	2	4	henrik.rasmussen@houseofcats.example.test	\N
20	Hjalte	Sørensen	+45 41 20 2020	5	5	hjalte.soerensen@houseofcats.example.test	\N
21	Ida	Vestergaard	+45 41 20 2021	6	1	ida.vestergaard@houseofcats.example.test	\N
22	Ingrid	Bech	+45 41 20 2022	3	2	ingrid.bech@houseofcats.example.test	\N
23	Ivan	Christensen	+45 41 20 2023	5	3	ivan.christensen@houseofcats.example.test	\N
24	Jakob	Eriksen	+45 41 20 2024	7	4	jakob.eriksen@houseofcats.example.test	\N
25	Karen	Henriksen	+45 41 20 2025	7	5	karen.henriksen@houseofcats.example.test	\N
26	Kirsten	Jessen	+45 41 20 2026	3	1	kirsten.jessen@houseofcats.example.test	\N
27	Lasse	Kristensen	+45 41 20 2027	3	2	lasse.kristensen@houseofcats.example.test	\N
28	Laura	Lund	+45 41 20 2028	5	3	laura.lund@houseofcats.example.test	\N
29	Lene	Nielsen	+45 41 20 2029	6	4	lene.nielsen@houseofcats.example.test	\N
30	Magnus	Petersen	+45 41 20 2030	5	5	magnus.petersen@houseofcats.example.test	\N
31	Malene	Simonsen	+45 41 20 2031	2	1	malene.simonsen@houseofcats.example.test	\N
32	Mathilde	Thorsen	+45 41 20 2032	2	2	mathilde.thorsen@houseofcats.example.test	\N
33	Mikkel	Andersen	+45 41 20 2033	3	3	mikkel.andersen@houseofcats.example.test	\N
34	Nanna	Brandt	+45 41 20 2034	5	4	nanna.brandt@houseofcats.example.test	\N
35	Nikolaj	Dahl	+45 41 20 2035	6	5	nikolaj.dahl@houseofcats.example.test	\N
36	Pernille	Gregersen	+45 41 20 2036	2	1	pernille.gregersen@houseofcats.example.test	\N
37	Rasmus	Jakobsen	+45 41 20 2037	7	2	rasmus.jakobsen@houseofcats.example.test	\N
38	Signe	Knudsen	+45 41 20 2038	7	3	signe.knudsen@houseofcats.example.test	\N
39	Søren	Laursen	+45 41 20 2039	6	4	soeren.laursen@houseofcats.example.test	\N
40	Tobias	Mortensen	+45 41 20 2040	6	5	tobias.mortensen@houseofcats.example.test	\N
\.


--
-- Data for Name: staff_locations; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.staff_locations (fk_staff_id, fk_locations_id) FROM stdin;
1	1
2	2
3	3
4	4
5	5
5	1
6	1
7	2
8	3
9	4
10	5
10	1
11	1
12	2
13	3
14	4
15	5
15	1
16	1
17	2
18	3
19	4
20	5
20	1
21	1
22	2
23	3
24	4
25	5
25	1
26	1
27	2
28	3
29	4
30	5
30	1
31	1
32	2
33	3
34	4
35	5
35	1
36	1
37	2
38	3
39	4
40	5
40	1
\.


--
-- Data for Name: staff_roles; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.staff_roles (fk_staff_id, fk_role_id, salary, employed_date, employment_end_date) FROM stdin;
1	1	42600.00	2025-11-17	\N
2	1	44300.00	2021-11-07	\N
3	1	44800.00	2024-02-04	\N
4	1	43600.00	2025-03-20	\N
5	1	43600.00	2021-04-06	\N
6	3	50700.00	2025-10-13	\N
7	7	25900.00	2023-08-14	\N
8	2	28200.00	2025-11-07	\N
8	6	0.00	2025-12-07	\N
9	2	26100.00	2023-01-07	\N
10	2	27300.00	2025-06-24	\N
11	5	31400.00	2024-09-03	\N
12	4	32600.00	2024-02-12	\N
13	2	28000.00	2023-08-19	\N
14	6	0.00	2023-07-28	\N
15	8	28600.00	2021-05-03	\N
16	5	31100.00	2024-02-01	\N
16	6	0.00	2024-03-02	\N
17	4	31000.00	2021-09-28	\N
18	4	33700.00	2023-02-21	\N
19	2	29000.00	2025-09-26	\N
20	5	30600.00	2022-10-09	\N
21	6	0.00	2023-04-14	\N
22	3	47100.00	2023-08-26	\N
23	5	29000.00	2022-08-10	\N
24	7	27100.00	2021-10-06	\N
24	6	0.00	2021-11-05	\N
25	7	26300.00	2024-08-26	\N
26	3	48700.00	2024-01-29	\N
27	3	49900.00	2025-02-14	\N
28	5	32500.00	2022-02-20	\N
29	6	0.00	2022-03-08	\N
30	5	30500.00	2022-06-30	\N
31	2	29700.00	2025-01-30	\N
32	2	27300.00	2025-09-13	\N
32	6	0.00	2025-10-13	\N
33	3	48800.00	2025-06-27	\N
34	5	31800.00	2024-06-11	\N
35	6	0.00	2021-03-28	\N
36	2	27400.00	2023-07-31	\N
37	7	28800.00	2021-04-07	\N
38	7	28100.00	2023-06-17	\N
39	6	0.00	2022-03-26	\N
40	6	0.00	2021-09-15	\N
\.


--
-- Data for Name: statuses; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.statuses (id, title) FROM stdin;
7	registreret
8	adopteret
9	returneret
\.


--
-- Data for Name: vaccines; Type: TABLE DATA; Schema: public; Owner: houseofcats
--

COPY public.vaccines (id, title, made_for_fk_species) FROM stdin;
1	Hundesyge	1
2	Parvovirus hos hunde	1
3	Adenovirus hos hunde	1
4	Leptospirose	1
5	Kattepest	2
6	Herpesvirus hos katte	2
7	Calicivirus hos katte	2
8	Leukæmivirus hos katte	2
9	Polyomavirus hos fugle	4
10	Newcastle-syge	4
\.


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
-- Name: customers customers_email_key; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_email_key UNIQUE (email);


--
-- Name: customers customers_fk_address_id_key; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_fk_address_id_key UNIQUE (fk_address_id);


--
-- Name: customers customers_phone_number_key; Type: CONSTRAINT; Schema: public; Owner: houseofcats
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_phone_number_key UNIQUE (phone_number);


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

\unrestrict LYnpkgUapPouXMaG6hMNBEiqc9KDYcEroxMkLRXl9ngCNpdtzuUZJuZADmPBATh

