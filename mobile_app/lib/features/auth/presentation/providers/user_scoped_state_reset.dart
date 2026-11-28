import 'package:darra_app/features/associations/presentation/providers/association_details_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_join_requests_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_schedule_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_share_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/notifications/presentation/providers/notification_unread_count_provider.dart';
import 'package:darra_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/edit_profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/settings_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_code_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_share_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_submission_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_contract_review_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_verification_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/mock_payment_card_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Drops every long-lived piece of authenticated/user-scoped application
/// state when the authenticated identity changes.
///
/// This prevents data from a previous account from remaining visible after
/// logout or an authenticated-user replacement in the same process.
void resetUserScopedState(Ref ref) {
  // Close the authenticated Dio instance first. This cancels outstanding
  // authenticated requests that may still belong to the previous identity.
  ref.invalidate(authenticatedApiDioProvider);

  // Shared application data.
  ref.invalidate(homeSummaryProvider);

  // Rental contract images (cached protected bytes, drafts, upload queue).
  ref.invalidate(rentalAttachmentImageProvider);
  ref.invalidate(rentalContractAttachmentsDraftProvider);
  ref.invalidate(rentalContractAttachmentUploadsProvider);

  // Notifications.
  ref.invalidate(notificationsProvider);
  ref.read(notificationUnreadCountProvider.notifier).reset();

  // Profile / settings.
  ref.invalidate(profileProvider);
  ref.invalidate(editProfileProvider);
  ref.invalidate(settingsProvider);

  // Wallet.
  ref.invalidate(unifiedWalletProvider);
  ref.invalidate(walletTransactionsProvider);
  ref.invalidate(mockPaymentCardProvider);

  // Jam3ete reads, compatibility stores, actions and drafts.
  ref.invalidate(associationHomeProvider);
  ref.invalidate(associationMembershipRequestActionProvider);

  ref.invalidate(associationInvitationsStoreProvider);
  ref.invalidate(associationInvitationActionProvider);

  ref.invalidate(associationJoinRequestsStoreProvider);
  ref.invalidate(associationJoinRequestActionProvider);

  ref.invalidate(associationManagementStoreProvider);

  ref.invalidate(associationMembersStoreProvider);
  ref.invalidate(associationMemberActionProvider);

  ref.invalidate(associationScheduleDraftStoreProvider);
  ref.invalidate(associationScheduleActionProvider);

  ref.invalidate(receivedAssociationInvitationsProvider);
  ref.invalidate(receivedAssociationInvitationsStoreProvider);
  ref.invalidate(receivedAssociationInvitationActionProvider);

  ref.invalidate(jam3eteCreationDraftProvider);
  ref.invalidate(jam3eteCreationProvider);
  ref.invalidate(jam3eteShareProvider);

  // Rentals.
  ref.invalidate(rentalHomeProvider);
  ref.invalidate(rentalHomeStoreProvider);

  ref.invalidate(rentalContractDraftProvider);
  ref.invalidate(rentalContractSubmissionProvider);
  ref.invalidate(rentalContractCodeProvider);
  ref.invalidate(rentalContractShareProvider);

  ref.invalidate(rentalTenantVerificationProvider);
  ref.invalidate(rentalTenantContractReviewProvider);
}
