SELECT kb.id_karnetu_biletu,
       kb.Klient_klient_id AS klient_id,
       t.nazwa,
       t.okres_dni,
       kb.data_konca,
       t.limit_wejsc
FROM Karnet_Bilet kb
JOIN Typ_Karnetu_Biletu t
    ON kb.Typ_Karnetu_Biletu_nazwa = t.nazwa
    AND kb.Typ_Karnetu_Biletu_okres_dni = t.okres_dni
JOIN Kategoria_Karnetu_Biletu k
    ON t.nazwa = k.nazwa
WHERE k.rodzaj = 'Karnet'
AND kb.status = 'aktywny'
AND TRUNC(SYSDATE) BETWEEN TRUNC(kb.data_poczatku)
                       AND TRUNC(kb.data_konca)
ORDER BY kb.id_karnetu_biletu;


SELECT kb.id_karnetu_biletu,
       t.limit_wejsc,
       COUNT(w.id_wejscia) AS liczba_wejsc
FROM Karnet_Bilet kb
JOIN Typ_Karnetu_Biletu t
    ON kb.Typ_Karnetu_Biletu_nazwa = t.nazwa
    AND kb.Typ_Karnetu_Biletu_okres_dni = t.okres_dni
JOIN Kategoria_Karnetu_Biletu k
    ON t.nazwa = k.nazwa
LEFT JOIN Wejscie w
    ON kb.id_karnetu_biletu = w.Karnet_Bilet_id_karnetu_biletu
WHERE k.rodzaj = 'Karnet'
AND kb.status = 'aktywny'
AND TRUNC(SYSDATE) BETWEEN TRUNC(kb.data_poczatku)
                       AND TRUNC(kb.data_konca)
GROUP BY kb.id_karnetu_biletu, t.limit_wejsc
ORDER BY kb.id_karnetu_biletu;


SELECT klient_id, imie, nazwisko
FROM Klient

MINUS

SELECT kl.klient_id, kl.imie, kl.nazwisko
FROM Klient kl
JOIN Karnet_Bilet kb
    ON kl.klient_id = kb.Klient_klient_id
JOIN Typ_Karnetu_Biletu t
    ON kb.Typ_Karnetu_Biletu_nazwa = t.nazwa
    AND kb.Typ_Karnetu_Biletu_okres_dni = t.okres_dni
JOIN Kategoria_Karnetu_Biletu k
    ON t.nazwa = k.nazwa
WHERE k.rodzaj = 'Karnet'
AND kb.status = 'aktywny'
AND TRUNC(SYSDATE) BETWEEN TRUNC(kb.data_poczatku)
                       AND TRUNC(kb.data_konca)
ORDER BY klient_id;



SELECT p.Karnet_Bilet_id_karnetu_biletu AS id_karnetu_biletu,
       COUNT(p.id_platnosci) AS liczba_wplat,
       SUM(p.kwota) AS suma_pierwotnych_wplat
FROM Platnosc p
WHERE p.status_platnosci IN (
    'potwierdzona',
    'częściowo zwrócona',
    'całkowicie zwrócona'
)
GROUP BY p.Karnet_Bilet_id_karnetu_biletu
HAVING COUNT(p.id_platnosci) >= 2
ORDER BY id_karnetu_biletu;


SELECT z.id_zajec,
       z.nazwa,
       z.data_rozpoczecia,
       z.limit_uczestnikow - COUNT(r.Klient_klient_id)
           AS wolne_miejsca
FROM Zajecia z
JOIN Szablon_Zajec s
    ON z.nazwa = s.nazwa
LEFT JOIN REZERWACJA r
    ON z.id_zajec = r.Zajecia_id_zajec
    AND r.status IN (
        'potwierdzona',
        'oczekująca na potwierdzenie'
    )
WHERE z.data_rozpoczecia > SYSDATE
AND z.status = 'planowane'
AND s.rodzaj = 'Grupowe'
GROUP BY z.id_zajec,
         z.nazwa,
         z.data_rozpoczecia,
         z.limit_uczestnikow
HAVING COUNT(r.Klient_klient_id) < z.limit_uczestnikow
ORDER BY z.data_rozpoczecia, z.id_zajec;

SELECT s.id_sprzetu,
       s.nazwa,
       s.Lokal_id_lokalu AS id_lokalu,
       l.miasto,
       l.adres
FROM Sprzet s
JOIN Lokal l
    ON s.Lokal_id_lokalu = l.id_lokalu
WHERE LOWER(TRIM(s.stan_techniczny)) = 'sprawny'
AND NOT EXISTS (
    SELECT 1
    FROM WYPOZYCZENIE w
    WHERE w.Sprzet_id_sprzetu = s.id_sprzetu
    AND w.status = 'aktywne'
)
ORDER BY l.miasto, s.nazwa;

SELECT p.id_planu,
       p.nazwa_planu,
       c.nazwa_cwiczenia,
       c.opis_wykonania
FROM Plan_Treningowy p
JOIN Szablon_Cwiczenie sc
    ON p.nazwa_planu = sc.Szablon_Planu_nazwa_planu
JOIN Cwiczenie c
    ON sc.nazwa_cwiczenia = c.nazwa_cwiczenia
WHERE p.Klient_klient_id = (
    SELECT klient_id
    FROM Klient
    WHERE imie = 'Anna'
    AND nazwisko = 'Kowalska'
    AND telefon = '500100101'
)
ORDER BY p.id_planu, c.nazwa_cwiczenia;



SELECT kb.Klient_klient_id AS klient_id
FROM Karnet_Bilet kb
JOIN Typ_Karnetu_Biletu t
    ON kb.Typ_Karnetu_Biletu_nazwa = t.nazwa
    AND kb.Typ_Karnetu_Biletu_okres_dni = t.okres_dni
JOIN Kategoria_Karnetu_Biletu k
    ON t.nazwa = k.nazwa
WHERE k.rodzaj = 'Karnet'
AND kb.status = 'aktywny'
AND TRUNC(SYSDATE) BETWEEN TRUNC(kb.data_poczatku)
                       AND TRUNC(kb.data_konca)

INTERSECT

SELECT p.Klient_klient_id
FROM Plan_Treningowy p
JOIN Szablon_Planu s
    ON p.nazwa_planu = s.nazwa_planu
WHERE s.link_filmu IS NOT NULL
OR s.link_planu_zywieniowego IS NOT NULL
ORDER BY klient_id;

SELECT p.id_promocji,
       p.nazwa,
       p.procent_rabatu,
       p.typ_zajec_objety
FROM Promocja p
WHERE p.typ_zajec_objety IS NOT NULL
AND TRUNC(SYSDATE) BETWEEN TRUNC(p.data_od)
                       AND TRUNC(p.data_do)
ORDER BY p.id_promocji;

SELECT p.id_promocji,
       p.procent_rabatu,
       t.nazwa,
       t.okres_dni,
       t.cena
FROM Promocja p
CROSS JOIN Typ_Karnetu_Biletu t
JOIN Kategoria_Karnetu_Biletu k
    ON t.nazwa = k.nazwa
WHERE p.typ_zajec_objety IS NULL
AND k.rodzaj = 'Karnet'
AND TRUNC(SYSDATE) BETWEEN TRUNC(p.data_od)
                       AND TRUNC(p.data_do)
ORDER BY p.id_promocji, t.nazwa, t.okres_dni;