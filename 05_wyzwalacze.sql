CREATE OR REPLACE TRIGGER TRG_BILET_LIMIT
BEFORE INSERT OR UPDATE OF nazwa, limit_wejsc
ON Typ_Karnetu_Biletu
FOR EACH ROW
DECLARE
    v_rodzaj Kategoria_Karnetu_Biletu.rodzaj%TYPE;
BEGIN
    SELECT rodzaj
    INTO v_rodzaj
    FROM Kategoria_Karnetu_Biletu
    WHERE nazwa = :NEW.nazwa
    FOR UPDATE;

    IF v_rodzaj = 'Bilet'
       AND (:NEW.limit_wejsc IS NULL OR :NEW.limit_wejsc <> 1) THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Bilet jednorazowy musi posiadac limit jednego wejscia.'
        );
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Nie istnieje wskazana kategoria karnetu lub biletu.'
        );
END;
/

CREATE OR REPLACE TRIGGER TRG_KATEGORIA_RODZAJ
BEFORE UPDATE OF rodzaj
ON Kategoria_Karnetu_Biletu
FOR EACH ROW
DECLARE
    v_liczba INTEGER;
BEGIN
    IF :OLD.rodzaj <> :NEW.rodzaj
       AND :NEW.rodzaj = 'Bilet' THEN

        SELECT COUNT(*)
        INTO v_liczba
        FROM Typ_Karnetu_Biletu
        WHERE nazwa = :OLD.nazwa
        AND (limit_wejsc IS NULL OR limit_wejsc <> 1);

        IF v_liczba > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20003,
                'Nie mozna zmienic rodzaju na Bilet. Istnieja warianty z nieprawidlowym limitem wejsc.'
            );
        END IF;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_BLOKADA_LIMITU
BEFORE UPDATE OF limit_wejsc
ON Typ_Karnetu_Biletu
FOR EACH ROW
DECLARE
    v_liczba INTEGER;
BEGIN
    IF :OLD.limit_wejsc <> :NEW.limit_wejsc
       OR (:OLD.limit_wejsc IS NULL AND :NEW.limit_wejsc IS NOT NULL)
       OR (:OLD.limit_wejsc IS NOT NULL AND :NEW.limit_wejsc IS NULL) THEN

        SELECT COUNT(*)
        INTO v_liczba
        FROM Karnet_Bilet
        WHERE Typ_Karnetu_Biletu_nazwa = :OLD.nazwa
        AND Typ_Karnetu_Biletu_okres_dni = :OLD.okres_dni;

        IF v_liczba > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'Nie mozna zmienic limitu wejsc dla sprzedanego wariantu.'
            );
        END IF;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER TRG_KONTROLA_ZAKUPU
BEFORE INSERT OR UPDATE OF Klient_klient_id, Promocja_id_promocji,
    Typ_Karnetu_Biletu_nazwa, Typ_Karnetu_Biletu_okres_dni,
    data_zakupu, cena_zakupu
ON Karnet_Bilet
FOR EACH ROW
DECLARE
    v_rodzaj Kategoria_Karnetu_Biletu.rodzaj%TYPE;
    v_cena Typ_Karnetu_Biletu.cena%TYPE;
    v_rabat Promocja.procent_rabatu%TYPE := 0;
    v_typ Promocja.typ_zajec_objety%TYPE;
    v_data_od DATE;
    v_data_do DATE;
    v_cena_koncowa NUMBER(10,2);
BEGIN
    SELECT cena
    INTO v_cena
    FROM Typ_Karnetu_Biletu
    WHERE nazwa = :NEW.Typ_Karnetu_Biletu_nazwa
    AND okres_dni = :NEW.Typ_Karnetu_Biletu_okres_dni
    FOR UPDATE;

    SELECT rodzaj
    INTO v_rodzaj
    FROM Kategoria_Karnetu_Biletu
    WHERE nazwa = :NEW.Typ_Karnetu_Biletu_nazwa
    FOR UPDATE;

    IF v_rodzaj = 'Karnet'
       AND :NEW.Klient_klient_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Karnet musi byc przypisany do klienta.'
        );
    END IF;

    IF v_rodzaj = 'Bilet'
       AND :NEW.Promocja_id_promocji IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Nie mozna zastosowac promocji do biletu.'
        );
    END IF;

    IF INSERTING
       OR :NEW.Typ_Karnetu_Biletu_nazwa <> :OLD.Typ_Karnetu_Biletu_nazwa
       OR :NEW.Typ_Karnetu_Biletu_okres_dni <> :OLD.Typ_Karnetu_Biletu_okres_dni
       OR :NEW.data_zakupu <> :OLD.data_zakupu
       OR :NEW.Promocja_id_promocji <> :OLD.Promocja_id_promocji
       OR (:NEW.Promocja_id_promocji IS NULL
           AND :OLD.Promocja_id_promocji IS NOT NULL)
       OR (:NEW.Promocja_id_promocji IS NOT NULL
           AND :OLD.Promocja_id_promocji IS NULL) THEN

        IF :NEW.Promocja_id_promocji IS NOT NULL THEN
            SELECT procent_rabatu, typ_zajec_objety, data_od, data_do
            INTO v_rabat, v_typ, v_data_od, v_data_do
            FROM Promocja
            WHERE id_promocji = :NEW.Promocja_id_promocji
            FOR UPDATE;

            IF v_typ IS NOT NULL THEN
                RAISE_APPLICATION_ERROR(
                    -20007,
                    'Promocja na zajecia nie obejmuje karnetow.'
                );
            END IF;

            IF TRUNC(:NEW.data_zakupu) NOT BETWEEN
               TRUNC(v_data_od) AND TRUNC(v_data_do) THEN
                RAISE_APPLICATION_ERROR(
                    -20008,
                    'Promocja nie jest wazna w dniu zakupu.'
                );
            END IF;
        END IF;

        v_cena_koncowa := ROUND(v_cena * (1 - v_rabat / 100), 2);

        IF v_cena_koncowa <= 0 THEN
            RAISE_APPLICATION_ERROR(
                -20009,
                'Cena po rabacie musi byc dodatnia.'
            );
        END IF;

        IF :NEW.cena_zakupu <> v_cena_koncowa THEN
            RAISE_APPLICATION_ERROR(
                -20010,
                'Nieprawidlowa cena zakupu po uwzglednieniu rabatu.'
            );
        END IF;

    ELSIF :NEW.cena_zakupu <> :OLD.cena_zakupu THEN
        RAISE_APPLICATION_ERROR(
            -20011,
            'Nie mozna zmieniac historycznej ceny zakupu.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'Nie istnieje wskazany wariant, kategoria lub promocja.'
        );
END;
/


CREATE OR REPLACE TRIGGER TRG_KATEGORIA_ZAKUPY
BEFORE UPDATE OF rodzaj
ON Kategoria_Karnetu_Biletu
FOR EACH ROW
DECLARE
    v_liczba INTEGER;
BEGIN
    IF :OLD.rodzaj <> :NEW.rodzaj THEN

        SELECT COUNT(*)
        INTO v_liczba
        FROM Karnet_Bilet
        WHERE Typ_Karnetu_Biletu_nazwa = :OLD.nazwa
        AND (
            (:NEW.rodzaj = 'Karnet'
             AND Klient_klient_id IS NULL)
            OR
            (:NEW.rodzaj = 'Bilet'
             AND Promocja_id_promocji IS NOT NULL)
        );

        IF v_liczba > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20013,
                'Zmiana rodzaju produktu narusza istniejace zakupy.'
            );
        END IF;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER TRG_KONTROLA_ZAJEC
BEFORE INSERT OR UPDATE OF Pracownik_id_pracownika,
    Sala_id_sali, limit_uczestnikow, nazwa
ON Zajecia
FOR EACH ROW
DECLARE
    v_rola Pracownik.rola%TYPE;
    v_limit Sala.limit_miejsc%TYPE;
    v_rodzaj Szablon_Zajec.rodzaj%TYPE;
BEGIN
    SELECT limit_miejsc
    INTO v_limit
    FROM Sala
    WHERE id_sali = :NEW.Sala_id_sali
    FOR UPDATE;

    SELECT rola
    INTO v_rola
    FROM Pracownik
    WHERE id_pracownika = :NEW.Pracownik_id_pracownika
    FOR UPDATE;

    SELECT rodzaj
    INTO v_rodzaj
    FROM Szablon_Zajec
    WHERE nazwa = :NEW.nazwa
    FOR UPDATE;

    IF v_rola <> 'trener' THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'Zajecia moze prowadzic wylacznie trener.'
        );
    END IF;

    IF :NEW.limit_uczestnikow > v_limit THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'Limit uczestnikow przekracza pojemnosc sali.'
        );
    END IF;

    IF v_rodzaj = 'Personalne'
       AND :NEW.limit_uczestnikow <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20016,
            'Trening personalny musi miec dokladnie jedno miejsce.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20017,
            'Nie istnieje wskazana sala, pracownik lub szablon zajec.'
        );
END;
/


CREATE OR REPLACE TRIGGER TRG_SALA_LIMIT
BEFORE UPDATE OF limit_miejsc
ON Sala
FOR EACH ROW
DECLARE
    v_liczba INTEGER;
BEGIN
    IF :NEW.limit_miejsc < :OLD.limit_miejsc THEN

        SELECT COUNT(*)
        INTO v_liczba
        FROM Zajecia
        WHERE Sala_id_sali = :OLD.id_sali
        AND limit_uczestnikow > :NEW.limit_miejsc;

        IF v_liczba > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20018,
                'Nowy limit miejsc jest mniejszy od limitu istniejacych zajec.'
            );
        END IF;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER TRG_SZABLON_RODZAJ
BEFORE UPDATE OF rodzaj
ON Szablon_Zajec
FOR EACH ROW
DECLARE
    v_liczba INTEGER;
BEGIN
    IF :OLD.rodzaj <> :NEW.rodzaj
       AND :NEW.rodzaj = 'Personalne' THEN

        SELECT COUNT(*)
        INTO v_liczba
        FROM Zajecia
        WHERE nazwa = :OLD.nazwa
        AND limit_uczestnikow <> 1;

        IF v_liczba > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20019,
                'Istniejace zajecia nie spelniaja limitu treningu personalnego.'
            );
        END IF;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER TRG_PLAN_TRENINGOWY
BEFORE INSERT OR UPDATE OF Pracownik_id_pracownika, nazwa_planu
ON Plan_Treningowy
FOR EACH ROW
DECLARE
    v_rola Pracownik.rola%TYPE;
    v_nazwa Szablon_Planu.nazwa_planu%TYPE;
    v_liczba INTEGER;
BEGIN
    SELECT rola
    INTO v_rola
    FROM Pracownik
    WHERE id_pracownika = :NEW.Pracownik_id_pracownika
    FOR UPDATE;

    IF v_rola <> 'trener' THEN
        RAISE_APPLICATION_ERROR(
            -20020,
            'Autorem planu treningowego moze byc wylacznie trener.'
        );
    END IF;

    SELECT nazwa_planu
    INTO v_nazwa
    FROM Szablon_Planu
    WHERE nazwa_planu = :NEW.nazwa_planu
    FOR UPDATE;

    SELECT COUNT(*)
    INTO v_liczba
    FROM Szablon_Cwiczenie
    WHERE Szablon_Planu_nazwa_planu = :NEW.nazwa_planu;

    IF v_liczba = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'Szablon planu musi zawierac przynajmniej jedno cwiczenie.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20022,
            'Nie istnieje wskazany pracownik lub szablon planu.'
        );
END;
/


CREATE OR REPLACE TRIGGER TRG_AUTOR_PUBLIKACJI
BEFORE INSERT OR UPDATE OF Pracownik_id_pracownika
ON Publikacja
FOR EACH ROW
DECLARE
    v_rola Pracownik.rola%TYPE;
BEGIN
    SELECT rola
    INTO v_rola
    FROM Pracownik
    WHERE id_pracownika = :NEW.Pracownik_id_pracownika
    FOR UPDATE;

    IF v_rola <> 'specjalista ds. mediów społecznościowych' THEN
        RAISE_APPLICATION_ERROR(
            -20023,
            'Autorem publikacji musi byc specjalista ds. mediow spolecznosciowych.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20024,
            'Nie istnieje wskazany pracownik.'
        );
END;
/

CREATE OR REPLACE TRIGGER TRG_ZMIANA_ROLI
BEFORE UPDATE OF rola
ON Pracownik
FOR EACH ROW
DECLARE
    v_liczba INTEGER;
BEGIN
    IF :OLD.rola <> :NEW.rola THEN

        IF :NEW.rola <> 'trener' THEN

            SELECT COUNT(*)
            INTO v_liczba
            FROM Zajecia
            WHERE Pracownik_id_pracownika = :OLD.id_pracownika;

            IF v_liczba > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20025,
                    'Pracownik jest przypisany do zajec jako trener.'
                );
            END IF;

            SELECT COUNT(*)
            INTO v_liczba
            FROM Plan_Treningowy
            WHERE Pracownik_id_pracownika = :OLD.id_pracownika;

            IF v_liczba > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20026,
                    'Pracownik jest autorem planu treningowego.'
                );
            END IF;

        END IF;

        IF :NEW.rola <> 'specjalista ds. mediów społecznościowych' THEN

            SELECT COUNT(*)
            INTO v_liczba
            FROM Publikacja
            WHERE Pracownik_id_pracownika = :OLD.id_pracownika;

            IF v_liczba > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20027,
                    'Pracownik jest autorem istniejacej publikacji.'
                );
            END IF;

        END IF;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER TRG_ZAKRES_PROMOCJI
BEFORE INSERT OR UPDATE OF typ_zajec_objety
ON Promocja
FOR EACH ROW
DECLARE
    v_liczba INTEGER := 0;
BEGIN
    IF :NEW.typ_zajec_objety IS NOT NULL THEN

        IF UPDATING THEN
            SELECT COUNT(*)
            INTO v_liczba
            FROM Karnet_Bilet
            WHERE Promocja_id_promocji = :OLD.id_promocji;

            IF v_liczba > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20028,
                    'Promocja zostala juz wykorzystana przy zakupie karnetu.'
                );
            END IF;
        END IF;

        v_liczba := 0;

        FOR rekord IN (
            SELECT nazwa
            FROM Szablon_Zajec
            WHERE typ_zajec = :NEW.typ_zajec_objety
            ORDER BY nazwa
            FOR UPDATE
        ) LOOP
            v_liczba := v_liczba + 1;
        END LOOP;

        IF v_liczba = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20029,
                'Wskazany typ zajec nie istnieje w szablonach.'
            );
        END IF;

    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_SZABLON_BLOKADA
BEFORE DELETE OR UPDATE OF typ_zajec
ON Szablon_Zajec
BEGIN
    FOR rekord IN (
        SELECT nazwa
        FROM Szablon_Zajec
        ORDER BY nazwa
        FOR UPDATE
    ) LOOP
        NULL;
    END LOOP;
END;
/

CREATE OR REPLACE TRIGGER TRG_OCHRONA_TYPU_ZAJEC
AFTER DELETE OR UPDATE OF typ_zajec
ON Szablon_Zajec
DECLARE
    v_liczba INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_liczba
    FROM Promocja p
    WHERE p.typ_zajec_objety IS NOT NULL
    AND NOT EXISTS (
        SELECT 1
        FROM Szablon_Zajec s
        WHERE s.typ_zajec = p.typ_zajec_objety
    );

    IF v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20030,
            'Nie mozna usunac ostatniego szablonu typu wykorzystywanego przez promocje.'
        );
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_PLAN_BLOKADA
BEFORE INSERT OR DELETE OR UPDATE
ON Szablon_Cwiczenie
FOR EACH ROW
BEGIN
    FOR rekord IN (
        SELECT nazwa_planu
        FROM Szablon_Planu
        WHERE nazwa_planu = :OLD.Szablon_Planu_nazwa_planu
        OR nazwa_planu = :NEW.Szablon_Planu_nazwa_planu
        ORDER BY nazwa_planu
        FOR UPDATE
    ) LOOP
        NULL;
    END LOOP;
END;
/

CREATE OR REPLACE TRIGGER TRG_OCHRONA_CWICZEN
AFTER DELETE OR UPDATE
ON Szablon_Cwiczenie
DECLARE
    v_liczba INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_liczba
    FROM Plan_Treningowy p
    WHERE NOT EXISTS (
        SELECT 1
        FROM Szablon_Cwiczenie sc
        WHERE sc.Szablon_Planu_nazwa_planu = p.nazwa_planu
    );

    IF v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'Nie mozna usunac ostatniego cwiczenia z przypisanego planu.'
        );
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_KWOTA_PLATNOSCI
BEFORE UPDATE OF kwota
ON Platnosc
FOR EACH ROW
BEGIN
    IF :OLD.kwota <> :NEW.kwota THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'Nie mozna zmieniac pierwotnej kwoty platnosci.'
        );
    END IF;
END;
/