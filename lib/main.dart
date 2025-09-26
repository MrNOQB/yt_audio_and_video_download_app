import 'dart:io';
import 'package:flutter/material.dart ';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Future<PermissionStatus> seeCurrentPermissions() async {
    var currentPermission = await Permission.storage.status;
    return currentPermission;
  }

  void downloadVideo(String videoURL) async {
    var youtube = YoutubeExplode();

    setState(() {
      isLoading = true;
    });

    var video = await youtube.videos.get(videoURL);
    var manifest = await youtube.videos.streamsClient.getManifest(video.id);
    var videoStreamInfo = manifest.videoOnly.withHighestBitrate();
    var extension = videoStreamInfo.container.name;
    final videoFile = File(
      '/storage/emulated/0/Download/$videoTitle.$extension',
    );
    var videoStream = videoFile.openWrite();
    await youtube.videos.streamsClient.get(videoStreamInfo).pipe(videoStream);

    await videoStream.flush();

    await videoStream.close();

    youtube.close();

    setState(() {
      isLoading = false;
    });
  }

  void downloadAudio(String videoURL) async {
    var youtube = YoutubeExplode();

    setState(() {
      isLoading = true;
    });

    var video = await youtube.videos.get(videoURL);
    var manifest = await youtube.videos.streamsClient.getManifest(video.id);
    var audioStreamInfo = manifest.audioOnly.withHighestBitrate();

    var extension = audioStreamInfo.container.name;
    final audioFile = File(
      '/storage/emulated/0/Download/$videoTitle.$extension',
    );
    var audioStream = audioFile.openWrite();

    await youtube.videos.streamsClient.get(audioStreamInfo).pipe(audioStream);

    await audioStream.flush();

    await audioStream.close();

    youtube.close();

    setState(() {
      isLoading = false;
    });
  }

  void requestStoragePermission() {
    Future.microtask(() => FocusScope.of(context).unfocus());

    Permission.storage.request();
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(content: Text("Please give access to device storage.")),
    );
    FocusScope.of(context).unfocus();
    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pop();
      FocusScope.of(context).unfocus();
      openAppSettings();
    });
  }

  Future<String> loadVideoCredentials() async {
    setState(() {
      isLoading = true;
    });
    var youtube = YoutubeExplode();
    var url = urlController.text.trim();

    try {
      var video = await youtube.videos.get(url);
      var manifest = await youtube.videos.streamsClient.getManifest(video.id);
      var streamInfo = manifest.videoOnly.withHighestBitrate();

      setState(() {
        videoTitle = video.title;
        videoDuration =
            video.duration?.toString().split(".").first ?? "Unknown";
        videoQuality = streamInfo.qualityLabel;
        videoSize = "${streamInfo.size.totalMegaBytes.toStringAsFixed(2)}MB";
        thumbnailUrl = video.thumbnails.highResUrl;
        videoLoaded = true;
      });

      youtube.close();
      setState(() {
        isLoading = false;
      });

      return url;
    } catch (error) {
      setState(() {
        isLoading = false;
        videoTitle = "$error";
        videoDuration = null;
        videoQuality = null;
        videoSize = null;
        thumbnailUrl = null;
        videoLoaded = false;
      });

      return "";
    }
  }

  bool isLoading = false;
  bool videoLoaded = false;
  String? videoTitle;
  String? videoDuration;
  String? videoQuality;
  String? videoSize;
  String? thumbnailUrl;

  var videoURL;

  TextEditingController urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    urlController = TextEditingController();
  }

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Download YT Audio & Video"),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              SizedBox(
                width: 320,
                height: 180,
                child: thumbnailUrl != null
                    ? Image.network(thumbnailUrl!, fit: BoxFit.cover)
                    : Card(color: Colors.blue),
              ),
              SizedBox(
                width: 320,
                height: 156,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                        "Title: ${videoTitle ?? ""}",
                      ),
                      Text(
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                        "Duration: ${videoDuration ?? ""}",
                      ),
                      Text(
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                        "Max Quailty: ${videoQuality ?? ""}",
                      ),
                      Text(
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                        "Size: ${videoSize ?? ""}",
                      ),

                      if (isLoading)
                        Center(
                          child: CircularProgressIndicator(color: Colors.black),
                        ),
                    ],
                  ),
                ),
              ),

              SizedBox(
                width: 350,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Enter URL",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  controller: urlController,
                  maxLines: 1,
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  elevation: 8.0,
                  shadowColor: Colors.black,
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(3),
                  ),
                ),
                onPressed: () async {
                  videoURL = await loadVideoCredentials();
                },
                child: Text("Load URL"),
              ),
              videoLoaded == false
                  ? SizedBox()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            elevation: 8.0,
                            shadowColor: Colors.black,
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(3),
                            ),
                          ),
                          onPressed: () async {
                            if (await seeCurrentPermissions().isDenied) {
                              Permission.storage.request();
                            } else if (await seeCurrentPermissions()
                                .isPermanentlyDenied) {
                              requestStoragePermission();
                            } else if (await seeCurrentPermissions()
                                .isGranted) {
                              //downloading video function will be here!!
                              downloadVideo(videoURL);
                            }
                          },
                          child: Text(
                            style: TextStyle(fontSize: 10),
                            "Download Video Only",
                          ),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            elevation: 8.0,
                            shadowColor: Colors.black,
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(3),
                            ),
                          ),
                          onPressed: () async {
                            if (await seeCurrentPermissions().isDenied) {
                              Permission.storage.request();
                            } else if (await seeCurrentPermissions()
                                .isPermanentlyDenied) {
                              requestStoragePermission();
                            } else if (await seeCurrentPermissions()
                                .isGranted) {
                              downloadAudio(videoURL);
                              // downloading audio function will be here!!
                            }
                          },
                          child: Text(
                            style: TextStyle(fontSize: 10),
                            "Download Audio Only",
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
