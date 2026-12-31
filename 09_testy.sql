DECLARE
    v_ok INTEGER := 0;
    v_bledy INTEGER := 0;

    v_klient1 INTEGER;
    v_klient2 INTEGER;
    v_trener INTEGER;
    v_recepcja INTEGER;
    v_media INTEGER;
    v_lokal INTEGER;
    v_sala1 INTEGER;
    v_sala2 INTEGER;
    v_sprzet INTEGER;
    v_uszkodzony INTEGER;

    v_karnet INTEGER;
    v_bilet INTEGER;
    v_platnosc INTEGER;
    v_wejscie INTEGER;
    v_wypozyczenie INTEGER;
    v_pozostalo NUMBER;
    v_id INTEGER;
    v_plan INTEGER;

    v_prom1 INTEGER := NULL;
    v_prom2 INTEGER := NULL;
    v_prom3 INTEGER := NULL;

    v_z1 INTEGER := NULL;
    v_z2 INTEGER := NULL;
    v_z3 INTEGER := NULL;

    v_dzis DATE := TRUNC(SYSDATE);
    v_liczba INTEGER;
    v_kwota NUMBER;
    v_status VARCHAR2(100);
    v_przed INTEGER;
    v_po INTEGER;

    PROCEDURE sprawdz (
        p_nazwa IN VARCHAR2,
        p_warunek IN BOOLEAN
    )
    AS
    BEGIN
        IF p_warunek THEN
            v_ok := v_ok + 1;
            DBMS_OUTPUT.PUT_LINE(
                '[OK] ' || p_nazwa
            );
        ELSE
            v_bledy := v_bledy + 1;
            DBMS_OUTPUT.PUT_LINE(
                '[BLAD] ' || p_nazwa
            );
        END IF;
    END;

    PROCEDURE test_negatywny (
        p_nr IN INTEGER,
        p_nazwa IN VARCHAR2,
        p_oczekiwany_kod IN INTEGER,
        p_fragment IN VARCHAR2 DEFAULT NULL
    )
    AS
        v_kod INTEGER;
        v_komunikat VARCHAR2(4000);
        v_test_id INTEGER;
        v_test_kwota NUMBER;
        v_test_plan INTEGER;
    BEGIN
        SAVEPOINT sp_jeden_test;

        CASE p_nr

            WHEN 1 THEN
                INSERT INTO Kategoria_Karnetu_Biletu (
                    nazwa, rodzaj
                )
                VALUES ('TEST_KARNET', 'Karnet');

            WHEN 2 THEN
                INSERT INTO Typ_Karnetu_Biletu (
                    nazwa, okres_dni, limit_wejsc, cena
                )
                VALUES ('TEST_KARNET', 30, 5, 100);

            WHEN 3 THEN
                INSERT INTO Sala (
                    limit_miejsc, Lokal_id_lokalu, nazwa_sali
                )
                VALUES (10, -999999, 'Sala testowa FK');

            WHEN 4 THEN
                DELETE FROM Lokal
                WHERE id_lokalu = v_lokal;

            WHEN 5 THEN
                INSERT INTO Promocja (
                    nazwa, kod_rabatowy, procent_rabatu,
                    data_od, data_do, typ_zajec_objety
                )
                VALUES (
                    'Duplikat kodu', 'TEST_KOD_20', 15,
                    v_dzis, v_dzis + 10, NULL
                );

            WHEN 6 THEN
                INSERT INTO Klient (
                    imie, nazwisko, telefon,
                    data_rejestracji, status_konta
                )
                VALUES (
                    NULL, 'Testowy', '700999111',
                    v_dzis, 'aktywne'
                );

            WHEN 7 THEN
                UPDATE Klient
                SET telefon = NULL
                WHERE klient_id = v_klient1;

            WHEN 8 THEN
                INSERT INTO Typ_Karnetu_Biletu (
                    nazwa, okres_dni, limit_wejsc, cena
                )
                VALUES ('TEST_KARNET', 45, 10, 0);

            WHEN 9 THEN
                INSERT INTO Platnosc (
                    kwota, data_platnosci, metoda_platnosci,
                    Karnet_Bilet_id_karnetu_biletu,
                    status_platnosci
                )
                VALUES (
                    -20, SYSDATE, 'karta',
                    v_karnet, 'potwierdzona'
                );

            WHEN 10 THEN
                UPDATE Zajecia
                SET cena = -10
                WHERE id_zajec = v_z1;

            WHEN 11 THEN
                UPDATE Promocja
                SET procent_rabatu = 100
                WHERE id_promocji = v_prom1;

            WHEN 12 THEN
                UPDATE Promocja
                SET procent_rabatu = 101
                WHERE id_promocji = v_prom2;

            WHEN 13 THEN
                UPDATE Promocja
                SET procent_rabatu = 0
                WHERE id_promocji = v_prom1;

            WHEN 14 THEN
                INSERT INTO Typ_Karnetu_Biletu (
                    nazwa, okres_dni, limit_wejsc, cena
                )
                VALUES ('TEST_KARNET', 0, 5, 100);

            WHEN 15 THEN
                INSERT INTO Typ_Karnetu_Biletu (
                    nazwa, okres_dni, limit_wejsc, cena
                )
                VALUES ('TEST_KARNET', 60, 0, 100);

            WHEN 16 THEN
                INSERT INTO Sala (
                    limit_miejsc, Lokal_id_lokalu, nazwa_sali
                )
                VALUES (0, v_lokal, 'Sala bez miejsc');

            WHEN 17 THEN
                UPDATE Zajecia
                SET limit_uczestnikow = 0
                WHERE id_zajec = v_z1;

            WHEN 18 THEN
                UPDATE Karnet_Bilet
                SET data_konca = data_poczatku - 1
                WHERE id_karnetu_biletu = v_karnet;

            WHEN 19 THEN
                UPDATE Promocja
                SET data_do = data_od - 1
                WHERE id_promocji = v_prom1;

            WHEN 20 THEN
                UPDATE Zajecia
                SET data_zakonczenia = data_rozpoczecia
                WHERE id_zajec = v_z1;

            WHEN 21 THEN
                INSERT INTO Wejscie (
                    data_wejscia, data_wyjscia,
                    Karnet_Bilet_id_karnetu_biletu
                )
                VALUES (
                    SYSDATE, SYSDATE - 1, v_karnet
                );

            WHEN 22 THEN
                INSERT INTO WYPOZYCZENIE (
                    Klient_klient_id, Sprzet_id_sprzetu,
                    data_wypozyczenia, data_zwrotu, status
                )
                VALUES (
                    v_klient1, v_sprzet,
                    SYSDATE, SYSDATE - 1, 'zakończone'
                );

            WHEN 23 THEN
                UPDATE Klient
                SET status_konta = 'nieznany'
                WHERE klient_id = v_klient1;

            WHEN 24 THEN
                INSERT INTO Pracownik (
                    imie, nazwisko, telefon,
                    rola, data_zatrudnienia
                )
                VALUES (
                    'Test', 'Pracownik', '700999222',
                    'kierownik', v_dzis
                );

            WHEN 25 THEN
                INSERT INTO Kategoria_Karnetu_Biletu (
                    nazwa, rodzaj
                )
                VALUES ('TEST_INNY', 'Abonament');

            WHEN 26 THEN
                INSERT INTO Szablon_Zajec (
                    nazwa, typ_zajec, poziom_zajec, rodzaj
                )
                VALUES (
                    'Test rodzaju', 'Test',
                    'Podstawowy', 'Inne'
                );

            WHEN 27 THEN
                UPDATE Zajecia
                SET status = 'nieznany'
                WHERE id_zajec = v_z1;

            WHEN 28 THEN
                UPDATE Karnet_Bilet
                SET status = 'nieznany'
                WHERE id_karnetu_biletu = v_karnet;

            WHEN 29 THEN
                UPDATE Platnosc
                SET status_platnosci = 'nieznana'
                WHERE id_platnosci = v_platnosc;

            WHEN 30 THEN
                INSERT INTO REZERWACJA (
                    Klient_klient_id, Zajecia_id_zajec,
                    data_rezerwacji, status
                )
                VALUES (
                    v_klient2, v_z1,
                    SYSDATE, 'nieznana'
                );

            WHEN 31 THEN
                INSERT INTO Publikacja (
                    platforma, data_utworzenia,
                    Pracownik_id_pracownika, tresc, status
                )
                VALUES (
                    'Facebook', SYSDATE,
                    v_media, 'Test', 'nieznany'
                );

            WHEN 32 THEN
                INSERT INTO WYPOZYCZENIE (
                    Klient_klient_id, Sprzet_id_sprzetu,
                    data_wypozyczenia, data_zwrotu, status
                )
                VALUES (
                    v_klient1, v_sprzet,
                    SYSDATE, SYSDATE, 'aktywne'
                );

            WHEN 33 THEN
                INSERT INTO WYPOZYCZENIE (
                    Klient_klient_id, Sprzet_id_sprzetu,
                    data_wypozyczenia, data_zwrotu, status
                )
                VALUES (
                    v_klient1, v_sprzet,
                    SYSDATE, NULL, 'zakończone'
                );

            WHEN 34 THEN
                INSERT INTO Publikacja (
                    platforma, data_utworzenia,
                    liczba_wyswietlen,
                    Pracownik_id_pracownika, tresc, status
                )
                VALUES (
                    'Facebook', SYSDATE, -10,
                    v_media, 'Test', 'szkic'
                );

            WHEN 35 THEN
                INSERT INTO Typ_Karnetu_Biletu (
                    nazwa, okres_dni, limit_wejsc, cena
                )
                VALUES ('TEST_BILET', 2, 5, 30);

            WHEN 36 THEN
                UPDATE Typ_Karnetu_Biletu
                SET limit_wejsc = 15
                WHERE nazwa = 'TEST_KARNET'
                AND okres_dni = 30;

            WHEN 37 THEN
                UPDATE Typ_Karnetu_Biletu
                SET limit_wejsc = NULL
                WHERE nazwa = 'TEST_KARNET'
                AND okres_dni = 30;

            WHEN 38 THEN
                UPDATE Karnet_Bilet
                SET Klient_klient_id = NULL
                WHERE id_karnetu_biletu = v_karnet;

            WHEN 39 THEN
                UPDATE Karnet_Bilet
                SET Promocja_id_promocji = v_prom1
                WHERE id_karnetu_biletu = v_bilet;

            WHEN 40 THEN
                UPDATE Zajecia
                SET Pracownik_id_pracownika = v_recepcja
                WHERE id_zajec = v_z1;

            WHEN 41 THEN
                UPDATE Zajecia
                SET limit_uczestnikow = 50
                WHERE id_zajec = v_z1;

            WHEN 42 THEN
                UPDATE Zajecia
                SET limit_uczestnikow = 2
                WHERE id_zajec = v_z2;

            WHEN 43 THEN
                UPDATE Sala
                SET limit_miejsc = 1
                WHERE id_sali = v_sala1;

            WHEN 44 THEN
                UPDATE Pracownik
                SET rola = 'administrator'
                WHERE id_pracownika = v_trener;

            WHEN 45 THEN
                INSERT INTO Publikacja (
                    platforma, data_utworzenia,
                    Pracownik_id_pracownika, tresc, status
                )
                VALUES (
                    'Facebook', SYSDATE,
                    v_trener, 'Test', 'szkic'
                );

            WHEN 46 THEN
                UPDATE Platnosc
                SET kwota = 999
                WHERE id_platnosci = v_platnosc;

            WHEN 47 THEN
                UPDATE Karnet_Bilet
                SET cena_zakupu = 0
                WHERE id_karnetu_biletu = v_karnet;

            WHEN 48 THEN
                UPDATE Szablon_Zajec
                SET rodzaj = 'Personalne'
                WHERE nazwa = 'TEST_GRUPOWE';

            WHEN 49 THEN
                UPDATE Kategoria_Karnetu_Biletu
                SET rodzaj = 'Bilet'
                WHERE nazwa = 'TEST_KARNET';

            WHEN 50 THEN
                PR_ZAKUP_PRODUKTU(
                    'TEST_KARNET', 30, NULL,
                    NULL, NULL,
                    v_dzis, 100, 'karta', v_test_id
                );

            WHEN 51 THEN
                PR_ZAKUP_PRODUKTU(
                    'TEST_BILET', 1, NULL,
                    NULL, NULL,
                    v_dzis, 10, 'karta', v_test_id
                );

            WHEN 52 THEN
                PR_ZAKUP_PRODUKTU(
                    'TEST_KARNET', 30, v_klient1,
                    v_prom1, 'BLEDNY_KOD',
                    v_dzis, 80, 'karta', v_test_id
                );

            WHEN 53 THEN
                PR_ZAKUP_PRODUKTU(
                    'TEST_KARNET', 30, v_klient1,
                    v_prom2, NULL,
                    v_dzis, 50, 'karta', v_test_id
                );

            WHEN 54 THEN
                PR_ZAKUP_PRODUKTU(
                    'TEST_KARNET', 30, v_klient1,
                    NULL, NULL,
                    v_dzis, 150, 'karta', v_test_id
                );

            WHEN 55 THEN
                PR_WPLATA(
                    v_karnet, 10, 'karta', 0, v_test_kwota
                );

            WHEN 56 THEN
                PR_ZWROT_PLATNOSCI(
                    v_platnosc, 999, 999
                );

            WHEN 57 THEN
                PR_ZAKUP_PRODUKTU(
                    'TEST_KARNET', 30, v_klient1,
                    v_prom3, NULL,
                    v_dzis, 90, 'karta', v_test_id
                );

            WHEN 58 THEN
                PR_WEJSCIE(
                    v_bilet, v_test_id
                );

            WHEN 59 THEN
                PR_WYJSCIE(v_wejscie);

            WHEN 60 THEN
                PR_WYPOZYCZENIE(
                    v_klient2, v_sprzet, v_test_id
                );

            WHEN 61 THEN
                PR_WYPOZYCZENIE(
                    v_klient1, v_uszkodzony, v_test_id
                );

            WHEN 62 THEN
                v_test_id := NULL;

                PR_HARMONOGRAM(
                    v_test_id, 'TEST_GRUPOWE',
                    v_dzis + 100 + 10/24,
                    v_dzis + 100 + 11/24,
                    2, 0, v_sala1, v_trener
                );

            WHEN 63 THEN
                v_test_id := NULL;

                PR_HARMONOGRAM(
                    v_test_id, 'TEST_GRUPOWE',
                    v_dzis + 100 + 10/24,
                    v_dzis + 100 + 11/24,
                    2, 0, v_sala2, v_trener
                );

            WHEN 64 THEN
                PR_REZERWACJA(
                    v_klient1, v_z3, v_karnet,
                    NULL, NULL,
                    v_dzis + 2 + 12/24,
                    v_dzis + 2 + 13/24,
                    0, v_test_kwota
                );

            WHEN 65 THEN
                PR_REZERWACJA(
                    v_klient2, v_z3, v_karnet,
                    NULL, NULL,
                    v_dzis + 2 + 12/24,
                    v_dzis + 2 + 13/24,
                    0, v_test_kwota
                );

            WHEN 66 THEN
                PR_REZERWACJA(
                    v_klient2, v_z1, v_karnet,
                    NULL, NULL,
                    v_dzis + 100 + 9/24,
                    v_dzis + 100 + 11/24,
                    0, v_test_kwota
                );

            WHEN 67 THEN
                v_test_id := NULL;

                PR_PROMOCJA(
                    v_test_id, 'Test promocji',
                    NULL, 10,
                    v_dzis, v_dzis + 10,
                    'ZAJECIA', 'NIEISTNIEJACY_TYP'
                );

            WHEN 68 THEN
                v_test_id := NULL;

                PR_PROMOCJA(
                    v_test_id, 'Test zakresu',
                    NULL, 10,
                    v_dzis, v_dzis + 10,
                    NULL, NULL
                );

            WHEN 69 THEN
                PR_PRZYDZIEL_PLAN(
                    v_klient1, v_recepcja,
                    'TEST_PLAN', v_test_plan
                );

            WHEN 70 THEN
                PR_PRZYDZIEL_PLAN(
                    v_klient1, v_trener,
                    'TEST_PUSTY_PLAN', v_test_plan
                );

            WHEN 71 THEN
                PR_CWICZENIE_PLANU(
                    'TEST_PLAN', 'TEST_CWICZENIE', 'USUN'
                );

            WHEN 72 THEN
                UPDATE Szablon_Zajec
                SET typ_zajec = 'TEST_ZMIENIONY'
                WHERE nazwa = 'TEST_GRUPOWE';

            WHEN 73 THEN
                UPDATE Promocja
                SET typ_zajec_objety = 'TEST_TYP'
                WHERE id_promocji = v_prom1;

            WHEN 74 THEN
                UPDATE Kategoria_Karnetu_Biletu
                SET rodzaj = 'Karnet'
                WHERE nazwa = 'TEST_BILET';

            ELSE
                RAISE_APPLICATION_ERROR(
                    -20999, 'Nieznany numer testu.'
                );

        END CASE;

        ROLLBACK TO sp_jeden_test;

        v_bledy := v_bledy + 1;

        DBMS_OUTPUT.PUT_LINE(
            '[BLAD] N' || LPAD(p_nr, 2, '0') ||
            ' ' || p_nazwa ||
            ' | Brak oczekiwanego bledu ' ||
            p_oczekiwany_kod
        );

    EXCEPTION
        WHEN OTHERS THEN
            v_kod := SQLCODE;
            v_komunikat := SQLERRM;

            ROLLBACK TO sp_jeden_test;

            IF v_kod = p_oczekiwany_kod
               AND (
                   p_fragment IS NULL
                   OR INSTR(UPPER(v_komunikat), UPPER(p_fragment)) > 0
               ) THEN

                v_ok := v_ok + 1;

                DBMS_OUTPUT.PUT_LINE(
                    '[OK] N' || LPAD(p_nr, 2, '0') ||
                    ' ' || p_nazwa ||
                    ' | ORA-' || LPAD(ABS(v_kod), 5, '0')
                );

            ELSE

                v_bledy := v_bledy + 1;

                DBMS_OUTPUT.PUT_LINE(
                    '[BLAD] N' || LPAD(p_nr, 2, '0') ||
                    ' ' || p_nazwa ||
                    ' | Oczekiwano: ' || p_oczekiwany_kod ||
                    ' | Otrzymano: ' || v_komunikat
                );

            END IF;
    END;

BEGIN
    SAVEPOINT sp_wszystkie_testy;

    DBMS_OUTPUT.PUT_LINE('==========================================');
    DBMS_OUTPUT.PUT_LINE('TESTY BAZY DANYCH KLUB FITNESS');
    DBMS_OUTPUT.PUT_LINE('==========================================');

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Test', 'Klient1', '700900001',
        v_dzis, 'aktywne'
    )
    RETURNING klient_id INTO v_klient1;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Test', 'Klient2', '700900002',
        v_dzis, 'aktywne'
    )
    RETURNING klient_id INTO v_klient2;

    sprawdz(
        'P01 - Dodanie dwoch klientow i generowanie IDENTITY',
        v_klient1 IS NOT NULL AND v_klient2 IS NOT NULL
        AND v_klient1 <> v_klient2
    );

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Test', 'Trener', '700900003',
        'trener', v_dzis
    )
    RETURNING id_pracownika INTO v_trener;

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Test', 'Recepcja', '700900004',
        'recepcjonista', v_dzis
    )
    RETURNING id_pracownika INTO v_recepcja;

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Test', 'Media', '700900005',
        'specjalista ds. mediów społecznościowych',
        v_dzis
    )
    RETURNING id_pracownika INTO v_media;

    INSERT INTO Lokal (
        nazwa, miasto, godzina_otwarcia,
        godzina_zamkniecia, adres
    )
    VALUES (
        'TEST_LOKAL', 'Rzeszów',
        DATE '2000-01-01' + 6/24,
        DATE '2000-01-01' + 23/24,
        'Adres testowy'
    )
    RETURNING id_lokalu INTO v_lokal;

    INSERT INTO Sala (
        limit_miejsc, Lokal_id_lokalu, nazwa_sali
    )
    VALUES (10, v_lokal, 'TEST_SALA_1')
    RETURNING id_sali INTO v_sala1;

    INSERT INTO Sala (
        limit_miejsc, Lokal_id_lokalu, nazwa_sali
    )
    VALUES (10, v_lokal, 'TEST_SALA_2')
    RETURNING id_sali INTO v_sala2;

    SELECT COUNT(*)
    INTO v_liczba
    FROM Sala
    WHERE Lokal_id_lokalu = v_lokal;

    sprawdz(
        'P02 - Poprawne powiazanie FK sal z lokalem',
        v_liczba = 2
    );

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES ('TEST_SPRZET', 'sprawny', v_lokal)
    RETURNING id_sprzetu INTO v_sprzet;

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES ('TEST_USZKODZONY', 'uszkodzony', v_lokal)
    RETURNING id_sprzetu INTO v_uszkodzony;

    INSERT INTO Kategoria_Karnetu_Biletu (
        nazwa, rodzaj
    )
    VALUES ('TEST_KARNET', 'Karnet');

    INSERT INTO Kategoria_Karnetu_Biletu (
        nazwa, rodzaj
    )
    VALUES ('TEST_BILET', 'Bilet');

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('TEST_KARNET', 30, 5, 100);

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('TEST_KARNET', 90, NULL, 250);

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('TEST_BILET', 1, 1, 30);

    SELECT COUNT(*)
    INTO v_liczba
    FROM Typ_Karnetu_Biletu
    WHERE nazwa = 'TEST_KARNET';

    sprawdz(
        'P03 - Zlozony PK i dwa warianty jednej kategorii',
        v_liczba = 2
    );

    INSERT INTO Szablon_Zajec (
        nazwa, typ_zajec, poziom_zajec, rodzaj
    )
    VALUES (
        'TEST_GRUPOWE', 'TEST_TYP',
        'Podstawowy', 'Grupowe'
    );

    INSERT INTO Szablon_Zajec (
        nazwa, typ_zajec, poziom_zajec, rodzaj
    )
    VALUES (
        'TEST_PERSONALNE', 'TEST_INDYWIDUALNY',
        'Podstawowy', 'Personalne'
    );

    PR_PROMOCJA(
        v_prom1, 'TEST_PROMOCJA_KARNET',
        'TEST_KOD_20', 20,
        v_dzis - 1, v_dzis + 30,
        'KARNETY', NULL
    );

    PR_PROMOCJA(
        v_prom2, 'TEST_PROMOCJA_ZAJECIA',
        NULL, 100,
        v_dzis - 1, v_dzis + 30,
        'ZAJECIA', 'TEST_TYP'
    );

    PR_PROMOCJA(
        v_prom3, 'TEST_PROMOCJA_WYGASLA',
        NULL, 10,
        v_dzis - 20, v_dzis - 10,
        'KARNETY', NULL
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Promocja
    WHERE id_promocji IN (v_prom2, v_prom3)
    AND kod_rabatowy IS NULL;

    sprawdz(
        'P04 - UNIQUE dopuszcza wiele wartosci NULL',
        v_liczba = 2
    );

    SELECT procent_rabatu
    INTO v_kwota
    FROM Promocja
    WHERE id_promocji = v_prom2;

    sprawdz(
        'P05 - Rabat 100 procent na zajecia',
        v_kwota = 100
    );

    PR_ZAKUP_PRODUKTU(
        'TEST_KARNET', 30, v_klient1,
        v_prom1, 'TEST_KOD_20',
        v_dzis, 30, 'karta', v_karnet
    );

    SELECT cena_zakupu, status
    INTO v_kwota, v_status
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_karnet;

    sprawdz(
        'P06 - Rabat 20 procent i czesciowa wplata',
        v_kwota = 80
        AND v_status = 'oczekujący na dopłatę'
    );

    SELECT id_platnosci
    INTO v_platnosc
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = v_karnet;

    PR_WPLATA(
        v_karnet, 50, 'gotówka', 0, v_pozostalo
    );

    SELECT status
    INTO v_status
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_karnet;

    sprawdz(
        'P07 - Doplata i aktywacja karnetu',
        v_pozostalo = 0 AND v_status = 'aktywny'
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = v_karnet;

    sprawdz(
        'P08 - Dwie oddzielne wplaty',
        v_liczba = 2
    );

    PR_ZAKUP_PRODUKTU(
        'TEST_BILET', 1, NULL,
        NULL, NULL,
        v_dzis, 30, 'gotówka', v_bilet
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_bilet
    AND Klient_klient_id IS NULL;

    sprawdz(
        'P09 - Zakup biletu bez rejestracji',
        v_liczba = 1
    );

    PR_WEJSCIE(v_bilet, v_wejscie);
    PR_WYJSCIE(v_wejscie);

    SELECT status
    INTO v_status
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_bilet;

    sprawdz(
        'P10 - Wykorzystanie biletu jednorazowego',
        v_status = 'wykorzystany'
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Wejscie
    WHERE id_wejscia = v_wejscie
    AND data_wyjscia IS NOT NULL;

    sprawdz(
        'P11 - Rejestracja zakonczenia wizyty',
        v_liczba = 1
    );

    PR_WYPOZYCZENIE(
        v_klient1, v_sprzet, v_wypozyczenie
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM WYPOZYCZENIE
    WHERE id_wypozyczenia = v_wypozyczenie
    AND status = 'aktywne'
    AND data_zwrotu IS NULL;

    sprawdz(
        'P12 - Poprawne wypozyczenie sprzetu',
        v_liczba = 1
    );

    PR_HARMONOGRAM(
        v_z1, 'TEST_GRUPOWE',
        v_dzis + 100 + 10/24,
        v_dzis + 100 + 11/24,
        5, 0, v_sala1, v_trener
    );

    PR_HARMONOGRAM(
        v_z2, 'TEST_PERSONALNE',
        v_dzis + 3 + 14/24,
        v_dzis + 3 + 15/24,
        1, 100, v_sala2, v_trener
    );

    PR_HARMONOGRAM(
        v_z3, 'TEST_GRUPOWE',
        v_dzis + 2 + 12/24,
        v_dzis + 2 + 13/24,
        1, 40, v_sala1, v_trener
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Zajecia
    WHERE id_zajec IN (v_z1, v_z2, v_z3);

    sprawdz(
        'P13 - Utworzenie trzech poprawnych terminow',
        v_liczba = 3
    );

    PR_REZERWACJA(
        v_klient1, v_z3, v_karnet,
        v_prom2, NULL,
        v_dzis + 2 + 12/24,
        v_dzis + 2 + 13/24,
        0, v_kwota
    );

    sprawdz(
        'P14 - Rezerwacja z rabatem 100 procent',
        v_kwota = 0
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM REZERWACJA
    WHERE Zajecia_id_zajec = v_z3
    AND status = 'potwierdzona';

    sprawdz(
        'P15 - Potwierdzenie zajec grupowych',
        v_liczba = 1
    );

    PR_REZERWACJA(
        v_klient2, v_z2, NULL,
        NULL, NULL,
        v_dzis + 3 + 14/24,
        v_dzis + 3 + 15/24,
        0, v_kwota
    );

    SELECT status
    INTO v_status
    FROM REZERWACJA
    WHERE Klient_klient_id = v_klient2
    AND Zajecia_id_zajec = v_z2;

    sprawdz(
        'P16 - Oczekujacy trening personalny',
        v_status = 'oczekująca na potwierdzenie'
    );

    PR_STATUS_REZERWACJI(
        v_klient2, v_z2, 'potwierdzona', v_trener
    );

    SELECT status
    INTO v_status
    FROM REZERWACJA
    WHERE Klient_klient_id = v_klient2
    AND Zajecia_id_zajec = v_z2;

    sprawdz(
        'P17 - Potwierdzenie treningu przez trenera',
        v_status = 'potwierdzona'
    );

    INSERT INTO Szablon_Planu (nazwa_planu)
    VALUES ('TEST_PLAN');

    INSERT INTO Szablon_Planu (nazwa_planu)
    VALUES ('TEST_PUSTY_PLAN');

    INSERT INTO Cwiczenie (
        nazwa_cwiczenia, opis_wykonania
    )
    VALUES (
        'TEST_CWICZENIE', 'Opis testowy'
    );

    PR_CWICZENIE_PLANU(
        'TEST_PLAN', 'TEST_CWICZENIE', 'DODAJ'
    );

    PR_PRZYDZIEL_PLAN(
        v_klient1, v_trener, 'TEST_PLAN', v_plan
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Plan_Treningowy
    WHERE id_planu = v_plan
    AND Klient_klient_id = v_klient1;

    sprawdz(
        'P18 - Przydzielenie planu z cwiczeniem',
        v_liczba = 1
    );

    DBMS_OUTPUT.PUT_LINE('--- PK, FK, UNIQUE, NOT NULL ---');

    test_negatywny(
        1, 'Duplikat klucza glownego',
        -1, 'KATEGORIA_KARNETU_BILETU_PK'
    );

    test_negatywny(
        2, 'Duplikat zlozonego PK',
        -1, 'TYP_KARNETU_BILETU_PK'
    );

    test_negatywny(
        3, 'Nieistniejacy lokal',
        -2291, 'SALA_LOKAL_FK'
    );

    test_negatywny(
        4, 'Usuniecie lokalu z zaleznymi rekordami',
        -2292
    );

    test_negatywny(
        5, 'Duplikat kodu rabatowego',
        -1, 'PROMOCJA_KOD_UK'
    );

    test_negatywny(
        6, 'NULL w wymaganym imieniu',
        -1400
    );

    test_negatywny(
        7, 'Aktualizacja telefonu na NULL',
        -1407
    );

    DBMS_OUTPUT.PUT_LINE('--- CHECK: CENY I RABATY ---');

    test_negatywny(
        8, 'Zerowa cena wariantu',
        -2290, 'TYP_KARNETU_BILETU_CENA_CK'
    );

    test_negatywny(
        9, 'Ujemna kwota platnosci',
        -2290, 'PLATNOSC_KWOTA_CK'
    );

    test_negatywny(
        10, 'Ujemna cena zajec',
        -2290, 'ZAJECIA_CENA_CK'
    );

    test_negatywny(
        11, 'Rabat 100 procent na karnet',
        -2290, 'PROMOCJA_RABAT_CK'
    );

    test_negatywny(
        12, 'Rabat powyzej 100 procent',
        -2290, 'PROMOCJA_RABAT_CK'
    );

    test_negatywny(
        13, 'Zerowy rabat',
        -2290, 'PROMOCJA_RABAT_CK'
    );

    DBMS_OUTPUT.PUT_LINE('--- CHECK: LIMITY ---');

    test_negatywny(
        14, 'Zerowy okres waznosci',
        -2290, 'TYP_KARNETU_BILETU_OKRES_CK'
    );

    test_negatywny(
        15, 'Zerowy limit wejsc',
        -2290, 'TYP_KARNETU_BILETU_LIMIT_CK'
    );

    test_negatywny(
        16, 'Zerowa pojemnosc sali',
        -2290, 'SALA_LIMIT_MIEJSC_CK'
    );

    test_negatywny(
        17, 'Zerowy limit uczestnikow',
        -2290, 'ZAJECIA_LIMIT_UCZESTNIKOW_CK'
    );

    DBMS_OUTPUT.PUT_LINE('--- CHECK: DATY ---');

    test_negatywny(
        18, 'Nieprawidlowe daty karnetu',
        -2290, 'KARNET_BILET_DATY_CK'
    );

    test_negatywny(
        19, 'Nieprawidlowe daty promocji',
        -2290, 'PROMOCJA_DATY_CK'
    );

    test_negatywny(
        20, 'Zerowy czas trwania zajec',
        -2290, 'ZAJECIA_DATY_CK'
    );

    test_negatywny(
        21, 'Wyjscie przed wejsciem',
        -2290, 'WEJSCIE_DATY_CK'
    );

    test_negatywny(
        22, 'Zwrot przed wypozyczeniem',
        -2290, 'WYPOZYCZENIE_DATY_CK'
    );

    DBMS_OUTPUT.PUT_LINE('--- CHECK: STATUSY I ROLE ---');

    test_negatywny(
        23, 'Niedozwolony status klienta',
        -2290, 'KLIENT_STATUS_CK'
    );

    test_negatywny(
        24, 'Niedozwolona rola pracownika',
        -2290, 'PRACOWNIK_ROLA_CK'
    );

    test_negatywny(
        25, 'Niedozwolony rodzaj produktu',
        -2290, 'KATEGORIA_RODZAJ_CK'
    );

    test_negatywny(
        26, 'Niedozwolony rodzaj zajec',
        -2290, 'SZABLON_ZAJEC_RODZAJ_CK'
    );

    test_negatywny(
        27, 'Niedozwolony status zajec',
        -2290, 'ZAJECIA_STATUS_CK'
    );

    test_negatywny(
        28, 'Niedozwolony status produktu',
        -2290, 'KARNET_BILET_STATUS_CK'
    );

    test_negatywny(
        29, 'Niedozwolony status platnosci',
        -2290, 'PLATNOSC_STATUS_CK'
    );

    test_negatywny(
        30, 'Niedozwolony status rezerwacji',
        -2290, 'REZERWACJA_STATUS_CK'
    );

    test_negatywny(
        31, 'Niedozwolony status publikacji',
        -2290, 'PUBLIKACJA_STATUS_CK'
    );

    test_negatywny(
        32, 'Aktywne wypozyczenie z data zwrotu',
        -2290, 'WYPOZYCZENIE_STATUS_CK'
    );

    test_negatywny(
        33, 'Zakonczone wypozyczenie bez daty zwrotu',
        -2290, 'WYPOZYCZENIE_STATUS_CK'
    );

    test_negatywny(
        34, 'Ujemna liczba wyswietlen',
        -2290, 'PUBLIKACJA_WYSWIETLENIA_CK'
    );

    DBMS_OUTPUT.PUT_LINE('--- WYZWALACZE ---');

    test_negatywny(
        35, 'Bilet z limitem pieciu wejsc', -20001
    );

    test_negatywny(
        36, 'Zmiana limitu sprzedanego wariantu', -20004
    );

    test_negatywny(
        37, 'Zmiana limitu sprzedanego wariantu na NULL', -20004
    );

    test_negatywny(
        38, 'Karnet bez klienta', -20005
    );

    test_negatywny(
        39, 'Promocja przypisana do biletu', -20006
    );

    test_negatywny(
        40, 'Recepcjonista jako trener', -20014
    );

    test_negatywny(
        41, 'Przekroczenie pojemnosci sali', -20015
    );

    test_negatywny(
        42, 'Dwie osoby na treningu personalnym', -20016
    );

    test_negatywny(
        43, 'Zmniejszenie pojemnosci sali', -20018
    );

    test_negatywny(
        44, 'Zmiana roli prowadzacego', -20025
    );

    test_negatywny(
        45, 'Trener jako autor publikacji', -20023
    );

    test_negatywny(
        46, 'Zmiana pierwotnej kwoty platnosci', -20032
    );

    test_negatywny(
        47, 'Zmiana historycznej ceny zakupu na zero', -20011
    );

    test_negatywny(
        48, 'Zmiana rodzaju zajec na personalne', -20019
    );

    SAVEPOINT sp_kategoria_test;

    BEGIN
        UPDATE Kategoria_Karnetu_Biletu
        SET rodzaj = 'Bilet'
        WHERE nazwa = 'TEST_KARNET';

        sprawdz(
            'N49 - Zmiana kategorii karnetu na bilet',
            FALSE
        );

    EXCEPTION
        WHEN OTHERS THEN
            sprawdz(
                'N49 - Zmiana kategorii karnetu na bilet ' ||
                SQLCODE,
                SQLCODE IN (-20003, -20013)
            );
    END;

    ROLLBACK TO sp_kategoria_test;

    DBMS_OUTPUT.PUT_LINE('--- ZAKUPY I PLATNOSCI ---');

    test_negatywny(
        50, 'Zakup karnetu bez klienta', -20101
    );

    test_negatywny(
        51, 'Niepelna platnosc za bilet', -20111
    );

    test_negatywny(
        52, 'Nieprawidlowy kod rabatowy', -20106
    );

    test_negatywny(
        53, 'Promocja na zajecia przy zakupie karnetu', -20105
    );

    test_negatywny(
        54, 'Nadplata podczas zakupu', -20110
    );

    test_negatywny(
        55, 'Doplata do calkowicie oplaconego karnetu', -20204
    );

    test_negatywny(
        56, 'Zwrot przekraczajacy kwote wplaty', -20207
    );

    test_negatywny(
        57, 'Zastosowanie wygaslej promocji', -20108
    );

    DBMS_OUTPUT.PUT_LINE('--- WEJSCIA I WYPOZYCZENIA ---');

    test_negatywny(
        58, 'Ponowne wykorzystanie biletu', -20211
    );

    test_negatywny(
        59, 'Ponowne zakonczenie wizyty', -20215
    );

    test_negatywny(
        60, 'Podwojne wypozyczenie sprzetu', -20218
    );

    test_negatywny(
        61, 'Wypozyczenie uszkodzonego sprzetu', -20217
    );

    DBMS_OUTPUT.PUT_LINE('--- HARMONOGRAM I REZERWACJE ---');

    test_negatywny(
        62, 'Kolizja terminow sali', -20235
    );

    test_negatywny(
        63, 'Kolizja terminow trenera', -20236
    );

    test_negatywny(
        64, 'Powtorna rezerwacja klienta', -20245
    );

    test_negatywny(
        65, 'Rezerwacja przy braku miejsc', -20246
    );

    test_negatywny(
        66, 'Niezgodnosc pierwotnego terminu', -20244
    );

    DBMS_OUTPUT.PUT_LINE('--- PROMOCJE I PLANY ---');

    test_negatywny(
        67, 'Nieistniejacy typ zajec w promocji', -20029
    );

    test_negatywny(
        68, 'Brak jawnego zakresu promocji', -20222
    );

    test_negatywny(
        69, 'Recepcjonista jako autor planu', -20020
    );

    test_negatywny(
        70, 'Przydzielenie pustego planu', -20021
    );

    test_negatywny(
        71, 'Usuniecie ostatniego cwiczenia', -20031
    );

    test_negatywny(
        72, 'Usuniecie ostatniego typu objętego promocja', -20030
    );

    test_negatywny(
        73, 'Zmiana zakresu wykorzystanej promocji', -20028
    );

    test_negatywny(
        74, 'Zmiana anonimowego biletu na karnet', -20013
    );

    DBMS_OUTPUT.PUT_LINE('--- OPERACJE TRANSAKCYJNE ---');

    PR_ZWROT_SPRZETU(v_wypozyczenie);

    SELECT COUNT(*)
    INTO v_liczba
    FROM WYPOZYCZENIE
    WHERE id_wypozyczenia = v_wypozyczenie
    AND status = 'zakończone'
    AND data_zwrotu IS NOT NULL;

    sprawdz(
        'P19 - Jednoczesna zmiana statusu i daty zwrotu',
        v_liczba = 1
    );

    PR_STATUS_REZERWACJI(
        v_klient1, v_z3, 'anulowana'
    );

    PR_REZERWACJA(
        v_klient1, v_z3, v_karnet,
        v_prom2, NULL,
        v_dzis + 2 + 12/24,
        v_dzis + 2 + 13/24,
        0, v_kwota
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM REZERWACJA
    WHERE Klient_klient_id = v_klient1
    AND Zajecia_id_zajec = v_z3
    AND status = 'potwierdzona';

    sprawdz(
        'P20 - Ponowny zapis bez duplikatu rezerwacji',
        v_liczba = 1
    );

    PR_HARMONOGRAM(
        v_z3, 'TEST_GRUPOWE',
        v_dzis + 4 + 12/24,
        v_dzis + 4 + 13/24,
        1, 40, v_sala1, v_trener
    );

    SELECT COUNT(*)
    INTO v_liczba
    FROM Zajecia z
    JOIN REZERWACJA r
        ON z.id_zajec = r.Zajecia_id_zajec
    WHERE z.id_zajec = v_z3
    AND z.data_rozpoczecia = v_dzis + 4 + 12/24
    AND r.Klient_klient_id = v_klient1
    AND r.status = 'potwierdzona';

    sprawdz(
        'P21 - Przeniesienie zajec z zachowaniem rezerwacji',
        v_liczba = 1
    );

    PR_ANULUJ_ZAJECIA(v_z3, v_liczba);

    SELECT status
    INTO v_status
    FROM REZERWACJA
    WHERE Zajecia_id_zajec = v_z3
    AND Klient_klient_id = v_klient1;

    sprawdz(
        'P22 - Anulowanie zajec i powiazanej rezerwacji',
        v_liczba = 1 AND v_status = 'anulowana'
    );

    PR_ZWROT_PLATNOSCI(
        v_platnosc, 10, 10
    );

    SELECT status
    INTO v_status
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_karnet;

    SELECT kwota
    INTO v_kwota
    FROM Platnosc
    WHERE id_platnosci = v_platnosc;

    sprawdz(
        'P23 - Czesciowy zwrot i zachowanie pierwotnej kwoty',
        v_status = 'zablokowany' AND v_kwota = 30
    );

    PR_WPLATA(
        v_karnet, 10, 'karta', 10, v_pozostalo
    );

    SELECT status
    INTO v_status
    FROM Karnet_Bilet
    WHERE id_karnetu_biletu = v_karnet;

    sprawdz(
        'P24 - Ponowna aktywacja po uregulowaniu salda',
        v_pozostalo = 0 AND v_status = 'aktywny'
    );

    SELECT COUNT(*)
    INTO v_przed
    FROM Karnet_Bilet
    WHERE Typ_Karnetu_Biletu_nazwa = 'TEST_KARNET';

    BEGIN
        PR_ZAKUP_PRODUKTU(
            'TEST_KARNET', 30, v_klient2,
            NULL, NULL,
            v_dzis, 100, NULL, v_id
        );

        sprawdz(
            'N75 - Brak metody platnosci',
            FALSE
        );

    EXCEPTION
        WHEN OTHERS THEN
            sprawdz(
                'N75 - Brak metody platnosci ' || SQLCODE,
                SQLCODE = -1400
            );
    END;

    SELECT COUNT(*)
    INTO v_po
    FROM Karnet_Bilet
    WHERE Typ_Karnetu_Biletu_nazwa = 'TEST_KARNET';

    sprawdz(
        'P25 - Wycofanie zakupu po bledzie zapisu platnosci',
        v_przed = v_po
    );

    SAVEPOINT sp_kontrola_rollback;

    INSERT INTO Klient (
        imie, nazwisko, telefon,
        data_rejestracji, status_konta
    )
    VALUES (
        'Test', 'Rollback', '700999999',
        v_dzis, 'aktywne'
    )
    RETURNING klient_id INTO v_id;

    ROLLBACK TO sp_kontrola_rollback;

    SELECT COUNT(*)
    INTO v_liczba
    FROM Klient
    WHERE klient_id = v_id;

    sprawdz(
        'P26 - Poprawne dzialanie SAVEPOINT i ROLLBACK',
        v_liczba = 0
    );

    ROLLBACK TO sp_wszystkie_testy;

    DBMS_OUTPUT.PUT_LINE('==========================================');
    DBMS_OUTPUT.PUT_LINE('PODSUMOWANIE TESTOW');
    DBMS_OUTPUT.PUT_LINE('==========================================');
    DBMS_OUTPUT.PUT_LINE('Testy zakonczone poprawnie: ' || v_ok);
    DBMS_OUTPUT.PUT_LINE('Testy zakonczone bledem: ' || v_bledy);
    DBMS_OUTPUT.PUT_LINE('Liczba wszystkich testow: ' ||
                         (v_ok + v_bledy));
    DBMS_OUTPUT.PUT_LINE('Dane testowe zostaly wycofane.');
    DBMS_OUTPUT.PUT_LINE('==========================================');

    IF v_bledy > 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'WYMAGANA ANALIZA NIEZALICZONYCH TESTOW.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'WSZYSTKIE TESTY AUTOMATYCZNE ZALICZONE.'
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_wszystkie_testy;

        DBMS_OUTPUT.PUT_LINE(
            'PRZERWANO PRZYGOTOWANIE LUB WYKONYWANIE TESTOW.'
        );

        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        DBMS_OUTPUT.PUT_LINE(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);

        RAISE;
END;
/

SELECT
    (SELECT COUNT(*) FROM Klient) +
    (SELECT COUNT(*) FROM Pracownik) +
    (SELECT COUNT(*) FROM Lokal) +
    (SELECT COUNT(*) FROM Sala) +
    (SELECT COUNT(*) FROM Sprzet) +
    (SELECT COUNT(*) FROM Szablon_Zajec) +
    (SELECT COUNT(*) FROM Zajecia) +
    (SELECT COUNT(*) FROM Kategoria_Karnetu_Biletu) +
    (SELECT COUNT(*) FROM Typ_Karnetu_Biletu) +
    (SELECT COUNT(*) FROM Promocja) +
    (SELECT COUNT(*) FROM Karnet_Bilet) +
    (SELECT COUNT(*) FROM Platnosc) +
    (SELECT COUNT(*) FROM Wejscie) +
    (SELECT COUNT(*) FROM REZERWACJA) +
    (SELECT COUNT(*) FROM WYPOZYCZENIE) +
    (SELECT COUNT(*) FROM Szablon_Planu) +
    (SELECT COUNT(*) FROM Cwiczenie) +
    (SELECT COUNT(*) FROM Szablon_Cwiczenie) +
    (SELECT COUNT(*) FROM Plan_Treningowy) +
    (SELECT COUNT(*) FROM Publikacja)
    AS liczba_rekordow
FROM dual;
