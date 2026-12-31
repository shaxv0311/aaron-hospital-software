BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "hospital_entry" ADD COLUMN "qualification" text;
ALTER TABLE "hospital_entry" ADD COLUMN "specialization" text;
ALTER TABLE "hospital_entry" ADD COLUMN "registrationNumber" text;
ALTER TABLE "hospital_entry" ADD COLUMN "mobile" text;
ALTER TABLE "hospital_entry" ADD COLUMN "address" text;
ALTER TABLE "hospital_entry" ADD COLUMN "doctorId" bigint;
ALTER TABLE "hospital_entry" ADD COLUMN "ipNumber" text;
ALTER TABLE "hospital_entry" ADD COLUMN "summaryLocal" text;

--
-- MIGRATION VERSION FOR aaron_hospital
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('aaron_hospital', '20261231045447481', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261231045447481', "timestamp" = now();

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
