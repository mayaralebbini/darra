-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('USER', 'ADMIN');

-- CreateEnum
CREATE TYPE "UserStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "TermsAcceptanceSource" AS ENUM ('REGISTRATION', 'LOGIN_ONBOARDING');

-- CreateEnum
CREATE TYPE "MockPaymentCardStatus" AS ENUM ('ACTIVE');

-- CreateEnum
CREATE TYPE "CurrencyCode" AS ENUM ('JOD');

-- CreateEnum
CREATE TYPE "FinancialSourceModule" AS ENUM ('JAM3ETE', 'RENTALS');

-- CreateEnum
CREATE TYPE "WalletTransactionType" AS ENUM ('RENTAL_RECEIVED', 'RENTAL_PAID', 'JAM3ETE_PAYOUT', 'JAM3ETE_CONTRIBUTION');

-- CreateEnum
CREATE TYPE "WalletTransactionStatus" AS ENUM ('COMPLETED', 'PENDING', 'FAILED');

-- CreateEnum
CREATE TYPE "PaymentStatus" AS ENUM ('SCHEDULED', 'DUE', 'PROCESSING', 'PAID', 'FAILED', 'RETRYING', 'OVERDUE');

-- CreateEnum
CREATE TYPE "NotificationModule" AS ENUM ('JAM3ETE', 'RENTALS', 'WALLET', 'SYSTEM');

-- CreateEnum
CREATE TYPE "NotificationType" AS ENUM ('ASSOCIATION_INVITATION', 'ASSOCIATION_JOIN_REQUEST', 'ASSOCIATION_JOIN_REQUEST_APPROVED', 'ASSOCIATION_UPDATE', 'RENTAL_TENANT_VERIFICATION', 'RENTAL_CONTRACT_REVIEW', 'RENTAL_UPDATE', 'RENTAL_TERMINATION_REQUESTED', 'RENTAL_TERMINATION_UPDATED', 'PAYMENT_DUE', 'PAYMENT_RECEIVED', 'PAYMENT_UPDATED', 'TRANSACTION_UPDATED', 'SYSTEM_UPDATE');

-- CreateEnum
CREATE TYPE "NotificationTargetType" AS ENUM ('ASSOCIATION_DETAILS', 'ASSOCIATION_INVITATIONS', 'ASSOCIATION_JOIN_REQUEST', 'RENTAL_DETAILS', 'RENTAL_VERIFICATION_REQUEST', 'RENTAL_TENANT_REVIEW', 'RENTAL_TERMINATION_REVIEW', 'PAYMENT_DETAILS', 'TRANSACTION_DETAILS');

-- CreateEnum
CREATE TYPE "AssociationVisibility" AS ENUM ('PUBLIC', 'PRIVATE');

-- CreateEnum
CREATE TYPE "AssociationStatus" AS ENUM ('DRAFT', 'OPEN_FOR_JOINING', 'FULL', 'READY_TO_START', 'ACTIVE', 'COMPLETED', 'SUSPENDED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "AssociationMemberRole" AS ENUM ('OWNER', 'MEMBER');

-- CreateEnum
CREATE TYPE "AssociationMemberStatus" AS ENUM ('ACTIVE', 'WITHDRAWN', 'REMOVED');

-- CreateEnum
CREATE TYPE "AssociationShareStatus" AS ENUM ('AVAILABLE', 'RESERVED', 'APPROVED', 'ACTIVE', 'WITHDRAWN', 'COMPLETED');

-- CreateEnum
CREATE TYPE "AssociationJoinRequestSource" AS ENUM ('PUBLIC_LISTING', 'PRIVATE_CODE');

-- CreateEnum
CREATE TYPE "AssociationJoinRequestStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "AssociationInvitationStatus" AS ENUM ('PENDING', 'ACCEPTED', 'DECLINED', 'CANCELLED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "RentalContractStatus" AS ENUM ('DRAFT', 'WAITING_FOR_TENANT_VERIFICATION', 'TENANT_VERIFICATION_REJECTED', 'WAITING_FOR_TENANT_REVIEW', 'RETURNED_WITH_NOTES', 'APPROVED', 'READY_TO_START', 'ACTIVE', 'EXPIRED', 'TERMINATION_REQUESTED', 'TERMINATION_REJECTED', 'TERMINATED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "RentalPropertyType" AS ENUM ('APARTMENT', 'STUDIO', 'HOUSE', 'VILLA', 'OTHER');

-- CreateEnum
CREATE TYPE "RentalLinkRequestStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "RentalTenantReviewStatus" AS ENUM ('PENDING', 'APPROVED', 'RETURNED_WITH_NOTES');

-- CreateEnum
CREATE TYPE "RentalTerminationRequestStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "RentalPartyRole" AS ENUM ('LANDLORD', 'TENANT');

-- CreateEnum
CREATE TYPE "RentalHistoryKind" AS ENUM ('CONTRACT_CREATED', 'TENANT_LINK', 'TENANT_REVIEW', 'REVISION', 'STATUS_CHANGE', 'TERMINATION', 'PAYMENT_STATUS', 'OTHER');

-- CreateEnum
CREATE TYPE "AuditActorType" AS ENUM ('USER', 'ADMIN', 'SYSTEM');

-- CreateEnum
CREATE TYPE "IdempotencyStatus" AS ENUM ('PROCESSING', 'COMPLETED', 'FAILED');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "full_name" VARCHAR(100) NOT NULL,
    "username" VARCHAR(30) NOT NULL,
    "mobile_number" VARCHAR(20) NOT NULL,
    "email" VARCHAR(254) NOT NULL,
    "password_hash" VARCHAR(255) NOT NULL,
    "role" "UserRole" NOT NULL DEFAULT 'USER',
    "status" "UserStatus" NOT NULL DEFAULT 'ACTIVE',
    "deactivated_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auth_sessions" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "refresh_token_hash" VARCHAR(255) NOT NULL,
    "remember_me" BOOLEAN NOT NULL DEFAULT false,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "last_used_at" TIMESTAMPTZ(3),
    "revoked_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "auth_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "password_recovery_contexts" (
    "id" UUID NOT NULL,
    "user_id" UUID,
    "token_hash" VARCHAR(255) NOT NULL,
    "issued_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "consumed_at" TIMESTAMPTZ(3),

    CONSTRAINT "password_recovery_contexts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "terms_acceptances" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "terms_version" VARCHAR(50) NOT NULL,
    "source" "TermsAcceptanceSource" NOT NULL,
    "accepted_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "terms_acceptances_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_settings" (
    "user_id" UUID NOT NULL,
    "in_app_notifications_enabled" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "user_settings_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "mock_payment_cards" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "status" "MockPaymentCardStatus" NOT NULL DEFAULT 'ACTIVE',
    "last4" CHAR(4) NOT NULL,
    "expiry_month" SMALLINT NOT NULL,
    "expiry_year" SMALLINT NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "mock_payment_cards_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "rental_schedule_item_id" UUID,
    "payment_number" VARCHAR(50) NOT NULL,
    "source_module" "FinancialSourceModule" NOT NULL,
    "source_object_id" UUID NOT NULL,
    "source_display_name" VARCHAR(160) NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "currency_code" "CurrencyCode" NOT NULL DEFAULT 'JOD',
    "status" "PaymentStatus" NOT NULL,
    "due_date" DATE NOT NULL,
    "rental_period_start" DATE,
    "rental_period_end" DATE,
    "jam3ete_cycle_number" INTEGER,
    "jam3ete_share_number" INTEGER,
    "paid_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_timeline_events" (
    "id" UUID NOT NULL,
    "payment_id" UUID NOT NULL,
    "status" "PaymentStatus" NOT NULL,
    "occurred_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "payment_timeline_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "wallet_transactions" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "payment_id" UUID,
    "type" "WalletTransactionType" NOT NULL,
    "status" "WalletTransactionStatus" NOT NULL,
    "title" VARCHAR(120) NOT NULL,
    "source_object_id" UUID NOT NULL,
    "source_display_name" VARCHAR(160) NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "currency_code" "CurrencyCode" NOT NULL DEFAULT 'JOD',
    "occurred_at" TIMESTAMPTZ(3) NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "wallet_transactions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "module" "NotificationModule" NOT NULL,
    "type" "NotificationType" NOT NULL,
    "title" VARCHAR(160) NOT NULL,
    "message" VARCHAR(500) NOT NULL,
    "read_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notification_targets" (
    "notification_id" UUID NOT NULL,
    "type" "NotificationTargetType" NOT NULL,
    "association_id" UUID,
    "association_join_request_id" UUID,
    "rental_contract_id" UUID,
    "rental_verification_request_id" UUID,
    "rental_termination_request_id" UUID,
    "payment_id" UUID,
    "transaction_id" UUID,

    CONSTRAINT "notification_targets_pkey" PRIMARY KEY ("notification_id")
);

-- CreateTable
CREATE TABLE "associations" (
    "id" UUID NOT NULL,
    "display_id" VARCHAR(30) NOT NULL,
    "owner_id" UUID NOT NULL,
    "name" VARCHAR(120) NOT NULL,
    "visibility" "AssociationVisibility" NOT NULL,
    "status" "AssociationStatus" NOT NULL DEFAULT 'OPEN_FOR_JOINING',
    "monthly_receiving_amount" DECIMAL(12,2) NOT NULL,
    "monthly_contribution_per_share" DECIMAL(12,2) NOT NULL,
    "total_shares" SMALLINT NOT NULL,
    "start_date" DATE NOT NULL,
    "owner_receiving_turn" SMALLINT NOT NULL,
    "description" TEXT NOT NULL,
    "conditions" TEXT NOT NULL,
    "schedule_version" INTEGER NOT NULL DEFAULT 1,
    "suspended_at" TIMESTAMPTZ(3),
    "cancelled_at" TIMESTAMPTZ(3),
    "completed_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "associations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "association_members" (
    "id" UUID NOT NULL,
    "association_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "role" "AssociationMemberRole" NOT NULL DEFAULT 'MEMBER',
    "status" "AssociationMemberStatus" NOT NULL DEFAULT 'ACTIVE',
    "joined_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "withdrawn_at" TIMESTAMPTZ(3),
    "removed_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "association_members_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "association_shares" (
    "id" UUID NOT NULL,
    "association_id" UUID NOT NULL,
    "member_id" UUID,
    "share_number" SMALLINT NOT NULL,
    "status" "AssociationShareStatus" NOT NULL DEFAULT 'AVAILABLE',
    "assigned_at" TIMESTAMPTZ(3),
    "released_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "association_shares_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "association_receiving_turns" (
    "id" UUID NOT NULL,
    "association_id" UUID NOT NULL,
    "share_id" UUID,
    "turn_number" SMALLINT NOT NULL,
    "scheduled_date" DATE NOT NULL,
    "owner_reserved" BOOLEAN NOT NULL DEFAULT false,
    "completed_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "association_receiving_turns_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "association_join_codes" (
    "id" UUID NOT NULL,
    "association_id" UUID NOT NULL,
    "code" CHAR(6) NOT NULL,
    "expires_at" TIMESTAMPTZ(3),
    "used_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "association_join_codes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "association_join_requests" (
    "id" UUID NOT NULL,
    "association_id" UUID NOT NULL,
    "applicant_id" UUID NOT NULL,
    "join_code_id" UUID,
    "source" "AssociationJoinRequestSource" NOT NULL,
    "requested_shares" SMALLINT NOT NULL,
    "status" "AssociationJoinRequestStatus" NOT NULL DEFAULT 'PENDING',
    "decision_by_user_id" UUID,
    "decision_reason" VARCHAR(500),
    "decided_at" TIMESTAMPTZ(3),
    "cancelled_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "association_join_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "association_invitations" (
    "id" UUID NOT NULL,
    "association_id" UUID NOT NULL,
    "invited_user_id" UUID NOT NULL,
    "invited_by_id" UUID NOT NULL,
    "requested_shares" SMALLINT NOT NULL,
    "status" "AssociationInvitationStatus" NOT NULL DEFAULT 'PENDING',
    "sent_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(3),
    "responded_at" TIMESTAMPTZ(3),
    "cancelled_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "association_invitations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_contracts" (
    "id" UUID NOT NULL,
    "display_id" VARCHAR(30) NOT NULL,
    "landlord_id" UUID NOT NULL,
    "tenant_id" UUID,
    "status" "RentalContractStatus" NOT NULL DEFAULT 'DRAFT',
    "tenant_linked_at" TIMESTAMPTZ(3),
    "approved_at" TIMESTAMPTZ(3),
    "ready_to_start_at" TIMESTAMPTZ(3),
    "activated_at" TIMESTAMPTZ(3),
    "expired_at" TIMESTAMPTZ(3),
    "terminated_at" TIMESTAMPTZ(3),
    "cancelled_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "rental_contracts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_contract_codes" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "code" CHAR(6) NOT NULL,
    "available" BOOLEAN NOT NULL DEFAULT true,
    "unavailable_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rental_contract_codes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_link_requests" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "contract_code_id" UUID NOT NULL,
    "requester_user_id" UUID NOT NULL,
    "status" "RentalLinkRequestStatus" NOT NULL DEFAULT 'PENDING',
    "decision_by_user_id" UUID,
    "rejection_reason" TEXT,
    "requested_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decided_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "rental_link_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_contract_revisions" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "revision_number" INTEGER NOT NULL,
    "created_by_user_id" UUID NOT NULL,
    "contract_name" VARCHAR(160) NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "monthly_rent" DECIMAL(12,2) NOT NULL,
    "payment_frequency_months" SMALLINT NOT NULL,
    "scheduled_payment_amount" DECIMAL(12,2) NOT NULL,
    "description" TEXT NOT NULL,
    "terms" TEXT NOT NULL,
    "notes" TEXT NOT NULL,
    "upfront_received" BOOLEAN NOT NULL DEFAULT false,
    "upfront_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "upfront_full_months_covered" INTEGER NOT NULL DEFAULT 0,
    "upfront_remainder_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "first_deduction_date" DATE,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rental_contract_revisions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_property_snapshots" (
    "id" UUID NOT NULL,
    "revision_id" UUID NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "type" "RentalPropertyType" NOT NULL,
    "governorate" VARCHAR(100) NOT NULL,
    "city_area" VARCHAR(160) NOT NULL,
    "detailed_address" VARCHAR(500) NOT NULL,
    "building_number" VARCHAR(50),
    "floor_number" VARCHAR(50),
    "unit_number" VARCHAR(50),
    "rooms" SMALLINT NOT NULL,
    "bathrooms" SMALLINT NOT NULL,
    "approximate_area_sq_m" DECIMAL(10,2) NOT NULL,
    "furnished" BOOLEAN NOT NULL DEFAULT false,
    "description" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rental_property_snapshots_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_schedule_items" (
    "id" UUID NOT NULL,
    "revision_id" UUID NOT NULL,
    "sequence" INTEGER NOT NULL,
    "period_start" DATE NOT NULL,
    "period_end" DATE NOT NULL,
    "scheduled_date" DATE NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "status" "PaymentStatus" NOT NULL DEFAULT 'SCHEDULED',
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "rental_schedule_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_tenant_reviews" (
    "id" UUID NOT NULL,
    "revision_id" UUID NOT NULL,
    "tenant_id" UUID NOT NULL,
    "status" "RentalTenantReviewStatus" NOT NULL DEFAULT 'PENDING',
    "notes" TEXT,
    "decided_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "rental_tenant_reviews_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_termination_requests" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "requester_user_id" UUID NOT NULL,
    "requester_role" "RentalPartyRole" NOT NULL,
    "reason" TEXT NOT NULL,
    "status" "RentalTerminationRequestStatus" NOT NULL DEFAULT 'PENDING',
    "decision_by_user_id" UUID,
    "decision_note" TEXT,
    "requested_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decided_at" TIMESTAMPTZ(3),
    "effective_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "rental_termination_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_contract_history_events" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "kind" "RentalHistoryKind" NOT NULL,
    "title" VARCHAR(160) NOT NULL,
    "description" VARCHAR(1000) NOT NULL,
    "revision_number" INTEGER,
    "occurred_at" TIMESTAMPTZ(3) NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rental_contract_history_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_events" (
    "id" UUID NOT NULL,
    "actor_type" "AuditActorType" NOT NULL,
    "actor_user_id" UUID,
    "action" VARCHAR(100) NOT NULL,
    "entity_type" VARCHAR(80) NOT NULL,
    "entity_id" UUID,
    "metadata" JSONB,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "idempotency_records" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "scope" VARCHAR(120) NOT NULL,
    "key_hash" CHAR(64) NOT NULL,
    "request_hash" CHAR(64) NOT NULL,
    "status" "IdempotencyStatus" NOT NULL DEFAULT 'PROCESSING',
    "response_status_code" SMALLINT,
    "response_code" VARCHAR(100),
    "response_body" JSONB,
    "resource_id" UUID,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "completed_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "idempotency_records_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_username_key" ON "users"("username");

-- CreateIndex
CREATE UNIQUE INDEX "users_mobile_number_key" ON "users"("mobile_number");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "users_status_idx" ON "users"("status");

-- CreateIndex
CREATE UNIQUE INDEX "auth_sessions_refresh_token_hash_key" ON "auth_sessions"("refresh_token_hash");

-- CreateIndex
CREATE INDEX "auth_sessions_user_id_idx" ON "auth_sessions"("user_id");

-- CreateIndex
CREATE INDEX "auth_sessions_expires_at_idx" ON "auth_sessions"("expires_at");

-- CreateIndex
CREATE INDEX "auth_sessions_revoked_at_idx" ON "auth_sessions"("revoked_at");

-- CreateIndex
CREATE UNIQUE INDEX "password_recovery_contexts_token_hash_key" ON "password_recovery_contexts"("token_hash");

-- CreateIndex
CREATE INDEX "password_recovery_contexts_user_id_idx" ON "password_recovery_contexts"("user_id");

-- CreateIndex
CREATE INDEX "password_recovery_contexts_expires_at_idx" ON "password_recovery_contexts"("expires_at");

-- CreateIndex
CREATE INDEX "password_recovery_contexts_consumed_at_idx" ON "password_recovery_contexts"("consumed_at");

-- CreateIndex
CREATE INDEX "terms_acceptances_user_id_idx" ON "terms_acceptances"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "terms_acceptances_user_id_terms_version_key" ON "terms_acceptances"("user_id", "terms_version");

-- CreateIndex
CREATE UNIQUE INDEX "mock_payment_cards_user_id_key" ON "mock_payment_cards"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "payments_rental_schedule_item_id_key" ON "payments"("rental_schedule_item_id");

-- CreateIndex
CREATE UNIQUE INDEX "payments_payment_number_key" ON "payments"("payment_number");

-- CreateIndex
CREATE INDEX "payments_user_id_due_date_idx" ON "payments"("user_id", "due_date");

-- CreateIndex
CREATE INDEX "payments_user_id_status_idx" ON "payments"("user_id", "status");

-- CreateIndex
CREATE INDEX "payments_source_module_source_object_id_idx" ON "payments"("source_module", "source_object_id");

-- CreateIndex
CREATE INDEX "payment_timeline_events_payment_id_occurred_at_idx" ON "payment_timeline_events"("payment_id", "occurred_at");

-- CreateIndex
CREATE UNIQUE INDEX "wallet_transactions_payment_id_key" ON "wallet_transactions"("payment_id");

-- CreateIndex
CREATE INDEX "wallet_transactions_user_id_occurred_at_idx" ON "wallet_transactions"("user_id", "occurred_at");

-- CreateIndex
CREATE INDEX "wallet_transactions_user_id_status_occurred_at_idx" ON "wallet_transactions"("user_id", "status", "occurred_at");

-- CreateIndex
CREATE INDEX "wallet_transactions_user_id_type_occurred_at_idx" ON "wallet_transactions"("user_id", "type", "occurred_at");

-- CreateIndex
CREATE INDEX "wallet_transactions_source_object_id_idx" ON "wallet_transactions"("source_object_id");

-- CreateIndex
CREATE INDEX "notifications_user_id_created_at_idx" ON "notifications"("user_id", "created_at");

-- CreateIndex
CREATE INDEX "notifications_user_id_module_created_at_idx" ON "notifications"("user_id", "module", "created_at");

-- CreateIndex
CREATE INDEX "notifications_user_id_read_at_created_at_idx" ON "notifications"("user_id", "read_at", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "associations_display_id_key" ON "associations"("display_id");

-- CreateIndex
CREATE INDEX "associations_owner_id_idx" ON "associations"("owner_id");

-- CreateIndex
CREATE INDEX "associations_visibility_status_idx" ON "associations"("visibility", "status");

-- CreateIndex
CREATE INDEX "associations_start_date_idx" ON "associations"("start_date");

-- CreateIndex
CREATE INDEX "associations_status_idx" ON "associations"("status");

-- CreateIndex
CREATE INDEX "association_members_association_id_status_idx" ON "association_members"("association_id", "status");

-- CreateIndex
CREATE INDEX "association_members_user_id_status_idx" ON "association_members"("user_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "association_members_association_id_user_id_key" ON "association_members"("association_id", "user_id");

-- CreateIndex
CREATE INDEX "association_shares_association_id_status_idx" ON "association_shares"("association_id", "status");

-- CreateIndex
CREATE INDEX "association_shares_member_id_idx" ON "association_shares"("member_id");

-- CreateIndex
CREATE UNIQUE INDEX "association_shares_association_id_share_number_key" ON "association_shares"("association_id", "share_number");

-- CreateIndex
CREATE UNIQUE INDEX "association_receiving_turns_share_id_key" ON "association_receiving_turns"("share_id");

-- CreateIndex
CREATE INDEX "association_receiving_turns_association_id_scheduled_date_idx" ON "association_receiving_turns"("association_id", "scheduled_date");

-- CreateIndex
CREATE UNIQUE INDEX "association_receiving_turns_association_id_turn_number_key" ON "association_receiving_turns"("association_id", "turn_number");

-- CreateIndex
CREATE UNIQUE INDEX "association_join_codes_code_key" ON "association_join_codes"("code");

-- CreateIndex
CREATE INDEX "association_join_codes_association_id_idx" ON "association_join_codes"("association_id");

-- CreateIndex
CREATE INDEX "association_join_codes_expires_at_idx" ON "association_join_codes"("expires_at");

-- CreateIndex
CREATE INDEX "association_join_codes_used_at_idx" ON "association_join_codes"("used_at");

-- CreateIndex
CREATE UNIQUE INDEX "association_join_requests_join_code_id_key" ON "association_join_requests"("join_code_id");

-- CreateIndex
CREATE INDEX "association_join_requests_association_id_status_idx" ON "association_join_requests"("association_id", "status");

-- CreateIndex
CREATE INDEX "association_join_requests_applicant_id_status_idx" ON "association_join_requests"("applicant_id", "status");

-- CreateIndex
CREATE INDEX "association_join_requests_decision_by_user_id_idx" ON "association_join_requests"("decision_by_user_id");

-- CreateIndex
CREATE INDEX "association_invitations_association_id_status_idx" ON "association_invitations"("association_id", "status");

-- CreateIndex
CREATE INDEX "association_invitations_invited_user_id_status_idx" ON "association_invitations"("invited_user_id", "status");

-- CreateIndex
CREATE INDEX "association_invitations_invited_by_id_idx" ON "association_invitations"("invited_by_id");

-- CreateIndex
CREATE INDEX "association_invitations_expires_at_idx" ON "association_invitations"("expires_at");

-- CreateIndex
CREATE UNIQUE INDEX "rental_contracts_display_id_key" ON "rental_contracts"("display_id");

-- CreateIndex
CREATE INDEX "rental_contracts_landlord_id_status_idx" ON "rental_contracts"("landlord_id", "status");

-- CreateIndex
CREATE INDEX "rental_contracts_tenant_id_status_idx" ON "rental_contracts"("tenant_id", "status");

-- CreateIndex
CREATE INDEX "rental_contracts_status_idx" ON "rental_contracts"("status");

-- CreateIndex
CREATE INDEX "rental_contracts_created_at_idx" ON "rental_contracts"("created_at");

-- CreateIndex
CREATE UNIQUE INDEX "rental_contract_codes_code_key" ON "rental_contract_codes"("code");

-- CreateIndex
CREATE INDEX "rental_contract_codes_contract_id_available_idx" ON "rental_contract_codes"("contract_id", "available");

-- CreateIndex
CREATE INDEX "rental_link_requests_contract_id_status_idx" ON "rental_link_requests"("contract_id", "status");

-- CreateIndex
CREATE INDEX "rental_link_requests_requester_user_id_status_idx" ON "rental_link_requests"("requester_user_id", "status");

-- CreateIndex
CREATE INDEX "rental_link_requests_contract_code_id_idx" ON "rental_link_requests"("contract_code_id");

-- CreateIndex
CREATE INDEX "rental_link_requests_decision_by_user_id_idx" ON "rental_link_requests"("decision_by_user_id");

-- CreateIndex
CREATE INDEX "rental_contract_revisions_contract_id_created_at_idx" ON "rental_contract_revisions"("contract_id", "created_at");

-- CreateIndex
CREATE INDEX "rental_contract_revisions_created_by_user_id_idx" ON "rental_contract_revisions"("created_by_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "rental_contract_revisions_contract_id_revision_number_key" ON "rental_contract_revisions"("contract_id", "revision_number");

-- CreateIndex
CREATE UNIQUE INDEX "rental_property_snapshots_revision_id_key" ON "rental_property_snapshots"("revision_id");

-- CreateIndex
CREATE INDEX "rental_schedule_items_revision_id_scheduled_date_idx" ON "rental_schedule_items"("revision_id", "scheduled_date");

-- CreateIndex
CREATE UNIQUE INDEX "rental_schedule_items_revision_id_sequence_key" ON "rental_schedule_items"("revision_id", "sequence");

-- CreateIndex
CREATE UNIQUE INDEX "rental_tenant_reviews_revision_id_key" ON "rental_tenant_reviews"("revision_id");

-- CreateIndex
CREATE INDEX "rental_tenant_reviews_tenant_id_status_idx" ON "rental_tenant_reviews"("tenant_id", "status");

-- CreateIndex
CREATE INDEX "rental_tenant_reviews_created_at_idx" ON "rental_tenant_reviews"("created_at");

-- CreateIndex
CREATE INDEX "rental_termination_requests_contract_id_status_idx" ON "rental_termination_requests"("contract_id", "status");

-- CreateIndex
CREATE INDEX "rental_termination_requests_requester_user_id_idx" ON "rental_termination_requests"("requester_user_id");

-- CreateIndex
CREATE INDEX "rental_termination_requests_decision_by_user_id_idx" ON "rental_termination_requests"("decision_by_user_id");

-- CreateIndex
CREATE INDEX "rental_termination_requests_requested_at_idx" ON "rental_termination_requests"("requested_at");

-- CreateIndex
CREATE INDEX "rental_contract_history_events_contract_id_occurred_at_idx" ON "rental_contract_history_events"("contract_id", "occurred_at");

-- CreateIndex
CREATE INDEX "rental_contract_history_events_contract_id_kind_occurred_at_idx" ON "rental_contract_history_events"("contract_id", "kind", "occurred_at");

-- CreateIndex
CREATE INDEX "audit_events_actor_user_id_created_at_idx" ON "audit_events"("actor_user_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_events_entity_type_entity_id_created_at_idx" ON "audit_events"("entity_type", "entity_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_events_action_created_at_idx" ON "audit_events"("action", "created_at");

-- CreateIndex
CREATE INDEX "idempotency_records_user_id_expires_at_idx" ON "idempotency_records"("user_id", "expires_at");

-- CreateIndex
CREATE INDEX "idempotency_records_status_expires_at_idx" ON "idempotency_records"("status", "expires_at");

-- CreateIndex
CREATE UNIQUE INDEX "idempotency_records_user_id_scope_key_hash_key" ON "idempotency_records"("user_id", "scope", "key_hash");

-- AddForeignKey
ALTER TABLE "auth_sessions" ADD CONSTRAINT "auth_sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "password_recovery_contexts" ADD CONSTRAINT "password_recovery_contexts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "terms_acceptances" ADD CONSTRAINT "terms_acceptances_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_settings" ADD CONSTRAINT "user_settings_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mock_payment_cards" ADD CONSTRAINT "mock_payment_cards_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_rental_schedule_item_id_fkey" FOREIGN KEY ("rental_schedule_item_id") REFERENCES "rental_schedule_items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_timeline_events" ADD CONSTRAINT "payment_timeline_events_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "payments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "wallet_transactions" ADD CONSTRAINT "wallet_transactions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "wallet_transactions" ADD CONSTRAINT "wallet_transactions_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "payments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notification_targets" ADD CONSTRAINT "notification_targets_notification_id_fkey" FOREIGN KEY ("notification_id") REFERENCES "notifications"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "associations" ADD CONSTRAINT "associations_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_members" ADD CONSTRAINT "association_members_association_id_fkey" FOREIGN KEY ("association_id") REFERENCES "associations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_members" ADD CONSTRAINT "association_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_shares" ADD CONSTRAINT "association_shares_association_id_fkey" FOREIGN KEY ("association_id") REFERENCES "associations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_shares" ADD CONSTRAINT "association_shares_member_id_fkey" FOREIGN KEY ("member_id") REFERENCES "association_members"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_receiving_turns" ADD CONSTRAINT "association_receiving_turns_association_id_fkey" FOREIGN KEY ("association_id") REFERENCES "associations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_receiving_turns" ADD CONSTRAINT "association_receiving_turns_share_id_fkey" FOREIGN KEY ("share_id") REFERENCES "association_shares"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_join_codes" ADD CONSTRAINT "association_join_codes_association_id_fkey" FOREIGN KEY ("association_id") REFERENCES "associations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_join_requests" ADD CONSTRAINT "association_join_requests_association_id_fkey" FOREIGN KEY ("association_id") REFERENCES "associations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_join_requests" ADD CONSTRAINT "association_join_requests_applicant_id_fkey" FOREIGN KEY ("applicant_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_join_requests" ADD CONSTRAINT "association_join_requests_decision_by_user_id_fkey" FOREIGN KEY ("decision_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_join_requests" ADD CONSTRAINT "association_join_requests_join_code_id_fkey" FOREIGN KEY ("join_code_id") REFERENCES "association_join_codes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_invitations" ADD CONSTRAINT "association_invitations_association_id_fkey" FOREIGN KEY ("association_id") REFERENCES "associations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_invitations" ADD CONSTRAINT "association_invitations_invited_user_id_fkey" FOREIGN KEY ("invited_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "association_invitations" ADD CONSTRAINT "association_invitations_invited_by_id_fkey" FOREIGN KEY ("invited_by_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contracts" ADD CONSTRAINT "rental_contracts_landlord_id_fkey" FOREIGN KEY ("landlord_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contracts" ADD CONSTRAINT "rental_contracts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_codes" ADD CONSTRAINT "rental_contract_codes_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "rental_contracts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_link_requests" ADD CONSTRAINT "rental_link_requests_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "rental_contracts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_link_requests" ADD CONSTRAINT "rental_link_requests_contract_code_id_fkey" FOREIGN KEY ("contract_code_id") REFERENCES "rental_contract_codes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_link_requests" ADD CONSTRAINT "rental_link_requests_requester_user_id_fkey" FOREIGN KEY ("requester_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_link_requests" ADD CONSTRAINT "rental_link_requests_decision_by_user_id_fkey" FOREIGN KEY ("decision_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_revisions" ADD CONSTRAINT "rental_contract_revisions_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "rental_contracts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_revisions" ADD CONSTRAINT "rental_contract_revisions_created_by_user_id_fkey" FOREIGN KEY ("created_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_property_snapshots" ADD CONSTRAINT "rental_property_snapshots_revision_id_fkey" FOREIGN KEY ("revision_id") REFERENCES "rental_contract_revisions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_schedule_items" ADD CONSTRAINT "rental_schedule_items_revision_id_fkey" FOREIGN KEY ("revision_id") REFERENCES "rental_contract_revisions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_tenant_reviews" ADD CONSTRAINT "rental_tenant_reviews_revision_id_fkey" FOREIGN KEY ("revision_id") REFERENCES "rental_contract_revisions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_tenant_reviews" ADD CONSTRAINT "rental_tenant_reviews_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_termination_requests" ADD CONSTRAINT "rental_termination_requests_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "rental_contracts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_termination_requests" ADD CONSTRAINT "rental_termination_requests_requester_user_id_fkey" FOREIGN KEY ("requester_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_termination_requests" ADD CONSTRAINT "rental_termination_requests_decision_by_user_id_fkey" FOREIGN KEY ("decision_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_contract_history_events" ADD CONSTRAINT "rental_contract_history_events_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "rental_contracts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_events" ADD CONSTRAINT "audit_events_actor_user_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "idempotency_records" ADD CONSTRAINT "idempotency_records_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- ============================================================
-- DARRA DATA-INTEGRITY HARDENING
-- Stable approved invariants only.
-- ============================================================

-- ------------------------------------------------------------
-- Authentication / recovery
-- ------------------------------------------------------------

ALTER TABLE "auth_sessions"
  ADD CONSTRAINT "auth_sessions_expiry_check"
  CHECK ("expires_at" > "created_at");

ALTER TABLE "password_recovery_contexts"
  ADD CONSTRAINT "password_recovery_contexts_expiry_check"
  CHECK ("expires_at" > "issued_at");


-- ------------------------------------------------------------
-- Mock payment card
-- ------------------------------------------------------------

ALTER TABLE "mock_payment_cards"
  ADD CONSTRAINT "mock_payment_cards_last4_check"
  CHECK ("last4" ~ '^[0-9]{4}$');

ALTER TABLE "mock_payment_cards"
  ADD CONSTRAINT "mock_payment_cards_expiry_month_check"
  CHECK ("expiry_month" BETWEEN 1 AND 12);

ALTER TABLE "mock_payment_cards"
  ADD CONSTRAINT "mock_payment_cards_expiry_year_check"
  CHECK (
    "expiry_year" >=
    EXTRACT(YEAR FROM "created_at")::INTEGER
  );


-- ------------------------------------------------------------
-- Payments / Wallet
-- ------------------------------------------------------------

ALTER TABLE "payments"
  ADD CONSTRAINT "payments_amount_positive_check"
  CHECK ("amount" > 0);

ALTER TABLE "payments"
  ADD CONSTRAINT "payments_coverage_shape_check"
  CHECK (
    (
      "source_module" = 'RENTALS'
      AND "rental_period_start" IS NOT NULL
      AND "rental_period_end" IS NOT NULL
      AND "rental_period_end" >= "rental_period_start"
      AND "jam3ete_cycle_number" IS NULL
      AND "jam3ete_share_number" IS NULL
    )
    OR
    (
      "source_module" = 'JAM3ETE'
      AND "rental_period_start" IS NULL
      AND "rental_period_end" IS NULL
      AND "jam3ete_cycle_number" IS NOT NULL
      AND "jam3ete_cycle_number" > 0
      AND "jam3ete_share_number" IS NOT NULL
      AND "jam3ete_share_number" > 0
    )
  );

ALTER TABLE "payments"
  ADD CONSTRAINT "payments_paid_at_status_check"
  CHECK (
    "paid_at" IS NULL
    OR "status" = 'PAID'
  );

ALTER TABLE "wallet_transactions"
  ADD CONSTRAINT "wallet_transactions_amount_positive_check"
  CHECK ("amount" > 0);


-- ------------------------------------------------------------
-- Jam3ete
-- ------------------------------------------------------------

ALTER TABLE "associations"
  ADD CONSTRAINT "associations_total_shares_check"
  CHECK ("total_shares" BETWEEN 2 AND 50);

ALTER TABLE "associations"
  ADD CONSTRAINT "associations_monthly_receiving_amount_positive_check"
  CHECK ("monthly_receiving_amount" > 0);

ALTER TABLE "associations"
  ADD CONSTRAINT "associations_monthly_contribution_positive_check"
  CHECK ("monthly_contribution_per_share" > 0);

ALTER TABLE "associations"
  ADD CONSTRAINT "associations_owner_receiving_turn_check"
  CHECK (
    "owner_receiving_turn" >= 1
    AND "owner_receiving_turn" <= "total_shares"
  );

ALTER TABLE "associations"
  ADD CONSTRAINT "associations_schedule_version_check"
  CHECK ("schedule_version" >= 1);

ALTER TABLE "association_shares"
  ADD CONSTRAINT "association_shares_share_number_check"
  CHECK ("share_number" >= 1);

ALTER TABLE "association_receiving_turns"
  ADD CONSTRAINT "association_receiving_turns_turn_number_check"
  CHECK ("turn_number" >= 1);

ALTER TABLE "association_join_codes"
  ADD CONSTRAINT "association_join_codes_format_check"
  CHECK ("code" ~ '^[A-Z0-9]{6}$');

ALTER TABLE "association_join_requests"
  ADD CONSTRAINT "association_join_requests_requested_shares_check"
  CHECK ("requested_shares" > 0);

ALTER TABLE "association_invitations"
  ADD CONSTRAINT "association_invitations_requested_shares_check"
  CHECK ("requested_shares" > 0);

CREATE UNIQUE INDEX
  "association_join_requests_one_pending_per_user_idx"
ON "association_join_requests" ("association_id", "applicant_id")
WHERE "status" = 'PENDING';

CREATE UNIQUE INDEX
  "association_invitations_one_pending_per_user_idx"
ON "association_invitations" ("association_id", "invited_user_id")
WHERE "status" = 'PENDING';


-- ------------------------------------------------------------
-- Rentals
-- ------------------------------------------------------------

CREATE UNIQUE INDEX
  "rental_contract_codes_one_available_per_contract_idx"
ON "rental_contract_codes" ("contract_id")
WHERE "available" = true;

CREATE UNIQUE INDEX
  "rental_link_requests_one_pending_per_user_idx"
ON "rental_link_requests" ("contract_id", "requester_user_id")
WHERE "status" = 'PENDING';

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_revision_number_check"
  CHECK ("revision_number" >= 1);

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_date_range_check"
  CHECK ("end_date" > "start_date");

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_monthly_rent_positive_check"
  CHECK ("monthly_rent" > 0);

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_frequency_check"
  CHECK ("payment_frequency_months" IN (1, 3, 6));

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_scheduled_amount_positive_check"
  CHECK ("scheduled_payment_amount" > 0);

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_scheduled_amount_formula_check"
  CHECK (
    "scheduled_payment_amount" =
    "monthly_rent" * "payment_frequency_months"
  );

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_upfront_values_check"
  CHECK (
    "upfront_amount" >= 0
    AND "upfront_full_months_covered" >= 0
    AND "upfront_remainder_amount" >= 0
    AND (
      ("upfront_received" = false AND "upfront_amount" = 0)
      OR
      ("upfront_received" = true AND "upfront_amount" > 0)
    )
  );

ALTER TABLE "rental_property_snapshots"
  ADD CONSTRAINT "rental_property_snapshots_rooms_check"
  CHECK ("rooms" >= 0);

ALTER TABLE "rental_property_snapshots"
  ADD CONSTRAINT "rental_property_snapshots_bathrooms_check"
  CHECK ("bathrooms" >= 0);

ALTER TABLE "rental_property_snapshots"
  ADD CONSTRAINT "rental_property_snapshots_area_check"
  CHECK ("approximate_area_sq_m" > 0);

ALTER TABLE "rental_schedule_items"
  ADD CONSTRAINT "rental_schedule_items_sequence_check"
  CHECK ("sequence" > 0);

ALTER TABLE "rental_schedule_items"
  ADD CONSTRAINT "rental_schedule_items_period_check"
  CHECK ("period_end" >= "period_start");

ALTER TABLE "rental_schedule_items"
  ADD CONSTRAINT "rental_schedule_items_amount_positive_check"
  CHECK ("amount" > 0);

ALTER TABLE "rental_termination_requests"
  ADD CONSTRAINT "rental_termination_requests_reason_check"
  CHECK (length(btrim("reason")) > 0);

ALTER TABLE "rental_termination_requests"
  ADD CONSTRAINT "rental_termination_requests_no_self_decision_check"
  CHECK (
    "decision_by_user_id" IS NULL
    OR "decision_by_user_id" <> "requester_user_id"
  );

CREATE UNIQUE INDEX
  "rental_termination_requests_one_pending_per_contract_idx"
ON "rental_termination_requests" ("contract_id")
WHERE "status" = 'PENDING';


-- ------------------------------------------------------------
-- Idempotency
-- ------------------------------------------------------------

ALTER TABLE "idempotency_records"
  ADD CONSTRAINT "idempotency_records_response_status_check"
  CHECK (
    "response_status_code" IS NULL
    OR "response_status_code" BETWEEN 100 AND 599
  );

ALTER TABLE "idempotency_records"
  ADD CONSTRAINT "idempotency_records_key_hash_check"
  CHECK ("key_hash" ~ '^[0-9A-Fa-f]{64}$');

ALTER TABLE "idempotency_records"
  ADD CONSTRAINT "idempotency_records_request_hash_check"
  CHECK ("request_hash" ~ '^[0-9A-Fa-f]{64}$');

ALTER TABLE "idempotency_records"
  ADD CONSTRAINT "idempotency_records_expiry_check"
  CHECK ("expires_at" > "created_at");