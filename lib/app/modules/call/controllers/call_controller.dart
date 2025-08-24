import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class CallController extends GetxController {
  // Agora App ID - আপনার Agora ড্যাশবোর্ড থেকে নিবেন
  final String appId = "08e100c41c8d4068b4196005093aeea0";

  // চ্যানেল নাম
  final String channelName = "test_channel";

  // টেম্পোরারি টোকেন (প্রোডাকশনে ডাইনামিক টোকেন ব্যবহার করুন)
  final String tempToken = "007eJxTYJj5auGz9//nSUrPUv4aecbG3ucd/yPlXLZ+7ZrfF67lKjxVYDCwSDU0MEg2MUy2SDExMLNIMjG0NDMwMDWwNE5MTU00KHq4KqMhkJGhO2wpEyMDBIL4PAwlqcUl8ckZiXl5qTkMDADgbSQa";
// ইউজার UID
  int uid = 0; // 0 মানে Agora অটো-অ্যাসাইন করবে

  // RTC ইঞ্জিন ইনস্ট্যান্স
  RtcEngine? agoraEngine;

  // রিমোট ইউজারদের UID লিস্ট
  final remoteUids = <int>[].obs;

  // লোকাল ইউজার ভিডিও enable/disable
  final isLocalVideoEnabled = true.obs;

  // লোকাল ইউজার অডিও enable/disable
  final isLocalAudioEnabled = true.obs;

  // কল স্টেটাস
  final isJoined = false.obs;

  // ইন্সট্যান্স ডিস্ট্রয় করার আগে ক্লিনআপ
  @override
  void onClose() {
    leaveChannel();
    super.onClose();
  }

  // Agora ইঞ্জিন সেটআপ
  Future<void> setupEngine() async {
    // পারমিশন চেক
    await [Permission.microphone, Permission.camera].request();

    // ইঞ্জিন তৈরি
    agoraEngine = createAgoraRtcEngine();
    await agoraEngine!.initialize(RtcEngineContext(appId: appId));

    // ইভেন্ট হ্যান্ডেলার রেজিস্টার
    agoraEngine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          debugPrint("চ্যানেলে যোগদান সফল! UID: ${connection.localUid}");
          isJoined.value = true;
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          debugPrint("রিমোট ইউজার যোগদান করেছে: $remoteUid");
          remoteUids.add(remoteUid);
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          debugPrint("রিমোট ইউজার চ্যানেল ছেড়েছে: $remoteUid");
          remoteUids.remove(remoteUid);
        },
        onLeaveChannel: (RtcConnection connection, RtcStats stats) {
          debugPrint("চ্যানেল ত্যাগ করা হয়েছে");
          remoteUids.clear();
          isJoined.value = false;
        },
      ),
    );

    // ভিডিও enable করুন
    await agoraEngine!.enableVideo();

    // ক্যামেরা প্রিভিউ enable করুন
    await agoraEngine!.startPreview();
  }

  // চ্যানেলে যোগদান
  Future<void> joinChannel() async {
    await setupEngine();

    await agoraEngine!.joinChannel(
      token: tempToken,
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  // চ্যানেল ত্যাগ - PUBLIC মেথড
  Future<void> leaveChannel() async {
    await agoraEngine?.leaveChannel();
    await agoraEngine?.stopPreview();
    remoteUids.clear();
    isJoined.value = false;
  }

  // ইঞ্জিন ডিস্ট্রয়
  Future<void> destroyEngine() async {
    await agoraEngine?.release();
  }

  // ভিডিও টগল
  void toggleLocalVideo() {
    isLocalVideoEnabled.toggle();
    agoraEngine?.enableLocalVideo(isLocalVideoEnabled.value);
  }

  // অডিও টগল
  void toggleLocalAudio() {
    isLocalAudioEnabled.toggle();
    agoraEngine?.enableLocalAudio(isLocalAudioEnabled.value);
  }

  // স위치 ক্যামেরা
  void switchCamera() {
    agoraEngine?.switchCamera();
  }
}