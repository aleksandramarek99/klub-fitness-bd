DECLARE

    v_k1 INTEGER;
    v_k2 INTEGER;
    v_k3 INTEGER;
    v_k4 INTEGER;
    v_k5 INTEGER;
    v_k6 INTEGER;
    v_k7 INTEGER;
    v_k8 INTEGER;
    v_k9 INTEGER;
    v_k10 INTEGER;

    v_admin INTEGER;
    v_recepcja INTEGER;
    v_trener1 INTEGER;
    v_trener2 INTEGER;
    v_media INTEGER;

    v_lokal1 INTEGER;
    v_lokal2 INTEGER;
    v_sala1 INTEGER;
    v_sala2 INTEGER;
    v_sala3 INTEGER;

    v_sprzet1 INTEGER;
    v_sprzet2 INTEGER;
    v_sprzet3 INTEGER;
    v_sprzet4 INTEGER;
    v_sprzet5 INTEGER;

    v_prom1 INTEGER := NULL;
    v_prom2 INTEGER := NULL;
    v_prom3 INTEGER := NULL;
    v_prom4 INTEGER := NULL;
    v_prom5 INTEGER := NULL;
    v_prom6 INTEGER := NULL;

    v_karnet1 INTEGER;
    v_karnet2 INTEGER;
    v_karnet3 INTEGER;
    v_karnet4 INTEGER;
    v_karnet5 INTEGER;
    v_karnet6 INTEGER;
    v_karnet7 INTEGER;
    v_karnet8 INTEGER;
    v_karnet9 INTEGER;
    v_bilet1 INTEGER;
    v_bilet2 INTEGER;

    v_z1 INTEGER := NULL;
    v_z2 INTEGER := NULL;
    v_z3 INTEGER := NULL;
    v_z4 INTEGER := NULL;
    v_z5 INTEGER := NULL;
    v_z6 INTEGER := NULL;
    v_z7 INTEGER := NULL;
    v_z8 INTEGER := NULL;
    v_z9 INTEGER := NULL;

    v_dzis DATE := TRUNC(SYSDATE);
    v_wejscie INTEGER;
    v_wypozyczenie INTEGER;
    v_plan INTEGER;
    v_platnosc INTEGER;
    v_pozostalo NUMBER;
    v_naleznosc NUMBER;
    v_liczba INTEGER;

BEGIN
    SAVEPOINT sp_dane_testowe;

    -- 0. Kontrola pustej bazy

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
    INTO v_liczba
    FROM dual;

    IF v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20301,
            'Tabele zawieraja juz dane. Przerwano wykonanie skryptu.'
        );
    END IF;

    -- 1. KLIENCI

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Anna', 'Kowalska', '500100101',
        v_dzis - 120, 'aktywne'
    )
    RETURNING klient_id INTO v_k1;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Piotr', 'Nowak', '500100102',
        v_dzis - 100, 'aktywne'
    )
    RETURNING klient_id INTO v_k2;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Julia', 'Wiśniewska', '500100103',
        v_dzis - 90, 'aktywne'
    )
    RETURNING klient_id INTO v_k3;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Michał', 'Wójcik', '500100104',
        v_dzis - 80, 'aktywne'
    )
    RETURNING klient_id INTO v_k4;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Karolina', 'Kamińska', '500100105',
        v_dzis - 70, 'aktywne'
    )
    RETURNING klient_id INTO v_k5;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Adam', 'Lewandowski', '500100106',
        v_dzis - 60, 'aktywne'
    )
    RETURNING klient_id INTO v_k6;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Natalia', 'Zielińska', '500100107',
        v_dzis - 50, 'aktywne'
    )
    RETURNING klient_id INTO v_k7;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Jakub', 'Szymański', '500100108',
        v_dzis - 40, 'aktywne'
    )
    RETURNING klient_id INTO v_k8;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Olga', 'Dąbrowska', '500100109',
        v_dzis - 30, 'nieaktywne'
    )
    RETURNING klient_id INTO v_k9;

    INSERT INTO Klient (
        imie, nazwisko, telefon, data_rejestracji, status_konta
    )
    VALUES (
        'Tomasz', 'Kozłowski', '500100110',
        v_dzis - 20, 'zablokowane'
    )
    RETURNING klient_id INTO v_k10;

    -- 2. PRACOWNICY

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Marcin', 'Mazur', '600100101',
        'administrator', v_dzis - 900
    )
    RETURNING id_pracownika INTO v_admin;

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Katarzyna', 'Krawczyk', '600100102',
        'recepcjonista', v_dzis - 700
    )
    RETURNING id_pracownika INTO v_recepcja;

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Paweł', 'Sikora', '600100103',
        'trener', v_dzis - 600
    )
    RETURNING id_pracownika INTO v_trener1;

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Monika', 'Baran', '600100104',
        'trener', v_dzis - 500
    )
    RETURNING id_pracownika INTO v_trener2;

    INSERT INTO Pracownik (
        imie, nazwisko, telefon, rola, data_zatrudnienia
    )
    VALUES (
        'Aleksandra', 'Lis', '600100105',
        'specjalista ds. mediów społecznościowych',
        v_dzis - 400
    )
    RETURNING id_pracownika INTO v_media;

    -- 3. LOKALE

    INSERT INTO Lokal (
        nazwa, miasto, godzina_otwarcia,
        godzina_zamkniecia, adres
    )
    VALUES (
        'Fitness Centrum',
        'Rzeszów',
        DATE '2000-01-01' + 6/24,
        DATE '2000-01-01' + 23/24,
        'ul. Sportowa 10'
    )
    RETURNING id_lokalu INTO v_lokal1;

    INSERT INTO Lokal (
        nazwa, miasto, godzina_otwarcia,
        godzina_zamkniecia, adres
    )
    VALUES (
        'Fitness Park',
        'Łańcut',
        DATE '2000-01-01' + 7/24,
        DATE '2000-01-01' + 22/24,
        'ul. Aktywna 15'
    )
    RETURNING id_lokalu INTO v_lokal2;

    -- 4. SALE

    INSERT INTO Sala (
        limit_miejsc, Lokal_id_lokalu, nazwa_sali
    )
    VALUES (
        20, v_lokal1, 'Sala fitness'
    )
    RETURNING id_sali INTO v_sala1;

    INSERT INTO Sala (
        limit_miejsc, Lokal_id_lokalu, nazwa_sali
    )
    VALUES (
        10, v_lokal1, 'Sala treningu personalnego'
    )
    RETURNING id_sali INTO v_sala2;

    INSERT INTO Sala (
        limit_miejsc, Lokal_id_lokalu, nazwa_sali
    )
    VALUES (
        15, v_lokal2, 'Sala wielofunkcyjna'
    )
    RETURNING id_sali INTO v_sala3;

    -- 5. SPRZET

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES (
        'Mata treningowa', 'sprawny', v_lokal1
    )
    RETURNING id_sprzetu INTO v_sprzet1;

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES (
        'Hantle 5 kg', 'sprawny', v_lokal1
    )
    RETURNING id_sprzetu INTO v_sprzet2;

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES (
        'Skakanka', 'sprawny', v_lokal1
    )
    RETURNING id_sprzetu INTO v_sprzet3;

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES (
        'Piłka gimnastyczna', 'sprawny', v_lokal2
    )
    RETURNING id_sprzetu INTO v_sprzet4;

    INSERT INTO Sprzet (
        nazwa, stan_techniczny, Lokal_id_lokalu
    )
    VALUES (
        'Guma oporowa', 'uszkodzony', v_lokal2
    )
    RETURNING id_sprzetu INTO v_sprzet5;

    -- 6. SZABLONY ZAJEC

    INSERT INTO Szablon_Zajec (
        nazwa, typ_zajec, poziom_zajec, rodzaj
    )
    VALUES (
        'Joga dla początkujących',
        'Joga', 'Podstawowy', 'Grupowe'
    );

    INSERT INTO Szablon_Zajec (
        nazwa, typ_zajec, poziom_zajec, rodzaj
    )
    VALUES (
        'Pilates klasyczny',
        'Pilates', 'Średniozaawansowany', 'Grupowe'
    );

    INSERT INTO Szablon_Zajec (
        nazwa, typ_zajec, poziom_zajec, rodzaj
    )
    VALUES (
        'Trening obwodowy',
        'Fitness', 'Zaawansowany', 'Grupowe'
    );

    INSERT INTO Szablon_Zajec (
        nazwa, typ_zajec, poziom_zajec, rodzaj
    )
    VALUES (
        'Trening indywidualny',
        'Trening siłowy', 'Indywidualny', 'Personalne'
    );

    -- 7. KATEGORIE KARNETOW I BILETOW
    
    INSERT INTO Kategoria_Karnetu_Biletu (
        nazwa, rodzaj
    )
    VALUES ('OPEN', 'Karnet');

    INSERT INTO Kategoria_Karnetu_Biletu (
        nazwa, rodzaj
    )
    VALUES ('STANDARD', 'Karnet');

    INSERT INTO Kategoria_Karnetu_Biletu (
        nazwa, rodzaj
    )
    VALUES ('JEDNORAZOWY', 'Bilet');

    -- 8. WARIANTY KARNETOW I BILETOW


    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('OPEN', 30, NULL, 200);

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('OPEN', 90, NULL, 480);

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('STANDARD', 30, 8, 120);

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('STANDARD', 7, 2, 60);

    INSERT INTO Typ_Karnetu_Biletu (
        nazwa, okres_dni, limit_wejsc, cena
    )
    VALUES ('JEDNORAZOWY', 1, 1, 30);

    -- 9. PROMOCJE


    PR_PROMOCJA(
        v_prom1,
        'Rabat na pierwszy karnet',
        'FIT20',
        20,
        v_dzis - 10,
        v_dzis + 60,
        'KARNETY',
        NULL
    );


    PR_PROMOCJA(
        v_prom2,
        'Promocja sezonowa',
        NULL,
        10,
        v_dzis - 5,
        v_dzis + 45,
        'KARNETY',
        NULL
    );


    PR_PROMOCJA(
        v_prom3,
        'Joga za polowe ceny',
        'JOGA50',
        50,
        v_dzis - 5,
        v_dzis + 30,
        'ZAJECIA',
        'Joga'
    );


    PR_PROMOCJA(
        v_prom4,
        'Bezpłatny Pilates',
        NULL,
        100,
        v_dzis - 3,
        v_dzis + 30,
        'ZAJECIA',
        'Pilates'
    );


    PR_PROMOCJA(
        v_prom5,
        'Archiwalna promocja fitness',
        'ARCH15',
        15,
        v_dzis - 45,
        v_dzis - 10,
        'ZAJECIA',
        'Fitness'
    );


    PR_PROMOCJA(
        v_prom6,
        'Przyszła promocja na karnety',
        'START25',
        25,
        v_dzis + 30,
        v_dzis + 60,
        'KARNETY',
        NULL
    );

    -- 10. KARNETY, BILETY I PLATNOSCI


    PR_ZAKUP_PRODUKTU(
        'OPEN', 30, v_k1,
        v_prom1, 'FIT20',
        v_dzis, 60, 'karta',
        v_karnet1
    );

    PR_WPLATA(
        v_karnet1, 100, 'przelew',
        0, v_pozostalo
    );


    PR_ZAKUP_PRODUKTU(
        'STANDARD', 30, v_k2,
        NULL, NULL,
        v_dzis, 120, 'gotówka',
        v_karnet2
    );


    PR_ZAKUP_PRODUKTU(
        'STANDARD', 30, v_k3,
        NULL, NULL,
        v_dzis, 50, 'karta',
        v_karnet3
    );


    PR_ZAKUP_PRODUKTU(
        'OPEN', 30, v_k4,
        NULL, NULL,
        v_dzis + 15, 200, 'przelew',
        v_karnet4
    );


    PR_ZAKUP_PRODUKTU(
        'STANDARD', 30, v_k5,
        NULL, NULL,
        v_dzis, 80, 'karta',
        v_karnet5
    );

    PR_WPLATA(
        v_karnet5, 40, 'gotówka',
        0, v_pozostalo
    );

    SELECT id_platnosci
    INTO v_platnosc
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = v_karnet5
    AND kwota = 80;


    PR_ZWROT_PLATNOSCI(
        v_platnosc, 20, 20
    );



    PR_ZAKUP_PRODUKTU(
        'OPEN', 30, v_k6,
        NULL, NULL,
        v_dzis, 200, 'karta',
        v_karnet6
    );

    SELECT id_platnosci
    INTO v_platnosc
    FROM Platnosc
    WHERE Karnet_Bilet_id_karnetu_biletu = v_karnet6;

    PR_ZWROT_PLATNOSCI(
        v_platnosc, 200, 200
    );


    PR_ZAKUP_PRODUKTU(
        'STANDARD', 7, v_k7,
        NULL, NULL,
        v_dzis, 60, 'gotówka',
        v_karnet7
    );


    PR_ZAKUP_PRODUKTU(
        'OPEN', 90, v_k8,
        v_prom2, NULL,
        v_dzis, 432, 'przelew',
        v_karnet8
    );


    PR_ZAKUP_PRODUKTU(
        'STANDARD', 30, v_k1,
        NULL, NULL,
        v_dzis + 30, 120, 'karta',
        v_karnet9
    );


    PR_ZAKUP_PRODUKTU(
        'JEDNORAZOWY', 1, NULL,
        NULL, NULL,
        v_dzis, 30, 'gotówka',
        v_bilet1
    );


    PR_ZAKUP_PRODUKTU(
        'JEDNORAZOWY', 1, v_k3,
        NULL, NULL,
        v_dzis, 30, 'karta',
        v_bilet2
    );


    INSERT INTO Platnosc (
        kwota, data_platnosci, metoda_platnosci,
        Karnet_Bilet_id_karnetu_biletu, status_platnosci
    )
    VALUES (
        70, SYSDATE, 'karta',
        v_karnet3, 'odrzucona'
    );

    -- 11. WEJSCIA I WYJSCIA

    PR_WEJSCIE(v_karnet1, v_wejscie);
    PR_WYJSCIE(v_wejscie);

    PR_WEJSCIE(v_karnet1, v_wejscie);
    PR_WYJSCIE(v_wejscie);


    PR_WEJSCIE(v_karnet7, v_wejscie);
    PR_WYJSCIE(v_wejscie);

    PR_WEJSCIE(v_karnet7, v_wejscie);
    PR_WYJSCIE(v_wejscie);


    PR_WEJSCIE(v_bilet1, v_wejscie);

    -- 12. HARMONOGRAM ZAJEC


    PR_HARMONOGRAM(
        v_z1,
        'Joga dla początkujących',
        v_dzis + 3 + 10/24,
        v_dzis + 3 + 11/24,
        4, 20,
        v_sala1, v_trener1
    );


    PR_HARMONOGRAM(
        v_z2,
        'Pilates klasyczny',
        v_dzis + 4 + 12/24,
        v_dzis + 4 + 13/24,
        3, 30,
        v_sala1, v_trener2
    );


    PR_HARMONOGRAM(
        v_z3,
        'Trening obwodowy',
        v_dzis + 5 + 16/24,
        v_dzis + 5 + 17/24,
        2, 0,
        v_sala3, v_trener1
    );


    PR_HARMONOGRAM(
        v_z4,
        'Joga dla początkujących',
        v_dzis + 6 + 9/24,
        v_dzis + 6 + 10/24,
        10, 0,
        v_sala1, v_trener2
    );


    PR_HARMONOGRAM(
        v_z5,
        'Trening obwodowy',
        v_dzis + 7 + 15/24,
        v_dzis + 7 + 16/24,
        10, 0,
        v_sala3, v_trener1
    );


    PR_HARMONOGRAM(
        v_z6,
        'Trening indywidualny',
        v_dzis + 3 + 14/24,
        v_dzis + 3 + 15/24,
        1, 100,
        v_sala2, v_trener1
    );


    PR_HARMONOGRAM(
        v_z7,
        'Trening indywidualny',
        v_dzis + 4 + 14/24,
        v_dzis + 4 + 15/24,
        1, 100,
        v_sala2, v_trener2
    );


    PR_HARMONOGRAM(
        v_z8,
        'Trening indywidualny',
        v_dzis + 5 + 10/24,
        v_dzis + 5 + 11/24,
        1, 120,
        v_sala2, v_trener1
    );

    PR_HARMONOGRAM(
        v_z9,
        'Trening indywidualny',
        v_dzis + 6 + 17/24,
        v_dzis + 6 + 18/24,
        1, 120,
        v_sala2, v_trener2
    );

    -- 13. REZERWACJE ZAJEC GRUPOWYCH


    PR_REZERWACJA(
        v_k1, v_z1, v_karnet1,
        v_prom3, 'JOGA50',
        v_dzis + 3 + 10/24,
        v_dzis + 3 + 11/24,
        10, v_naleznosc
    );


    PR_REZERWACJA(
        v_k2, v_z1, v_karnet2,
        NULL, NULL,
        v_dzis + 3 + 10/24,
        v_dzis + 3 + 11/24,
        20, v_naleznosc
    );


    PR_REZERWACJA(
        v_k1, v_z2, v_karnet1,
        v_prom4, NULL,
        v_dzis + 4 + 12/24,
        v_dzis + 4 + 13/24,
        0, v_naleznosc
    );


    PR_REZERWACJA(
        v_k2, v_z3, v_karnet2,
        NULL, NULL,
        v_dzis + 5 + 16/24,
        v_dzis + 5 + 17/24,
        0, v_naleznosc
    );


    PR_REZERWACJA(
        v_k8, v_z3, v_karnet8,
        NULL, NULL,
        v_dzis + 5 + 16/24,
        v_dzis + 5 + 17/24,
        0, v_naleznosc
    );


    PR_REZERWACJA(
        v_k1, v_z5, v_karnet1,
        NULL, NULL,
        v_dzis + 7 + 15/24,
        v_dzis + 7 + 16/24,
        0, v_naleznosc
    );


    PR_ANULUJ_ZAJECIA(v_z5, v_liczba);

    -- 14. REZERWACJE TRENINGOW PERSONALNYCH

    PR_REZERWACJA(
        v_k1, v_z6, NULL,
        NULL, NULL,
        v_dzis + 3 + 14/24,
        v_dzis + 3 + 15/24,
        0, v_naleznosc
    );

    PR_STATUS_REZERWACJI(
        v_k1, v_z6, 'potwierdzona', v_trener1
    );


    PR_REZERWACJA(
        v_k2, v_z7, NULL,
        NULL, NULL,
        v_dzis + 4 + 14/24,
        v_dzis + 4 + 15/24,
        0, v_naleznosc
    );


    PR_REZERWACJA(
        v_k3, v_z8, NULL,
        NULL, NULL,
        v_dzis + 5 + 10/24,
        v_dzis + 5 + 11/24,
        0, v_naleznosc
    );

    PR_STATUS_REZERWACJI(
        v_k3, v_z8, 'odrzucona', v_trener1
    );


    PR_REZERWACJA(
        v_k8, v_z9, NULL,
        NULL, NULL,
        v_dzis + 6 + 17/24,
        v_dzis + 6 + 18/24,
        0, v_naleznosc
    );

    PR_STATUS_REZERWACJI(
        v_k8, v_z9, 'anulowana'
    );

    -- 15. WYPOZYCZENIA SPRZETU

    PR_WYPOZYCZENIE(
        v_k1, v_sprzet1, v_wypozyczenie
    );

    PR_ZWROT_SPRZETU(v_wypozyczenie);


    PR_WYPOZYCZENIE(
        v_k2, v_sprzet2, v_wypozyczenie
    );


    PR_WYPOZYCZENIE(
        v_k8, v_sprzet3, v_wypozyczenie
    );

    PR_ZWROT_SPRZETU(v_wypozyczenie);

    -- 16. SZABLONY PLANOW TRENINGOWYCH

    INSERT INTO Szablon_Planu (
        nazwa_planu, link_filmu, link_planu_zywieniowego
    )
    VALUES (
        'Trening ogólnorozwojowy',
        'https://example.com/film/trening-ogolny',
        'https://example.com/dieta/plan-ogolny'
    );

    INSERT INTO Szablon_Planu (
        nazwa_planu, link_filmu, link_planu_zywieniowego
    )
    VALUES (
        'Trening siłowy',
        'https://example.com/film/trening-silowy',
        NULL
    );

    INSERT INTO Szablon_Planu (
        nazwa_planu, link_filmu, link_planu_zywieniowego
    )
    VALUES (
        'Trening podstawowy',
        NULL,
        NULL
    );

    -- 17. CWICZENIA

    INSERT INTO Cwiczenie (
        nazwa_cwiczenia, opis_wykonania
    )
    VALUES (
        'Przysiad',
        'Ugięcie nóg w stawach kolanowych i biodrowych oraz powrót do pozycji stojącej.'
    );

    INSERT INTO Cwiczenie (
        nazwa_cwiczenia, opis_wykonania
    )
    VALUES (
        'Pompki',
        'Uginanie i prostowanie ramion w podporze przodem.'
    );

    INSERT INTO Cwiczenie (
        nazwa_cwiczenia, opis_wykonania
    )
    VALUES (
        'Wiosłowanie hantlami',
        'Przyciąganie hantli do tułowia w pozycji pochylonej.'
    );

    INSERT INTO Cwiczenie (
        nazwa_cwiczenia, opis_wykonania
    )
    VALUES (
        'Deska',
        'Utrzymywanie stabilnej pozycji ciała w podporze na przedramionach.'
    );

    -- =====================================================
    -- 18. POWIAZANIA SZABLONOW Z CWICZENIAMI
    -- =====================================================

    PR_CWICZENIE_PLANU(
        'Trening ogólnorozwojowy', 'Przysiad', 'DODAJ'
    );

    PR_CWICZENIE_PLANU(
        'Trening ogólnorozwojowy', 'Pompki', 'DODAJ'
    );

    PR_CWICZENIE_PLANU(
        'Trening ogólnorozwojowy', 'Deska', 'DODAJ'
    );

    PR_CWICZENIE_PLANU(
        'Trening siłowy', 'Wiosłowanie hantlami', 'DODAJ'
    );

    PR_CWICZENIE_PLANU(
        'Trening siłowy', 'Przysiad', 'DODAJ'
    );

    PR_CWICZENIE_PLANU(
        'Trening podstawowy', 'Deska', 'DODAJ'
    );

    -- =====================================================
    -- 19. PRZYDZIELANIE PLANOW TRENINGOWYCH
    -- =====================================================

    PR_PRZYDZIEL_PLAN(
        v_k1, v_trener1,
        'Trening ogólnorozwojowy', v_plan
    );

    PR_PRZYDZIEL_PLAN(
        v_k1, v_trener2,
        'Trening siłowy', v_plan
    );

    PR_PRZYDZIEL_PLAN(
        v_k2, v_trener1,
        'Trening podstawowy', v_plan
    );

    PR_PRZYDZIEL_PLAN(
        v_k8, v_trener2,
        'Trening siłowy', v_plan
    );

    -- =====================================================
    -- 20. PUBLIKACJE
    -- =====================================================

    INSERT INTO Publikacja (
        platforma, data_utworzenia, data_publikacji,
        liczba_wyswietlen, data_planowana,
        Pracownik_id_pracownika, Promocja_id_promocji,
        tresc, status, link_multimediow
    )
    VALUES (
        'Facebook',
        v_dzis - 8,
        v_dzis - 7,
        1250,
        v_dzis - 7,
        v_media,
        v_prom1,
        'Skorzystaj z rabatu 20 procent na zakup karnetu.',
        'opublikowana',
        'https://example.com/media/fit20'
    );

    INSERT INTO Publikacja (
        platforma, data_utworzenia, data_publikacji,
        liczba_wyswietlen, data_planowana,
        Pracownik_id_pracownika, Promocja_id_promocji,
        tresc, status, link_multimediow
    )
    VALUES (
        'Instagram',
        v_dzis - 2,
        NULL,
        NULL,
        v_dzis + 2,
        v_media,
        v_prom3,
        'Zapraszamy na zajęcia jogi z rabatem 50 procent.',
        'zaplanowana',
        'https://example.com/media/joga'
    );

    INSERT INTO Publikacja (
        platforma, data_utworzenia, data_publikacji,
        liczba_wyswietlen, data_planowana,
        Pracownik_id_pracownika, Promocja_id_promocji,
        tresc, status, link_multimediow
    )
    VALUES (
        'Facebook',
        v_dzis - 1,
        NULL,
        NULL,
        NULL,
        v_media,
        NULL,
        'Nowy harmonogram zajęć grupowych.',
        'szkic',
        NULL
    );

    INSERT INTO Publikacja (
        platforma, data_utworzenia, data_publikacji,
        liczba_wyswietlen, data_planowana,
        Pracownik_id_pracownika, Promocja_id_promocji,
        tresc, status, link_multimediow
    )
    VALUES (
        'Instagram',
        v_dzis - 3,
        NULL,
        NULL,
        v_dzis - 1,
        v_media,
        v_prom4,
        'Bezpłatne zajęcia Pilates dla klientów klubu.',
        'błąd publikacji',
        'https://example.com/media/pilates'
    );

    -- Koncowa aktualizacja statusow

    PR_AKTUALIZUJ_STATUSY;

    DBMS_OUTPUT.PUT_LINE(
        'Dane testowe zostaly wprowadzone poprawnie.'
    );

    DBMS_OUTPUT.PUT_LINE(
        'Przed zatwierdzeniem wykonaj zapytanie weryfikacyjne.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_dane_testowe;
        RAISE;
END;
/

WITH dane AS (
    SELECT 'KLIENT' AS tabela, COUNT(*) AS liczba FROM Klient
    UNION ALL
    SELECT 'PRACOWNIK', COUNT(*) FROM Pracownik
    UNION ALL
    SELECT 'LOKAL', COUNT(*) FROM Lokal
    UNION ALL
    SELECT 'SALA', COUNT(*) FROM Sala
    UNION ALL
    SELECT 'SPRZET', COUNT(*) FROM Sprzet
    UNION ALL
    SELECT 'SZABLON_ZAJEC', COUNT(*) FROM Szablon_Zajec
    UNION ALL
    SELECT 'ZAJECIA', COUNT(*) FROM Zajecia
    UNION ALL
    SELECT 'KATEGORIA_KARNETU_BILETU', COUNT(*)
    FROM Kategoria_Karnetu_Biletu
    UNION ALL
    SELECT 'TYP_KARNETU_BILETU', COUNT(*)
    FROM Typ_Karnetu_Biletu
    UNION ALL
    SELECT 'PROMOCJA', COUNT(*) FROM Promocja
    UNION ALL
    SELECT 'KARNET_BILET', COUNT(*) FROM Karnet_Bilet
    UNION ALL
    SELECT 'PLATNOSC', COUNT(*) FROM Platnosc
    UNION ALL
    SELECT 'WEJSCIE', COUNT(*) FROM Wejscie
    UNION ALL
    SELECT 'REZERWACJA', COUNT(*) FROM REZERWACJA
    UNION ALL
    SELECT 'WYPOZYCZENIE', COUNT(*) FROM WYPOZYCZENIE
    UNION ALL
    SELECT 'SZABLON_PLANU', COUNT(*) FROM Szablon_Planu
    UNION ALL
    SELECT 'CWICZENIE', COUNT(*) FROM Cwiczenie
    UNION ALL
    SELECT 'SZABLON_CWICZENIE', COUNT(*) FROM Szablon_Cwiczenie
    UNION ALL
    SELECT 'PLAN_TRENINGOWY', COUNT(*) FROM Plan_Treningowy
    UNION ALL
    SELECT 'PUBLIKACJA', COUNT(*) FROM Publikacja
)
SELECT tabela, liczba
FROM (
    SELECT tabela, liczba, 1 AS kolejnosc
    FROM dane
    UNION ALL
    SELECT 'RAZEM', SUM(liczba), 2
    FROM dane
)
ORDER BY kolejnosc, tabela;

COMMIT;
