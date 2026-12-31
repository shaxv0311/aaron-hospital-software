BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "hospital_patient" ADD COLUMN "serial" bigint NOT NULL DEFAULT 0;
-- The previous client displayed the patient primary key as the OP.No serial.
UPDATE "hospital_patient" SET "serial" = "id";
ALTER TABLE "hospital_patient" ADD CONSTRAINT hospital_positive_serial CHECK ("serial" > 0);
CREATE UNIQUE INDEX "hospital_op_number" ON "hospital_patient" USING btree ("year", "serial");
--
-- ACTION ALTER TABLE
--
ALTER TABLE "lab_report" ADD COLUMN "requestKey" text;
ALTER TABLE "lab_report" ADD COLUMN "invoice" text;
ALTER TABLE "lab_report" ADD COLUMN "history" text;
ALTER TABLE "lab_report" ADD COLUMN "referrer" text;
UPDATE "lab_report" SET "requestKey"='legacy-' || id,
 "result"=json_build_array(json_build_object('key','legacy-' || id,'name',test,'category','Laboratory','categoryId',0,'unit','','range','','value',result,'price',0))::text;
CREATE UNIQUE INDEX "hospital_request_key" ON "lab_report" USING btree ("requestKey");

--
-- MIGRATION VERSION FOR aaron_hospital
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('aaron_hospital', '20261217050615149', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261217050615149', "timestamp" = now();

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
