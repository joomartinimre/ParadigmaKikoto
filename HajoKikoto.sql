/* =========================================================
   HajoKikoto adatbázis – Kapitány, Kikötő, Hajó
   My SQL Server
   ========================================================= */

CREATE DATABASE HajoKikoto;


USE HajoKikoto;



/* ---------- Kapitány ---------- */
CREATE TABLE Kapitany
(
    ID      INT AUTO_INCREMENT NOT NULL,
    Nev     VARCHAR(100)     NOT NULL,
    Jelszo  VARCHAR(256)     NOT NULL,   -- PBKDF2 hash: "so_base64.hash_base64"
    Kor     INT               NOT NULL,

    CONSTRAINT PK_Kapitany PRIMARY KEY (ID)
    
);


/* ---------- Kikötő ---------- */
CREATE TABLE Kikoto
(
    ID         INT AUTO_INCREMENT NOT NULL,
    Nev        VARCHAR(100)     NOT NULL,
    Varos      VARCHAR(100)     NOT NULL,
    Orszag     VARCHAR(100)     NOT NULL,
    Kapacitas  INT               NOT NULL,

    CONSTRAINT PK_Kikoto PRIMARY KEY (ID)
);


/* ---------- Hajó ---------- */
CREATE TABLE Hajo
(
    ID          INT AUTO_INCREMENT NOT NULL,
    Nev         VARCHAR(100)     NOT NULL,
    Tipus       VARCHAR(50)      NOT NULL,
    Hossz       float(6,2)      NOT NULL,   -- méterben
    KapitanyID  INT               NOT NULL,   -- minden hajónak van kapitánya
    KikotoID    INT               NULL,       -- NULL = éppen úton van

    CONSTRAINT PK_Hajo PRIMARY KEY (ID),
    

    -- Kapitány 1 : N Hajó ("irányít")
    -- Nem törölhető az a kapitány, akinek van hajója
    CONSTRAINT FK_Hajo_Kapitany FOREIGN KEY (KapitanyID)
        REFERENCES Kapitany (ID)
        ON DELETE NO ACTION,

    -- Kikötő 1 : N Hajó ("kiköt")
    -- Kikötő törlésekor a hajói "úton" állapotba kerülnek
    CONSTRAINT FK_Hajo_Kikoto FOREIGN KEY (KikotoID)
        REFERENCES Kikoto (ID)
        ON DELETE SET NULL
);


CREATE INDEX IX_Hajo_KapitanyID ON Hajo (KapitanyID);
CREATE INDEX IX_Hajo_KikotoID   ON Hajo (KikotoID);


/* ---------- Összes adat egy táblázatban ---------- */
CREATE VIEW vw_OsszesAdat
AS
SELECT  h.ID            AS HajoID,
        h.Nev           AS HajoNev,
        h.Tipus,
        h.Hossz,
        k.Nev           AS KapitanyNev,
        k.Kor           AS KapitanyKor,
        ki.Nev          AS KikotoNev,
        ki.Varos,
        ki.Orszag
FROM    Hajo h
JOIN    Kapitany k   ON k.ID  = h.KapitanyID
LEFT JOIN Kikoto ki  ON ki.ID = h.KikotoID;


/* ---------- Tesztadatok ----------
   Jelszavak (csak teszteléshez): kapitany1 ... kapitany4
   A hash-ek C#-ban Rfc2898DeriveBytes.Pbkdf2(..., 100_000, SHA256, 32)
   hívással ellenőrizhetők.                                          */
INSERT INTO Kapitany (Nev, Jelszo, Kor) VALUES
('Kovács Péter',  'h7Js3gjUX4BzrMbFJwUMSQ==.dnC8xYFrLcLbhHnTc0RZ3cRj10sEendtYJhJvfwUz7k=', 45),
('Nagy Anna',     'jn7R1Ro4zgMVUINrl9xBiw==.Wy+P5Rf6x4Og97AwKm3wSj51uL6UkC/zbgHZ4c85bPA=', 38),
('Szabó Gábor',   'veQ4dChg92QsdNtDJh565w==.SWgCKLcsTH6Kuep+D+gSJsGWgpbxIY8fjZBYraYf36c=', 52),
('Tóth Eszter',   'T6JDdG8RErw+RHXSu+DU/g==.orqm4rh5yh6V2taQFqQ+KQcmSuPHNw/UItsS4UP8TC4=', 29);

INSERT INTO Kikoto (Nev, Varos, Orszag, Kapacitas) VALUES
('Balatonfüredi kikötő', 'Balatonfüred', 'Magyarország', 10),
('Hamburgi kikötő',      'Hamburg',      'Németország',  50),
('Rotterdami kikötő',    'Rotterdam',    'Hollandia',    80),
('Splitti kikötő',       'Split',        'Horvátország', 25);

INSERT INTO Hajo (Nev, Tipus, Hossz, KapitanyID, KikotoID) VALUES
('Kék Szalag',     'Vitorlás',   12.50, 1, 1),
('Hullámlovas',    'Jacht',      18.20, 1, 4),
('Északi Szél',    'Teherhajó', 145.00, 2, 2),
('Duna Királynő',  'Személyszállító', 65.30, 3, 3),
('Tengeri Sas',    'Teherhajó', 210.75, 3, 3),
('Sirály',         'Vitorlás',    9.80, 4, NULL);   -- éppen úton


SELECT * FROM vw_OsszesAdat;

