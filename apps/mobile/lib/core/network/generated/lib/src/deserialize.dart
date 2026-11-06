import 'package:arene_api_client/src/model/arenatierreached.dart';
import 'package:arene_api_client/src/model/auth_controller_login201_response.dart';
import 'package:arene_api_client/src/model/auth_tokens_response.dart';
import 'package:arene_api_client/src/model/battleconfigured.dart';
import 'package:arene_api_client/src/model/battleended.dart';
import 'package:arene_api_client/src/model/battlestatuschanged.dart';
import 'package:arene_api_client/src/model/battle_reminder_response.dart';
import 'package:arene_api_client/src/model/battle_result_response.dart';
import 'package:arene_api_client/src/model/battle_truth_response.dart';
import 'package:arene_api_client/src/model/battle_video_token_response.dart';
import 'package:arene_api_client/src/model/block_response.dart';
import 'package:arene_api_client/src/model/challengepollopened.dart';
import 'package:arene_api_client/src/model/challengeselected.dart';
import 'package:arene_api_client/src/model/code_dto.dart';
import 'package:arene_api_client/src/model/comment_page_response.dart';
import 'package:arene_api_client/src/model/comment_response.dart';
import 'package:arene_api_client/src/model/complete_upload_response.dart';
import 'package:arene_api_client/src/model/content_page_response.dart';
import 'package:arene_api_client/src/model/create_battle_dto.dart';
import 'package:arene_api_client/src/model/create_battle_response.dart';
import 'package:arene_api_client/src/model/create_comment_dto.dart';
import 'package:arene_api_client/src/model/create_creator_challenge_dto.dart';
import 'package:arene_api_client/src/model/create_duel_dto.dart';
import 'package:arene_api_client/src/model/create_media_dto.dart';
import 'package:arene_api_client/src/model/create_post_dto.dart';
import 'package:arene_api_client/src/model/create_report_dto.dart';
import 'package:arene_api_client/src/model/create_sponsor_campaign_dto.dart';
import 'package:arene_api_client/src/model/create_story_dto.dart';
import 'package:arene_api_client/src/model/creator_application_decision_dto.dart';
import 'package:arene_api_client/src/model/creator_application_response.dart';
import 'package:arene_api_client/src/model/creator_decision_dto.dart';
import 'package:arene_api_client/src/model/creator_verification_dto.dart';
import 'package:arene_api_client/src/model/creator_verification_request_response.dart';
import 'package:arene_api_client/src/model/creator_verification_state_response.dart';
import 'package:arene_api_client/src/model/delete_account_dto.dart';
import 'package:arene_api_client/src/model/duel_candidate_response.dart';
import 'package:arene_api_client/src/model/duel_page_response.dart';
import 'package:arene_api_client/src/model/duel_result_response.dart';
import 'package:arene_api_client/src/model/duel_verdict_details_response.dart';
import 'package:arene_api_client/src/model/duels_controller_pronostic201_response.dart';
import 'package:arene_api_client/src/model/earned_verdict_badge_response.dart';
import 'package:arene_api_client/src/model/email_change_dto.dart';
import 'package:arene_api_client/src/model/feed_controller_record_views200_response.dart';
import 'package:arene_api_client/src/model/feed_item_response.dart';
import 'package:arene_api_client/src/model/feed_page_response.dart';
import 'package:arene_api_client/src/model/forgot_password_dto.dart';
import 'package:arene_api_client/src/model/gageselected.dart';
import 'package:arene_api_client/src/model/giftconfirmed.dart';
import 'package:arene_api_client/src/model/gift_dto.dart';
import 'package:arene_api_client/src/model/gift_purchase_dto.dart';
import 'package:arene_api_client/src/model/gift_purchase_response.dart';
import 'package:arene_api_client/src/model/gift_send_dto.dart';
import 'package:arene_api_client/src/model/gift_send_ledger_response.dart';
import 'package:arene_api_client/src/model/gift_send_response.dart';
import 'package:arene_api_client/src/model/glory_award_response.dart';
import 'package:arene_api_client/src/model/glory_badge_response.dart';
import 'package:arene_api_client/src/model/glory_profile_response.dart';
import 'package:arene_api_client/src/model/glory_streak_response.dart';
import 'package:arene_api_client/src/model/google_play_recharge_dto.dart';
import 'package:arene_api_client/src/model/google_play_recharge_response.dart';
import 'package:arene_api_client/src/model/http_error.dart';
import 'package:arene_api_client/src/model/http_error_message.dart';
import 'package:arene_api_client/src/model/identity_link_dto.dart';
import 'package:arene_api_client/src/model/jury_invitation_response.dart';
import 'package:arene_api_client/src/model/jury_invitation_result_response.dart';
import 'package:arene_api_client/src/model/jury_response_dto.dart';
import 'package:arene_api_client/src/model/jury_score_dto.dart';
import 'package:arene_api_client/src/model/like_response.dart';
import 'package:arene_api_client/src/model/login_challenge_dto.dart';
import 'package:arene_api_client/src/model/login_challenge_response.dart';
import 'package:arene_api_client/src/model/login_dto.dart';
import 'package:arene_api_client/src/model/logout_dto.dart';
import 'package:arene_api_client/src/model/momenttriggered.dart';
import 'package:arene_api_client/src/model/me_response.dart';
import 'package:arene_api_client/src/model/media_status_response.dart';
import 'package:arene_api_client/src/model/media_variant_response.dart';
import 'package:arene_api_client/src/model/message_response.dart';
import 'package:arene_api_client/src/model/moderate_content_dto.dart';
import 'package:arene_api_client/src/model/moderate_media_dto.dart';
import 'package:arene_api_client/src/model/moderation_decision_dto.dart';
import 'package:arene_api_client/src/model/moderation_preview_response.dart';
import 'package:arene_api_client/src/model/moderation_queue_item_response.dart';
import 'package:arene_api_client/src/model/moderation_queue_response.dart';
import 'package:arene_api_client/src/model/moment_dto.dart';
import 'package:arene_api_client/src/model/new_posts_count_response.dart';
import 'package:arene_api_client/src/model/notification_page_response.dart';
import 'package:arene_api_client/src/model/notification_preference_dto.dart';
import 'package:arene_api_client/src/model/notification_preference_response.dart';
import 'package:arene_api_client/src/model/notification_preferences_response.dart';
import 'package:arene_api_client/src/model/notification_response.dart';
import 'package:arene_api_client/src/model/notifications_controller_mark_all_read200_response.dart';
import 'package:arene_api_client/src/model/notifications_controller_mark_read200_response.dart';
import 'package:arene_api_client/src/model/notifications_controller_unread_count200_response.dart';
import 'package:arene_api_client/src/model/official_event.dart';
import 'package:arene_api_client/src/model/performancestarted.dart';
import 'package:arene_api_client/src/model/password_change_dto.dart';
import 'package:arene_api_client/src/model/pause_dto.dart';
import 'package:arene_api_client/src/model/phone_dto.dart';
import 'package:arene_api_client/src/model/post_response.dart';
import 'package:arene_api_client/src/model/profile_connection_response.dart';
import 'package:arene_api_client/src/model/profile_connections_page_response.dart';
import 'package:arene_api_client/src/model/profile_response.dart';
import 'package:arene_api_client/src/model/profile_response_tribe.dart';
import 'package:arene_api_client/src/model/pronostic_dto.dart';
import 'package:arene_api_client/src/model/public_live_battle_response.dart';
import 'package:arene_api_client/src/model/public_live_camp_response.dart';
import 'package:arene_api_client/src/model/public_upcoming_battle_response.dart';
import 'package:arene_api_client/src/model/roundpaused.dart';
import 'package:arene_api_client/src/model/roundreplayed.dart';
import 'package:arene_api_client/src/model/roundresumed.dart';
import 'package:arene_api_client/src/model/roundrevealed.dart';
import 'package:arene_api_client/src/model/roundstarted.dart';
import 'package:arene_api_client/src/model/reauthentication_dto.dart';
import 'package:arene_api_client/src/model/refresh_dto.dart';
import 'package:arene_api_client/src/model/register_dto.dart';
import 'package:arene_api_client/src/model/register_push_token_dto.dart';
import 'package:arene_api_client/src/model/resend_verification_dto.dart';
import 'package:arene_api_client/src/model/reset_password_dto.dart';
import 'package:arene_api_client/src/model/respond_creator_challenge_dto.dart';
import 'package:arene_api_client/src/model/restore_account_dto.dart';
import 'package:arene_api_client/src/model/revealed_verdict_response.dart';
import 'package:arene_api_client/src/model/revealed_verdict_response_result.dart';
import 'package:arene_api_client/src/model/round_result_response.dart';
import 'package:arene_api_client/src/model/rule_violation_error.dart';
import 'package:arene_api_client/src/model/streamcut.dart';
import 'package:arene_api_client/src/model/supporterscupawarded.dart';
import 'package:arene_api_client/src/model/save_response.dart';
import 'package:arene_api_client/src/model/schedule_creator_challenge_dto.dart';
import 'package:arene_api_client/src/model/sealed_payload_response.dart';
import 'package:arene_api_client/src/model/sealed_verdict_response.dart';
import 'package:arene_api_client/src/model/search_controller_page200_response.dart';
import 'package:arene_api_client/src/model/security_alert_response.dart';
import 'package:arene_api_client/src/model/security_device_response.dart';
import 'package:arene_api_client/src/model/security_overview_response.dart';
import 'package:arene_api_client/src/model/select_title_dto.dart';
import 'package:arene_api_client/src/model/side_dto.dart';
import 'package:arene_api_client/src/model/social_login_dto.dart';
import 'package:arene_api_client/src/model/sponsor_campaign_page_response.dart';
import 'package:arene_api_client/src/model/sponsor_campaign_response.dart';
import 'package:arene_api_client/src/model/story_page_response.dart';
import 'package:arene_api_client/src/model/story_reaction_dto.dart';
import 'package:arene_api_client/src/model/story_response.dart';
import 'package:arene_api_client/src/model/submit_creator_application_dto.dart';
import 'package:arene_api_client/src/model/title_catalog_item_response.dart';
import 'package:arene_api_client/src/model/title_catalog_response.dart';
import 'package:arene_api_client/src/model/today_verdict_item_response.dart';
import 'package:arene_api_client/src/model/today_verdict_summary_response.dart';
import 'package:arene_api_client/src/model/today_verdicts_response.dart';
import 'package:arene_api_client/src/model/two_factor_dto.dart';
import 'package:arene_api_client/src/model/update_profile_dto.dart';
import 'package:arene_api_client/src/model/update_sponsor_campaign_dto.dart';
import 'package:arene_api_client/src/model/upload_url_response.dart';
import 'package:arene_api_client/src/model/verdictrevealed.dart';
import 'package:arene_api_client/src/model/verdictsealed.dart';
import 'package:arene_api_client/src/model/voteclosed.dart';
import 'package:arene_api_client/src/model/voteopened.dart';
import 'package:arene_api_client/src/model/verdict_controller_get_by_source200_response.dart';
import 'package:arene_api_client/src/model/verification_dto.dart';
import 'package:arene_api_client/src/model/vote_dto.dart';
import 'package:arene_api_client/src/model/vote_response.dart';
import 'package:arene_api_client/src/model/wallet_controller_response.dart';
import 'package:arene_api_client/src/model/wallet_history_response.dart';
import 'package:arene_api_client/src/model/wallet_inventory_item_response.dart';
import 'package:arene_api_client/src/model/wallet_ledger_entry_response.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

  ReturnType deserialize<ReturnType, BaseType>(dynamic value, String targetType, {bool growable= true}) {
      switch (targetType) {
        case 'String':
          return '$value' as ReturnType;
        case 'int':
          return (value is int ? value : int.parse('$value')) as ReturnType;
        case 'bool':
          if (value is bool) {
            return value as ReturnType;
          }
          final valueString = '$value'.toLowerCase();
          return (valueString == 'true' || valueString == '1') as ReturnType;
        case 'double':
          return (value is double ? value : double.parse('$value')) as ReturnType;
        case 'ARENATIERREACHED':
          return ARENATIERREACHED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuthControllerLogin201Response':
          return AuthControllerLogin201Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuthTokensResponse':
          return AuthTokensResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BATTLECONFIGURED':
          return BATTLECONFIGURED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BATTLEENDED':
          return BATTLEENDED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BATTLESTATUSCHANGED':
          return BATTLESTATUSCHANGED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BattleReminderResponse':
          return BattleReminderResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BattleResultResponse':
          return BattleResultResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BattleTruthResponse':
          return BattleTruthResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BattleVideoTokenResponse':
          return BattleVideoTokenResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BlockResponse':
          return BlockResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CHALLENGEPOLLOPENED':
          return CHALLENGEPOLLOPENED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CHALLENGESELECTED':
          return CHALLENGESELECTED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CodeDto':
          return CodeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CommentPageResponse':
          return CommentPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CommentResponse':
          return CommentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CompleteUploadResponse':
          return CompleteUploadResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContentPageResponse':
          return ContentPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateBattleDto':
          return CreateBattleDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateBattleResponse':
          return CreateBattleResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateCommentDto':
          return CreateCommentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateCreatorChallengeDto':
          return CreateCreatorChallengeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateDuelDto':
          return CreateDuelDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateMediaDto':
          return CreateMediaDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatePostDto':
          return CreatePostDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateReportDto':
          return CreateReportDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateSponsorCampaignDto':
          return CreateSponsorCampaignDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateStoryDto':
          return CreateStoryDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatorApplicationDecisionDto':
          return CreatorApplicationDecisionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatorApplicationResponse':
          return CreatorApplicationResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatorDecisionDto':
          return CreatorDecisionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatorVerificationDto':
          return CreatorVerificationDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatorVerificationRequestResponse':
          return CreatorVerificationRequestResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatorVerificationStateResponse':
          return CreatorVerificationStateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteAccountDto':
          return DeleteAccountDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DuelCandidateResponse':
          return DuelCandidateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DuelPageResponse':
          return DuelPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DuelResultResponse':
          return DuelResultResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DuelVerdictDetailsResponse':
          return DuelVerdictDetailsResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DuelsControllerPronostic201Response':
          return DuelsControllerPronostic201Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EarnedVerdictBadgeResponse':
          return EarnedVerdictBadgeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmailChangeDto':
          return EmailChangeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FeedControllerRecordViews200Response':
          return FeedControllerRecordViews200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FeedItemResponse':
          return FeedItemResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FeedPageResponse':
          return FeedPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ForgotPasswordDto':
          return ForgotPasswordDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GAGESELECTED':
          return GAGESELECTED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GIFTCONFIRMED':
          return GIFTCONFIRMED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftDto':
          return GiftDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftPurchaseDto':
          return GiftPurchaseDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftPurchaseResponse':
          return GiftPurchaseResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftSendDto':
          return GiftSendDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftSendLedgerResponse':
          return GiftSendLedgerResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftSendResponse':
          return GiftSendResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GloryAwardResponse':
          return GloryAwardResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GloryBadgeResponse':
          return GloryBadgeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GloryProfileResponse':
          return GloryProfileResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GloryStreakResponse':
          return GloryStreakResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GooglePlayRechargeDto':
          return GooglePlayRechargeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GooglePlayRechargeResponse':
          return GooglePlayRechargeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HttpError':
          return HttpError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HttpErrorMessage':
          return HttpErrorMessage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'IdentityLinkDto':
          return IdentityLinkDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'JuryInvitationResponse':
          return JuryInvitationResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'JuryInvitationResultResponse':
          return JuryInvitationResultResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'JuryResponseDto':
          return JuryResponseDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'JuryScoreDto':
          return JuryScoreDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LikeResponse':
          return LikeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoginChallengeDto':
          return LoginChallengeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoginChallengeResponse':
          return LoginChallengeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoginDto':
          return LoginDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LogoutDto':
          return LogoutDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MOMENTTRIGGERED':
          return MOMENTTRIGGERED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeResponse':
          return MeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MediaStatusResponse':
          return MediaStatusResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MediaVariantResponse':
          return MediaVariantResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageResponse':
          return MessageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ModerateContentDto':
          return ModerateContentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ModerateMediaDto':
          return ModerateMediaDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ModerationDecisionDto':
          return ModerationDecisionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ModerationPreviewResponse':
          return ModerationPreviewResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ModerationQueueItemResponse':
          return ModerationQueueItemResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ModerationQueueResponse':
          return ModerationQueueResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MomentDto':
          return MomentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NewPostsCountResponse':
          return NewPostsCountResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationPageResponse':
          return NotificationPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationPreferenceDto':
          return NotificationPreferenceDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationPreferenceResponse':
          return NotificationPreferenceResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationPreferencesResponse':
          return NotificationPreferencesResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationResponse':
          return NotificationResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationsControllerMarkAllRead200Response':
          return NotificationsControllerMarkAllRead200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationsControllerMarkRead200Response':
          return NotificationsControllerMarkRead200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationsControllerUnreadCount200Response':
          return NotificationsControllerUnreadCount200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OfficialEvent':
          return OfficialEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PERFORMANCESTARTED':
          return PERFORMANCESTARTED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasswordChangeDto':
          return PasswordChangeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PauseDto':
          return PauseDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PhoneDto':
          return PhoneDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PostResponse':
          return PostResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProfileConnectionResponse':
          return ProfileConnectionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProfileConnectionsPageResponse':
          return ProfileConnectionsPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProfileResponse':
          return ProfileResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProfileResponseTribe':
          return ProfileResponseTribe.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PronosticDto':
          return PronosticDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicLiveBattleResponse':
          return PublicLiveBattleResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicLiveCampResponse':
          return PublicLiveCampResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicUpcomingBattleResponse':
          return PublicUpcomingBattleResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ROUNDPAUSED':
          return ROUNDPAUSED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ROUNDREPLAYED':
          return ROUNDREPLAYED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ROUNDRESUMED':
          return ROUNDRESUMED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ROUNDREVEALED':
          return ROUNDREVEALED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ROUNDSTARTED':
          return ROUNDSTARTED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReauthenticationDto':
          return ReauthenticationDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefreshDto':
          return RefreshDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegisterDto':
          return RegisterDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegisterPushTokenDto':
          return RegisterPushTokenDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResendVerificationDto':
          return ResendVerificationDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResetPasswordDto':
          return ResetPasswordDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RespondCreatorChallengeDto':
          return RespondCreatorChallengeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RestoreAccountDto':
          return RestoreAccountDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RevealedVerdictResponse':
          return RevealedVerdictResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RevealedVerdictResponseResult':
          return RevealedVerdictResponseResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoundResultResponse':
          return RoundResultResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RuleViolationError':
          return RuleViolationError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'STREAMCUT':
          return STREAMCUT.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SUPPORTERSCUPAWARDED':
          return SUPPORTERSCUPAWARDED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaveResponse':
          return SaveResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ScheduleCreatorChallengeDto':
          return ScheduleCreatorChallengeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SealedPayloadResponse':
          return SealedPayloadResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SealedVerdictResponse':
          return SealedVerdictResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SearchControllerPage200Response':
          return SearchControllerPage200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SecurityAlertResponse':
          return SecurityAlertResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SecurityDeviceResponse':
          return SecurityDeviceResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SecurityOverviewResponse':
          return SecurityOverviewResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SelectTitleDto':
          return SelectTitleDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SideDto':
          return SideDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SocialLoginDto':
          return SocialLoginDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SponsorCampaignPageResponse':
          return SponsorCampaignPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SponsorCampaignResponse':
          return SponsorCampaignResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StoryPageResponse':
          return StoryPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StoryReactionDto':
          return StoryReactionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StoryResponse':
          return StoryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubmitCreatorApplicationDto':
          return SubmitCreatorApplicationDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TitleCatalogItemResponse':
          return TitleCatalogItemResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TitleCatalogResponse':
          return TitleCatalogResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayVerdictItemResponse':
          return TodayVerdictItemResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayVerdictSummaryResponse':
          return TodayVerdictSummaryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayVerdictsResponse':
          return TodayVerdictsResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TwoFactorDto':
          return TwoFactorDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateProfileDto':
          return UpdateProfileDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateSponsorCampaignDto':
          return UpdateSponsorCampaignDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UploadUrlResponse':
          return UploadUrlResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VERDICTREVEALED':
          return VERDICTREVEALED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VERDICTSEALED':
          return VERDICTSEALED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VOTECLOSED':
          return VOTECLOSED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VOTEOPENED':
          return VOTEOPENED.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VerdictControllerGetBySource200Response':
          return VerdictControllerGetBySource200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VerificationDto':
          return VerificationDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VoteDto':
          return VoteDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VoteResponse':
          return VoteResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalletControllerResponse':
          return WalletControllerResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalletHistoryResponse':
          return WalletHistoryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalletInventoryItemResponse':
          return WalletInventoryItemResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalletLedgerEntryResponse':
          return WalletLedgerEntryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        default:
          RegExpMatch? match;

          if (value is List && (match = _regList.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toList(growable: growable) as ReturnType;
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toSet() as ReturnType;
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
            targetType = match![1]!.trim(); // ignore: parameter_assignments
            return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable)),
            ) as ReturnType;
          }
          break;
    }
    throw Exception('Cannot deserialize');
  }