CREATE OR REPLACE PROCEDURE PR_ZAKUP_PRODUKTU (
    p_nazwa IN Typ_Karnetu_Biletu.nazwa%TYPE,
    p_okres_dni IN Typ_Karnetu_Biletu.okres_dni%TYPE,
    p_klient_id IN Klient.klient_id%TYPE,
    p_promocja_id IN Promocja.id_promocji%TYPE,
    p_kod_rabatowy IN Promocja.kod_rabatowy%TYPE,
    p_data_poczatku IN DATE,
    p_kwota IN Platnosc.kwota%TYPE,
    p_metoda_platnosci IN Platnosc.metoda_platnosci%TYPE,
    p_id_zakupu OUT Karnet_Bilet.id_karnetu_biletu%TYPE
)
AS
    v_cena Typ_Karnetu_Biletu.cena%TYPE;
    v_rodzaj Kategoria_Karnetu_Biletu.rodzaj%TYPE;
    v_rabat Promocja.procent_rabatu%TYPE := 0;
    v_kod Promocja.kod_rabatowy%TYPE;
    v_typ_zajec Promocja.typ_zajec_objety%TYPE;
    v_data_od DATE;
    v_data_do DATE;
    v_data_zakupu DATE;
    v_data_konca DATE;
    v_cena_koncowa NUMBER(10,2);
    v_status Karnet_Bilet.status%TYPE;
BEGIN
    SAVEPOINT sp_zakup_produktu;

    SELECT cena
    INTO v_cena
    FROM Typ_Karnetu_Biletu
    WHERE nazwa = p_nazwa
    AND okres_dni = p_okres_dni
    FOR UPDATE;

    SELECT rodzaj
    INTO v_rodzaj
    FROM Kategoria_Karnetu_Biletu
    WHERE nazwa = p_nazwa
    FOR UPDATE;

    IF v_rodzaj = 'Karnet' AND p_klient_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20101,
            'Zakup karnetu wymaga wskazania klienta.'
        );
    END IF;

    IF v_rodzaj = 'Bilet'
       AND p_promocja_id IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20102,
            'Bilet jednorazowy nie moze byc objety promocja.'
        );
    END IF;

    IF p_kwota IS NULL OR p_kwota <= 0
       OR p_kwota <> ROUND(p_kwota, 2) THEN
        RAISE_APPLICATION_ERROR(
            -20103,
            'Kwota wplaty musi byc dodatnia i miec najwyzej dwa miejsca po przecinku.'
        );
    END IF;

    IF p_promocja_id IS NULL
       AND p_kod_rabatowy IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20104,
            'Nie wskazano promocji dla podanego kodu.'
        );
    END IF;

    IF p_promocja_id IS NOT NULL THEN

        SELECT procent_rabatu, kod_rabatowy,
               typ_zajec_objety, data_od, data_do
        INTO v_rabat, v_kod, v_typ_zajec, v_data_od, v_data_do
        FROM Promocja
        WHERE id_promocji = p_promocja_id
        FOR UPDATE;

        IF v_typ_zajec IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(
                -20105,
                'Promocja dotyczy wylacznie zajec.'
            );
        END IF;

        IF v_kod IS NOT NULL
           AND (p_kod_rabatowy IS NULL
                OR p_kod_rabatowy <> v_kod) THEN
            RAISE_APPLICATION_ERROR(
                -20106,
                'Nieprawidlowy lub brakujacy kod rabatowy.'
            );
        END IF;

        IF v_kod IS NULL AND p_kod_rabatowy IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(
                -20107,
                'Wybrana promocja nie posiada kodu rabatowego.'
            );
        END IF;

    END IF;

    v_data_zakupu := SYSDATE;

    IF p_promocja_id IS NOT NULL THEN
        IF TRUNC(v_data_zakupu) NOT BETWEEN
           TRUNC(v_data_od) AND TRUNC(v_data_do) THEN
            RAISE_APPLICATION_ERROR(
                -20108,
                'Promocja nie jest wazna w dniu zakupu.'
            );
        END IF;
    END IF;

    v_cena_koncowa := ROUND(v_cena * (1 - v_rabat / 100), 2);

    IF v_cena_koncowa <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20109,
            'Cena koncowa produktu musi byc dodatnia.'
        );
    END IF;

    IF p_kwota > v_cena_koncowa THEN
        RAISE_APPLICATION_ERROR(
            -20110,
            'Kwota wplaty przekracza naleznosc.'
        );
    END IF;

    IF v_rodzaj = 'Bilet' AND p_kwota < v_cena_koncowa THEN
        RAISE_APPLICATION_ERROR(
            -20111,
            'Bilet wymaga oplacenia pelnej naleznosci.'
        );
    END IF;

    IF p_data_poczatku IS NULL
       OR TRUNC(p_data_poczatku) < TRUNC(v_data_zakupu) THEN
        RAISE_APPLICATION_ERROR(
            -20112,
            'Nieprawidlowa data rozpoczecia waznosci.'
        );
    END IF;

    v_data_konca := TRUNC(p_data_poczatku)
                    + p_okres_dni - 1 / 86400;

    IF p_kwota < v_cena_koncowa THEN
        v_status := 'oczekujący na dopłatę';
    ELSIF TRUNC(p_data_poczatku) > TRUNC(v_data_zakupu) THEN
        v_status := 'oczekujący na aktywację';
    ELSE
        v_status := 'aktywny';
    END IF;

    INSERT INTO Karnet_Bilet (
        data_poczatku,
        data_konca,
        cena_zakupu,
        data_zakupu,
        Klient_klient_id,
        Promocja_id_promocji,
        status,
        Typ_Karnetu_Biletu_nazwa,
        Typ_Karnetu_Biletu_okres_dni
    )
    VALUES (
        TRUNC(p_data_poczatku),
        v_data_konca,
        v_cena_koncowa,
        v_data_zakupu,
        p_klient_id,
        p_promocja_id,
        v_status,
        p_nazwa,
        p_okres_dni
    )
    RETURNING id_karnetu_biletu INTO p_id_zakupu;

    INSERT INTO Platnosc (
        kwota,
        data_platnosci,
        metoda_platnosci,
        Karnet_Bilet_id_karnetu_biletu,
        status_platnosci
    )
    VALUES (
        p_kwota,
        v_data_zakupu,
        p_metoda_platnosci,
        p_id_zakupu,
        'potwierdzona'
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_zakup_produktu;
        RAISE_APPLICATION_ERROR(
            -20113,
            'Nie istnieje wskazany wariant, kategoria lub promocja.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_zakup_produktu;
        RAISE;
END;
/


CREATE OR REPLACE PROCEDURE PR_WPLATA (
    p_id_zakupu IN INTEGER,
    p_kwota IN NUMBER,
    p_metoda IN VARCHAR2,
    p_suma_zwrotow IN NUMBER,
    p_pozostalo OUT NUMBER
)
AS
    v_cena NUMBER(10,2);
    v_suma NUMBER;
    v_saldo NUMBER;
    v_data_od DATE;
    v_data_do DATE;
    v_status Karnet_Bilet.status%TYPE;
    v_pelne_zwroty NUMBER;
    v_czesciowe NUMBER;
    v_liczba_czesciowych INTEGER;
BEGIN
    SAVEPOINT sp_wplata;

    SELECT cena_zakupu, data_poczatku, data_konca, status
    INTO v_cena, v_data_od, v_data_do, v_status
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = p_id_zakupu
    FOR UPDATE;

    IF v_status IN ('anulowany', 'wykorzystany', 'wygasły')
       OR SYSDATE > v_data_do THEN
        RAISE_APPLICATION_ERROR(
            -20201, 'Produkt nie przyjmuje kolejnych wplat.'
        );
    END IF;

    IF p_kwota IS NULL OR p_kwota <= 0
       OR p_kwota <> ROUND(p_kwota, 2) THEN
        RAISE_APPLICATION_ERROR(
            -20202, 'Nieprawidlowa kwota wplaty.'
        );
    END IF;

    SELECT NVL(SUM(kwota), 0),
           NVL(SUM(CASE WHEN status_platnosci = 'całkowicie zwrócona'
                        THEN kwota ELSE 0 END), 0),
           NVL(SUM(CASE WHEN status_platnosci = 'częściowo zwrócona'
                        THEN kwota ELSE 0 END), 0),
           COUNT(CASE WHEN status_platnosci = 'częściowo zwrócona'
                      THEN 1 END)
    INTO v_suma, v_pelne_zwroty, v_czesciowe, v_liczba_czesciowych
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = p_id_zakupu
    AND status_platnosci IN (
        'potwierdzona',
        'częściowo zwrócona',
        'całkowicie zwrócona'
    );

    IF p_suma_zwrotow IS NULL
       OR p_suma_zwrotow <> ROUND(p_suma_zwrotow, 2)
       OR p_suma_zwrotow < v_pelne_zwroty
       OR (v_liczba_czesciowych = 0
           AND p_suma_zwrotow <> v_pelne_zwroty)
       OR (v_liczba_czesciowych > 0
           AND (p_suma_zwrotow <= v_pelne_zwroty
                OR p_suma_zwrotow >= v_pelne_zwroty + v_czesciowe)) THEN
        RAISE_APPLICATION_ERROR(
            -20203, 'Niespojna suma zwrotow.'
        );
    END IF;

    v_saldo := v_suma - p_suma_zwrotow;

    IF p_kwota > v_cena - v_saldo THEN
        RAISE_APPLICATION_ERROR(
            -20204, 'Wplata przekracza pozostala naleznosc.'
        );
    END IF;

    INSERT INTO Platnosc (
        kwota, data_platnosci, metoda_platnosci,
        Karnet_Bilet_id_karnetu_biletu, status_platnosci
    )
    VALUES (
        p_kwota, SYSDATE, p_metoda,
        p_id_zakupu, 'potwierdzona'
    );

    p_pozostalo := v_cena - v_saldo - p_kwota;

    IF p_pozostalo = 0 THEN
        IF SYSDATE < v_data_od THEN
            v_status := 'oczekujący na aktywację';
        ELSE
            v_status := 'aktywny';
        END IF;
    ELSIF p_suma_zwrotow > 0 THEN
        v_status := 'zablokowany';
    ELSE
        v_status := 'oczekujący na dopłatę';
    END IF;

    UPDATE Karnet_Bilet
    SET status = v_status
    WHERE id_karnetu_biletu = p_id_zakupu;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_wplata;
        RAISE_APPLICATION_ERROR(-20205, 'Zakup nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_wplata;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_ZWROT_PLATNOSCI (
    p_id_platnosci IN INTEGER,
    p_zwrot_wplaty IN NUMBER,
    p_suma_zwrotow IN NUMBER
)
AS
    v_id_zakupu INTEGER;
    v_kwota NUMBER;
    v_cena NUMBER;
    v_suma NUMBER;
    v_saldo NUMBER;
    v_pelne NUMBER;
    v_czesciowe NUMBER;
    v_liczba INTEGER;
    v_status_platnosci Platnosc.status_platnosci%TYPE;
    v_status_produktu Karnet_Bilet.status%TYPE;
    v_data_od DATE;
    v_data_do DATE;
BEGIN
    SAVEPOINT sp_zwrot_platnosci;

    SELECT Karnet_Bilet_id_karnetu_biletu
    INTO v_id_zakupu
    FROM Platnosc
    WHERE id_platnosci = p_id_platnosci;

    SELECT cena_zakupu, status, data_poczatku, data_konca
    INTO v_cena, v_status_produktu, v_data_od, v_data_do
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_id_zakupu
    FOR UPDATE;

    SELECT kwota, status_platnosci
    INTO v_kwota, v_status_platnosci
    FROM Platnosc
    WHERE id_platnosci = p_id_platnosci
    AND Karnet_Bilet_id_karnetu_biletu = v_id_zakupu
    FOR UPDATE;

    IF v_status_platnosci NOT IN (
        'potwierdzona', 'częściowo zwrócona'
    ) THEN
        RAISE_APPLICATION_ERROR(
            -20206, 'Platnosc nie kwalifikuje sie do zwrotu.'
        );
    END IF;

    IF p_zwrot_wplaty IS NULL
       OR p_zwrot_wplaty <= 0
       OR p_zwrot_wplaty > v_kwota
       OR p_zwrot_wplaty <> ROUND(p_zwrot_wplaty, 2) THEN
        RAISE_APPLICATION_ERROR(
            -20207, 'Nieprawidlowa kwota zwrotu.'
        );
    END IF;

    IF p_zwrot_wplaty = v_kwota THEN
        v_status_platnosci := 'całkowicie zwrócona';
    ELSE
        v_status_platnosci := 'częściowo zwrócona';
    END IF;

    UPDATE Platnosc
    SET status_platnosci = v_status_platnosci
    WHERE id_platnosci = p_id_platnosci;

    SELECT NVL(SUM(kwota), 0)
    INTO v_suma
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = v_id_zakupu
    AND status_platnosci IN (
        'potwierdzona',
        'częściowo zwrócona',
        'całkowicie zwrócona'
    );

    SELECT NVL(SUM(CASE WHEN status_platnosci = 'całkowicie zwrócona'
                        THEN kwota ELSE 0 END), 0),
           NVL(SUM(CASE WHEN status_platnosci = 'częściowo zwrócona'
                        THEN kwota ELSE 0 END), 0),
           COUNT(CASE WHEN status_platnosci = 'częściowo zwrócona'
                      THEN 1 END)
    INTO v_pelne, v_czesciowe, v_liczba
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = v_id_zakupu
    AND id_platnosci <> p_id_platnosci;

    IF p_suma_zwrotow IS NULL
       OR p_suma_zwrotow <> ROUND(p_suma_zwrotow, 2)
       OR p_suma_zwrotow > v_suma
       OR (v_liczba = 0
           AND p_suma_zwrotow <> v_pelne + p_zwrot_wplaty)
       OR (v_liczba > 0
           AND (p_suma_zwrotow <= v_pelne + p_zwrot_wplaty
                OR p_suma_zwrotow >= v_pelne + p_zwrot_wplaty + v_czesciowe)) THEN
        RAISE_APPLICATION_ERROR(
            -20208, 'Niespojna suma zrealizowanych zwrotow.'
        );
    END IF;

    v_saldo := v_suma - p_suma_zwrotow;

    IF v_saldo = 0 THEN
        v_status_produktu := 'anulowany';
    ELSIF v_status_produktu IN ('wykorzystany', 'anulowany') THEN
        NULL;
    ELSIF SYSDATE > v_data_do THEN
        v_status_produktu := 'wygasły';
    ELSIF v_saldo < v_cena THEN
        v_status_produktu := 'zablokowany';
    ELSIF SYSDATE < v_data_od THEN
        v_status_produktu := 'oczekujący na aktywację';
    ELSE
        v_status_produktu := 'aktywny';
    END IF;

    UPDATE Karnet_Bilet
    SET status = v_status_produktu
    WHERE id_karnetu_biletu = v_id_zakupu;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_zwrot_platnosci;
        RAISE_APPLICATION_ERROR(-20209, 'Platnosc lub zakup nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_zwrot_platnosci;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_AKTUALIZUJ_STATUSY
AS
BEGIN
    SAVEPOINT sp_statusy;

    UPDATE Karnet_Bilet
    SET status = 'aktywny'
    WHERE status = 'oczekujący na aktywację'
    AND SYSDATE BETWEEN data_poczatku AND data_konca;

    UPDATE Karnet_Bilet
    SET status = 'wygasły'
    WHERE data_konca < SYSDATE
    AND status IN (
        'aktywny',
        'oczekujący na aktywację',
        'oczekujący na dopłatę',
        'zablokowany'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_statusy;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_WEJSCIE (
    p_id_zakupu IN INTEGER,
    p_id_wejscia OUT INTEGER
)
AS
    v_status Karnet_Bilet.status%TYPE;
    v_data_od DATE;
    v_data_do DATE;
    v_nazwa Typ_Karnetu_Biletu.nazwa%TYPE;
    v_okres INTEGER;
    v_limit INTEGER;
    v_liczba INTEGER;
    v_rodzaj Kategoria_Karnetu_Biletu.rodzaj%TYPE;
    v_teraz DATE;
BEGIN
    SAVEPOINT sp_wejscie;

    SELECT status, data_poczatku, data_konca,
           Typ_Karnetu_Biletu_nazwa, Typ_Karnetu_Biletu_okres_dni
    INTO v_status, v_data_od, v_data_do, v_nazwa, v_okres
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = p_id_zakupu
    FOR UPDATE;

    SELECT t.limit_wejsc, k.rodzaj
    INTO v_limit, v_rodzaj
    FROM Typ_Karnetu_Biletu t
    JOIN Kategoria_Karnetu_Biletu k ON t.nazwa = k.nazwa
    WHERE t.nazwa = v_nazwa
    AND t.okres_dni = v_okres;

    v_teraz := SYSDATE;

    IF v_teraz NOT BETWEEN v_data_od AND v_data_do THEN
        RAISE_APPLICATION_ERROR(
            -20210, 'Produkt znajduje sie poza okresem waznosci.'
        );
    END IF;

    IF v_status = 'oczekujący na aktywację' THEN
        UPDATE Karnet_Bilet
        SET status = 'aktywny'
        WHERE id_karnetu_biletu = p_id_zakupu;

        v_status := 'aktywny';
    END IF;

    IF v_status <> 'aktywny' THEN
        RAISE_APPLICATION_ERROR(
            -20211, 'Produkt nie jest aktywny.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_liczba
    FROM Wejscie
    WHERE Karnet_Bilet_id_karnetu_biletu = p_id_zakupu;

    IF v_limit IS NOT NULL AND v_liczba >= v_limit THEN
        RAISE_APPLICATION_ERROR(
            -20212, 'Wyczerpano limit wejsc.'
        );
    END IF;

    IF v_rodzaj = 'Bilet' AND v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20213, 'Bilet zostal juz wykorzystany.'
        );
    END IF;

    INSERT INTO Wejscie (
        data_wejscia, data_wyjscia,
        Karnet_Bilet_id_karnetu_biletu
    )
    VALUES (
        v_teraz, NULL, p_id_zakupu
    )
    RETURNING id_wejscia INTO p_id_wejscia;

    IF v_rodzaj = 'Bilet'
       OR (v_limit IS NOT NULL AND v_liczba + 1 >= v_limit) THEN

        UPDATE Karnet_Bilet
        SET status = 'wykorzystany'
        WHERE id_karnetu_biletu = p_id_zakupu;

    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_wejscie;
        RAISE_APPLICATION_ERROR(-20214, 'Produkt nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_wejscie;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_WYJSCIE (
    p_id_wejscia IN INTEGER
)
AS
    v_data_wyjscia DATE;
BEGIN
    SAVEPOINT sp_wyjscie;

    SELECT data_wyjscia
    INTO v_data_wyjscia
    FROM Wejscie
    WHERE id_wejscia = p_id_wejscia
    FOR UPDATE;

    IF v_data_wyjscia IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20215, 'Wizyta zostala juz zakonczona.'
        );
    END IF;

    UPDATE Wejscie
    SET data_wyjscia = SYSDATE
    WHERE id_wejscia = p_id_wejscia;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_wyjscie;
        RAISE_APPLICATION_ERROR(-20216, 'Wejscie nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_wyjscie;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_WYPOZYCZENIE (
    p_id_klienta IN INTEGER,
    p_id_sprzetu IN INTEGER,
    p_id_wypozyczenia OUT INTEGER
)
AS
    v_stan Sprzet.stan_techniczny%TYPE;
    v_liczba INTEGER;
BEGIN
    SAVEPOINT sp_wypozyczenie;

    SELECT stan_techniczny
    INTO v_stan
    FROM Sprzet
    WHERE id_sprzetu = p_id_sprzetu
    FOR UPDATE;

    IF LOWER(TRIM(v_stan)) <> 'sprawny'
       OR TRIM(v_stan) IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20217, 'Stan techniczny nie pozwala na wypozyczenie.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_liczba
    FROM WYPOZYCZENIE
    WHERE Sprzet_id_sprzetu = p_id_sprzetu
    AND status = 'aktywne';

    IF v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20218, 'Sprzet jest juz wypozyczony.'
        );
    END IF;

    INSERT INTO WYPOZYCZENIE (
        Klient_klient_id, Sprzet_id_sprzetu,
        data_wypozyczenia, data_zwrotu, status
    )
    VALUES (
        p_id_klienta, p_id_sprzetu,
        SYSDATE, NULL, 'aktywne'
    )
    RETURNING id_wypozyczenia INTO p_id_wypozyczenia;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_wypozyczenie;
        RAISE_APPLICATION_ERROR(-20219, 'Sprzet nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_wypozyczenie;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_ZWROT_SPRZETU (
    p_id_wypozyczenia IN INTEGER
)
AS
    v_id_sprzetu INTEGER;
    v_sprzet INTEGER;
    v_status WYPOZYCZENIE.status%TYPE;
BEGIN
    SAVEPOINT sp_zwrot_sprzetu;

    SELECT Sprzet_id_sprzetu
    INTO v_id_sprzetu
    FROM WYPOZYCZENIE
    WHERE id_wypozyczenia = p_id_wypozyczenia;

    SELECT id_sprzetu
    INTO v_sprzet
    FROM Sprzet
    WHERE id_sprzetu = v_id_sprzetu
    FOR UPDATE;

    SELECT status
    INTO v_status
    FROM WYPOZYCZENIE
    WHERE id_wypozyczenia = p_id_wypozyczenia
    AND Sprzet_id_sprzetu = v_id_sprzetu
    FOR UPDATE;

    IF v_status <> 'aktywne' THEN
        RAISE_APPLICATION_ERROR(
            -20220, 'Sprzet zostal juz zwrocony.'
        );
    END IF;

    UPDATE WYPOZYCZENIE
    SET data_zwrotu = SYSDATE,
        status = 'zakończone'
    WHERE id_wypozyczenia = p_id_wypozyczenia;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_zwrot_sprzetu;
        RAISE_APPLICATION_ERROR(-20221, 'Wypozyczenie nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_zwrot_sprzetu;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_PROMOCJA (
    p_id_promocji IN OUT INTEGER,
    p_nazwa IN VARCHAR2,
    p_kod IN VARCHAR2,
    p_rabat IN NUMBER,
    p_data_od IN DATE,
    p_data_do IN DATE,
    p_zakres IN VARCHAR2,
    p_typ_zajec IN VARCHAR2
)
AS
    v_id INTEGER;
BEGIN
    SAVEPOINT sp_promocja;

    IF p_zakres IS NULL
       OR p_zakres NOT IN ('KARNETY', 'ZAJECIA') THEN
        RAISE_APPLICATION_ERROR(
            -20222, 'Nalezy jawnie wskazac zakres promocji.'
        );
    END IF;

    IF p_zakres = 'KARNETY'
       AND p_typ_zajec IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20223, 'Promocja na karnety nie moze wskazywac typu zajec.'
        );
    END IF;

    IF p_zakres = 'ZAJECIA'
       AND TRIM(p_typ_zajec) IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20224, 'Nalezy wskazac typ zajec.'
        );
    END IF;

    IF p_id_promocji IS NULL THEN

        INSERT INTO Promocja (
            nazwa, kod_rabatowy, procent_rabatu,
            data_od, data_do, typ_zajec_objety
        )
        VALUES (
            p_nazwa, p_kod, p_rabat,
            p_data_od, p_data_do, p_typ_zajec
        )
        RETURNING id_promocji INTO p_id_promocji;

    ELSE

        SELECT id_promocji
        INTO v_id
        FROM Promocja
        WHERE id_promocji = p_id_promocji
        FOR UPDATE;

        UPDATE Promocja
        SET nazwa = p_nazwa,
            kod_rabatowy = p_kod,
            procent_rabatu = p_rabat,
            data_od = p_data_od,
            data_do = p_data_do,
            typ_zajec_objety = p_typ_zajec
        WHERE id_promocji = p_id_promocji;

    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_promocja;
        RAISE_APPLICATION_ERROR(-20225, 'Promocja nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_promocja;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_CWICZENIE_PLANU (
    p_nazwa_planu IN VARCHAR2,
    p_nazwa_cwiczenia IN VARCHAR2,
    p_operacja IN VARCHAR2
)
AS
    v_plan Szablon_Planu.nazwa_planu%TYPE;
BEGIN
    SAVEPOINT sp_cwiczenie;

    SELECT nazwa_planu
    INTO v_plan
    FROM Szablon_Planu
    WHERE nazwa_planu = p_nazwa_planu
    FOR UPDATE;

    IF p_operacja = 'DODAJ' THEN

        INSERT INTO Szablon_Cwiczenie (
            nazwa_cwiczenia, Szablon_Planu_nazwa_planu
        )
        VALUES (
            p_nazwa_cwiczenia, p_nazwa_planu
        );

    ELSIF p_operacja = 'USUN' THEN

        DELETE FROM Szablon_Cwiczenie
        WHERE nazwa_cwiczenia = p_nazwa_cwiczenia
        AND Szablon_Planu_nazwa_planu = p_nazwa_planu;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20226, 'Cwiczenie nie nalezy do szablonu.'
            );
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(
            -20227, 'Dozwolone operacje to DODAJ lub USUN.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_cwiczenie;
        RAISE_APPLICATION_ERROR(-20228, 'Szablon planu nie istnieje.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_cwiczenie;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_PRZYDZIEL_PLAN (
    p_id_klienta IN INTEGER,
    p_id_trenera IN INTEGER,
    p_nazwa_planu IN VARCHAR2,
    p_id_planu OUT INTEGER
)
AS
BEGIN
    SAVEPOINT sp_przydziel_plan;

    INSERT INTO Plan_Treningowy (
        nazwa_planu, data_utworzenia,
        Klient_klient_id, Pracownik_id_pracownika
    )
    VALUES (
        p_nazwa_planu, SYSDATE,
        p_id_klienta, p_id_trenera
    )
    RETURNING id_planu INTO p_id_planu;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_przydziel_plan;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_SPRAWDZ_KARNET (
    p_id_klienta IN INTEGER,
    p_id_karnetu IN INTEGER,
    p_termin IN DATE
)
AS
    v_status Karnet_Bilet.status%TYPE;
    v_data_od DATE;
    v_data_do DATE;
    v_nazwa Typ_Karnetu_Biletu.nazwa%TYPE;
    v_okres INTEGER;
    v_limit INTEGER;
    v_liczba INTEGER;
    v_rodzaj Kategoria_Karnetu_Biletu.rodzaj%TYPE;
BEGIN
    SELECT status, data_poczatku, data_konca,
           Typ_Karnetu_Biletu_nazwa, Typ_Karnetu_Biletu_okres_dni
    INTO v_status, v_data_od, v_data_do, v_nazwa, v_okres
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = p_id_karnetu
    AND Klient_klient_id = p_id_klienta
    FOR UPDATE;

    SELECT t.limit_wejsc, k.rodzaj
    INTO v_limit, v_rodzaj
    FROM Typ_Karnetu_Biletu t
    JOIN Kategoria_Karnetu_Biletu k ON t.nazwa = k.nazwa
    WHERE t.nazwa = v_nazwa
    AND t.okres_dni = v_okres;

    IF v_rodzaj <> 'Karnet' THEN
        RAISE_APPLICATION_ERROR(
            -20229, 'Bilet nie uprawnia do zajec grupowych.'
        );
    END IF;

    IF v_status = 'oczekujący na aktywację'
       AND SYSDATE BETWEEN v_data_od AND v_data_do THEN
        UPDATE Karnet_Bilet
        SET status = 'aktywny'
        WHERE id_karnetu_biletu = p_id_karnetu;

        v_status := 'aktywny';
    END IF;

    IF v_status <> 'aktywny'
       OR SYSDATE NOT BETWEEN v_data_od AND v_data_do THEN
        RAISE_APPLICATION_ERROR(
            -20230, 'Karnet nie jest aktywny.'
        );
    END IF;

    IF p_termin IS NULL
       OR p_termin NOT BETWEEN v_data_od AND v_data_do THEN
        RAISE_APPLICATION_ERROR(
            -20231, 'Karnet nie jest wazny w terminie zajec.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_liczba
    FROM Wejscie
    WHERE Karnet_Bilet_id_karnetu_biletu = p_id_karnetu;

    IF v_limit IS NOT NULL AND v_liczba >= v_limit THEN
        RAISE_APPLICATION_ERROR(
            -20232, 'Wyczerpany limit wejsc karnetu.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20233, 'Klient nie posiada wskazanego karnetu.'
        );
END;
/

CREATE OR REPLACE PROCEDURE PR_SPRAWDZ_KOLIZJE (
    p_id_zajec IN INTEGER,
    p_id_sali IN INTEGER,
    p_id_trenera IN INTEGER,
    p_od IN DATE,
    p_do IN DATE,
    p_sprawdz_sale IN INTEGER
)
AS
    v_id INTEGER;
    v_liczba INTEGER;
BEGIN
    IF p_od IS NULL OR p_do IS NULL OR p_do <= p_od THEN
        RAISE_APPLICATION_ERROR(
            -20234, 'Nieprawidlowy przedzial czasu.'
        );
    END IF;

    SELECT id_sali
    INTO v_id
    FROM Sala
    WHERE id_sali = p_id_sali
    FOR UPDATE;

    SELECT id_pracownika
    INTO v_id
    FROM Pracownik
    WHERE id_pracownika = p_id_trenera
    AND rola = 'trener'
    FOR UPDATE;

    IF p_sprawdz_sale = 1 THEN

        SELECT COUNT(*)
        INTO v_liczba
        FROM Zajecia z
        WHERE z.Sala_id_sali = p_id_sali
        AND z.status = 'planowane'
        AND (p_id_zajec IS NULL OR z.id_zajec <> p_id_zajec)
        AND z.data_rozpoczecia < p_do
        AND z.data_zakonczenia > p_od;

        IF v_liczba > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20235, 'Sala jest zajeta w wybranym terminie.'
            );
        END IF;

    END IF;

    SELECT COUNT(*)
    INTO v_liczba
    FROM Zajecia z
    JOIN Szablon_Zajec s ON z.nazwa = s.nazwa
    WHERE z.Pracownik_id_pracownika = p_id_trenera
    AND z.status = 'planowane'
    AND (p_id_zajec IS NULL OR z.id_zajec <> p_id_zajec)
    AND z.data_rozpoczecia < p_do
    AND z.data_zakonczenia > p_od
    AND (
        s.rodzaj = 'Grupowe'
        OR (
            s.rodzaj = 'Personalne'
            AND EXISTS (
                SELECT 1
                FROM REZERWACJA r
                WHERE r.Zajecia_id_zajec = z.id_zajec
                AND r.status IN (
                    'potwierdzona',
                    'oczekująca na potwierdzenie'
                )
            )
        )
    );

    IF v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20236, 'Trener jest niedostepny w wybranym terminie.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20237, 'Nie istnieje wskazana sala lub trener.'
        );
END;
/

CREATE OR REPLACE PROCEDURE PR_HARMONOGRAM (
    p_id_zajec IN OUT INTEGER,
    p_nazwa IN VARCHAR2,
    p_od IN DATE,
    p_do IN DATE,
    p_limit IN INTEGER,
    p_cena IN NUMBER,
    p_id_sali IN INTEGER,
    p_id_trenera IN INTEGER
)
AS
    v_nazwa Zajecia.nazwa%TYPE;
    v_status Zajecia.status%TYPE;
    v_rodzaj Szablon_Zajec.rodzaj%TYPE;
    v_limit INTEGER;
    v_cena NUMBER;
    v_poprawny BOOLEAN;
BEGIN
    SAVEPOINT sp_harmonogram;

    IF p_od IS NULL OR p_od <= SYSDATE THEN
        RAISE_APPLICATION_ERROR(
            -20238, 'Termin zajec musi byc przyszly.'
        );
    END IF;

    IF p_id_zajec IS NOT NULL THEN

        SELECT nazwa, status, limit_uczestnikow, cena
        INTO v_nazwa, v_status, v_limit, v_cena
        FROM Zajecia
        WHERE id_zajec = p_id_zajec
        FOR UPDATE;

        IF v_status <> 'planowane' THEN
            RAISE_APPLICATION_ERROR(
                -20239, 'Mozna przenosic tylko planowane zajecia.'
            );
        END IF;

        IF p_nazwa IS NULL OR p_nazwa <> v_nazwa
           OR p_limit IS NULL OR p_limit <> v_limit
           OR p_cena IS NULL OR p_cena <> v_cena THEN
            RAISE_APPLICATION_ERROR(
                -20240, 'Przeniesienie nie zmienia szablonu, limitu ani ceny.'
            );
        END IF;

    END IF;

    PR_SPRAWDZ_KOLIZJE(
        p_id_zajec, p_id_sali, p_id_trenera,
        p_od, p_do, 1
    );

    SELECT rodzaj
    INTO v_rodzaj
    FROM Szablon_Zajec
    WHERE nazwa = p_nazwa
    FOR UPDATE;

    IF p_id_zajec IS NULL THEN

        INSERT INTO Zajecia (
            data_rozpoczecia, data_zakonczenia,
            limit_uczestnikow, nazwa, cena,
            Sala_id_sali, Pracownik_id_pracownika, status
        )
        VALUES (
            p_od, p_do, p_limit, p_nazwa, p_cena,
            p_id_sali, p_id_trenera, 'planowane'
        )
        RETURNING id_zajec INTO p_id_zajec;

    ELSE

        IF v_rodzaj = 'Grupowe' THEN

            FOR r IN (
                SELECT Klient_klient_id
                FROM REZERWACJA
                WHERE Zajecia_id_zajec = p_id_zajec
                AND status IN (
                    'potwierdzona',
                    'oczekująca na potwierdzenie'
                )
                ORDER BY Klient_klient_id
            ) LOOP

                v_poprawny := FALSE;

                FOR k IN (
                    SELECT kb.id_karnetu_biletu
                    FROM Karnet_Bilet kb
                    JOIN Kategoria_Karnetu_Biletu kat
                    ON kb.Typ_Karnetu_Biletu_nazwa = kat.nazwa
                    WHERE kb.Klient_klient_id = r.Klient_klient_id
                    AND kat.rodzaj = 'Karnet'
                    AND kb.status IN (
                        'aktywny', 'oczekujący na aktywację'
                    )
                    ORDER BY kb.id_karnetu_biletu
                ) LOOP

                    BEGIN
                        PR_SPRAWDZ_KARNET(
                            r.Klient_klient_id,
                            k.id_karnetu_biletu,
                            p_od
                        );

                        v_poprawny := TRUE;
                        EXIT;

                    EXCEPTION
                        WHEN OTHERS THEN
                            IF SQLCODE NOT IN (
                                -20229, -20230, -20231,
                                -20232, -20233
                            ) THEN
                                RAISE;
                            END IF;
                    END;

                END LOOP;

                IF NOT v_poprawny THEN
                    RAISE_APPLICATION_ERROR(
                        -20241,
                        'Zapisany klient nie ma uprawnien w nowym terminie.'
                    );
                END IF;

            END LOOP;

        END IF;

        UPDATE Zajecia
        SET data_rozpoczecia = p_od,
            data_zakonczenia = p_do,
            Sala_id_sali = p_id_sali,
            Pracownik_id_pracownika = p_id_trenera
        WHERE id_zajec = p_id_zajec;

    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_harmonogram;
        RAISE_APPLICATION_ERROR(
            -20242, 'Nie istnieja wskazane zajecia lub szablon.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_harmonogram;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_REZERWACJA (
    p_id_klienta IN INTEGER,
    p_id_zajec IN INTEGER,
    p_id_karnetu IN INTEGER,
    p_id_promocji IN INTEGER,
    p_kod IN VARCHAR2,
    p_oczekiwany_start IN DATE,
    p_oczekiwany_koniec IN DATE,
    p_zaplacono IN NUMBER,
    p_naleznosc OUT NUMBER
)
AS
    v_start DATE;
    v_koniec DATE;
    v_limit INTEGER;
    v_cena NUMBER;
    v_sala INTEGER;
    v_trener INTEGER;
    v_nazwa Zajecia.nazwa%TYPE;
    v_status Zajecia.status%TYPE;
    v_rodzaj Szablon_Zajec.rodzaj%TYPE;
    v_typ Szablon_Zajec.typ_zajec%TYPE;
    v_typ_promocji Promocja.typ_zajec_objety%TYPE;
    v_kod Promocja.kod_rabatowy%TYPE;
    v_rabat NUMBER := 0;
    v_od DATE;
    v_do DATE;
    v_liczba INTEGER;
    v_status_rez REZERWACJA.status%TYPE;
    v_poprzedni REZERWACJA.status%TYPE;
    v_teraz DATE;
BEGIN
    SAVEPOINT sp_rezerwacja;

    SELECT data_rozpoczecia, data_zakonczenia,
           limit_uczestnikow, cena,
           Sala_id_sali, Pracownik_id_pracownika,
           nazwa, status
    INTO v_start, v_koniec, v_limit, v_cena,
         v_sala, v_trener, v_nazwa, v_status
    FROM Zajecia
    WHERE id_zajec = p_id_zajec
    FOR UPDATE;

    IF v_status <> 'planowane' OR v_start <= SYSDATE THEN
        RAISE_APPLICATION_ERROR(
            -20243, 'Zajecia nie sa dostepne do rezerwacji.'
        );
    END IF;

    IF p_oczekiwany_start IS NULL
       OR p_oczekiwany_koniec IS NULL
       OR p_oczekiwany_start <> v_start
       OR p_oczekiwany_koniec <> v_koniec THEN
        RAISE_APPLICATION_ERROR(
            -20244, 'Termin zajec ulegl zmianie.'
        );
    END IF;

    SELECT rodzaj, typ_zajec
    INTO v_rodzaj, v_typ
    FROM Szablon_Zajec
    WHERE nazwa = v_nazwa;

    SELECT MAX(status)
    INTO v_poprzedni
    FROM REZERWACJA
    WHERE Klient_klient_id = p_id_klienta
    AND Zajecia_id_zajec = p_id_zajec;

    IF v_poprzedni IN (
        'potwierdzona', 'oczekująca na potwierdzenie'
    ) THEN
        RAISE_APPLICATION_ERROR(
            -20245, 'Klient posiada juz aktywna rezerwacje.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_liczba
    FROM REZERWACJA
    WHERE Zajecia_id_zajec = p_id_zajec
    AND Klient_klient_id <> p_id_klienta
    AND status IN (
        'potwierdzona', 'oczekująca na potwierdzenie'
    );

    IF v_liczba >= v_limit THEN
        RAISE_APPLICATION_ERROR(
            -20246, 'Brak wolnych miejsc.'
        );
    END IF;

    IF v_rodzaj = 'Grupowe' THEN

        PR_SPRAWDZ_KARNET(
            p_id_klienta, p_id_karnetu, v_start
        );

        v_status_rez := 'potwierdzona';

    ELSE

        PR_SPRAWDZ_KOLIZJE(
            p_id_zajec, v_sala, v_trener,
            v_start, v_koniec, 1
        );

        v_status_rez := 'oczekująca na potwierdzenie';

    END IF;

    IF p_id_promocji IS NOT NULL THEN

        SELECT procent_rabatu, typ_zajec_objety,
               kod_rabatowy, data_od, data_do
        INTO v_rabat, v_typ_promocji, v_kod, v_od, v_do
        FROM Promocja
        WHERE id_promocji = p_id_promocji
        FOR UPDATE;

        IF v_typ_promocji IS NULL OR v_typ_promocji <> v_typ THEN
            RAISE_APPLICATION_ERROR(
                -20247, 'Promocja nie obejmuje tego typu zajec.'
            );
        END IF;

        IF v_kod IS NOT NULL
           AND (p_kod IS NULL OR p_kod <> v_kod) THEN
            RAISE_APPLICATION_ERROR(
                -20248, 'Nieprawidlowy kod rabatowy.'
            );
        END IF;

        IF v_kod IS NULL AND p_kod IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(
                -20249, 'Wybrana promocja nie posiada kodu.'
            );
        END IF;

    ELSIF p_kod IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20250, 'Nie wskazano promocji.'
        );
    END IF;

    DECLARE
        v_aktualny_typ Szablon_Zajec.typ_zajec%TYPE;
        v_aktualny_rodzaj Szablon_Zajec.rodzaj%TYPE;
    BEGIN
        SELECT typ_zajec, rodzaj
        INTO v_aktualny_typ, v_aktualny_rodzaj
        FROM Szablon_Zajec
        WHERE nazwa = v_nazwa
        FOR UPDATE;

        IF v_aktualny_typ <> v_typ
           OR v_aktualny_rodzaj <> v_rodzaj THEN
            RAISE_APPLICATION_ERROR(
                -20251, 'Zmieniono parametry szablonu zajec.'
            );
        END IF;
    END;

    v_teraz := SYSDATE;

    IF v_start <= v_teraz THEN
        RAISE_APPLICATION_ERROR(
            -20252, 'Termin rozpoczecia zajec juz minal.'
        );
    END IF;

    IF p_id_promocji IS NOT NULL
       AND TRUNC(v_teraz) NOT BETWEEN TRUNC(v_od) AND TRUNC(v_do) THEN
        RAISE_APPLICATION_ERROR(
            -20253, 'Promocja nie jest wazna w dniu rezerwacji.'
        );
    END IF;

    p_naleznosc := ROUND(v_cena * (1 - v_rabat / 100), 2);

    IF v_rodzaj = 'Grupowe' THEN

        IF p_zaplacono IS NULL OR p_zaplacono <> p_naleznosc THEN
            RAISE_APPLICATION_ERROR(
                -20254, 'Brak potwierdzenia wymaganej doplaty.'
            );
        END IF;

    ELSIF NVL(p_zaplacono, 0) <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20255, 'Trening personalny jest rozliczany po potwierdzeniu.'
        );
    END IF;

    IF v_poprzedni IS NULL THEN

        INSERT INTO REZERWACJA (
            Klient_klient_id, Zajecia_id_zajec,
            data_rezerwacji, status
        )
        VALUES (
            p_id_klienta, p_id_zajec,
            v_teraz, v_status_rez
        );

    ELSE

        UPDATE REZERWACJA
        SET data_rezerwacji = v_teraz,
            status = v_status_rez
        WHERE Klient_klient_id = p_id_klienta
        AND Zajecia_id_zajec = p_id_zajec;

    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_rezerwacja;
        RAISE_APPLICATION_ERROR(
            -20256, 'Nie istnieja zajecia, szablon lub promocja.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_rezerwacja;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE PR_STATUS_REZERWACJI (
    p_id_klienta IN INTEGER,
    p_id_zajec IN INTEGER,
    p_nowy_status IN VARCHAR2,
    p_id_trenera IN INTEGER DEFAULT NULL
)
AS
    v_status REZERWACJA.status%TYPE;
    v_status_zajec Zajecia.status%TYPE;
    v_rodzaj Szablon_Zajec.rodzaj%TYPE;
    v_nazwa Zajecia.nazwa%TYPE;
    v_trener INTEGER;
    v_sala INTEGER;
    v_start DATE;
    v_koniec DATE;
    v_limit INTEGER;
    v_liczba INTEGER;
BEGIN
    SAVEPOINT sp_status_rezerwacji;

    SELECT status, nazwa, Pracownik_id_pracownika,
           Sala_id_sali, data_rozpoczecia,
           data_zakonczenia, limit_uczestnikow
    INTO v_status_zajec, v_nazwa, v_trener,
         v_sala, v_start, v_koniec, v_limit
    FROM Zajecia
    WHERE id_zajec = p_id_zajec
    FOR UPDATE;

    SELECT status
    INTO v_status
    FROM REZERWACJA
    WHERE Klient_klient_id = p_id_klienta
    AND Zajecia_id_zajec = p_id_zajec
    FOR UPDATE;

    SELECT rodzaj
    INTO v_rodzaj
    FROM Szablon_Zajec
    WHERE nazwa = v_nazwa;

    IF p_nowy_status IS NULL
       OR p_nowy_status NOT IN (
           'potwierdzona', 'odrzucona', 'anulowana'
       ) THEN
        RAISE_APPLICATION_ERROR(
            -20257, 'Nieprawidlowy status rezerwacji.'
        );
    END IF;

    IF v_status_zajec <> 'planowane' OR v_start <= SYSDATE THEN
        RAISE_APPLICATION_ERROR(
            -20258, 'Nie mozna zmienic tej rezerwacji.'
        );
    END IF;

    IF p_nowy_status = 'anulowana' THEN

        IF v_status NOT IN (
            'potwierdzona', 'oczekująca na potwierdzenie'
        ) THEN
            RAISE_APPLICATION_ERROR(
                -20259, 'Rezerwacja nie jest aktywna.'
            );
        END IF;

    ELSE

        IF v_rodzaj <> 'Personalne'
           OR v_status <> 'oczekująca na potwierdzenie' THEN
            RAISE_APPLICATION_ERROR(
                -20260, 'Brak oczekujacego treningu personalnego.'
            );
        END IF;

        IF p_id_trenera IS NULL OR p_id_trenera <> v_trener THEN
            RAISE_APPLICATION_ERROR(
                -20261, 'Nieprawidlowy trener.'
            );
        END IF;

        IF p_nowy_status = 'potwierdzona' THEN

            PR_SPRAWDZ_KOLIZJE(
                p_id_zajec, v_sala, v_trener,
                v_start, v_koniec, 1
            );

            SELECT COUNT(*)
            INTO v_liczba
            FROM REZERWACJA
            WHERE Zajecia_id_zajec = p_id_zajec
            AND Klient_klient_id <> p_id_klienta
            AND status IN (
                'potwierdzona', 'oczekująca na potwierdzenie'
            );

            IF v_liczba >= v_limit THEN
                RAISE_APPLICATION_ERROR(
                    -20262, 'Brak miejsca na treningu.'
                );
            END IF;

        END IF;

    END IF;

    UPDATE REZERWACJA
    SET status = p_nowy_status
    WHERE Klient_klient_id = p_id_klienta
    AND Zajecia_id_zajec = p_id_zajec;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_status_rezerwacji;
        RAISE_APPLICATION_ERROR(
            -20263, 'Rezerwacja lub zajecia nie istnieja.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO sp_status_rezerwacji;
        RAISE;
END;
/
