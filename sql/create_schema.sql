
drop table if exists absencia;
drop table if exists dochadzka;
drop table if exists zamestnanec_projekt;
drop table if exists projekt;
drop table if exists zamestnanec;
drop table if exists oddelenie;
drop table if exists spolocnost;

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
    pracovna_pozicia varchar(50) check (pracovna_pozicia in ('Riaditeľ', 'Manažér', 'Zamestnanec')),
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
    status varchar(50) check (status in ('Schválená', 'Neschválená', 'Požiadaná')),
    id_zamestnanec int not null,
    foreign key (id_zamestnanec) references zamestnanec(id)
);

