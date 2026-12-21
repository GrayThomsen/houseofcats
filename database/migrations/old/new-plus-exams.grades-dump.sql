--
-- PostgreSQL database dump
--

\restrict GKMlAG2gPFa2kf57e18wq4xKs8hzn0CfrQ7UKwAHM8OrgA6BmR4Qoah7EpYYh2g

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: addresses; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.addresses OWNER TO postgres;

--
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: adoptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.adoptions (
    fk_rescue_id integer NOT NULL,
    fk_customer_id integer NOT NULL,
    adoption_date date,
    paid_price numeric,
    adoption_end_date date
);


ALTER TABLE public.adoptions OWNER TO postgres;

--
-- Name: blacklist; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.blacklist (
    fk_customer_id integer NOT NULL,
    created_at_date date NOT NULL,
    reason text
);


ALTER TABLE public.blacklist OWNER TO postgres;

--
-- Name: customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customers (
    id integer NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    phone_number character varying(16) NOT NULL,
    fk_address_id integer NOT NULL,
    email character varying(255),
    birthday_date date NOT NULL,
    created_at_date date NOT NULL
);


ALTER TABLE public.customers OWNER TO postgres;

--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: health_visits; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.health_visits (
    id integer NOT NULL,
    fk_rescue_id integer,
    created_date timestamp without time zone NOT NULL,
    title character varying(255) NOT NULL,
    note text,
    updated_date timestamp without time zone
);


ALTER TABLE public.health_visits OWNER TO postgres;

--
-- Name: health_visits_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: health_visits_vaccines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.health_visits_vaccines (
    fk_health_visit_id integer NOT NULL,
    fk_vaccine_id integer NOT NULL
);


ALTER TABLE public.health_visits_vaccines OWNER TO postgres;

--
-- Name: locations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.locations (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    fk_address_id integer NOT NULL,
    ean_number character(13),
    cvr_number character(8) NOT NULL,
    phone_number character varying(16),
    email character varying(255) NOT NULL
);


ALTER TABLE public.locations OWNER TO postgres;

--
-- Name: locations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: races; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.races (
    id integer NOT NULL,
    name character varying(255),
    fk_species_id integer NOT NULL
);


ALTER TABLE public.races OWNER TO postgres;

--
-- Name: races_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: rescue_birds; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rescue_birds (
    fk_rescue_id integer NOT NULL,
    outdoor boolean
);


ALTER TABLE public.rescue_birds OWNER TO postgres;

--
-- Name: rescue_cats; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rescue_cats (
    fk_rescue_id integer NOT NULL,
    chipped boolean,
    grooming boolean,
    outdoor boolean
);


ALTER TABLE public.rescue_cats OWNER TO postgres;

--
-- Name: rescue_dogs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rescue_dogs (
    fk_rescue_id integer NOT NULL,
    chipped boolean,
    grooming boolean,
    activity_level character varying(50),
    living_space character varying(30)
);


ALTER TABLE public.rescue_dogs OWNER TO postgres;

--
-- Name: rescue_fish; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rescue_fish (
    fk_rescue_id integer NOT NULL,
    outdoor boolean
);


ALTER TABLE public.rescue_fish OWNER TO postgres;

--
-- Name: rescue_rodents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rescue_rodents (
    fk_rescue_id integer NOT NULL,
    chipped boolean,
    grooming boolean,
    outdoor boolean
);


ALTER TABLE public.rescue_rodents OWNER TO postgres;

--
-- Name: rescues; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rescues (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    arrival_date date NOT NULL,
    sex character varying(20) NOT NULL,
    sterile boolean,
    img text,
    price numeric,
    weight numeric(10,2),
    color text NOT NULL,
    birthday_date date,
    tame boolean,
    child_friendly boolean,
    other_animals boolean,
    fk_dependant_on_other_rescue_id integer,
    fk_race_id integer,
    fk_location_id integer NOT NULL,
    fk_status_id integer NOT NULL,
    notes text
);


ALTER TABLE public.rescues OWNER TO postgres;

--
-- Name: rescues_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    "position" character varying(255) NOT NULL,
    salary numeric NOT NULL,
    employed_date timestamp without time zone NOT NULL,
    employment_end_date timestamp without time zone
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: species; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.species (
    id integer NOT NULL,
    name character varying(255) NOT NULL
);


ALTER TABLE public.species OWNER TO postgres;

--
-- Name: species_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: staff; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.staff (
    id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    phone_number character(11),
    email character varying(255) NOT NULL,
    img text,
    fk_location integer NOT NULL
);


ALTER TABLE public.staff OWNER TO postgres;

--
-- Name: staff_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: staff_locations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.staff_locations (
    fk_staff_id integer NOT NULL,
    fk_locations_id integer NOT NULL
);


ALTER TABLE public.staff_locations OWNER TO postgres;

--
-- Name: staff_roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.staff_roles (
    fk_staff_id integer NOT NULL,
    fk_role_id integer NOT NULL
);


ALTER TABLE public.staff_roles OWNER TO postgres;

--
-- Name: statuses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.statuses (
    id integer NOT NULL,
    title character varying(50) NOT NULL
);


ALTER TABLE public.statuses OWNER TO postgres;

--
-- Name: statuses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: vaccines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaccines (
    id integer NOT NULL,
    title character varying(255),
    made_for_fk_species integer NOT NULL
);


ALTER TABLE public.vaccines OWNER TO postgres;

--
-- Name: vaccines_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Data for Name: addresses; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (1, 'Hovedgaden', '12', '1', 'tv', '9000', 'Aalborg', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (2, 'Nørregade', '15', NULL, NULL, '5000', 'Odense C', 'DK');
INSERT INTO public.addresses OVERRIDING SYSTEM VALUE VALUES (3, 'Nørrebrogade', '45', '2', 'tv', '2200', 'København N', 'DK');


--
-- Data for Name: adoptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.adoptions VALUES (2, 2, '2026-11-15', 1500, NULL);
INSERT INTO public.adoptions VALUES (3, 1, '2026-11-20', 300, NULL);


--
-- Data for Name: blacklist; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.blacklist VALUES (2, '2026-12-01', 'Gentagne aflysninger af aftaler.');


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (1, 'Mette', 'Larsen', '20112233', 1, 'mette@email.dk', '1990-04-12', '2026-10-01');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (2, 'Jonas', 'Jensen', '22113344', 2, 'jonas@email.dk', '1985-08-20', '2026-11-05');
INSERT INTO public.customers OVERRIDING SYSTEM VALUE VALUES (3, 'Sofie', 'Nielsen', '30112244', 3, 'sofie@email.dk', '1998-02-15', '2026-06-10');


--
-- Data for Name: health_visits; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (1, 1, '2026-10-20 00:00:00', 'Sundhedstjek', 'Mille er sund og rask. Ingen bemærkninger.', '2026-10-20 00:00:00');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (2, 2, '2026-10-21 00:00:00', 'Vaccinationstjek', 'Buster har fået kontrolleret sine vaccinationer.', '2026-10-21 00:00:00');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (3, 3, '2026-10-22 00:00:00', 'Vægtkontrol', 'Ninus har en normal vægt.', '2026-10-22 00:00:00');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (4, 4, '2026-10-23 00:00:00', 'Sundhedstjek', 'Bubbles er sund og rask.', '2026-10-23 00:00:00');
INSERT INTO public.health_visits OVERRIDING SYSTEM VALUE VALUES (5, 5, '2026-10-24 00:00:00', 'Sundhedstjek', 'Pip er sund og rask.', '2026-10-24 00:00:00');


--
-- Data for Name: health_visits_vaccines; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.health_visits_vaccines VALUES (1, 1);
INSERT INTO public.health_visits_vaccines VALUES (2, 2);
INSERT INTO public.health_visits_vaccines VALUES (3, 3);
INSERT INTO public.health_visits_vaccines VALUES (4, 4);
INSERT INTO public.health_visits_vaccines VALUES (5, 5);


--
-- Data for Name: locations; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (1, 'House of Cats Aalborg', 1, '5790000000001', '12345678', '98112233', 'houseofcats@aalborg.dk');
INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (2, 'House of Cats Fyn', 2, '5790000000002', '87654321', '66112233', 'houseofcats@fyn.dk');
INSERT INTO public.locations OVERRIDING SYSTEM VALUE VALUES (3, 'House of Cats København', 3, '5790000000003', '11223344', '33112233', 'houseofcats@koebenhavn.dk');


--
-- Data for Name: races; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (1, 'Huskat', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (2, 'Maine Coon', 1);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (3, 'Terrier', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (4, 'Labrador', 2);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (5, 'Dværghamster', 3);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (6, 'Guldfisk', 4);
INSERT INTO public.races OVERRIDING SYSTEM VALUE VALUES (7, 'Undulat', 5);


--
-- Data for Name: rescue_birds; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.rescue_birds VALUES (5, false);


--
-- Data for Name: rescue_cats; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.rescue_cats VALUES (1, true, true, false);


--
-- Data for Name: rescue_dogs; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.rescue_dogs VALUES (2, true, true, 'Høj', 'true');


--
-- Data for Name: rescue_fish; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.rescue_fish VALUES (4, false);


--
-- Data for Name: rescue_rodents; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.rescue_rodents VALUES (3, false, true, false);


--
-- Data for Name: rescues; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (1, 'Mille', '2026-10-01', 'Hun', true, NULL, 1200, 4.50, 'Sort', '2022-05-10', true, true, true, NULL, 1, 1, 1, 'Rolig og kælen kat');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (2, 'Buster', '2026-10-05', 'Han', true, NULL, 1500, 18.50, 'Brun', '2021-03-15', true, true, true, NULL, 4, 2, 1, 'Venlig familiehund');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (3, 'Ninus', '2026-10-10', 'Han', false, NULL, 300, 0.80, 'Hvid', '2025-01-20', true, false, true, NULL, 5, 3, 1, 'Lille dværghamster');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (4, 'Guldfisken Bubbles', '2026-10-12', 'Ukendt', false, NULL, 100, 0.10, 'Guld', '2025-06-01', true, true, true, NULL, 6, 2, 1, 'Rolig guldfisk');
INSERT INTO public.rescues OVERRIDING SYSTEM VALUE VALUES (5, 'Pip', '2026-10-15', 'Han', false, NULL, 250, 0.05, 'Grøn', '2025-04-10', true, true, true, NULL, 7, 3, 1, 'Venlig undulat');


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (1, 'Dyrepasser', 'Dyreplejer', 28000, '2024-01-15 00:00:00', NULL);
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (2, 'Dyrlæge', 'Behandler', 42000, '2023-06-01 00:00:00', NULL);
INSERT INTO public.roles OVERRIDING SYSTEM VALUE VALUES (3, 'Administrator', 'Kontormedarbejder', 30000, '2025-02-01 00:00:00', NULL);


--
-- Data for Name: species; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (1, 'Kat');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (2, 'Hund');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (3, 'Gnaver');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (4, 'Fisk');
INSERT INTO public.species OVERRIDING SYSTEM VALUE VALUES (5, 'Fugl');


--
-- Data for Name: staff; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.staff OVERRIDING SYSTEM VALUE VALUES (1, 'Anna', 'Pedersen', '40112233   ', 'anna@houseofcats.dk', NULL, 1);
INSERT INTO public.staff OVERRIDING SYSTEM VALUE VALUES (2, 'Peter', 'Madsen', '40223344   ', 'peter@houseofcats.dk', NULL, 2);
INSERT INTO public.staff OVERRIDING SYSTEM VALUE VALUES (3, 'Camilla', 'Holm', '40334455   ', 'camilla@houseofcats.dk', NULL, 3);


--
-- Data for Name: staff_locations; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.staff_locations VALUES (1, 1);
INSERT INTO public.staff_locations VALUES (2, 2);
INSERT INTO public.staff_locations VALUES (3, 3);


--
-- Data for Name: staff_roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.staff_roles VALUES (1, 1);
INSERT INTO public.staff_roles VALUES (2, 2);
INSERT INTO public.staff_roles VALUES (3, 3);


--
-- Data for Name: statuses; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (1, 'Klar til adoption');
INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (2, 'Adopteret');
INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (3, 'Reserveret');
INSERT INTO public.statuses OVERRIDING SYSTEM VALUE VALUES (4, 'Under behandling');


--
-- Data for Name: vaccines; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (1, 'Kattebasisvaccine', 1);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (2, 'Hundevaccine', 2);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (3, 'Gnavervaccine', 3);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (4, 'Fiskevaccine', 4);
INSERT INTO public.vaccines OVERRIDING SYSTEM VALUE VALUES (5, 'Fuglevaccine', 5);


--
-- Name: addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.addresses_id_seq', 3, true);


--
-- Name: customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_id_seq', 3, true);


--
-- Name: health_visits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.health_visits_id_seq', 5, true);


--
-- Name: locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.locations_id_seq', 3, true);


--
-- Name: races_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.races_id_seq', 7, true);


--
-- Name: rescues_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rescues_id_seq', 5, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- Name: species_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.species_id_seq', 5, true);


--
-- Name: staff_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.staff_id_seq', 3, true);


--
-- Name: statuses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.statuses_id_seq', 4, true);


--
-- Name: vaccines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vaccines_id_seq', 5, true);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: adoptions adoptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_pkey PRIMARY KEY (fk_rescue_id, fk_customer_id);


--
-- Name: customers customers_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pk PRIMARY KEY (id);


--
-- Name: health_visits health_visits_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_visits
    ADD CONSTRAINT health_visits_pkey PRIMARY KEY (id);


--
-- Name: health_visits_vaccines health_visits_vaccines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_visits_vaccines
    ADD CONSTRAINT health_visits_vaccines_pkey PRIMARY KEY (fk_health_visit_id, fk_vaccine_id);


--
-- Name: locations locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT locations_pkey PRIMARY KEY (id);


--
-- Name: races races_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.races
    ADD CONSTRAINT races_pk PRIMARY KEY (id);


--
-- Name: rescue_birds rescue_birds_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_birds
    ADD CONSTRAINT rescue_birds_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_cats rescue_cats_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_cats
    ADD CONSTRAINT rescue_cats_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_dogs rescue_dogs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_dogs
    ADD CONSTRAINT rescue_dogs_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_fish rescue_fish_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_fish
    ADD CONSTRAINT rescue_fish_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescue_rodents rescue_rodents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_rodents
    ADD CONSTRAINT rescue_rodents_pkey PRIMARY KEY (fk_rescue_id);


--
-- Name: rescues rescues_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: species species_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.species
    ADD CONSTRAINT species_pkey PRIMARY KEY (id);


--
-- Name: staff_locations staff_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff_locations
    ADD CONSTRAINT staff_locations_pkey PRIMARY KEY (fk_staff_id, fk_locations_id);


--
-- Name: staff staff_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_pkey PRIMARY KEY (id);


--
-- Name: staff_roles staff_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_pkey PRIMARY KEY (fk_staff_id, fk_role_id);


--
-- Name: statuses statuses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.statuses
    ADD CONSTRAINT statuses_pkey PRIMARY KEY (id);


--
-- Name: vaccines vaccines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccines
    ADD CONSTRAINT vaccines_pkey PRIMARY KEY (id);


--
-- Name: customers address_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT address_fk FOREIGN KEY (fk_address_id) REFERENCES public.addresses(id);


--
-- Name: locations address_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT address_fk FOREIGN KEY (fk_address_id) REFERENCES public.addresses(id);


--
-- Name: adoptions adoptions_fk_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_fk_customer_id_fkey FOREIGN KEY (fk_customer_id) REFERENCES public.customers(id);


--
-- Name: adoptions adoptions_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id);


--
-- Name: blacklist blacklist_customer_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.blacklist
    ADD CONSTRAINT blacklist_customer_fk FOREIGN KEY (fk_customer_id) REFERENCES public.customers(id);


--
-- Name: rescues dependant_on_other_rescues_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT dependant_on_other_rescues_fk FOREIGN KEY (fk_dependant_on_other_rescue_id) REFERENCES public.rescues(id);


--
-- Name: health_visits health_visits_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_visits
    ADD CONSTRAINT health_visits_fk FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id);


--
-- Name: health_visits_vaccines health_visits_vaccines_fk_health_visit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_visits_vaccines
    ADD CONSTRAINT health_visits_vaccines_fk_health_visit_id_fkey FOREIGN KEY (fk_health_visit_id) REFERENCES public.health_visits(id);


--
-- Name: health_visits_vaccines health_visits_vaccines_fk_vaccine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_visits_vaccines
    ADD CONSTRAINT health_visits_vaccines_fk_vaccine_id_fkey FOREIGN KEY (fk_vaccine_id) REFERENCES public.vaccines(id);


--
-- Name: rescue_birds rescue_birds_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_birds
    ADD CONSTRAINT rescue_birds_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_cats rescue_cats_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_cats
    ADD CONSTRAINT rescue_cats_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_dogs rescue_dogs_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_dogs
    ADD CONSTRAINT rescue_dogs_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_fish rescue_fish_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_fish
    ADD CONSTRAINT rescue_fish_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescue_rodents rescue_rodents_fk_rescue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescue_rodents
    ADD CONSTRAINT rescue_rodents_fk_rescue_id_fkey FOREIGN KEY (fk_rescue_id) REFERENCES public.rescues(id) ON DELETE CASCADE;


--
-- Name: rescues rescues_location_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_location_fk FOREIGN KEY (fk_location_id) REFERENCES public.locations(id);


--
-- Name: rescues rescues_race_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_race_fk FOREIGN KEY (fk_race_id) REFERENCES public.races(id);


--
-- Name: rescues rescues_status_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rescues
    ADD CONSTRAINT rescues_status_fk FOREIGN KEY (fk_status_id) REFERENCES public.statuses(id);


--
-- Name: races species_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.races
    ADD CONSTRAINT species_fk FOREIGN KEY (fk_species_id) REFERENCES public.species(id);


--
-- Name: vaccines species_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccines
    ADD CONSTRAINT species_fk FOREIGN KEY (made_for_fk_species) REFERENCES public.species(id);


--
-- Name: staff staff_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_fk FOREIGN KEY (fk_location) REFERENCES public.locations(id);


--
-- Name: staff_locations staff_locations_fk_locations_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff_locations
    ADD CONSTRAINT staff_locations_fk_locations_id_fkey FOREIGN KEY (fk_locations_id) REFERENCES public.locations(id);


--
-- Name: staff_locations staff_locations_fk_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff_locations
    ADD CONSTRAINT staff_locations_fk_staff_id_fkey FOREIGN KEY (fk_staff_id) REFERENCES public.staff(id);


--
-- Name: staff_roles staff_roles_fk_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_fk_role_id_fkey FOREIGN KEY (fk_role_id) REFERENCES public.roles(id);


--
-- Name: staff_roles staff_roles_fk_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_fk_staff_id_fkey FOREIGN KEY (fk_staff_id) REFERENCES public.staff(id);


--
-- PostgreSQL database dump complete
--

\unrestrict GKMlAG2gPFa2kf57e18wq4xKs8hzn0CfrQ7UKwAHM8OrgA6BmR4Qoah7EpYYh2g

