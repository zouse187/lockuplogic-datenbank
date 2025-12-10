/*==============================================================*/
/* Table: ANGESTELLTER                                          */
/*==============================================================*/
drop table ANGESTELLTER cascade constraints;

create table ANGESTELLTER (
   ANGESTELLTER_ID      NUMBER(10) not null,
   PERSON_ID            NUMBER(10) not null,
   ABTEILUNG            VARCHAR2(50),
   POSITION             VARCHAR2(50),
   EINTRITTSDATUM       DATE,
   constraint PK_ANGESTELLTER primary key (ANGESTELLTER_ID)
);

/*==============================================================*/
/* Table: ANWALT                                                */
/*==============================================================*/
drop table ANWALT cascade constraints;

create table ANWALT (
   ANWALT_ID            NUMBER(10) not null,
   NAME                 VARCHAR2(100) not null,
   TELEFON              VARCHAR2(50),
   EMAIL                VARCHAR2(100),
   constraint PK_ANWALT primary key (ANWALT_ID)
);

/*==============================================================*/
/* Table: ARTIKEL                                               */
/*==============================================================*/
drop table ARTIKEL cascade constraints;

create table ARTIKEL (
   ARTIKEL_ID           NUMBER(10) not null,
   NAME                 VARCHAR2(100) not null,
   BESCHREIBUNG         VARCHAR2(255),
   PREIS                NUMBER(10,2),
   constraint PK_ARTIKEL primary key (ARTIKEL_ID)
);

/*==============================================================*/
/* Table: AUSBILDUNG                                            */
/*==============================================================*/
drop table AUSBILDUNG cascade constraints;

create table AUSBILDUNG (
   AUSBILDUNG_ID        NUMBER(10) not null,
   PERSON_ID            NUMBER(10) not null,
   ABSCHLUSS            VARCHAR2(100),
   JAHR                 DATE,
   constraint PK_AUSBILDUNG primary key (AUSBILDUNG_ID)
);

/*==============================================================*/
/* Table: BELEGUNG                                              */
/*==============================================================*/
drop table BELEGUNG cascade constraints;

create table BELEGUNG (
   BELEGUNG_ID          NUMBER(10) not null,
   ZELLE_ID             NUMBER(10) not null,
   GEFANGENER_ID        NUMBER(10) not null,
   VON_DATUM            DATE not null,
   BIS_DATUM            DATE,
   constraint PK_BELEGUNG primary key (BELEGUNG_ID)
);

/*==============================================================*/
/* Table: BESCHAEFTIGUNG                                        */
/*==============================================================*/
drop table BESCHAEFTIGUNG cascade constraints;

create table BESCHAEFTIGUNG (
   BESCHAEFTIGUNG_ID    NUMBER(10) not null,
   NAME                 VARCHAR2(100) not null,
   BESCHREIBUNG         VARCHAR2(255),
   constraint PK_BESCHAEFTIGUNG primary key (BESCHAEFTIGUNG_ID)
);

/*==============================================================*/
/* Table: BESUCH                                                */
/*==============================================================*/
drop table BESUCH cascade constraints;

create table BESUCH (
   BESUCH_ID            NUMBER(10) not null,
   GEFANGENER_ID        NUMBER(10) not null,
   BESUCHER_ID          NUMBER(10) not null,
   DATUM                DATE not null,
   DAUER_MIN            NUMBER(10),
   constraint PK_BESUCH primary key (BESUCH_ID)
);

/*==============================================================*/
/* Table: BESUCHER                                              */
/*==============================================================*/
drop table BESUCHER cascade constraints;

create table BESUCHER (
   BESUCHER_ID          NUMBER(10) not null,
   NAME                 VARCHAR2(100) not null,
   TELEFON              VARCHAR2(50),
   EMAIL                VARCHAR2(100),
   constraint PK_BESUCHER primary key (BESUCHER_ID)
);

/*==============================================================*/
/* Table: DELIKT                                                */
/*==============================================================*/
drop table DELIKT cascade constraints;

create table DELIKT (
   DELIKT_ID            NUMBER(10) not null,
   BEZEICHNUNG          VARCHAR2(100) not null,
   STRAFRAHMEN          VARCHAR2(100),
   constraint PK_DELIKT primary key (DELIKT_ID)
);

/*==============================================================*/
/* Table: GEBAEUDE                                              */
/*==============================================================*/
drop table GEBAEUDE cascade constraints;

create table GEBAEUDE (
   GEBAEUDE_ID          NUMBER(10) not null,
   STANDORT_ID          NUMBER(10) not null,
   NAME                 VARCHAR2(100),
   TYP                  VARCHAR2(50),
   constraint PK_GEBAEUDE primary key (GEBAEUDE_ID)
);

/*==============================================================*/
/* Table: GEFANGENER                                            */
/*==============================================================*/
drop table GEFANGENER cascade constraints;

create table GEFANGENER (
   GEFANGENER_ID        NUMBER(10) not null,
   PERSON_ID            NUMBER(10) not null,
   STATUS               VARCHAR2(50),
   SICHERHEITSSTUFE     VARCHAR2(20),
   constraint PK_GEFANGENER primary key (GEFANGENER_ID)
);

/*==============================================================*/
/* Table: GEFANGENER_ANWALT                                     */
/*==============================================================*/
drop table GEFANGENER_ANWALT cascade constraints;

create table GEFANGENER_ANWALT (
   GEFANGENER_ID        NUMBER(10) not null,
   ANWALT_ID            NUMBER(10) not null,
   constraint PK_GEFANGENER_ANWALT primary key (GEFANGENER_ID, ANWALT_ID)
);

/*==============================================================*/
/* Table: GEFANGENER_BESCHAEFTIGUNG                             */
/*==============================================================*/
drop table GEFANGENER_BESCHAEFTIGUNG cascade constraints;

create table GEFANGENER_BESCHAEFTIGUNG (
   GEFANGENER_ID        NUMBER(10) not null,
   BESCHAEFTIGUNG_ID    NUMBER(10) not null,
   constraint PK_GEFANGENER_BESCHAEFTIGUNG primary key (GEFANGENER_ID, BESCHAEFTIGUNG_ID)
);

/*==============================================================*/
/* Table: GEFANGENER_RISIKO                                     */
/*==============================================================*/
drop table GEFANGENER_RISIKO cascade constraints;

create table GEFANGENER_RISIKO (
   GEFANGENER_ID        NUMBER(10) not null,
   RISIKOKATEGORIE_ID   NUMBER(10) not null,
   constraint PK_GEFANGENER_RISIKO primary key (GEFANGENER_ID, RISIKOKATEGORIE_ID)
);

/*==============================================================*/
/* Table: LIEFERANT                                             */
/*==============================================================*/
drop table LIEFERANT cascade constraints;

create table LIEFERANT (
   LIEFERANT_ID         NUMBER(10) not null,
   NAME                 VARCHAR2(100) not null,
   TELEFON              VARCHAR2(50),
   EMAIL                VARCHAR2(100),
   constraint PK_LIEFERANT primary key (LIEFERANT_ID)
);

/*==============================================================*/
/* Table: LIEFERPOSITION                                        */
/*==============================================================*/
drop table LIEFERPOSITION cascade constraints;

create table LIEFERPOSITION (
   LIEFERPOSITION_ID    NUMBER(10) not null,
   LIEFERUNG_ID         NUMBER(10) not null,
   ARTIKEL_ID           NUMBER(10) not null,
   MENGE                NUMBER(10),
   constraint PK_LIEFERPOSITION primary key (LIEFERPOSITION_ID)
);

/*==============================================================*/
/* Table: LIEFERUNG                                             */
/*==============================================================*/
drop table LIEFERUNG cascade constraints;

create table LIEFERUNG (
   STANDORT_STANDORT_ID NUMBER(10) not null,
   LIEFERANT_LIEFERANT_ID NUMBER(10) not null,
   LIEFERUNG_ID         NUMBER(10) not null,
   LIEFERANT_ID         NUMBER(10) not null,
   STANDORT_ID          NUMBER(10) not null,
   LIEFERDATUM          DATE not null,
   STATUS               VARCHAR2(50),
   BEMERKUNG            VARCHAR2(255),
   constraint PK_LIEFERUNG primary key (STANDORT_STANDORT_ID, LIEFERANT_LIEFERANT_ID, LIEFERUNG_ID)
);

create index FK_LIEFERUNG_STANDORT_FK on LIEFERUNG (STANDORT_STANDORT_ID ASC);
create index FK_LIEFERUNG_LIEFERANT_FK on LIEFERUNG (LIEFERANT_LIEFERANT_ID ASC);

alter table LIEFERUNG
   add constraint FK_LIEFERUN_FK_LIEFER_LIEFERAN foreign key (LIEFERANT_LIEFERANT_ID)
      references LIEFERANT (LIEFERANT_ID);

alter table LIEFERUNG
   add constraint FK_LIEFERUN_FK_LIEFER_STANDORT foreign key (STANDORT_STANDORT_ID)
      references STANDORT (STANDORT_ID);

/*==============================================================*/
/* Table: PERSON                                                */
/*==============================================================*/
drop table PERSON cascade constraints;

create table PERSON (
   PERSON_ID            NUMBER(10) not null,
   VORNAME              VARCHAR2(50) not null,
   NACHNAME             VARCHAR2(50) not null,
   GEBURTSDATUM         DATE not null,
   GESCHLECHT           VARCHAR2(10),
   TELEFON              VARCHAR2(50),
   EMAIL                VARCHAR2(255),
   constraint PK_PERSON primary key (PERSON_ID),
   constraint AK_UK_PERSON_EMAIL_PERSON unique (EMAIL)
);

/*==============================================================*/
/* Table: RAUM                                                  */
/*==============================================================*/
alter table RAUM
   drop constraint FK_RAUM_FK_RAUM_G_GEBAEUDE;

drop index FK_RAUM_GEBAEUDE_FK;

drop table RAUM cascade constraints;

create table RAUM (
   GEBAEUDE_ID          NUMBER(10) not null,
   STANDORT_ID          NUMBER(10) not null,
   GEBAEUDE_GEBAEUDE_ID NUMBER(10) not null,
   RAUMNR               VARCHAR2(20) not null,
   TYP                  VARCHAR2(30) not null,
   constraint PK_RAUM primary key (GEBAEUDE_ID)
);

create index FK_RAUM_GEBAEUDE_FK on RAUM (
   STANDORT_ID ASC,
   GEBAEUDE_GEBAEUDE_ID ASC
);

alter table RAUM
   add constraint FK_RAUM_FK_RAUM_G_GEBAEUDE foreign key (STANDORT_ID, GEBAEUDE_GEBAEUDE_ID)
      references GEBAEUDE (STANDORT_ID, GEBAEUDE_ID);

/*==============================================================*/
/* Table: RISIKOKATEGORIE                                       */
/*==============================================================*/
drop table RISIKOKATEGORIE cascade constraints;

create table RISIKOKATEGORIE (
   RISIKOKATEGORIE_ID   NUMBER(10) not null,
   BEZEICHNUNG          VARCHAR2(50) not null,
   BESCHREIBUNG         VARCHAR2(255),
   constraint PK_RISIKOKATEGORIE primary key (RISIKOKATEGORIE_ID),
   constraint AK_UQ_RISIKOKAT_CODE_RISIKOKA unique (BEZEICHNUNG)
);

/*==============================================================*/
/* Table: SCHULBILDUNG                                          */
/*==============================================================*/
alter table SCHULBILDUNG
   drop constraint FK_SCHULBIL_FK_PERSON_PERSON;

drop index FK_PERSON_SCHULBILDUNG_FK;

drop table SCHULBILDUNG cascade constraints;

create table SCHULBILDUNG (
   SCHULBILDUNG_ID      NUMBER(10) not null,
   PERSON_ID            NUMBER(10) not null,
   ABSCHLUSSART         VARCHAR2(50) not null,
   SCHULNAME            VARCHAR2(50),
   ORT                  VARCHAR2(50),
   ABSCHLUSS_JAHR       DATE,
   BEMERKUNG            VARCHAR2(50),
   constraint PK_SCHULBILDUNG primary key (SCHULBILDUNG_ID)
);

create index FK_PERSON_SCHULBILDUNG_FK on SCHULBILDUNG (
   PERSON_ID ASC
);

alter table SCHULBILDUNG
   add constraint FK_SCHULBIL_FK_PERSON_PERSON foreign key (PERSON_ID)
      references PERSON (PERSON_ID);

/*==============================================================*/
/* Table: STANDORT                                              */
/*==============================================================*/
drop table STANDORT cascade constraints;

create table STANDORT (
   STANDORT_ID          NUMBER(10) not null,
   NAME                 VARCHAR2(50) not null,
   STRASSE              VARCHAR2(50) not null,
   PLZ                  NUMBER(10) not null,
   ORT                  VARCHAR2(50) not null,
   constraint PK_STANDORT primary key (STANDORT_ID)
);

/*==============================================================*/
/* Table: THERAPIE                                              */
/*==============================================================*/
alter table THERAPIE
   drop constraint FK_THERAPIE_FK_GEFANG_GEFANGEN;

alter table THERAPIE
   drop constraint FK_THERAPIE_FK_RAUM_T_RAUM;

alter table THERAPIE
   drop constraint FK_THERAPIE_FK_THERAP_THERAPIE;

drop index FK_RAUM_THERAPIE_FK;
drop index FK_THERAPIEART_THERAPIE_FK;
drop index FK_GEFANGENER_THERAPIE_FK;

drop table THERAPIE cascade constraints;

create table THERAPIE (
   THERAPIE_ID          NUMBER(10) not null,
   GEBAEUDE_ID          NUMBER(10),
   THERAPIEART_ID       NUMBER(10) not null,
   GEFANGENER_ID        NUMBER(10) not null,
   DATUM                DATE not null,
   DAUER_MIN            DATE,
   STATUS               VARCHAR2(50),
   BEMERKUNG            VARCHAR2(50),
   constraint PK_THERAPIE primary key (THERAPIE_ID)
);

create index FK_GEFANGENER_THERAPIE_FK on THERAPIE (GEFANGENER_ID ASC);
create index FK_THERAPIEART_THERAPIE_FK on THERAPIE (THERAPIEART_ID ASC);
create index FK_RAUM_THERAPIE_FK on THERAPIE (GEBAEUDE_ID ASC);

alter table THERAPIE
   add constraint FK_THERAPIE_FK_GEFANG_GEFANGEN foreign key (GEFANGENER_ID)
      references GEFANGENER (GEFANGENER_ID);

alter table THERAPIE
   add constraint FK_THERAPIE_FK_RAUM_T_RAUM foreign key (GEBAEUDE_ID)
      references RAUM (GEBAEUDE_ID);

alter table THERAPIE
   add constraint FK_THERAPIE_FK_THERAP_THERAPIE foreign key (THERAPIEART_ID)
      references THERAPIEART (THERAPIEART_ID);

/*==============================================================*/
/* Table: THERAPIEART                                           */
/*==============================================================*/
drop table THERAPIEART cascade constraints;

create table THERAPIEART (
   THERAPIEART_ID       NUMBER(10) not null,
   BEZEICHNUNG          VARCHAR2(50) not null,
   KATEGORIE            VARCHAR2(50),
   STANDARD_DAUER_MIN   DATE,
   BESCHREIBUNG         VARCHAR2(50),
   constraint PK_THERAPIEART primary key (THERAPIEART_ID)
);

/*==============================================================*/
/* Table: VERURTEILUNG                                          */
/*==============================================================*/
alter table VERURTEILUNG
   drop constraint FK_VERURTEI_FK_DELIKT_DELIKT;

alter table VERURTEILUNG
   drop constraint FK_VERURTEI_FK_GEFANG_GEFANGEN;

drop index FK_DELIKT_VERURTEILUNG_FK;
drop index FK_GEFANGENER_VERURTEILUNG_FK;

drop table VERURTEILUNG cascade constraints;

create table VERURTEILUNG (
   VERURTEILUNG_ID      NUMBER(10) not null,
   GEFANGENER_ID        NUMBER(10) not null,
   DELIKT_ID            NUMBER(10) not null,
   URTEIL_DATUM         DATE not null,
   STRAFDAUER_MONATE    NUMBER(10) not null,
   STRAFENDE_DATUM      DATE,
   BEWAEHRUNG           SMALLINT,
   GERICHT              VARCHAR2(200),
   AKTENZEICHEN         VARCHAR2(300),
   constraint PK_VERURTEILUNG primary key (VERURTEILUNG_ID)
);

create index FK_GEFANGENER_VERURTEILUNG_FK on VERURTEILUNG (GEFANGENER_ID ASC);
create index FK_DELIKT_VERURTEILUNG_FK on VERURTEILUNG (DELIKT_ID ASC);

alter table VERURTEILUNG
   add constraint FK_VERURTEI_FK_DELIKT_DELIKT foreign key (DELIKT_ID)
      references DELIKT (DELIKT_ID);

alter table VERURTEILUNG
   add constraint FK_VERURTEI_FK_GEFANG_GEFANGEN foreign key (GEFANGENER_ID)
      references GEFANGENER (GEFANGENER_ID);

/*==============================================================*/
/* Table: ZELLE                                                 */
/*==============================================================*/
alter table ZELLE
   drop constraint FK_ZELLE_FK_ZELLE__RAUM;

drop index FK_ZELLE_RAUM_FK;

drop table ZELLE cascade constraints;

create table ZELLE (
   ZELLE_ID             NUMBER(10) not null,
   GEBAEUDE_ID          NUMBER(10) not null,
   MAX_BELEGUNG         NUMBER(2) not null,
   SICHERHEITSSTUFE     VARCHAR2(20),
   constraint PK_ZELLE primary key (ZELLE_ID)
);

create index FK_ZELLE_RAUM_FK on ZELLE (GEBAEUDE_ID ASC);

alter table ZELLE
   add constraint FK_ZELLE_FK_ZELLE__RAUM foreign key (GEBAEUDE_ID)
      references RAUM (GEBAEUDE_ID);