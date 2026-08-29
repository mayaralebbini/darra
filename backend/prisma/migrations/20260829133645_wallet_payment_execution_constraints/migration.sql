/*
  Warnings:

  - A unique constraint covering the columns `[user_id,source_module,source_object_id,jam3ete_cycle_number,jam3ete_share_number]` on the table `payments` will be added. If there are existing duplicate values, this will fail.

*/
-- CreateIndex
CREATE UNIQUE INDEX "payments_jam3ete_obligation_key" ON "payments"("user_id", "source_module", "source_object_id", "jam3ete_cycle_number", "jam3ete_share_number");
