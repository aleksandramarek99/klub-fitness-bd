ALTER TABLE Promocja
ADD CONSTRAINT Promocja_Kod_UK UNIQUE (kod_rabatowy);

ALTER TABLE Typ_Karnetu_Biletu
ADD CONSTRAINT Typ_Karnetu_Biletu_Cena_CK
CHECK (cena > 0);

ALTER TABLE Karnet_Bilet
ADD CONSTRAINT Karnet_Bilet_Cena_CK
CHECK (cena_zakupu > 0);

ALTER TABLE Platnosc
ADD CONSTRAINT Platnosc_Kwota_CK
CHECK (kwota > 0);

ALTER TABLE Zajecia
ADD CONSTRAINT Zajecia_Cena_CK
CHECK (cena >= 0);


ALTER TABLE Promocja
ADD CONSTRAINT Promocja_Rabat_CK
CHECK (
    procent_rabatu > 0
    AND (
        (typ_zajec_objety IS NULL AND procent_rabatu < 100)
        OR
        (typ_zajec_objety IS NOT NULL AND procent_rabatu <= 100)
    )
);

ALTER TABLE Typ_Karnetu_Biletu
ADD CONSTRAINT Typ_Karnetu_Biletu_Okres_CK
CHECK (okres_dni > 0);

ALTER TABLE Typ_Karnetu_Biletu
ADD CONSTRAINT Typ_Karnetu_Biletu_Limit_CK
CHECK (limit_wejsc IS NULL OR limit_wejsc > 0);

ALTER TABLE Sala
ADD CONSTRAINT Sala_Limit_Miejsc_CK
CHECK (limit_miejsc > 0);

ALTER TABLE Zajecia
ADD CONSTRAINT Zajecia_Limit_Uczestnikow_CK
CHECK (limit_uczestnikow > 0);




ALTER TABLE Karnet_Bilet
ADD CONSTRAINT Karnet_Bilet_Daty_CK
CHECK (data_konca >= data_poczatku);

ALTER TABLE Promocja
ADD CONSTRAINT Promocja_Daty_CK
CHECK (data_do >= data_od);

ALTER TABLE Zajecia
ADD CONSTRAINT Zajecia_Daty_CK
CHECK (data_zakonczenia > data_rozpoczecia);

ALTER TABLE Wejscie
ADD CONSTRAINT Wejscie_Daty_CK
CHECK (data_wyjscia IS NULL OR data_wyjscia >= data_wejscia);

ALTER TABLE WYPOZYCZENIE
ADD CONSTRAINT Wypozyczenie_Daty_CK
CHECK (data_zwrotu IS NULL OR data_zwrotu >= data_wypozyczenia);



ALTER TABLE Klient
ADD CONSTRAINT Klient_Status_CK
CHECK (status_konta IN ('aktywne', 'nieaktywne', 'zablokowane'));

ALTER TABLE Pracownik
ADD CONSTRAINT Pracownik_Rola_CK
CHECK (rola IN ('administrator', 'recepcjonista', 'trener',
                'specjalista ds. mediów społecznościowych'));

ALTER TABLE Kategoria_Karnetu_Biletu
ADD CONSTRAINT Kategoria_Rodzaj_CK
CHECK (rodzaj IN ('Karnet', 'Bilet'));

ALTER TABLE Szablon_Zajec
ADD CONSTRAINT Szablon_Zajec_Rodzaj_CK
CHECK (rodzaj IN ('Grupowe', 'Personalne'));

ALTER TABLE Zajecia
ADD CONSTRAINT Zajecia_Status_CK
CHECK (status IN ('planowane', 'zakończone', 'anulowane'));

ALTER TABLE Karnet_Bilet
ADD CONSTRAINT Karnet_Bilet_Status_CK
CHECK (status IN ('oczekujący na aktywację', 'aktywny',
                  'oczekujący na dopłatę', 'zablokowany',
                  'anulowany', 'wykorzystany', 'wygasły'));

ALTER TABLE Platnosc
ADD CONSTRAINT Platnosc_Status_CK
CHECK (status_platnosci IN ('oczekująca na potwierdzenie',
                            'potwierdzona', 'odrzucona',
                            'częściowo zwrócona', 'całkowicie zwrócona'));

ALTER TABLE REZERWACJA
ADD CONSTRAINT Rezerwacja_Status_CK
CHECK (status IN ('oczekująca na potwierdzenie',
                  'potwierdzona', 'odrzucona', 'anulowana'));

ALTER TABLE Publikacja
ADD CONSTRAINT Publikacja_Status_CK
CHECK (status IN ('szkic', 'zaplanowana', 'opublikowana', 'błąd publikacji'));

ALTER TABLE WYPOZYCZENIE
ADD CONSTRAINT Wypozyczenie_Status_CK
CHECK (
    (status = 'aktywne' AND data_zwrotu IS NULL)
    OR
    (status = 'zakończone' AND data_zwrotu IS NOT NULL)
);

ALTER TABLE Publikacja
ADD CONSTRAINT Publikacja_Wyswietlenia_CK
CHECK (liczba_wyswietlen >= 0);