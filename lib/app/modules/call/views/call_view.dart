import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/call_controller.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

class CallView extends GetView<CallController> {
  const CallView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agora Call'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // রিমোট ইউজার ভিডিও ডিসপ্লে
            _renderRemoteVideo(),
            // লোকাল ইউজার ভিডিও ডিসপ্লে
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                width: 120,
                height: 180,
                margin: const EdgeInsets.only(bottom: 80, right: 20),
                child: _renderLocalPreview(),
              ),
            ),
            // কন্ট্রোল বাটন
            _renderControlButtons(),
          ],
        ),
      ),
      floatingActionButton: Obx(() {
        // যোগদান বাটন শুধুমাত্র দেখাবে যখন ইউজার চ্যানেলে যোগ দেয়নি
        if (!controller.isJoined.value) {
          return FloatingActionButton(
            onPressed: controller.joinChannel,
            child: const Icon(Icons.call),
          );
        }
        return Container();
      }),
    );
  }

  // রিমোট ইউজার ভিডিও
  Widget _renderRemoteVideo() {
    return Obx(() {
      if (controller.remoteUids.isEmpty) {
        return const Center(
          child: Text('অন্য ইউজারের জন্য অপেক্ষা করছি...'),
        );
      }
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: controller.agoraEngine!,
          canvas: VideoCanvas(uid: controller.remoteUids.first),
          connection: RtcConnection(channelId: controller.channelName),
        ),
      );
    });
  }

  // লোকাল ইউজার ভিডিও প্রিভিউ
  Widget _renderLocalPreview() {
    return Obx(() {
      if (!controller.isLocalVideoEnabled.value) {
        return Container(
          color: Colors.black,
          child: const Center(
            child: Text('ক্যামেরা বন্ধ', style: TextStyle(color: Colors.white)),
          ),
        );
      }
      return AgoraVideoView(
        controller: VideoViewController(
          rtcEngine: controller.agoraEngine!,
          canvas: const VideoCanvas(uid: 0),
        ),
      );
    });
  }

  // কন্ট্রোল বাটন
  Widget _renderControlButtons() {
    return Obx(() {
      // শুধুমাত্র দেখাবে যখন ইউজার চ্যানেলে যোগদান করেছে
      if (!controller.isJoined.value) {
        return Container();
      }

      return Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ভিডিও টগল বাটন
              CircleAvatar(
                radius: 25,
                child: IconButton(
                  icon: Icon(controller.isLocalVideoEnabled.value
                      ? Icons.videocam
                      : Icons.videocam_off),
                  onPressed: controller.toggleLocalVideo,
                ),
              ),
              const SizedBox(width: 20),
              // কল শেষ বাটন
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.red,
                child: IconButton(
                  icon: const Icon(Icons.call_end, color: Colors.white),
                  onPressed: () {
                    controller.leaveChannel();
                    Get.back();
                  },
                ),
              ),
              const SizedBox(width: 20),
              // অডিও টগল বাটন
              CircleAvatar(
                radius: 25,
                child: IconButton(
                  icon: Icon(controller.isLocalAudioEnabled.value
                      ? Icons.mic
                      : Icons.mic_off),
                  onPressed: controller.toggleLocalAudio,
                ),
              ),
              const SizedBox(width: 20),
              // ক্যামেরা স্যুইচ বাটন
              CircleAvatar(
                radius: 25,
                child: IconButton(
                  icon: const Icon(Icons.cameraswitch),
                  onPressed: controller.switchCamera,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}