UPDATE "accounts" SET "created_at" = now() WHERE "created_at" IS NULL;
UPDATE "entries" SET "created_at" = now() WHERE "created_at" IS NULL;

ALTER TABLE "accounts" ALTER COLUMN "created_at" SET NOT NULL;
ALTER TABLE "entries" ALTER COLUMN "created_at" SET NOT NULL;
