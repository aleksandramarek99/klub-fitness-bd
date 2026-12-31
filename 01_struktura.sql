-- Projekt: Klub Fitness
-- Etap III - Implementacja bazy danych
-- 01_struktura.sql
CREATE TABLE Klient (
    klient_id INTEGER GENERATED ALWAYS AS IDENTITY,
    imie VARCHAR2(60 CHAR) NOT NULL,
    nazwisko VARCHAR2(60 CHAR) NOT NULL,
    telefon VARCHAR2(60 CHAR) NOT NULL,
    data_rejestracji DATE NOT NULL,
    status_konta VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Klient_PK PRIMARY KEY (klient_id)
);

CREATE TABLE Pracownik (
    id_pracownika INTEGER GENERATED ALWAYS AS IDENTITY,
    imie VARCHAR2(60 CHAR) NOT NULL,
    nazwisko VARCHAR2(60 CHAR) NOT NULL,
    telefon VARCHAR2(60 CHAR) NOT NULL,
    rola VARCHAR2(60 CHAR) NOT NULL,
    data_zatrudnienia DATE NOT NULL,
    CONSTRAINT Pracownik_PK PRIMARY KEY (id_pracownika)
);

CREATE TABLE Lokal (
    id_lokalu INTEGER GENERATED ALWAYS AS IDENTITY,
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    miasto VARCHAR2(60 CHAR) NOT NULL,
    godzina_otwarcia DATE NOT NULL,
    godzina_zamkniecia DATE NOT NULL,
    adres VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Lokal_PK PRIMARY KEY (id_lokalu)
);


CREATE TABLE Sala (
    id_sali INTEGER GENERATED ALWAYS AS IDENTITY,
    limit_miejsc INTEGER NOT NULL,
    Lokal_id_lokalu INTEGER NOT NULL,
    nazwa_sali VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Sala_PK PRIMARY KEY (id_sali),
    CONSTRAINT Sala_Lokal_FK FOREIGN KEY (Lokal_id_lokalu)
        REFERENCES Lokal (id_lokalu)
);


CREATE TABLE Sprzet (
    id_sprzetu INTEGER GENERATED ALWAYS AS IDENTITY,
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    stan_techniczny VARCHAR2(60 CHAR) NOT NULL,
    Lokal_id_lokalu INTEGER NOT NULL,
    CONSTRAINT Sprzet_PK PRIMARY KEY (id_sprzetu),
    CONSTRAINT Sprzet_Lokal_FK FOREIGN KEY (Lokal_id_lokalu)
        REFERENCES Lokal (id_lokalu)
);


CREATE TABLE Szablon_Zajec (
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    typ_zajec VARCHAR2(60 CHAR) NOT NULL,
    poziom_zajec VARCHAR2(60 CHAR) NOT NULL,
    rodzaj VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Szablon_Zajec_PK PRIMARY KEY (nazwa)
);


CREATE TABLE Zajecia (
    id_zajec INTEGER GENERATED ALWAYS AS IDENTITY,
    data_rozpoczecia DATE NOT NULL,
    data_zakonczenia DATE NOT NULL,
    limit_uczestnikow INTEGER NOT NULL,
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    cena NUMBER(10,2) NOT NULL,
    Sala_id_sali INTEGER NOT NULL,
    Pracownik_id_pracownika INTEGER NOT NULL,
    status VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Zajecia_PK PRIMARY KEY (id_zajec),
    CONSTRAINT Zajecia_Sala_FK FOREIGN KEY (Sala_id_sali)
        REFERENCES Sala (id_sali),
    CONSTRAINT Zajecia_Pracownik_FK FOREIGN KEY (Pracownik_id_pracownika)
        REFERENCES Pracownik (id_pracownika),
    CONSTRAINT Zajecia_Szablon_Zajec_FK FOREIGN KEY (nazwa)
        REFERENCES Szablon_Zajec (nazwa)
);


CREATE TABLE Kategoria_Karnetu_Biletu (
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    rodzaj VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Kategoria_Karnetu_Biletu_PK PRIMARY KEY (nazwa)
);


CREATE TABLE Typ_Karnetu_Biletu (
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    okres_dni INTEGER NOT NULL,
    limit_wejsc INTEGER,
    cena NUMBER(10,2) NOT NULL,
    CONSTRAINT Typ_Karnetu_Biletu_PK PRIMARY KEY (nazwa, okres_dni),
    CONSTRAINT Typ_Karnetu_Biletu_Kategoria_Karnetu_Biletu_FK
        FOREIGN KEY (nazwa)
        REFERENCES Kategoria_Karnetu_Biletu (nazwa)
);


CREATE TABLE Promocja (
    id_promocji INTEGER GENERATED ALWAYS AS IDENTITY,
    kod_rabatowy VARCHAR2(60 CHAR),
    procent_rabatu NUMBER(5,2) NOT NULL,
    data_od DATE NOT NULL,
    data_do DATE NOT NULL,
    nazwa VARCHAR2(60 CHAR) NOT NULL,
    typ_zajec_objety VARCHAR2(60 CHAR),
    CONSTRAINT Promocja_PK PRIMARY KEY (id_promocji)
);


CREATE TABLE Karnet_Bilet (
    id_karnetu_biletu INTEGER GENERATED ALWAYS AS IDENTITY,
    data_poczatku DATE NOT NULL,
    data_konca DATE NOT NULL,
    cena_zakupu NUMBER(10,2) NOT NULL,
    data_zakupu DATE NOT NULL,
    Klient_klient_id INTEGER,
    Promocja_id_promocji INTEGER,
    status VARCHAR2(60 CHAR) NOT NULL,
    Typ_Karnetu_Biletu_nazwa VARCHAR2(60 CHAR) NOT NULL,
    Typ_Karnetu_Biletu_okres_dni INTEGER NOT NULL,
    CONSTRAINT Karnet_Bilet_PK PRIMARY KEY (id_karnetu_biletu),
    CONSTRAINT Karnet_Bilet_Klient_FK FOREIGN KEY (Klient_klient_id)
        REFERENCES Klient (klient_id),
    CONSTRAINT Karnet_Bilet_Promocja_FK FOREIGN KEY (Promocja_id_promocji)
        REFERENCES Promocja (id_promocji),
    CONSTRAINT Karnet_Bilet_Typ_Karnetu_Biletu_FK
        FOREIGN KEY (Typ_Karnetu_Biletu_nazwa, Typ_Karnetu_Biletu_okres_dni)
        REFERENCES Typ_Karnetu_Biletu (nazwa, okres_dni)
);


CREATE TABLE Platnosc (
    id_platnosci INTEGER GENERATED ALWAYS AS IDENTITY,
    kwota NUMBER(10,2) NOT NULL,
    data_platnosci DATE NOT NULL,
    metoda_platnosci VARCHAR2(60 CHAR) NOT NULL,
    Karnet_Bilet_id_karnetu_biletu INTEGER NOT NULL,
    status_platnosci VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Platnosc_PK PRIMARY KEY (id_platnosci),
    CONSTRAINT Platnosc_Karnet_Bilet_FK
        FOREIGN KEY (Karnet_Bilet_id_karnetu_biletu)
        REFERENCES Karnet_Bilet (id_karnetu_biletu)
);


CREATE TABLE Wejscie (
    id_wejscia INTEGER GENERATED ALWAYS AS IDENTITY,
    data_wejscia DATE NOT NULL,
    data_wyjscia DATE,
    Karnet_Bilet_id_karnetu_biletu INTEGER NOT NULL,
    CONSTRAINT Wejscie_PK PRIMARY KEY (id_wejscia),
    CONSTRAINT Wejscie_Karnet_Bilet_FK
        FOREIGN KEY (Karnet_Bilet_id_karnetu_biletu)
        REFERENCES Karnet_Bilet (id_karnetu_biletu)
);


CREATE TABLE REZERWACJA (
    Klient_klient_id INTEGER NOT NULL,
    Zajecia_id_zajec INTEGER NOT NULL,
    data_rezerwacji DATE NOT NULL,
    status VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Relation_22_PK PRIMARY KEY (Klient_klient_id, Zajecia_id_zajec),
    CONSTRAINT Relation_22_Klient_FK FOREIGN KEY (Klient_klient_id)
        REFERENCES Klient (klient_id),
    CONSTRAINT Relation_22_Zajecia_FK FOREIGN KEY (Zajecia_id_zajec)
        REFERENCES Zajecia (id_zajec)
);


CREATE TABLE WYPOZYCZENIE (
    Klient_klient_id INTEGER NOT NULL,
    Sprzet_id_sprzetu INTEGER NOT NULL,
    data_wypozyczenia DATE NOT NULL,
    id_wypozyczenia INTEGER GENERATED ALWAYS AS IDENTITY,
    data_zwrotu DATE,
    status VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Relation_27_PK PRIMARY KEY (id_wypozyczenia),
    CONSTRAINT Relation_27_Klient_FK FOREIGN KEY (Klient_klient_id)
        REFERENCES Klient (klient_id),
    CONSTRAINT Relation_27_Sprzet_FK FOREIGN KEY (Sprzet_id_sprzetu)
        REFERENCES Sprzet (id_sprzetu)
);


CREATE TABLE Szablon_Planu (
    nazwa_planu VARCHAR2(60 CHAR) NOT NULL,
    link_filmu VARCHAR2(1000 CHAR),
    link_planu_zywieniowego VARCHAR2(1000 CHAR),
    CONSTRAINT Szablon_Planu_PK PRIMARY KEY (nazwa_planu)
);


CREATE TABLE Cwiczenie (
    nazwa_cwiczenia VARCHAR2(60 CHAR) NOT NULL,
    opis_wykonania VARCHAR2(1000 CHAR) NOT NULL,
    CONSTRAINT Cwiczenie_PK PRIMARY KEY (nazwa_cwiczenia)
);
E

CREATE TABLE Szablon_Cwiczenie (
    nazwa_cwiczenia VARCHAR2(60 CHAR) NOT NULL,
    Szablon_Planu_nazwa_planu VARCHAR2(60 CHAR) NOT NULL,
    CONSTRAINT Szablon_Cwiczenie_PK
        PRIMARY KEY (nazwa_cwiczenia, Szablon_Planu_nazwa_planu),
    CONSTRAINT Szablon_Cwiczenie_Cwiczenie_FK
        FOREIGN KEY (nazwa_cwiczenia)
        REFERENCES Cwiczenie (nazwa_cwiczenia),
    CONSTRAINT Szablon_Cwiczenie_Szablon_Planu_FK
        FOREIGN KEY (Szablon_Planu_nazwa_planu)
        REFERENCES Szablon_Planu (nazwa_planu)
);


CREATE TABLE Plan_Treningowy (
    id_planu INTEGER GENERATED ALWAYS AS IDENTITY,
    nazwa_planu VARCHAR2(60 CHAR) NOT NULL,
    data_utworzenia DATE NOT NULL,
    Klient_klient_id INTEGER NOT NULL,
    Pracownik_id_pracownika INTEGER NOT NULL,
    CONSTRAINT Plan_Treningowy_PK PRIMARY KEY (id_planu),
    CONSTRAINT Plan_Treningowy_Klient_FK FOREIGN KEY (Klient_klient_id)
        REFERENCES Klient (klient_id),
    CONSTRAINT Plan_Treningowy_Pracownik_FK FOREIGN KEY (Pracownik_id_pracownika)
        REFERENCES Pracownik (id_pracownika),
    CONSTRAINT Plan_Treningowy_Szablon_Planu_FK FOREIGN KEY (nazwa_planu)
        REFERENCES Szablon_Planu (nazwa_planu)
);


CREATE TABLE Publikacja (
    id_publikacji INTEGER GENERATED ALWAYS AS IDENTITY,
    platforma VARCHAR2(60 CHAR) NOT NULL,
    data_utworzenia DATE NOT NULL,
    data_publikacji DATE,
    liczba_wyswietlen INTEGER,
    data_planowana DATE,
    Pracownik_id_pracownika INTEGER NOT NULL,
    Promocja_id_promocji INTEGER,
    tresc VARCHAR2(1000 CHAR) NOT NULL,
    status VARCHAR2(60 CHAR) NOT NULL,
    link_multimediow VARCHAR2(1000 CHAR),
    CONSTRAINT Publikacja_PK PRIMARY KEY (id_publikacji),
    CONSTRAINT Publikacja_Pracownik_FK FOREIGN KEY (Pracownik_id_pracownika)
        REFERENCES Pracownik (id_pracownika),
    CONSTRAINT Publikacja_Promocja_FK FOREIGN KEY (Promocja_id_promocji)
        REFERENCES Promocja (id_promocji)
);