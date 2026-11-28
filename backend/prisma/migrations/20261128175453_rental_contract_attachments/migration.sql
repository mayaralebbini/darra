-- CreateTable
CREATE TABLE "rental_contract_attachments" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "revision_id" UUID,
    "uploaded_by_user_id" UUID NOT NULL,
    "source_attachment_id" UUID,
    "storage_key" VARCHAR(255) NOT NULL,
    "original_filename" VARCHAR(255) NOT NULL,
    "mime_type" VARCHAR(50) NOT NULL,
    "size_bytes" INTEGER NOT NULL,
    "sha256" CHAR(64) NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,
    "display_order" SMALLINT NOT NULL,
    "upload_key_hash" CHAR(64),
    "uploaded_at" TIMESTAMPTZ(3) NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "rental_contract_attachments_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "rental_contract_attachments_contract_id_revision_id_idx" ON "rental_contract_attachments"("contract_id", "revision_id");

-- CreateIndex
CREATE INDEX "rental_contract_attachments_storage_key_idx" ON "rental_contract_attachments"("storage_key");

-- CreateIndex
CREATE INDEX "rental_contract_attachments_uploaded_by_user_id_idx" ON "rental_contract_attachments"("uploaded_by_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "rental_contract_attachments_revision_id_display_order_key" ON "rental_contract_attachments"("revision_id", "display_order");

-- CreateIndex
CREATE UNIQUE INDEX "rental_contract_attachments_contract_id_upload_key_hash_key" ON "rental_contract_attachments"("contract_id", "upload_key_hash");

-- AddForeignKey
ALTER TABLE "rental_contract_attachments" ADD CONSTRAINT "rental_contract_attachments_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "rental_contracts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_attachments" ADD CONSTRAINT "rental_contract_attachments_revision_id_fkey" FOREIGN KEY ("revision_id") REFERENCES "rental_contract_revisions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_attachments" ADD CONSTRAINT "rental_contract_attachments_uploaded_by_user_id_fkey" FOREIGN KEY ("uploaded_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_attachments" ADD CONSTRAINT "rental_contract_attachments_source_attachment_id_fkey" FOREIGN KEY ("source_attachment_id") REFERENCES "rental_contract_attachments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- Integrity constraints (hand-written)
ALTER TABLE "rental_contract_attachments"
  ADD CONSTRAINT "rental_contract_attachments_mime_type_check"
  CHECK ("mime_type" IN ('image/jpeg', 'image/png', 'image/webp'));

ALTER TABLE "rental_contract_attachments"
  ADD CONSTRAINT "rental_contract_attachments_size_bytes_check"
  CHECK ("size_bytes" > 0 AND "size_bytes" <= 5242880);

ALTER TABLE "rental_contract_attachments"
  ADD CONSTRAINT "rental_contract_attachments_dimensions_check"
  CHECK ("width" > 0 AND "height" > 0);

ALTER TABLE "rental_contract_attachments"
  ADD CONSTRAINT "rental_contract_attachments_display_order_check"
  CHECK ("display_order" >= 1);

ALTER TABLE "rental_contract_attachments"
  ADD CONSTRAINT "rental_contract_attachments_sha256_check"
  CHECK ("sha256" ~ '^[0-9a-f]{64}$');
