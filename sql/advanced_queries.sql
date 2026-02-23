
drop table if exists absencia CASCADE ;
drop table if exists dochadzka CASCADE ;
drop table if exists zamestnanec_projekt CASCADE ;
drop table if exists projekt CASCADE ;
drop table if exists zamestnanec CASCADE ;
drop table if exists oddelenie CASCADE ;
drop table if exists spolocnost CASCADE ;

create table spolocnost
(
    id int primary key,
    nazov varchar(50) not null,
    telefon varchar(20),
    email varchar(100),
    stat varchar(50),
    mesto varchar(50),
    ulica varchar(50),
    popisne_cislo varchar(20)
);

create table oddelenie
(
    id int primary key,
    nazov varchar(50) not null,
    id_spolocnost int not null,
    foreign key (id_spolocnost) references spolocnost(id)
);

create table zamestnanec
(
    id int primary key,
    meno varchar(50) not null,
    priezvisko varchar(50) not null,
    telefon varchar(20),
    email varchar(100),
    pracovna_pozicia varchar(50) check (pracovna_pozicia in ('Riaditeľ', 'Manažér', 'Vedúci', 'Zamestnanec')),
    id_oddelenie int not null,
    id_nadriadeny int,
    foreign key (id_oddelenie) references oddelenie(id),
    foreign key (id_nadriadeny) references zamestnanec(id)
);

create table projekt
(
    id int primary key,
    nazov varchar(50) not null,
    datum_zaciatku date not null,
    datum_konca date
);

create table zamestnanec_projekt
(
    id_zamestnanec int not null,
    id_projekt int not null,
    foreign key (id_zamestnanec) references zamestnanec(id),
    foreign key (id_projekt) references projekt(id),
    primary key (id_zamestnanec, id_projekt)
);

create table dochadzka
(
    id int primary key,
    prichod timestamp not null,
    odchod timestamp,
    id_zamestnanec int not null,
    foreign key (id_zamestnanec) references zamestnanec(id)
);

create table absencia
(
    id int primary key,
    zaciatok timestamp not null,
    koniec timestamp,
    dovod varchar(50) check (dovod in ('Dovolenka', 'PN', 'Návšteva lekára', 'OČR')),
    status varchar(50) check (status in ('Schválená', 'Neschválená', 'Požiadaná', null)),
    id_zamestnanec int not null,
    foreign key (id_zamestnanec) references zamestnanec(id)
);

DROP SEQUENCE IF EXISTS spolocnost_id_seq;
DROP SEQUENCE IF EXISTS oddelenie_id_seq;
DROP SEQUENCE IF EXISTS zamestnanec_id_seq;
DROP SEQUENCE IF EXISTS dochadzka_id_seq;
DROP SEQUENCE IF EXISTS absencia_id_seq;
DROP SEQUENCE IF EXISTS projekt_id_seq;

CREATE SEQUENCE spolocnost_id_seq START 1;
CREATE SEQUENCE oddelenie_id_seq START 1;
CREATE SEQUENCE zamestnanec_id_seq START 1;
CREATE SEQUENCE dochadzka_id_seq START 1;
CREATE SEQUENCE absencia_id_seq START 1;
CREATE SEQUENCE projekt_id_seq START 1;

CREATE OR REPLACE FUNCTION set_id_spolocnost()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
  IF NEW.id IS NULL THEN
    NEW.id := nextval('spolocnost_id_seq');
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION set_id_oddelenie()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
  IF NEW.id IS NULL THEN
    NEW.id := nextval('oddelenie_id_seq');
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION set_id_zamestnanec()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
  IF NEW.id IS NULL THEN
    NEW.id := nextval('zamestnanec_id_seq');
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION set_id_dochadzka()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
  IF NEW.id IS NULL THEN
    NEW.id := nextval('dochadzka_id_seq');
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION set_id_absencia()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
  IF NEW.id IS NULL THEN
    NEW.id := nextval('absencia_id_seq');
  END IF;
  RETURN NEW;
END
$$;

CREATE OR REPLACE FUNCTION set_id_projekt()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
  IF NEW.id IS NULL THEN
    NEW.id := nextval('projekt_id_seq');
  END IF;
  RETURN NEW;
END
$$;

DROP TRIGGER IF EXISTS autoincrement_id_spolocnost ON spolocnost;
DROP TRIGGER IF EXISTS autoincrement_id_oddelenie ON oddelenie;
DROP TRIGGER IF EXISTS autoincrement_id_zamestnanec ON zamestnanec;
DROP TRIGGER IF EXISTS autoincrement_id_dochadzka ON dochadzka;
DROP TRIGGER IF EXISTS autoincrement_id_absencia ON absencia;
DROP TRIGGER IF EXISTS autoincrement_id_projekt ON projekt;

CREATE TRIGGER autoincrement_id_spolocnost
    BEFORE INSERT
    ON spolocnost
    FOR EACH ROW
        EXECUTE FUNCTION set_id_spolocnost();

CREATE TRIGGER autoincrement_id_oddelenie
    BEFORE INSERT
    ON oddelenie
    FOR EACH ROW
        EXECUTE FUNCTION set_id_oddelenie();

CREATE TRIGGER autoincrement_id_zamestnanec
    BEFORE INSERT
    ON zamestnanec
    FOR EACH ROW
        EXECUTE FUNCTION set_id_zamestnanec();

CREATE TRIGGER autoincrement_id_dochadzka
    BEFORE INSERT
    ON dochadzka
    FOR EACH ROW
        EXECUTE FUNCTION set_id_dochadzka();

CREATE TRIGGER autoincrement_id_absencia
    BEFORE INSERT
    ON absencia
    FOR EACH ROW
        EXECUTE FUNCTION set_id_absencia();

CREATE TRIGGER autoincrement_id_projekt
    BEFORE INSERT
    ON projekt
    FOR EACH ROW
        EXECUTE FUNCTION set_id_projekt();



CREATE OR REPLACE FUNCTION nastav_defaultny_status_absencie()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
    IF NEW.status IS NULL THEN
        NEW.status := 'Požiadaná';
    END IF;
    RETURN NEW;
END
$$;

DROP TRIGGER IF EXISTS defaultny_status_absencie ON absencia;

CREATE TRIGGER defaultny_status_absencie
    BEFORE INSERT OR UPDATE
    ON absencia
    FOR EACH ROW
        EXECUTE FUNCTION nastav_defaultny_status_absencie();

CREATE OR REPLACE FUNCTION kontrola_casu_dochadzky()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
    IF NEW.odchod IS NOT NULL AND NEW.odchod < NEW.prichod
        THEN RAISE EXCEPTION 'Odchod nemôže byť skôr ako príchod';
    END IF;
    RETURN NEW;
END
$$;

DROP TRIGGER IF EXISTS kontrola_dochadzky ON dochadzka;

CREATE TRIGGER kontrola_dochadzky
    BEFORE INSERT OR UPDATE
    ON dochadzka
    FOR EACH ROW
        EXECUTE FUNCTION kontrola_casu_dochadzky();

CREATE OR REPLACE PROCEDURE odstran_zamestnanca_z_projektu(in_id_zamestnanec INT, in_id_projekt INT)
    LANGUAGE PLPGSQL
AS $$
BEGIN
    DELETE FROM zamestnanec_projekt
    WHERE id_zamestnanec = in_id_zamestnanec
      AND id_projekt = in_id_projekt;
END
$$;

CREATE OR REPLACE FUNCTION odpracovane_hodiny_vo_firme_mesacne( nazov_firmy VARCHAR(50), rok INT, mesiac INT)
    RETURNS TABLE (
        meno VARCHAR,
        priezvisko VARCHAR,
        pracovna_pozicia VARCHAR,
        odpracovane_hodiny NUMERIC(10,2)
    )
    LANGUAGE PLPGSQL
AS $$
BEGIN
    RETURN QUERY
    SELECT
        z.meno,
        z.priezvisko,
        z.pracovna_pozicia,
        ROUND(SUM(EXTRACT(EPOCH FROM (d.odchod - d.prichod)) / 3600)::numeric, 2) AS odpracovane_hodiny
    FROM zamestnanec z
    JOIN dochadzka d
        ON z.id = d.id_zamestnanec
    JOIN oddelenie o
        ON z.id_oddelenie = o.id
    JOIN spolocnost s
        ON o.id_spolocnost = s.id
    WHERE s.nazov = nazov_firmy
      AND EXTRACT(YEAR FROM d.prichod) = rok
      AND EXTRACT(MONTH FROM d.prichod) = mesiac
    GROUP BY z.id, z.meno, z.priezvisko, z.pracovna_pozicia;
END
$$;




INSERT INTO spolocnost (nazov, telefon, email, stat, mesto, ulica, popisne_cislo)
VALUES ( 'Elbau Construction s.r.o.', '+421 903 656 007', 'elbauconstruction2024@gmail.com', 'Slovensko', 'Košice', 'Zámočnícka', '4');

INSERT INTO spolocnost (nazov, telefon, email, stat, mesto, ulica, popisne_cislo)
VALUES ( 'GH Real s.r.o.', '+421 907 425 613', 'info@ghrealke.com', 'Slovensko', 'Košice', 'Skladná', '245/31');

INSERT INTO spolocnost (nazov, telefon, email, stat, mesto, ulica, popisne_cislo)
VALUES ( 'B10 reality s.r.o.', '+421 949 833 900', 'info@automotion.sk', 'Slovensko', 'Žilina', 'Jána Milca', '6');

INSERT INTO spolocnost (nazov, telefon, email, stat, mesto, ulica, popisne_cislo)
VALUES ( 'AGRO Business s.r.o.', '+421 903 216 426', 'klimova.agrobusiness@gmail.com', 'Slovensko', 'Nitra', 'Bazovského', '414/3');

INSERT INTO spolocnost (nazov, telefon, email, stat, mesto, ulica, popisne_cislo)
VALUES ( 'Drevona s.r.o.', null, '09@drevona.sk', 'Slovensko', 'Trnava', 'Suchovská cesta', '5');

INSERT INTO spolocnost (nazov, telefon, email, stat, mesto, ulica, popisne_cislo)
VALUES ( 'MILK-AGRO s.r.o.', '+421 51 7470 131', null, 'Slovensko', 'Prešov', 'Čapajevova', '36');



INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'CEO', 1);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Obchod', 1);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Stavebné oddelenie', 1);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'CEO', 2);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Obchod', 2);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Marketing', 2);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'CEO', 3);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Obchod', 3);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Právne oddelenie', 3);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Marketing', 3);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'CEO', 4);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Obchod', 4);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Výroba', 4);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Distribúcia', 4);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'CEO', 5);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Obchod', 5);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'CEO', 6);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'HR', 6);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Obchod', 6);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Právne oddelenie', 6);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Marketing', 6);

INSERT INTO oddelenie (nazov, id_spolocnost)
VALUES ( 'Distribúcia', 6);



INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Patrik', 'Škorec', '+421 903 111 111', 'skorec@gmail.com', 'Riaditeľ', 1, null);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Jakub', 'Kachman', '+421 903 222 222', 'kachman@gmail.com', 'Manažér', 2, 1);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Tomáš', 'Ruttkay', '+421 903 333 333', 'ruttkay@gmail.com', 'Manažér', 2, 1);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Jusuf', 'Ramadani', '+421 903 444 444', 'ramadani@gmail.com', 'Vedúci', 3, 1);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Rastislav', 'Makel', '+421 903 555 555', 'makel@gmail.com', 'Zamestnanec', 3, 4);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Viktor', 'Ginelli', '+421 903 666 666', 'ginelli@gmail.com', 'Riaditeľ', 4, null);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Rastislav', 'Hancin', '+421 903 777 777', 'hancin@gmail.com', 'Manažér', 5, 6);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Filip', 'Nevrly', '+421 903 888 888', 'nevrly@gmail.com', 'Zamestnanec', 5, 7);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Denis', 'Borovský', '+421 903 999 999', 'borovsky@gmail.com', 'Zamestnanec', 5, 7);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Nikola', 'Melkantová', '+421 903 111 222', 'melikantova@gmail.com', 'Zamestnanec', 6, 6);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Branislav', 'Chudík', '+421 903 111 333', 'chudik@gmail.com', 'Riaditeľ', 7, null);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Miroslav', 'Krajčík', '+421 903 111 444', 'krajcik@gmail.com', 'Manažér', 8, 11);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Martin', 'Lysý', '+421 903 111 555', 'lysy@gmail.com', 'Zamestnanec', 8, 12);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Denisa', 'Balintová', '+421 903 111 666', 'balintova@gmail.com', 'Zamestnanec', 9, 12);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Martina', 'Lacková', '+421 903 111 777', 'lackova@gmail.com', 'Zamestnanec', 10, 12);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Jana', 'Klimová', '+421 903 111 888', 'klimova@gmail.com', 'Riaditeľ', 11, null);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Anton', 'Koleslav', '+421 903 111 999', 'koleslav@gmail.com', 'Manažér', 12, 16);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Patrik', 'Svat', '+421 903 222 111', 'svat@gmail.com', 'Zamestnanec', 12, 17);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Andrea', 'Barnová', '+421 903 222 333', 'barnova@gmail.com', 'Zamestnanec', 13, 17);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Vladislav', 'Priščak', '+421 903 222 444', 'priscak@gmail.com', 'Zamestnanec', 14, 17);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Stanislav', 'Kmec', '+421 903 222 555', 'kmec@gmail.com', 'Riaditeľ', 15, null);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Ladislav', 'Gerec', '+421 903 222 666', 'gerec@gmail.com', 'Zamestnanec', 16, 21);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Ján', 'Agrovský', '+421 903 222 777', 'agrovský@gmail.com', 'Riaditeľ', 17, null);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Peter', 'Beňo', '+421 903 222 888', 'beno@gmail.com', 'Zamestnanec', 18, 23);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Laura', 'Malá', '+421 903 222 999', 'mala@gmail.com', 'Manažér', 19, 23);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Ondrej', 'Macko', '+421 903 333 111', 'macko@gmail.com', 'Vedúci', 19, 25);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Jozef', 'Kalináč', '+421 903 333 222', 'kalinac@gmail.com', 'Vedúci', 19, 25);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Markéta', 'Kecerová', '+421 903 333 444', 'kecerova@gmail.com', 'Zamestnanec', 19, 26);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Mária', 'Gembická', '+421 903 333 555', 'gembicka@gmail.com', 'Zamestnanec', 19, 27);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Jozef', 'Ondrej', '+421 903 333 666', 'ondrej@gmail.com', 'Zamestnanec', 20, 23);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Mark', 'Kerberos', '+421 903 333 777', 'kerberos@gmail.com', 'Zamestnanec', 21, 23);

INSERT INTO zamestnanec (meno, priezvisko, telefon, email, pracovna_pozicia, id_oddelenie, id_nadriadeny)
VALUES ( 'Július', 'Kocper', '+421 903 333 888', 'kocper@gmail.com', 'Zamestnanec', 22, 25);



INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Hamburg', '2025-1-1', '2025-1-4');

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Berlin', '2025-2-1', '2025-3-1');

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Borovicový háj', '2025-1-10', null);

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Panoráma', '2025-2-3', null);

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Slnečnice', '2024-8-1', '2025-3-1');

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ('Palisády', '2025-2-12', null);

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Krivá', '2025-2-1', null);

INSERT INTO projekt (nazov, datum_zaciatku, datum_konca)
VALUES ( 'Herberia', '2025-1-1', '2025-3-1');



INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (2, 1);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (4, 1);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (2, 2);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (3, 2);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (4, 2);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (7, 3);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (8, 4);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (8, 7);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (9, 8);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (13, 5);

INSERT INTO zamestnanec_projekt (id_zamestnanec, id_projekt)
VALUES (13, 6);


INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-03 08:00:00', '2025-03-03 16:30:00', 2);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-03 08:05:00', '2025-03-03 16:36:00', 3);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-04 08:01:00', '2025-03-04 16:31:00', 3);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-05 08:02:00', '2025-03-05 16:46:00', 3);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-06 08:11:00', '2025-03-06 16:54:00', 3);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-07 08:09:40', null, 3);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-03 08:01:00', '2025-03-03 16:30:00', 4);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-04 07:59:00', '2025-03-04 17:15:00', 4);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-06 08:02:00', '2025-03-06 16:39:00', 4);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-07 08:00:45', null, 4);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-04 11:05:00', '2025-03-04 18:36:00', 7);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-05 09:05:00', '2025-03-05 21:36:00', 8);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-06 08:05:00', '2025-03-06 16:16:00', 8);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-07 08:00:10', null, 8);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-03 08:04:00', '2025-03-03 10:15:00', 12);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-04 08:00:00', '2025-03-04 16:36:00', 12);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-05 08:02:00', '2025-03-05 16:32:00', 13);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-06 09:05:00', '2025-03-06 19:36:00', 13);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-07 07:05:00', null, 13);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-03 08:00:10', '2025-03-03 16:31:00', 22);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-04 08:01:00', '2025-03-04 16:36:00', 22);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-05 08:05:55', '2025-03-05 16:39:00', 22);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-06 08:04:00', '2025-03-06 16:33:00', 22);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-07 07:57:00', '2025-03-07 12:05:25', 22);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-03 08:00:00', '2025-03-03 16:30:00', 1);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-04 08:00:00', '2025-03-04 16:30:00', 1);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-08 08:55:00', '2025-03-08 17:00:00', 5);

INSERT INTO dochadzka (prichod, odchod, id_zamestnanec)
VALUES ('2025-03-10 08:55:00', '2025-03-10 17:00:00', 5);


INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-04 08:00:00', '2025-03-07 16:30:00', 'PN', 'Schválená', 2);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-05 08:00:00', '2025-03-05 16:30:00', 'OČR', 'Schválená', 4);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-03 08:00:00', '2025-03-07 16:30:00', 'Dovolenka', 'Neschválená', 5);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-06 08:00:00', '2025-03-06 16:30:00', 'Návšteva lekára', 'Schválená', 7);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-04 08:00:00', '2025-03-04 16:30:00', 'PN', 'Schválená', 8);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-05 08:00:00', '2025-03-07 16:30:00', 'Dovolenka', 'Schválená', 12);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-04 08:00:00', '2025-03-06 16:30:00', 'PN', 'Schválená', 17);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-07 08:00:00', '2025-03-07 16:30:00', 'OČR', 'Schválená', 17);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-04 08:00:00', '2025-03-05 16:30:00', 'PN', 'Schválená', 19);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-07 12:00:00', '2025-03-07 16:30:00', 'Návšteva lekára', 'Schválená', 22);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-10 08:00:00', '2025-03-15 16:30:00', 'Dovolenka', 'Neschválená', 2);

INSERT INTO absencia (zaciatok, koniec, dovod, status, id_zamestnanec)
VALUES ( '2025-03-10 08:00:00', '2025-03-15 16:30:00', 'Dovolenka', 'Požiadaná', 3);

INSERT INTO absencia (zaciatok, koniec, dovod, id_zamestnanec)
VALUES ( '2025-03-4 08:00:00', null, 'PN',  23);


CREATE VIEW spolocnosti_so_sidlom_v_Kosiciach AS
SELECT id, nazov, mesto, ulica, popisne_cislo
FROM spolocnost
WHERE mesto LIKE 'Košice';
COMMENT ON VIEW spolocnosti_so_sidlom_v_Kosiciach IS 'Najdi spolocnosti so sidlom v Kosiciach';

CREATE VIEW spolocnosti_bez_kompletnych_kontaktnych_udajov AS
SELECT id, nazov, telefon, email
FROM spolocnost
WHERE telefon IS NULL
   OR email IS NULL;
COMMENT ON VIEW spolocnosti_bez_kompletnych_kontaktnych_udajov IS 'Najdi spolocnosti bez kompletnych kontaktnych udajov';

CREATE VIEW zamestnanci_a_firmy AS
SELECT
    z.id AS id_zamestnanca,
    z.meno,
    z.priezvisko,
    s.nazov AS spolocnost
FROM zamestnanec z
JOIN oddelenie o
    ON z.id_oddelenie = o.id
JOIN spolocnost s
    ON o.id_spolocnost = s.id;
COMMENT ON VIEW zamestnanci_a_firmy IS 'Zobraz zamestnancov a firmu, pre ktoru pracuju';


CREATE VIEW spolocnosti_a_riaditelia AS
SELECT
    s.nazov AS spolocnost,
    z.meno,
    z.priezvisko,
    o.nazov AS oddelenie
FROM spolocnost s
JOIN oddelenie o
    ON o.id_spolocnost = s.id
JOIN zamestnanec z
    ON z.id_oddelenie = o.id
WHERE z.pracovna_pozicia = 'Riaditeľ';
COMMENT ON VIEW spolocnosti_a_riaditelia IS 'Zobraz spolocnosti a ich riaditelov';

CREATE VIEW projekty_gh_real_so_zamestnancami AS
SELECT
    s.nazov AS firma,
    p.nazov AS projekt,
    z.meno,
    z.priezvisko
FROM spolocnost s
JOIN oddelenie o
    ON o.id_spolocnost = s.id
JOIN zamestnanec z
    ON z.id_oddelenie = o.id
JOIN zamestnanec_projekt zp
    ON zp.id_zamestnanec = z.id
JOIN projekt p
    ON p.id = zp.id_projekt
WHERE s.nazov = 'GH Real s.r.o.';
COMMENT ON VIEW projekty_gh_real_so_zamestnancami IS 'Zobraz projekty firmy GH Real a zamestnancov, ktori na nich pracuju';

CREATE VIEW elbau_zamestnanci_neschvalene_absencie AS
SELECT
    z.meno,
    z.priezvisko,
    a.zaciatok,
    a.status,
    a.dovod
FROM spolocnost s
JOIN oddelenie o
    ON o.id_spolocnost = s.id
JOIN zamestnanec z
    ON z.id_oddelenie = o.id
LEFT JOIN absencia a
    ON a.id_zamestnanec = z.id
           AND a.status = 'Neschválená'
WHERE s.nazov = 'Elbau Construction s.r.o.'
ORDER BY a.zaciatok;
COMMENT ON VIEW elbau_zamestnanci_neschvalene_absencie IS 'Zobraz zamestnancov firmy Elbau Construction a ich neschvalene absencie';

CREATE VIEW zamestnanci_elbau_a_absencie AS
SELECT
    z.meno,
    z.priezvisko,
    a.zaciatok,
    a.koniec,
    a.dovod,
    a.status
FROM spolocnost s
JOIN oddelenie o
    ON o.id_spolocnost = s.id
JOIN zamestnanec z
    ON z.id_oddelenie = o.id
LEFT JOIN absencia a
    ON z.id = a.id_zamestnanec
WHERE s.nazov = 'Elbau Construction s.r.o.'
ORDER BY a.zaciatok;
COMMENT ON VIEW zamestnanci_elbau_a_absencie IS 'Zobraz vsetkych zamestnancov firmy Elbau Construction a ich absencie, vratane tych, ktori ziadne nemaju';

CREATE VIEW pocet_odpracovanych_hodin_elbau_3_7_marec AS
SELECT
    z.meno,
    z.priezvisko,
    ROUND(SUM(EXTRACT(EPOCH FROM (d.odchod - d.prichod)) / 3600)::numeric, 2) AS pocet_odpracovanych_hodin
FROM spolocnost s
JOIN oddelenie o
    ON o.id_spolocnost = s.id
JOIN zamestnanec z
    ON z.id_oddelenie = o.id
JOIN dochadzka d
    ON d.id_zamestnanec = z.id
WHERE s.nazov = 'Elbau Construction s.r.o.'
  AND d.prichod BETWEEN '2025-03-03' AND '2025-03-07'
GROUP BY z.id, z.meno, z.priezvisko;
COMMENT ON VIEW pocet_odpracovanych_hodin_elbau_3_7_marec IS 'Zobraz celkovy pocet odpracovanych hodin pre kazdeho zamestnanca firmy ELBAU v obdobi od 3.3. do 7.3.2025';

CREATE VIEW pocet_zamestnancov_vo_firme_milk_agro AS
SELECT
    s.nazov AS spolocnost,
    COUNT(z.id) AS pocet_zamestnancov
FROM spolocnost s
JOIN oddelenie o
    ON o.id_spolocnost = s.id
JOIN zamestnanec z
    ON z.id_oddelenie = o.id
WHERE s.nazov = 'MILK-AGRO s.r.o.'
GROUP BY s.nazov;
COMMENT ON VIEW pocet_zamestnancov_vo_firme_milk_agro IS 'Zobraz pocet zamestnancov pracujucich pre firmu MILK AGRO';

CREATE VIEW zamestnanci_s_dochadzkou_bez_priradeneho_projektu_elbau AS
SELECT
    z.meno,
    z.priezvisko,
    z.pracovna_pozicia
FROM zamestnanec z
JOIN dochadzka d
    ON z.id = d.id_zamestnanec
JOIN oddelenie o
    ON z.id_oddelenie = o.id
JOIN spolocnost s
    ON o.id_spolocnost = s.id
WHERE s.nazov = 'Elbau Construction s.r.o.'
EXCEPT
SELECT
    z.meno,
    z.priezvisko,
    z.pracovna_pozicia
FROM zamestnanec z
JOIN zamestnanec_projekt zp
    ON z.id = zp.id_zamestnanec
JOIN oddelenie o
    ON z.id_oddelenie = o.id
JOIN spolocnost s
    ON o.id_spolocnost = s.id
WHERE s.nazov = 'Elbau Construction s.r.o.';
COMMENT ON VIEW zamestnanci_s_dochadzkou_bez_priradeneho_projektu_elbau IS 'Zobraz zamestnancov Elbau Construction, ktori maju dochadzku ale nemaju priradeny projekt.';

CREATE VIEW nadriadeni_bez_zamestnancov_s_neospravedlnenymi_absenciami AS
SELECT
    n.meno,
    n.priezvisko,
    n.pracovna_pozicia,
    s.nazov AS spolocnost
FROM zamestnanec n
JOIN oddelenie o
    ON n.id_oddelenie = o.id
JOIN spolocnost s
    ON o.id_spolocnost = s.id
WHERE n.pracovna_pozicia IN ('Riaditeľ', 'Manažér', 'Vedúci')
  AND NOT EXISTS (
    SELECT 1
    FROM zamestnanec z
    JOIN absencia a
        ON z.id = a.id_zamestnanec
    WHERE z.id_nadriadeny = n.id
      AND a.status = 'Neschválená'
);
COMMENT ON VIEW nadriadeni_bez_zamestnancov_s_neospravedlnenymi_absenciami IS 'Zobraz vsetkych nadriadenych, ktorych podriadeni nemaju neschvalenu absenciu.';

CREATE VIEW nadpriemerni_zamestnanci_elbau AS
SELECT
    z.meno,
    z.priezvisko,
    z.pracovna_pozicia,
    ROUND(SUM(EXTRACT(EPOCH FROM (d.odchod - d.prichod)) / 3600)::numeric, 2) AS pocet_odpracovanych_hodin
FROM zamestnanec z
JOIN dochadzka d
    ON z.id = d.id_zamestnanec
JOIN oddelenie o
    ON z.id_oddelenie = o.id
JOIN spolocnost s
    ON o.id_spolocnost = s.id
WHERE s.nazov = 'Elbau Construction s.r.o.'
GROUP BY z.id, z.meno, z.priezvisko
HAVING SUM(EXTRACT(EPOCH FROM (d.odchod - d.prichod)) / 3600) > (
    SELECT AVG(priemer) FROM (
        SELECT SUM(EXTRACT(EPOCH FROM (d.odchod - d.prichod)) / 3600) AS priemer
        FROM zamestnanec z
        JOIN dochadzka d
            ON z.id = d.id_zamestnanec
        JOIN oddelenie o
            ON z.id_oddelenie = o.id
        JOIN spolocnost s
            ON o.id_spolocnost = s.id
        WHERE s.nazov = 'Elbau Construction s.r.o.'
        GROUP BY z.id
    ) poddotaz
);
COMMENT ON VIEW nadpriemerni_zamestnanci_elbau IS 'Zobraz vsetkych zamestnancov Elbau, s nadpriemernym poctom odpracovanych hodin.';

CREATE OR REPLACE FUNCTION aktualizuj_status_absencie()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
    UPDATE absencia
    SET status = NEW.status
    WHERE id_zamestnanec = (
              SELECT z.id
              FROM zamestnanec z
              JOIN oddelenie o
                   ON z.id_oddelenie = o.id
              JOIN spolocnost s
                   ON o.id_spolocnost = s.id
              WHERE z.meno = OLD.meno
                AND z.priezvisko = OLD.priezvisko
                AND s.nazov = 'Elbau Construction s.r.o.'
          )
      AND zaciatok = OLD.zaciatok
      AND koniec = OLD.koniec;
    RETURN NULL;
END
$$;


DROP TRIGGER IF EXISTS update_status ON zamestnanci_elbau_a_absencie;

CREATE TRIGGER update_status
    INSTEAD OF UPDATE ON zamestnanci_elbau_a_absencie
    FOR EACH ROW
        EXECUTE FUNCTION aktualizuj_status_absencie();


SELECT * FROM odpracovane_hodiny_vo_firme_mesacne('Elbau Construction s.r.o.', 2025, 3);
--CALL odstran_zamestnanca_z_projektu(2, 1);
/*UPDATE zamestnanci_elbau_a_absencie
SET status = 'Schválená'
WHERE meno = 'Jakub' AND priezvisko = 'Kachman' AND zaciatok = '2025-03-10 08:00:00';*/


















