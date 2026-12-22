import 'package:mc_api/src/model/analyzer.dart';
import 'package:mc_api/src/model/analyzer_create.dart';
import 'package:mc_api/src/model/analyzer_default.dart';
import 'package:mc_api/src/model/analyzer_envelope.dart';
import 'package:mc_api/src/model/analyzer_list.dart';
import 'package:mc_api/src/model/analyzer_update.dart';
import 'package:mc_api/src/model/auth_settings.dart';
import 'package:mc_api/src/model/auth_settings_update.dart';
import 'package:mc_api/src/model/block_name.dart';
import 'package:mc_api/src/model/blocked_contact.dart';
import 'package:mc_api/src/model/blocked_name.dart';
import 'package:mc_api/src/model/blocklist.dart';
import 'package:mc_api/src/model/cancelled.dart';
import 'package:mc_api/src/model/capability.dart';
import 'package:mc_api/src/model/capability_list.dart';
import 'package:mc_api/src/model/channel.dart';
import 'package:mc_api/src/model/channel_create.dart';
import 'package:mc_api/src/model/channel_deleted.dart';
import 'package:mc_api/src/model/channel_envelope.dart';
import 'package:mc_api/src/model/channel_list.dart';
import 'package:mc_api/src/model/channel_share.dart';
import 'package:mc_api/src/model/channel_update.dart';
import 'package:mc_api/src/model/chat_settings.dart';
import 'package:mc_api/src/model/chat_settings_envelope.dart';
import 'package:mc_api/src/model/chat_settings_update.dart';
import 'package:mc_api/src/model/cleanup_contact.dart';
import 'package:mc_api/src/model/cleanup_contact_newer.dart';
import 'package:mc_api/src/model/cleanup_filters.dart';
import 'package:mc_api/src/model/cleanup_kept_back.dart';
import 'package:mc_api/src/model/cleanup_kept_back_reasons.dart';
import 'package:mc_api/src/model/cleanup_preview.dart';
import 'package:mc_api/src/model/cleanup_preview_request.dart';
import 'package:mc_api/src/model/cleanup_request.dart';
import 'package:mc_api/src/model/cleanup_settings.dart';
import 'package:mc_api/src/model/cleanup_settings_envelope.dart';
import 'package:mc_api/src/model/cleanup_settings_update.dart';
import 'package:mc_api/src/model/contact.dart';
import 'package:mc_api/src/model/contact_auto_add.dart';
import 'package:mc_api/src/model/contact_auto_add_types.dart';
import 'package:mc_api/src/model/contact_create.dart';
import 'package:mc_api/src/model/contact_deleted.dart';
import 'package:mc_api/src/model/contact_envelope.dart';
import 'package:mc_api/src/model/contact_keys.dart';
import 'package:mc_api/src/model/contact_list.dart';
import 'package:mc_api/src/model/contact_outcome.dart';
import 'package:mc_api/src/model/contact_outcomes.dart';
import 'package:mc_api/src/model/contact_policy.dart';
import 'package:mc_api/src/model/contact_policy_envelope.dart';
import 'package:mc_api/src/model/contact_policy_update.dart';
import 'package:mc_api/src/model/contact_policy_update_auto_add.dart';
import 'package:mc_api/src/model/contact_policy_update_auto_add_types.dart';
import 'package:mc_api/src/model/contact_update.dart';
import 'package:mc_api/src/model/contact_uri.dart';
import 'package:mc_api/src/model/conversation.dart';
import 'package:mc_api/src/model/conversation_envelope.dart';
import 'package:mc_api/src/model/conversation_list.dart';
import 'package:mc_api/src/model/conversation_room.dart';
import 'package:mc_api/src/model/database_counts.dart';
import 'package:mc_api/src/model/default_region.dart';
import 'package:mc_api/src/model/deleted_count.dart';
import 'package:mc_api/src/model/delivery.dart';
import 'package:mc_api/src/model/demo_device_issued.dart';
import 'package:mc_api/src/model/demo_device_request.dart';
import 'package:mc_api/src/model/device.dart';
import 'package:mc_api/src/model/device_envelope.dart';
import 'package:mc_api/src/model/device_list.dart';
import 'package:mc_api/src/model/device_path.dart';
import 'package:mc_api/src/model/device_update.dart';
import 'package:mc_api/src/model/echo.dart';
import 'package:mc_api/src/model/echo_list.dart';
import 'package:mc_api/src/model/ended.dart';
import 'package:mc_api/src/model/error.dart';
import 'package:mc_api/src/model/error_error.dart';
import 'package:mc_api/src/model/me.dart';
import 'package:mc_api/src/model/message.dart';
import 'package:mc_api/src/model/message_author.dart';
import 'package:mc_api/src/model/message_envelope.dart';
import 'package:mc_api/src/model/message_list.dart';
import 'package:mc_api/src/model/message_page.dart';
import 'package:mc_api/src/model/notification_page.dart';
import 'package:mc_api/src/model/notification_profile.dart';
import 'package:mc_api/src/model/notification_profile_deleted.dart';
import 'package:mc_api/src/model/notification_profile_envelope.dart';
import 'package:mc_api/src/model/notification_profile_list.dart';
import 'package:mc_api/src/model/notification_profile_rules_inner.dart';
import 'package:mc_api/src/model/notification_profile_write.dart';
import 'package:mc_api/src/model/notification_profile_write_rules_inner.dart';
import 'package:mc_api/src/model/notify_frame.dart';
import 'package:mc_api/src/model/notify_frame_profile.dart';
import 'package:mc_api/src/model/notify_settings.dart';
import 'package:mc_api/src/model/notify_settings_settings.dart';
import 'package:mc_api/src/model/notify_settings_update.dart';
import 'package:mc_api/src/model/observer.dart';
import 'package:mc_api/src/model/observer_broker.dart';
import 'package:mc_api/src/model/observer_broker_create.dart';
import 'package:mc_api/src/model/observer_broker_envelope.dart';
import 'package:mc_api/src/model/observer_broker_list.dart';
import 'package:mc_api/src/model/observer_broker_update.dart';
import 'package:mc_api/src/model/observer_live.dart';
import 'package:mc_api/src/model/observer_preset.dart';
import 'package:mc_api/src/model/observer_settings.dart';
import 'package:mc_api/src/model/observer_settings_envelope.dart';
import 'package:mc_api/src/model/observer_settings_update.dart';
import 'package:mc_api/src/model/observer_status.dart';
import 'package:mc_api/src/model/operation.dart';
import 'package:mc_api/src/model/operation_envelope.dart';
import 'package:mc_api/src/model/operation_list.dart';
import 'package:mc_api/src/model/operation_progress.dart';
import 'package:mc_api/src/model/operation_progress_info.dart';
import 'package:mc_api/src/model/operation_request.dart';
import 'package:mc_api/src/model/operation_result_envelope.dart';
import 'package:mc_api/src/model/operation_with_result.dart';
import 'package:mc_api/src/model/pair_request.dart';
import 'package:mc_api/src/model/pairing_code_issued.dart';
import 'package:mc_api/src/model/pairing_code_request.dart';
import 'package:mc_api/src/model/pairing_state.dart';
import 'package:mc_api/src/model/pairing_status.dart';
import 'package:mc_api/src/model/password_change.dart';
import 'package:mc_api/src/model/password_changed.dart';
import 'package:mc_api/src/model/pending_contact.dart';
import 'package:mc_api/src/model/pending_list.dart';
import 'package:mc_api/src/model/radio.dart';
import 'package:mc_api/src/model/radio_envelope.dart';
import 'package:mc_api/src/model/radio_firmware.dart';
import 'package:mc_api/src/model/radio_limits.dart';
import 'package:mc_api/src/model/radio_stats.dart';
import 'package:mc_api/src/model/radio_stats_envelope.dart';
import 'package:mc_api/src/model/radio_stats_packets.dart';
import 'package:mc_api/src/model/radio_stats_radio.dart';
import 'package:mc_api/src/model/radio_stats_storage.dart';
import 'package:mc_api/src/model/radio_telemetry.dart';
import 'package:mc_api/src/model/read_request.dart';
import 'package:mc_api/src/model/region.dart';
import 'package:mc_api/src/model/region_create.dart';
import 'package:mc_api/src/model/region_envelope.dart';
import 'package:mc_api/src/model/region_list.dart';
import 'package:mc_api/src/model/region_result.dart';
import 'package:mc_api/src/model/repeater.dart';
import 'package:mc_api/src/model/repeater_action_params.dart';
import 'package:mc_api/src/model/repeater_action_result.dart';
import 'package:mc_api/src/model/repeater_cli_params.dart';
import 'package:mc_api/src/model/repeater_cli_result.dart';
import 'package:mc_api/src/model/repeater_clock_result.dart';
import 'package:mc_api/src/model/repeater_create.dart';
import 'package:mc_api/src/model/repeater_deleted.dart';
import 'package:mc_api/src/model/repeater_envelope.dart';
import 'package:mc_api/src/model/repeater_list.dart';
import 'package:mc_api/src/model/repeater_login_params.dart';
import 'package:mc_api/src/model/repeater_login_result.dart';
import 'package:mc_api/src/model/repeater_logout_result.dart';
import 'package:mc_api/src/model/repeater_neighbour.dart';
import 'package:mc_api/src/model/repeater_neighbour_remove_params.dart';
import 'package:mc_api/src/model/repeater_neighbour_remove_result.dart';
import 'package:mc_api/src/model/repeater_neighbours_result.dart';
import 'package:mc_api/src/model/repeater_owner_info_result.dart';
import 'package:mc_api/src/model/repeater_region.dart';
import 'package:mc_api/src/model/repeater_region_edit_params.dart';
import 'package:mc_api/src/model/repeater_region_edit_result.dart';
import 'package:mc_api/src/model/repeater_regions_anonymous_result.dart';
import 'package:mc_api/src/model/repeater_regions_result.dart';
import 'package:mc_api/src/model/repeater_session.dart';
import 'package:mc_api/src/model/repeater_session_info.dart';
import 'package:mc_api/src/model/repeater_session_list.dart';
import 'package:mc_api/src/model/repeater_setting_read.dart';
import 'package:mc_api/src/model/repeater_setting_written.dart';
import 'package:mc_api/src/model/repeater_settings_read_params.dart';
import 'package:mc_api/src/model/repeater_settings_read_result.dart';
import 'package:mc_api/src/model/repeater_settings_write_params.dart';
import 'package:mc_api/src/model/repeater_settings_write_result.dart';
import 'package:mc_api/src/model/repeater_status_result.dart';
import 'package:mc_api/src/model/repeater_target.dart';
import 'package:mc_api/src/model/repeater_telemetry_result.dart';
import 'package:mc_api/src/model/repeater_update.dart';
import 'package:mc_api/src/model/resend_request.dart';
import 'package:mc_api/src/model/revoked.dart';
import 'package:mc_api/src/model/room.dart';
import 'package:mc_api/src/model/room_envelope.dart';
import 'package:mc_api/src/model/room_list.dart';
import 'package:mc_api/src/model/room_login.dart';
import 'package:mc_api/src/model/room_session.dart';
import 'package:mc_api/src/model/room_update.dart';
import 'package:mc_api/src/model/saved_path.dart';
import 'package:mc_api/src/model/saved_path_create.dart';
import 'package:mc_api/src/model/saved_path_envelope.dart';
import 'package:mc_api/src/model/saved_path_list.dart';
import 'package:mc_api/src/model/saved_path_order.dart';
import 'package:mc_api/src/model/saved_path_update.dart';
import 'package:mc_api/src/model/search_page.dart';
import 'package:mc_api/src/model/search_result.dart';
import 'package:mc_api/src/model/search_snippet.dart';
import 'package:mc_api/src/model/send_request.dart';
import 'package:mc_api/src/model/server_info.dart';
import 'package:mc_api/src/model/server_info_auth.dart';
import 'package:mc_api/src/model/settings.dart';
import 'package:mc_api/src/model/settings_channel_resend.dart';
import 'package:mc_api/src/model/settings_contacts.dart';
import 'package:mc_api/src/model/settings_dm_retry.dart';
import 'package:mc_api/src/model/settings_envelope.dart';
import 'package:mc_api/src/model/settings_update.dart';
import 'package:mc_api/src/model/settings_update_channel_resend.dart';
import 'package:mc_api/src/model/settings_update_contacts.dart';
import 'package:mc_api/src/model/settings_update_dm_retry.dart';
import 'package:mc_api/src/model/sync_event.dart';
import 'package:mc_api/src/model/sync_page.dart';
import 'package:mc_api/src/model/token_issued.dart';
import 'package:mc_api/src/model/token_request.dart';
import 'package:mc_api/src/model/unblock_name.dart';
import 'package:mc_api/src/model/web_session_code.dart';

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
        case 'Analyzer':
          return Analyzer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyzerCreate':
          return AnalyzerCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyzerDefault':
          return AnalyzerDefault.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyzerEnvelope':
          return AnalyzerEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyzerList':
          return AnalyzerList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyzerUpdate':
          return AnalyzerUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuthSettings':
          return AuthSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuthSettingsUpdate':
          return AuthSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BlockName':
          return BlockName.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BlockedContact':
          return BlockedContact.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BlockedName':
          return BlockedName.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Blocklist':
          return Blocklist.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Cancelled':
          return Cancelled.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Capability':
          return Capability.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CapabilityList':
          return CapabilityList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Channel':
          return Channel.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChannelCreate':
          return ChannelCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChannelDeleted':
          return ChannelDeleted.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChannelEnvelope':
          return ChannelEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChannelList':
          return ChannelList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChannelShare':
          return ChannelShare.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChannelUpdate':
          return ChannelUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChatSettings':
          return ChatSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChatSettingsEnvelope':
          return ChatSettingsEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChatSettingsUpdate':
          return ChatSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupContact':
          return CleanupContact.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupContactNewer':
          return CleanupContactNewer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupFilters':
          return CleanupFilters.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupKeptBack':
          return CleanupKeptBack.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupKeptBackReasons':
          return CleanupKeptBackReasons.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupPreview':
          return CleanupPreview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupPreviewRequest':
          return CleanupPreviewRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupRequest':
          return CleanupRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupSettings':
          return CleanupSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupSettingsEnvelope':
          return CleanupSettingsEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CleanupSettingsUpdate':
          return CleanupSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Contact':
          return Contact.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactAutoAdd':
          return ContactAutoAdd.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactAutoAddTypes':
          return ContactAutoAddTypes.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactCreate':
          return ContactCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactDeleted':
          return ContactDeleted.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactEnvelope':
          return ContactEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactKeys':
          return ContactKeys.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactList':
          return ContactList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactOutcome':
          return ContactOutcome.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactOutcomes':
          return ContactOutcomes.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactPolicy':
          return ContactPolicy.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactPolicyEnvelope':
          return ContactPolicyEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactPolicyUpdate':
          return ContactPolicyUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactPolicyUpdateAutoAdd':
          return ContactPolicyUpdateAutoAdd.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactPolicyUpdateAutoAddTypes':
          return ContactPolicyUpdateAutoAddTypes.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactUpdate':
          return ContactUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ContactUri':
          return ContactUri.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Conversation':
          return Conversation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationEnvelope':
          return ConversationEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationList':
          return ConversationList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationRoom':
          return ConversationRoom.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DatabaseCounts':
          return DatabaseCounts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DefaultRegion':
          return DefaultRegion.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeletedCount':
          return DeletedCount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Delivery':
          return Delivery.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DemoDeviceIssued':
          return DemoDeviceIssued.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DemoDeviceRequest':
          return DemoDeviceRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Device':
          return Device.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceEnvelope':
          return DeviceEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceList':
          return DeviceList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DevicePath':
          return DevicePath.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceUpdate':
          return DeviceUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Echo':
          return Echo.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EchoList':
          return EchoList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Ended':
          return Ended.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Error':
          return Error.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ErrorError':
          return ErrorError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Me':
          return Me.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Message':
          return Message.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageAuthor':
          return MessageAuthor.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageEnvelope':
          return MessageEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageList':
          return MessageList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessagePage':
          return MessagePage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationPage':
          return NotificationPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfile':
          return NotificationProfile.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfileDeleted':
          return NotificationProfileDeleted.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfileEnvelope':
          return NotificationProfileEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfileList':
          return NotificationProfileList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfileRulesInner':
          return NotificationProfileRulesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfileWrite':
          return NotificationProfileWrite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationProfileWriteRulesInner':
          return NotificationProfileWriteRulesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotifyFrame':
          return NotifyFrame.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotifyFrameProfile':
          return NotifyFrameProfile.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotifySettings':
          return NotifySettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotifySettingsSettings':
          return NotifySettingsSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotifySettingsUpdate':
          return NotifySettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Observer':
          return Observer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverBroker':
          return ObserverBroker.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverBrokerCreate':
          return ObserverBrokerCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverBrokerEnvelope':
          return ObserverBrokerEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverBrokerList':
          return ObserverBrokerList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverBrokerUpdate':
          return ObserverBrokerUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverLive':
          return ObserverLive.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverPreset':
          return ObserverPreset.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverSettings':
          return ObserverSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverSettingsEnvelope':
          return ObserverSettingsEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverSettingsUpdate':
          return ObserverSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ObserverStatus':
          return ObserverStatus.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Operation':
          return Operation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationEnvelope':
          return OperationEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationList':
          return OperationList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationProgress':
          return OperationProgress.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationProgressInfo':
          return OperationProgressInfo.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationRequest':
          return OperationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationResultEnvelope':
          return OperationResultEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OperationWithResult':
          return OperationWithResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PairRequest':
          return PairRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PairingCodeIssued':
          return PairingCodeIssued.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PairingCodeRequest':
          return PairingCodeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PairingState':
          return PairingState.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PairingStatus':
          return PairingStatus.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasswordChange':
          return PasswordChange.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasswordChanged':
          return PasswordChanged.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingContact':
          return PendingContact.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingList':
          return PendingList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Radio':
          return Radio.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioEnvelope':
          return RadioEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioFirmware':
          return RadioFirmware.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioLimits':
          return RadioLimits.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioStats':
          return RadioStats.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioStatsEnvelope':
          return RadioStatsEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioStatsPackets':
          return RadioStatsPackets.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioStatsRadio':
          return RadioStatsRadio.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioStatsStorage':
          return RadioStatsStorage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RadioTelemetry':
          return RadioTelemetry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReadRequest':
          return ReadRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Region':
          return Region.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegionCreate':
          return RegionCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegionEnvelope':
          return RegionEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegionList':
          return RegionList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegionResult':
          return RegionResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Repeater':
          return Repeater.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterActionParams':
          return RepeaterActionParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterActionResult':
          return RepeaterActionResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterCliParams':
          return RepeaterCliParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterCliResult':
          return RepeaterCliResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterClockResult':
          return RepeaterClockResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterCreate':
          return RepeaterCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterDeleted':
          return RepeaterDeleted.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterEnvelope':
          return RepeaterEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterList':
          return RepeaterList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterLoginParams':
          return RepeaterLoginParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterLoginResult':
          return RepeaterLoginResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterLogoutResult':
          return RepeaterLogoutResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterNeighbour':
          return RepeaterNeighbour.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterNeighbourRemoveParams':
          return RepeaterNeighbourRemoveParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterNeighbourRemoveResult':
          return RepeaterNeighbourRemoveResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterNeighboursResult':
          return RepeaterNeighboursResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterOwnerInfoResult':
          return RepeaterOwnerInfoResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterRegion':
          return RepeaterRegion.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterRegionEditParams':
          return RepeaterRegionEditParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterRegionEditResult':
          return RepeaterRegionEditResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterRegionsAnonymousResult':
          return RepeaterRegionsAnonymousResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterRegionsResult':
          return RepeaterRegionsResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSession':
          return RepeaterSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSessionInfo':
          return RepeaterSessionInfo.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSessionList':
          return RepeaterSessionList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSettingRead':
          return RepeaterSettingRead.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSettingWritten':
          return RepeaterSettingWritten.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSettingsReadParams':
          return RepeaterSettingsReadParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSettingsReadResult':
          return RepeaterSettingsReadResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSettingsWriteParams':
          return RepeaterSettingsWriteParams.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterSettingsWriteResult':
          return RepeaterSettingsWriteResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterStatusResult':
          return RepeaterStatusResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterTarget':
          return RepeaterTarget.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterTelemetryResult':
          return RepeaterTelemetryResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RepeaterUpdate':
          return RepeaterUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResendRequest':
          return ResendRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Revoked':
          return Revoked.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Room':
          return Room.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoomEnvelope':
          return RoomEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoomList':
          return RoomList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoomLogin':
          return RoomLogin.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoomSession':
          return RoomSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoomUpdate':
          return RoomUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SavedPath':
          return SavedPath.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SavedPathCreate':
          return SavedPathCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SavedPathEnvelope':
          return SavedPathEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SavedPathList':
          return SavedPathList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SavedPathOrder':
          return SavedPathOrder.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SavedPathUpdate':
          return SavedPathUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SearchPage':
          return SearchPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SearchResult':
          return SearchResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SearchSnippet':
          return SearchSnippet.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendRequest':
          return SendRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServerInfo':
          return ServerInfo.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServerInfoAuth':
          return ServerInfoAuth.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Settings':
          return Settings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsChannelResend':
          return SettingsChannelResend.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsContacts':
          return SettingsContacts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsDmRetry':
          return SettingsDmRetry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsEnvelope':
          return SettingsEnvelope.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsUpdate':
          return SettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsUpdateChannelResend':
          return SettingsUpdateChannelResend.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsUpdateContacts':
          return SettingsUpdateContacts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SettingsUpdateDmRetry':
          return SettingsUpdateDmRetry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SyncEvent':
          return SyncEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SyncPage':
          return SyncPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TokenIssued':
          return TokenIssued.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TokenRequest':
          return TokenRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UnblockName':
          return UnblockName.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WebSessionCode':
          return WebSessionCode.fromJson(value as Map<String, dynamic>) as ReturnType;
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