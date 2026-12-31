CREATE INDEX IX_KB_KLIENT_STATUS
ON Karnet_Bilet (Klient_klient_id, status);

CREATE INDEX IX_WEJ_PRODUKT_DATA
ON Wejscie (Karnet_Bilet_id_karnetu_biletu, data_wejscia);

CREATE INDEX IX_PLAT_PROD_STATUS
ON Platnosc (Karnet_Bilet_id_karnetu_biletu, status_platnosci);

CREATE INDEX IX_REZ_ZAJ_STATUS
ON REZERWACJA (Zajecia_id_zajec, status);

CREATE INDEX IX_ZAJ_SALA_START
ON Zajecia (Sala_id_sali, data_rozpoczecia);

CREATE INDEX IX_ZAJ_TRENER_START
ON Zajecia (Pracownik_id_pracownika, data_rozpoczecia);

CREATE INDEX IX_WYP_SPRZ_STATUS
ON WYPOZYCZENIE (Sprzet_id_sprzetu, status);

CREATE INDEX IX_PLAN_KLIENT_DATA
ON Plan_Treningowy (Klient_klient_id, data_utworzenia);

CREATE INDEX IX_PUB_TERMIN
ON Publikacja (data_planowana);

CREATE INDEX IX_SC_SZABLON
ON Szablon_Cwiczenie (Szablon_Planu_nazwa_planu);