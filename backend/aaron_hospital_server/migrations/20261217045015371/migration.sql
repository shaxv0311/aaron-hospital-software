BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "hospital_entry" (
    "id" bigserial PRIMARY KEY,
    "kind" text NOT NULL,
    "title" text NOT NULL,
    "content" text NOT NULL,
    "patientId" bigint,
    "total" bigint NOT NULL DEFAULT 0,
    "paid" bigint NOT NULL DEFAULT 0,
    "locked" boolean NOT NULL DEFAULT false,
    "revision" bigint NOT NULL DEFAULT 0
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "hospital_entry"
    ADD CONSTRAINT "hospital_entry_fk_0"
    FOREIGN KEY("patientId")
    REFERENCES "hospital_patient"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR aaron_hospital
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('aaron_hospital', '20261217045015371', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261217045015371', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260213194423028', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260213194423028', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;
