CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE city (
    city_id      bigint GENERATED ALWAYS AS IDENTITY,
    name         text NOT NULL,
    country_code text NOT NULL,
    timezone     text NOT NULL,

    CONSTRAINT pk_city PRIMARY KEY (city_id),
    CONSTRAINT uq_city_name_country UNIQUE (name, country_code),
    CONSTRAINT ck_city_name_len CHECK (char_length(trim(name)) BETWEEN 2 AND 100),
    CONSTRAINT ck_city_country_code CHECK (country_code ~ '^[A-Z]{2}$')
);

CREATE TABLE hotel (
    hotel_id  bigint GENERATED ALWAYS AS IDENTITY,
    city_id   bigint        NOT NULL,
    name      text          NOT NULL,
    address   text          NOT NULL,
    stars     smallint      NOT NULL,
    email     text          NOT NULL,
    rating    numeric(3, 1) NULL,
    is_active boolean       NOT NULL DEFAULT true,

    CONSTRAINT pk_hotel PRIMARY KEY (hotel_id),
    CONSTRAINT uq_hotel_email UNIQUE (email),
    CONSTRAINT ck_hotel_stars CHECK (stars BETWEEN 1 AND 5),
    CONSTRAINT ck_hotel_rating CHECK (rating IS NULL OR (rating >= 0.0 AND rating <= 10.0)),
    CONSTRAINT ck_hotel_email CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    CONSTRAINT fk_hotel_city
        FOREIGN KEY (city_id) REFERENCES city (city_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE room (
    room_id         bigint GENERATED ALWAYS AS IDENTITY,
    hotel_id        bigint         NOT NULL,
    room_number     text           NOT NULL,
    room_type       text           NOT NULL,
    capacity        smallint       NOT NULL,
    price_per_night numeric(12, 2) NOT NULL,
    area_sqm        numeric(5, 1)  NOT NULL,

    CONSTRAINT pk_room PRIMARY KEY (room_id),
    CONSTRAINT uq_room_hotel_number UNIQUE (hotel_id, room_number),
    CONSTRAINT ck_room_type CHECK (room_type IN ('standard', 'superior', 'deluxe', 'suite')),
    CONSTRAINT ck_room_capacity CHECK (capacity BETWEEN 1 AND 10),
    CONSTRAINT ck_room_price CHECK (price_per_night > 0),
    CONSTRAINT ck_room_area CHECK (area_sqm > 0),
    CONSTRAINT fk_room_hotel
        FOREIGN KEY (hotel_id) REFERENCES hotel (hotel_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE amenity (
    amenity_id bigint GENERATED ALWAYS AS IDENTITY,
    code       text NOT NULL,
    name       text NOT NULL,
    category   text NOT NULL,

    CONSTRAINT pk_amenity PRIMARY KEY (amenity_id),
    CONSTRAINT uq_amenity_code UNIQUE (code),
    CONSTRAINT ck_amenity_code CHECK (code ~ '^[a-z0-9_]+$'),
    CONSTRAINT ck_amenity_category CHECK (category IN ('general', 'wellness', 'food', 'business', 'transport'))
);

CREATE TABLE hotel_amenity (
    hotel_id   bigint         NOT NULL,
    amenity_id bigint         NOT NULL,
    is_free    boolean        NOT NULL DEFAULT true,
    extra_fee  numeric(10, 2) NOT NULL DEFAULT 0.00,

    CONSTRAINT pk_hotel_amenity PRIMARY KEY (hotel_id, amenity_id),
    CONSTRAINT ck_hotel_amenity_fee CHECK (
        (is_free = true AND extra_fee = 0)
        OR (is_free = false AND extra_fee > 0)
    ),
    CONSTRAINT fk_hotel_amenity_hotel
        FOREIGN KEY (hotel_id) REFERENCES hotel (hotel_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_hotel_amenity_amenity
        FOREIGN KEY (amenity_id) REFERENCES amenity (amenity_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE guest (
    guest_id      bigint GENERATED ALWAYS AS IDENTITY,
    first_name    text        NOT NULL,
    last_name     text        NOT NULL,
    email         text        NOT NULL,
    phone         text        NULL,
    registered_at timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT pk_guest PRIMARY KEY (guest_id),
    CONSTRAINT uq_guest_email UNIQUE (email),
    CONSTRAINT ck_guest_email CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

CREATE TABLE booking (
    booking_id       bigint GENERATED ALWAYS AS IDENTITY,
    room_id          bigint         NOT NULL,
    guest_id         bigint         NOT NULL,
    stay_period      daterange      NOT NULL,
    status           text           NOT NULL DEFAULT 'confirmed',
    guests_count     smallint       NOT NULL,
    total_price      numeric(12, 2) NOT NULL,
    special_requests text           NULL,
    created_at       timestamptz    NOT NULL DEFAULT now(),

    CONSTRAINT pk_booking PRIMARY KEY (booking_id),
    CONSTRAINT ck_booking_status CHECK (status IN ('confirmed', 'checked_in', 'completed', 'cancelled')),
    CONSTRAINT ck_booking_guests CHECK (guests_count BETWEEN 1 AND 10),
    CONSTRAINT ck_booking_price CHECK (total_price >= 0),
    CONSTRAINT ck_booking_period CHECK (
        NOT isempty(stay_period)
        AND lower_inc(stay_period)
        AND NOT upper_inc(stay_period)
    ),

	CONSTRAINT ex_booking_no_overlap
        EXCLUDE USING gist (room_id WITH =, stay_period WITH &&)
        WHERE (status <> 'cancelled'),
    CONSTRAINT fk_booking_room
        FOREIGN KEY (room_id) REFERENCES room (room_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_booking_guest
        FOREIGN KEY (guest_id) REFERENCES guest (guest_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX ix_hotel_city_id            ON hotel (city_id);
CREATE INDEX ix_hotel_amenity_amenity_id ON hotel_amenity (amenity_id);
CREATE INDEX ix_booking_room_id          ON booking (room_id);
CREATE INDEX ix_booking_guest_id         ON booking (guest_id);

CREATE INDEX ix_hotel_active_rating
    ON hotel (rating DESC, stars DESC)
    WHERE is_active = true;

CREATE INDEX ix_room_type_price
    ON room (room_type, price_per_night DESC);

CREATE INDEX ix_booking_status
    ON booking (status);