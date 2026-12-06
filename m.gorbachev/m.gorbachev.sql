--
-- PostgreSQL database dump
--

\restrict TkwkRC1ovgzpeQtxcvdEUquMoLmzHR3cXIgbGAYS0EiuCef5kxzU0ZtuWzYcAuL

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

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

DROP DATABASE IF EXISTS "m.gorbachev";
--
-- Name: m.gorbachev; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "m.gorbachev" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'C';


\unrestrict TkwkRC1ovgzpeQtxcvdEUquMoLmzHR3cXIgbGAYS0EiuCef5kxzU0ZtuWzYcAuL
\connect "m.gorbachev"
\restrict TkwkRC1ovgzpeQtxcvdEUquMoLmzHR3cXIgbGAYS0EiuCef5kxzU0ZtuWzYcAuL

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
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: amenity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.amenity (
    amenity_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    CONSTRAINT ck_amenity_category CHECK ((category = ANY (ARRAY['general'::text, 'wellness'::text, 'food'::text, 'business'::text, 'transport'::text]))),
    CONSTRAINT ck_amenity_code CHECK ((code ~ '^[a-z0-9_]+$'::text))
);


--
-- Name: amenity_amenity_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.amenity ALTER COLUMN amenity_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.amenity_amenity_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: booking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.booking (
    booking_id bigint NOT NULL,
    room_id bigint NOT NULL,
    guest_id bigint NOT NULL,
    stay_period daterange NOT NULL,
    status text DEFAULT 'confirmed'::text NOT NULL,
    guests_count smallint NOT NULL,
    total_price numeric(12,2) NOT NULL,
    special_requests text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_booking_guests CHECK (((guests_count >= 1) AND (guests_count <= 10))),
    CONSTRAINT ck_booking_period CHECK (((NOT isempty(stay_period)) AND lower_inc(stay_period) AND (NOT upper_inc(stay_period)))),
    CONSTRAINT ck_booking_price CHECK ((total_price >= (0)::numeric)),
    CONSTRAINT ck_booking_status CHECK ((status = ANY (ARRAY['confirmed'::text, 'checked_in'::text, 'completed'::text, 'cancelled'::text])))
);


--
-- Name: booking_booking_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.booking ALTER COLUMN booking_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.booking_booking_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: city; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.city (
    city_id bigint NOT NULL,
    name text NOT NULL,
    country_code text NOT NULL,
    timezone text NOT NULL,
    CONSTRAINT ck_city_country_code CHECK ((country_code ~ '^[A-Z]{2}$'::text)),
    CONSTRAINT ck_city_name_len CHECK (((char_length(TRIM(BOTH FROM name)) >= 2) AND (char_length(TRIM(BOTH FROM name)) <= 100)))
);


--
-- Name: city_city_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.city ALTER COLUMN city_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.city_city_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: guest; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.guest (
    guest_id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email text NOT NULL,
    phone text,
    registered_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_guest_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text))
);


--
-- Name: guest_guest_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.guest ALTER COLUMN guest_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.guest_guest_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: hotel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hotel (
    hotel_id bigint NOT NULL,
    city_id bigint NOT NULL,
    name text NOT NULL,
    address text NOT NULL,
    stars smallint NOT NULL,
    email text NOT NULL,
    rating numeric(3,1),
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_hotel_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text)),
    CONSTRAINT ck_hotel_rating CHECK (((rating IS NULL) OR ((rating >= 0.0) AND (rating <= 10.0)))),
    CONSTRAINT ck_hotel_stars CHECK (((stars >= 1) AND (stars <= 5)))
);


--
-- Name: hotel_amenity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hotel_amenity (
    hotel_id bigint NOT NULL,
    amenity_id bigint NOT NULL,
    is_free boolean DEFAULT true NOT NULL,
    extra_fee numeric(10,2) DEFAULT 0.00 NOT NULL,
    CONSTRAINT ck_hotel_amenity_fee CHECK ((((is_free = true) AND (extra_fee = (0)::numeric)) OR ((is_free = false) AND (extra_fee > (0)::numeric))))
);


--
-- Name: hotel_hotel_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hotel ALTER COLUMN hotel_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hotel_hotel_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: room; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.room (
    room_id bigint NOT NULL,
    hotel_id bigint NOT NULL,
    room_number text NOT NULL,
    room_type text NOT NULL,
    capacity smallint NOT NULL,
    price_per_night numeric(12,2) NOT NULL,
    area_sqm numeric(5,1) NOT NULL,
    CONSTRAINT ck_room_area CHECK ((area_sqm > (0)::numeric)),
    CONSTRAINT ck_room_capacity CHECK (((capacity >= 1) AND (capacity <= 10))),
    CONSTRAINT ck_room_price CHECK ((price_per_night > (0)::numeric)),
    CONSTRAINT ck_room_type CHECK ((room_type = ANY (ARRAY['standard'::text, 'superior'::text, 'deluxe'::text, 'suite'::text])))
);


--
-- Name: room_room_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.room ALTER COLUMN room_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.room_room_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: amenity; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.amenity (amenity_id, code, name, category) FROM stdin;
1	wifi	High-Speed Wi-Fi	general
2	parking	Private Parking	transport
3	breakfast	Buffet Breakfast	food
4	pool	Indoor Swimming Pool	wellness
5	spa	Spa & Sauna Center	wellness
6	gym	Fitness Center	wellness
7	airport_shuttle	Airport Transfer	transport
8	conference_hall	Conference Hall	business
9	pet_friendly	Pet Friendly Stay	general
10	restaurant	Fine Dining Restaurant	food
\.


--
-- Data for Name: booking; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.booking (booking_id, room_id, guest_id, stay_period, status, guests_count, total_price, special_requests, created_at) FROM stdin;
1	1	1	[2026-05-01,2026-05-05)	completed	2	880.00	High floor please	2026-12-06 15:18:04.226495+00
2	1	2	[2026-06-10,2026-06-14)	completed	2	880.00	\N	2026-12-06 15:18:04.226495+00
3	1	3	[2026-08-01,2026-08-05)	confirmed	1	880.00	Late check-in after 22:00	2026-12-06 15:18:04.226495+00
4	2	1	[2026-05-10,2026-05-15)	completed	3	1750.00	Baby cot required	2026-12-06 15:18:04.226495+00
5	2	4	[2026-07-10,2026-07-15)	cancelled	2	1750.00	\N	2026-12-06 15:18:04.226495+00
6	2	5	[2026-07-12,2026-07-16)	confirmed	2	1400.00	Quiet room away from elevator	2026-12-06 15:18:04.226495+00
7	3	6	[2026-05-02,2026-05-06)	completed	4	2480.00	Champagne on arrival	2026-12-06 15:18:04.226495+00
8	4	2	[2026-06-01,2026-06-04)	completed	2	540.00	\N	2026-12-06 15:18:04.226495+00
9	4	7	[2026-08-02,2026-08-06)	confirmed	2	720.00	\N	2026-12-06 15:18:04.226495+00
10	5	8	[2026-05-15,2026-05-20)	completed	3	2100.00	Extra pillows	2026-12-06 15:18:04.226495+00
11	6	9	[2026-06-05,2026-06-09)	completed	2	1120.00	\N	2026-12-06 15:18:04.226495+00
12	6	10	[2026-09-01,2026-09-09)	confirmed	2	2240.00	City view	2026-12-06 15:18:04.226495+00
13	7	3	[2026-05-10,2026-05-14)	completed	2	1240.00	\N	2026-12-06 15:18:04.226495+00
14	8	11	[2026-06-12,2026-06-15)	completed	4	1770.00	Airport pickup	2026-12-06 15:18:04.226495+00
15	9	12	[2026-05-20,2026-05-25)	completed	1	550.00	\N	2026-12-06 15:18:04.226495+00
16	12	1	[2026-07-01,2026-07-04)	checked_in	2	1170.00	Hypoallergenic bedding	2026-12-06 15:18:04.226495+00
17	13	5	[2026-07-02,2026-07-07)	checked_in	3	3550.00	\N	2026-12-06 15:18:04.226495+00
18	15	9	[2026-05-03,2026-05-08)	completed	2	1650.00	\N	2026-12-06 15:18:04.226495+00
19	18	2	[2026-06-18,2026-06-21)	completed	2	720.00	Early breakfast	2026-12-06 15:18:04.226495+00
20	22	9	[2026-07-20,2026-07-25)	confirmed	2	2050.00	\N	2026-12-06 15:18:04.226495+00
21	23	11	[2026-06-25,2026-06-28)	cancelled	4	2550.00	Flight delayed	2026-12-06 15:18:04.226495+00
\.


--
-- Data for Name: city; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.city (city_id, name, country_code, timezone) FROM stdin;
1	Paris	FR	Europe/Paris
2	Berlin	DE	Europe/Berlin
3	Rome	IT	Europe/Rome
4	Madrid	ES	Europe/Madrid
5	Prague	CZ	Europe/Prague
6	Vienna	AT	Europe/Vienna
7	Amsterdam	NL	Europe/Amsterdam
8	Lisbon	PT	Europe/Lisbon
9	Tokyo	JP	Asia/Tokyo
10	Oslo	NO	Europe/Oslo
\.


--
-- Data for Name: guest; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.guest (guest_id, first_name, last_name, email, phone, registered_at) FROM stdin;
1	Liam	Carter	liam.carter@example.com	+1-202-555-0141	2026-12-06 15:18:04.226495+00
2	Emma	Stone	emma.stone@example.com	+44-20-7946-0921	2026-12-06 15:18:04.226495+00
3	Noah	Weber	noah.weber@example.de	+49-30-901820	2026-12-06 15:18:04.226495+00
4	Olivia	Rossi	olivia.rossi@example.it	\N	2026-12-06 15:18:04.226495+00
5	Lucas	Moreau	lucas.moreau@example.fr	+33-1-42-68-55-01	2026-12-06 15:18:04.226495+00
6	Mia	Kowalski	mia.kowalski@example.pl	+48-22-555-0199	2026-12-06 15:18:04.226495+00
7	Ethan	Novak	ethan.novak@example.cz	\N	2026-12-06 15:18:04.226495+00
8	Sophia	Silva	sophia.silva@example.pt	+351-21-555-0174	2026-12-06 15:18:04.226495+00
9	Mason	Tanaka	mason.tanaka@example.jp	+81-3-5555-0123	2026-12-06 15:18:04.226495+00
10	Ava	Lindqvist	ava.lindqvist@example.se	+46-8-555-0188	2026-12-06 15:18:04.226495+00
11	James	Miller	james.miller@example.com	+1-415-555-0162	2026-12-06 15:18:04.226495+00
12	Chloe	Dubois	chloe.dubois@example.fr	+33-1-45-55-0190	2026-12-06 15:18:04.226495+00
\.


--
-- Data for Name: hotel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hotel (hotel_id, city_id, name, address, stars, email, rating, is_active) FROM stdin;
1	1	Grand Lumiere Paris	12 Rue de Rivoli	5	info@grandlumiere.fr	9.4	t
2	1	Montmartre Boutique	45 Rue Lepic	4	stay@montmartreboutique.fr	8.7	t
3	1	Seine View Inn	8 Quai de la Tournelle	3	hello@seineview.fr	8.1	t
4	2	Brandenburg Palace	77 Unter den Linden	5	booking@brandenburg.de	9.2	t
5	2	Kreuzberg Loft Hotel	19 Oranienstrasse	3	contact@kreuzbergloft.de	7.9	t
6	2	Spree Riverside	3 Muehlenstrasse	4	desk@spreeriverside.de	8.6	f
7	3	Colosseo Imperial	24 Via dei Fori Imperiali	5	res@colosseoimperial.it	9.5	t
8	3	Trastevere Garden	14 Vicolo del Cinque	4	info@trasteveregarden.it	8.8	t
9	4	Palacio del Sol	5 Calle Mayor	5	reservas@palaciosol.es	9.0	t
10	4	Retiro Park Suites	31 Calle de Alcala	4	hello@retirosuites.es	\N	t
11	5	Old Town Clockwork	10 Staromestske namesti	4	info@clockworkprague.cz	8.9	t
12	6	Belvedere Opera Hotel	16 Kaerntner Ring	5	stay@belvedereopera.at	9.3	t
13	7	Canal House Amsterdam	102 Herengracht	4	desk@canalhouse.nl	8.5	t
14	8	Alfama Terrace Hotel	28 Rua de Sao Pedro	4	info@alfamaterrace.pt	8.8	t
15	9	Shinjuku Horizon	2-14-1 Nishi-Shinjuku	5	booking@shinjukuhorizon.jp	9.6	t
16	9	Asakusa Ryokan Stay	1-9-4 Asakusa	3	stay@asakusaryokan.jp	\N	t
\.


--
-- Data for Name: hotel_amenity; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hotel_amenity (hotel_id, amenity_id, is_free, extra_fee) FROM stdin;
1	1	t	0.00
1	2	t	0.00
1	3	f	35.00
1	5	f	60.00
2	1	t	0.00
2	2	t	0.00
2	9	f	20.00
3	1	t	0.00
4	1	t	0.00
4	2	f	25.00
4	6	t	0.00
4	8	f	120.00
5	1	t	0.00
5	9	t	0.00
7	1	t	0.00
7	4	t	0.00
7	10	f	55.00
8	1	t	0.00
8	3	t	0.00
9	1	t	0.00
9	2	t	0.00
11	1	t	0.00
11	7	f	30.00
12	1	t	0.00
12	5	t	0.00
13	1	t	0.00
15	1	t	0.00
15	6	t	0.00
\.


--
-- Data for Name: room; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.room (room_id, hotel_id, room_number, room_type, capacity, price_per_night, area_sqm) FROM stdin;
1	1	101	superior	2	220.00	28.5
2	1	201	deluxe	3	350.00	42.0
3	1	501	suite	4	620.00	75.0
4	2	12	standard	2	180.00	22.0
5	2	24	suite	3	420.00	54.0
6	3	305	deluxe	2	280.00	34.0
7	4	110	deluxe	2	310.00	38.0
8	4	402	suite	4	590.00	70.0
9	5	04	standard	1	110.00	18.0
10	5	15	superior	2	155.00	25.0
11	6	208	superior	2	190.00	27.0
12	7	301	deluxe	2	390.00	40.0
13	7	601	suite	4	710.00	82.0
14	8	104	standard	2	175.00	23.5
15	9	212	deluxe	3	330.00	41.0
16	9	505	suite	4	580.00	68.0
17	10	102	superior	2	210.00	29.0
18	11	303	deluxe	2	240.00	35.0
19	12	401	suite	3	540.00	64.0
20	13	11	superior	2	260.00	30.0
21	14	22	deluxe	2	230.00	33.0
22	15	1801	deluxe	2	410.00	44.0
23	15	2401	suite	4	850.00	90.0
24	16	07	standard	2	145.00	20.0
\.


--
-- Name: amenity_amenity_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.amenity_amenity_id_seq', 10, true);


--
-- Name: booking_booking_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.booking_booking_id_seq', 21, true);


--
-- Name: city_city_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.city_city_id_seq', 10, true);


--
-- Name: guest_guest_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.guest_guest_id_seq', 12, true);


--
-- Name: hotel_hotel_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hotel_hotel_id_seq', 16, true);


--
-- Name: room_room_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.room_room_id_seq', 24, true);


--
-- Name: booking ex_booking_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT ex_booking_no_overlap EXCLUDE USING gist (room_id WITH =, stay_period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: amenity pk_amenity; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amenity
    ADD CONSTRAINT pk_amenity PRIMARY KEY (amenity_id);


--
-- Name: booking pk_booking; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT pk_booking PRIMARY KEY (booking_id);


--
-- Name: city pk_city; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.city
    ADD CONSTRAINT pk_city PRIMARY KEY (city_id);


--
-- Name: guest pk_guest; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest
    ADD CONSTRAINT pk_guest PRIMARY KEY (guest_id);


--
-- Name: hotel pk_hotel; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel
    ADD CONSTRAINT pk_hotel PRIMARY KEY (hotel_id);


--
-- Name: hotel_amenity pk_hotel_amenity; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel_amenity
    ADD CONSTRAINT pk_hotel_amenity PRIMARY KEY (hotel_id, amenity_id);


--
-- Name: room pk_room; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room
    ADD CONSTRAINT pk_room PRIMARY KEY (room_id);


--
-- Name: amenity uq_amenity_code; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amenity
    ADD CONSTRAINT uq_amenity_code UNIQUE (code);


--
-- Name: city uq_city_name_country; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.city
    ADD CONSTRAINT uq_city_name_country UNIQUE (name, country_code);


--
-- Name: guest uq_guest_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest
    ADD CONSTRAINT uq_guest_email UNIQUE (email);


--
-- Name: hotel uq_hotel_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel
    ADD CONSTRAINT uq_hotel_email UNIQUE (email);


--
-- Name: room uq_room_hotel_number; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room
    ADD CONSTRAINT uq_room_hotel_number UNIQUE (hotel_id, room_number);


--
-- Name: ix_booking_guest_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_booking_guest_id ON public.booking USING btree (guest_id);


--
-- Name: ix_booking_room_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_booking_room_id ON public.booking USING btree (room_id);


--
-- Name: ix_booking_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_booking_status ON public.booking USING btree (status);


--
-- Name: ix_hotel_active_rating; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_hotel_active_rating ON public.hotel USING btree (rating DESC, stars DESC) WHERE (is_active = true);


--
-- Name: ix_hotel_amenity_amenity_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_hotel_amenity_amenity_id ON public.hotel_amenity USING btree (amenity_id);


--
-- Name: ix_hotel_city_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_hotel_city_id ON public.hotel USING btree (city_id);


--
-- Name: ix_room_type_price; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_room_type_price ON public.room USING btree (room_type, price_per_night DESC);


--
-- Name: booking fk_booking_guest; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT fk_booking_guest FOREIGN KEY (guest_id) REFERENCES public.guest(guest_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: booking fk_booking_room; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking
    ADD CONSTRAINT fk_booking_room FOREIGN KEY (room_id) REFERENCES public.room(room_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: hotel_amenity fk_hotel_amenity_amenity; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel_amenity
    ADD CONSTRAINT fk_hotel_amenity_amenity FOREIGN KEY (amenity_id) REFERENCES public.amenity(amenity_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: hotel_amenity fk_hotel_amenity_hotel; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel_amenity
    ADD CONSTRAINT fk_hotel_amenity_hotel FOREIGN KEY (hotel_id) REFERENCES public.hotel(hotel_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: hotel fk_hotel_city; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel
    ADD CONSTRAINT fk_hotel_city FOREIGN KEY (city_id) REFERENCES public.city(city_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: room fk_room_hotel; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room
    ADD CONSTRAINT fk_room_hotel FOREIGN KEY (hotel_id) REFERENCES public.hotel(hotel_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict TkwkRC1ovgzpeQtxcvdEUquMoLmzHR3cXIgbGAYS0EiuCef5kxzU0ZtuWzYcAuL

