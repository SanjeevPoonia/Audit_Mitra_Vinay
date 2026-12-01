import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:qaudit_tata_flutter/network/api_dialog.dart';
import 'package:qaudit_tata_flutter/network/api_helper.dart';
import 'package:qaudit_tata_flutter/network/loader.dart';
import 'package:qaudit_tata_flutter/utils/app_modal.dart';
import 'package:qaudit_tata_flutter/utils/app_theme.dart';
import 'package:qaudit_tata_flutter/view/image_view_screen.dart';
import 'package:toast/toast.dart';

class ViewArtifactScreen extends StatefulWidget {
  final String sheetID;
  final String paramID;
  final String subParamID;
  final String tempAuditID;

  const ViewArtifactScreen(
      this.sheetID,
      this.paramID,
      this.subParamID,
      this.tempAuditID, {
        super.key,
      });

  @override
  State<ViewArtifactScreen> createState() =>
      _ViewArtifactScreenState();
}

class _ViewArtifactScreenState
    extends State<ViewArtifactScreen> {

  List<dynamic> artifactList = [];

  bool isLoading = false;

  // --------------------------------------------------
  // AUDIO PLAYER
  // --------------------------------------------------

  final AudioPlayer _audioPlayer = AudioPlayer();

  int? playingIndex;

  Duration audioDuration = Duration.zero;
  Duration audioPosition = Duration.zero;

  @override
  void initState() {
    super.initState();

    _initializeAudioListeners();

    if (widget.tempAuditID.isNotEmpty) {
      fetchArtifacts();
    } else {
      fetchLocalData();
    }
  }

  // --------------------------------------------------
  // AUDIO LISTENERS
  // --------------------------------------------------

  void _initializeAudioListeners() {

    _audioPlayer.durationStream.listen((duration) {

      if (!mounted) {
        return;
      }

      setState(() {
        audioDuration =
            duration ?? Duration.zero;
      });

    });

    _audioPlayer.positionStream.listen((position) {

      if (!mounted) {
        return;
      }

      setState(() {
        audioPosition = position;
      });

    });

    _audioPlayer.playerStateStream.listen((state) {

      if (!mounted) {
        return;
      }

      if (state.processingState ==
          ProcessingState.completed) {

        setState(() {
          playingIndex = null;
          audioPosition = Duration.zero;
        });
      }

    });
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {

    ToastContext().init(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),

        body: Column(
          children: [

            // --------------------------------------------------
            // HEADER
            // --------------------------------------------------

            _buildHeader(),

            const SizedBox(height: 8),

            // --------------------------------------------------
            // CONTENT
            // --------------------------------------------------

            Expanded(
              child: isLoading
                  ? Center(
                child: Loader(),
              )
                  : artifactList.isEmpty
                  ? _buildEmptyState()
                  : _buildArtifactList(),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),

      decoration: const BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [

          InkWell(
            borderRadius: BorderRadius.circular(30),

            onTap: () {
              Navigator.pop(context);
            },

            child: Container(
              height: 40,
              width: 40,

              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.black87,
              ),
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Text(
              "View Artifacts",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),

            decoration: BoxDecoration(
              color: AppTheme.themeColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Text(
              "${artifactList.length}",
              style: TextStyle(
                color: AppTheme.themeColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState() {

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            Container(
              height: 80,
              width: 80,

              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),

              child: Icon(
                Icons.perm_media_outlined,
                size: 40,
                color: Colors.grey.shade500,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              "No Artifacts Found",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              "No image or audio artifact has been uploaded for this question.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ARTIFACT LIST
  // --------------------------------------------------

  Widget _buildArtifactList() {

    return GridView.builder(

      padding: const EdgeInsets.fromLTRB(
        12,
        8,
        12,
        20,
      ),

      itemCount: artifactList.length,

      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(

        crossAxisCount: 2,

        crossAxisSpacing: 10,

        mainAxisSpacing: 10,

        mainAxisExtent: 245,
      ),

      itemBuilder: (
          BuildContext context,
          int index,
          ) {

        final artifact =
        artifactList[index];

        if (_isAudioArtifact(artifact)) {

          return _buildAudioCard(
            artifact,
            index,
          );
        }

        return _buildImageCard(
          artifact,
          index,
        );
      },
    );
  }

  // --------------------------------------------------
  // CHECK AUDIO
  // --------------------------------------------------

  bool _isAudioArtifact(
      Map<String, dynamic> artifact) {

    final fileType =
    artifact["fileType"]?.toString()
        .toLowerCase();

    if (fileType == "audio") {
      return true;
    }

    final file =
        artifact["file"]?.toString() ??
            artifact["filePath"]?.toString() ??
            artifact["imagePath"]?.toString() ??
            "";

    final extension =
    file.split("?").first
        .split(".")
        .last
        .toLowerCase();

    const audioExtensions = [
      "mp3",
      "wav",
      "m4a",
      "aac",
      "ogg",
      "flac",
      "amr",
    ];

    return audioExtensions.contains(
      extension,
    );
  }

  // --------------------------------------------------
  // GET FILE PATH
  // --------------------------------------------------

  String _getArtifactPath(
      Map<String, dynamic> artifact) {

    if (widget.tempAuditID.isNotEmpty) {

      return artifact["file"]
          ?.toString() ??
          "";
    }

    return artifact["filePath"]
        ?.toString() ??
        artifact["imagePath"]
            ?.toString() ??
        "";
  }

  // --------------------------------------------------
  // IMAGE CARD
  // --------------------------------------------------

  Widget _buildImageCard(
      Map<String, dynamic> artifact,
      int index) {

    final path =
    _getArtifactPath(artifact);

    final isNetwork =
        widget.tempAuditID.isNotEmpty;

    return GestureDetector(

      onTap: () {

        if (path.isEmpty) {
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ImageView(
              path,
              widget.tempAuditID,
            ),
          ),
        );
      },

      child: Card(

        elevation: 2,

        margin: EdgeInsets.zero,

        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(14),
        ),

        clipBehavior:
        Clip.antiAlias,

        child: Stack(
          children: [

            Positioned.fill(
              child: isNetwork
                  ? Image.network(
                path,
                fit: BoxFit.cover,

                errorBuilder:
                    (
                    context,
                    error,
                    stackTrace,
                    ) {

                  return _buildFileError(
                    Icons.broken_image_outlined,
                  );
                },
              )
                  : Image.file(
                File(path),
                fit: BoxFit.cover,

                errorBuilder:
                    (
                    context,
                    error,
                    stackTrace,
                    ) {

                  return _buildFileError(
                    Icons.broken_image_outlined,
                  );
                },
              ),
            ),

            // Bottom overlay
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,

              child: Container(
                padding:
                const EdgeInsets.all(10),

                decoration:
                const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black87,
                    ],
                  ),
                ),

                child: Row(
                  children: [

                    const Icon(
                      Icons.image_outlined,
                      color: Colors.white,
                      size: 18,
                    ),

                    const SizedBox(width: 6),

                    const Expanded(
                      child: Text(
                        "Image",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight:
                          FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    /*if (widget.tempAuditID
                        .isNotEmpty)
                      InkWell(
                        onTap: () {
                          _confirmDelete(
                            artifact,
                            index,
                          );
                        },

                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),*/
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // AUDIO CARD
  // --------------------------------------------------

  Widget _buildAudioCard(
      Map<String, dynamic> artifact,
      int index) {

    final bool isPlaying = playingIndex == index;

    final String path = _getArtifactPath(artifact);

    final String fileName = _getFileName(artifact);

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),

      child: Padding(
        padding: const EdgeInsets.all(10),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // --------------------------------------------------
            // AUDIO PREVIEW
            // --------------------------------------------------

            SizedBox(
              height: 105,
              width: double.infinity,

              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.themeColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [

                    InkWell(
                      borderRadius: BorderRadius.circular(40),

                      onTap: () {
                        _playAudio(
                          path,
                          index,
                        );
                      },

                      child: Container(
                        height: 54,
                        width: 54,

                        decoration: BoxDecoration(
                          color: AppTheme.themeColor,
                          shape: BoxShape.circle,
                        ),

                        child: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,

                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      isPlaying
                          ? "Playing..."
                          : "Audio Artifact",

                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // --------------------------------------------------
            // FILE NAME
            // --------------------------------------------------

            Text(
              fileName,

              maxLines: 1,

              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 4),

            // --------------------------------------------------
            // PROGRESS
            // --------------------------------------------------

            if (isPlaying) ...[

              SizedBox(
                height: 18,

                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,

                    thumbShape:
                    const RoundSliderThumbShape(
                      enabledThumbRadius: 4,
                    ),

                    overlayShape:
                    const RoundSliderOverlayShape(
                      overlayRadius: 8,
                    ),
                  ),

                  child: Slider(
                    min: 0,

                    max: audioDuration.inMilliseconds
                        .toDouble() >
                        0
                        ? audioDuration.inMilliseconds
                        .toDouble()
                        : 1,

                    value: audioPosition
                        .inMilliseconds
                        .toDouble()
                        .clamp(
                      0,
                      audioDuration.inMilliseconds
                          .toDouble() >
                          0
                          ? audioDuration
                          .inMilliseconds
                          .toDouble()
                          : 1,
                    ),

                    onChanged: (value) {

                      _audioPlayer.seek(
                        Duration(
                          milliseconds:
                          value.toInt(),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 2),
            ],

            // --------------------------------------------------
            // BOTTOM ROW
            // --------------------------------------------------

            SizedBox(
              height: 32,

              child: Row(
                children: [

                  Expanded(
                    child: Text(
                      isPlaying
                          ? _formatDuration(
                        audioPosition,
                      )
                          : "Tap to play",

                      maxLines: 1,

                      overflow:
                      TextOverflow.ellipsis,

                      style: TextStyle(
                        fontSize: 10,
                        color:
                        Colors.grey.shade600,
                      ),
                    ),
                  ),

                  InkWell(
                    borderRadius:
                    BorderRadius.circular(20),

                    onTap: () {
                      _playAudio(
                        path,
                        index,
                      );
                    },

                    child: Container(
                      height: 30,
                      width: 30,

                      decoration: BoxDecoration(
                        color:
                        AppTheme.themeColor,
                        shape:
                        BoxShape.circle,
                      ),

                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,

                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),

                  if (widget.tempAuditID.isNotEmpty) ...[

                    const SizedBox(width: 5),

                    /*InkWell(
                      borderRadius:
                      BorderRadius.circular(20),

                      onTap: () {
                        _confirmDelete(
                          artifact,
                          index,
                        );
                      },

                      child: const SizedBox(
                        height: 30,
                        width: 30,

                        child: Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                      ),
                    ),*/
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PLAY AUDIO
  // --------------------------------------------------

  Future<void> _playAudio(
      String path,
      int index) async {

    if (path.isEmpty) {

      Toast.show(
        "Audio file not found",
        duration:
        Toast.lengthLong,
        gravity:
        Toast.bottom,
        backgroundColor:
        Colors.red,
      );

      return;
    }

    try {

      // Same audio tapped
      if (playingIndex == index) {

        if (_audioPlayer.playing) {

          await _audioPlayer.pause();

        } else {

          await _audioPlayer.play();
        }

        setState(() {});

        return;
      }

      // Stop previous audio
      await _audioPlayer.stop();

      setState(() {

        playingIndex = index;

        audioPosition =
            Duration.zero;

        audioDuration =
            Duration.zero;
      });

      // Local or Network
      if (path.startsWith("http://") ||
          path.startsWith("https://")) {

        await _audioPlayer.setUrl(
          path,
        );

      } else {

        await _audioPlayer.setFilePath(
          path,
        );
      }

      await _audioPlayer.play();

    } catch (e) {

      log(
        "Audio playback error: $e",
      );

      if (!mounted) {
        return;
      }

      setState(() {
        playingIndex = null;
      });

      Toast.show(
        "Unable to play audio",
        duration:
        Toast.lengthLong,
        gravity:
        Toast.bottom,
        backgroundColor:
        Colors.red,
      );
    }
  }

  // --------------------------------------------------
  // FILE NAME
  // --------------------------------------------------

  String _getFileName(
      Map<String, dynamic> artifact) {

    final name =
    artifact["fileName"]
        ?.toString();

    if (name != null &&
        name.isNotEmpty) {
      return name;
    }

    final path =
    _getArtifactPath(artifact);

    if (path.isEmpty) {
      return "Audio";
    }

    return path
        .split("/")
        .last
        .split("?")
        .first;
  }

  // --------------------------------------------------
  // FILE ERROR
  // --------------------------------------------------

  Widget _buildFileError(
      IconData icon) {

    return Container(
      color: Colors.grey.shade200,

      child: Center(
        child: Icon(
          icon,
          size: 40,
          color: Colors.grey,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // DELETE CONFIRMATION
  // --------------------------------------------------

  Future<void> _confirmDelete(
      Map<String, dynamic> artifact,
      int index) async {

    final result =
    await showDialog<bool>(
      context: context,

      builder: (context) {

        return AlertDialog(
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(16),
          ),

          title: const Text(
            "Delete Artifact?",
            style: TextStyle(
              fontWeight:
              FontWeight.w700,
            ),
          ),

          content: const Text(
            "Are you sure you want to remove this artifact?",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },

              child: const Text(
                "Cancel",
              ),
            ),

            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                Colors.red,
              ),

              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },

              child: const Text(
                "Delete",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    // Only server artifacts have an API ID
    final id =
    artifact["id"]?.toString();

    if (id == null || id.isEmpty) {

      setState(() {
        artifactList.removeAt(index);
      });

      return;
    }

    await deleteArtifacts(
      id,
      index,
    );
  }

  // --------------------------------------------------
  // FETCH SERVER ARTIFACTS
  // --------------------------------------------------

  Future<void> fetchArtifacts() async {

    if (!mounted) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      final requestModel = {

        "sheet_id":
        widget.sheetID,

        "parameter_id":
        widget.paramID,

        "sub_parameter_id":
        widget.subParamID,

        "audit_id":
        widget.tempAuditID,
      };

      log(
        "Artifacts Request: $requestModel",
      );

      ApiBaseHelper helper =
      ApiBaseHelper();

      final response =
      await helper.postAPIWithHeader(
        'artifactsList',
        requestModel,
        context,
      );

      final responseJSON =
      json.decode(response.body);

      log(
        "Artifacts Response: "
            "$responseJSON",
      );

      final data =
      responseJSON["data"];

      if (data is List) {

        artifactList =
        List<dynamic>.from(data);

      } else {

        artifactList = [];
      }

    } catch (e) {

      log(
        "Fetch artifacts error: $e",
      );

      artifactList = [];

      Toast.show(
        "Unable to load artifacts",
        duration:
        Toast.lengthLong,
        gravity:
        Toast.bottom,
        backgroundColor:
        Colors.red,
      );

    } finally {

      if (mounted) {

        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // DELETE SERVER ARTIFACT
  // --------------------------------------------------

  Future<void> deleteArtifacts(
      String id,
      int pos) async {

    APIDialog.showAlertDialog(
      context,
      "Removing...",
    );

    try {

      final requestModel = {
        "artifact_id": id,
      };

      log(
        "Delete Artifact: $requestModel",
      );

      ApiBaseHelper helper =
      ApiBaseHelper();

      final response =
      await helper.postAPIWithHeader(
        'deleteArtifact',
        requestModel,
        context,
      );

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      final responseJSON =
      json.decode(response.body);

      if (responseJSON['status'] == 200) {

        if (playingIndex == pos) {
          await _audioPlayer.stop();

          playingIndex = null;
        }

        Toast.show(
          responseJSON['message']
              ?.toString() ??
              "Artifact deleted",
          duration:
          Toast.lengthLong,
          gravity:
          Toast.bottom,
          backgroundColor:
          Colors.green,
        );

        if (pos >= 0 &&
            pos < artifactList.length) {

          setState(() {
            artifactList.removeAt(pos);
          });
        }

      } else {

        Toast.show(
          responseJSON['message']
              ?.toString() ??
              "Unable to delete artifact",
          duration:
          Toast.lengthLong,
          gravity:
          Toast.bottom,
          backgroundColor:
          Colors.red,
        );
      }

    } catch (e) {

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      log(
        "Delete artifact error: $e",
      );

      Toast.show(
        "Unable to delete artifact",
        duration:
        Toast.lengthLong,
        gravity:
        Toast.bottom,
        backgroundColor:
        Colors.red,
      );
    }
  }

  // --------------------------------------------------
  // LOCAL ARTIFACTS
  // --------------------------------------------------

  void fetchLocalData() {

    final imageData =
        AppModel.rebuttalData;

    artifactList = [];

    for (final item in imageData) {

      if (item["sheet_id"]?.toString() ==
          widget.sheetID &&
          item["parameter_id"]?.toString() ==
              widget.paramID &&
          item["sub_parameter_id"]?.toString() ==
              widget.subParamID) {

        artifactList.add(item);
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  // --------------------------------------------------
  // FORMAT DURATION
  // --------------------------------------------------

  String _formatDuration(
      Duration duration) {

    final minutes =
    duration.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    final seconds =
    duration.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    return "$minutes:$seconds";
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {

    _audioPlayer.dispose();

    super.dispose();
  }
}


/*


import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qaudit_tata_flutter/network/api_dialog.dart';
import 'package:qaudit_tata_flutter/network/api_helper.dart';
import 'package:qaudit_tata_flutter/network/constants.dart';
import 'package:qaudit_tata_flutter/network/loader.dart';
import 'package:qaudit_tata_flutter/utils/app_modal.dart';
import 'package:qaudit_tata_flutter/utils/app_theme.dart';
import 'package:qaudit_tata_flutter/view/image_view_screen.dart';
import 'package:qaudit_tata_flutter/view/upload_artifact_screen.dart';
import 'package:toast/toast.dart';

class ViewArtifactScreen extends StatefulWidget
{
  final String sheetID,paramID,subParamID,tempAuditID;
  ViewArtifactScreen(this.sheetID,this.paramID,this.subParamID,this.tempAuditID);
  ArtifactState createState()=>ArtifactState();
}

class ArtifactState extends State<ViewArtifactScreen>
{
  List<dynamic> imageList=[];
  bool isLoading=false;


  @override
  Widget build(BuildContext context) {
    ToastContext().init(context);
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [

            Card(
              elevation: 4,
              margin: EdgeInsets.only(bottom: 10),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20))),
              child: Container(
                height: 69,
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Icon(Icons.keyboard_backspace_rounded,
                            color: Colors.black)),
                    Text("View Artifact",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        )),
                    Container()
                  ],
                ),
              ),
            ),

            SizedBox(height: 12),
            Expanded(child:

            isLoading?
            Center(
                child:Loader()
            ):

            imageList.length==0?

            Center(
              child: Text("No Artifacts found!"),
            ):

            GridView.builder(
              padding: const EdgeInsets.only(left: 12, right: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5,
                  crossAxisCount: 3,
                  childAspectRatio: (2 / 2)),
              itemCount:imageList.length,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Navigator.push(context,MaterialPageRoute(builder: (context)=>ImageView(widget.tempAuditID!=""?imageList[index]["file"].toString():imageList[index]["imagePath"],widget.tempAuditID)));
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      image:


                      widget.tempAuditID!=""?
                      DecorationImage(
                          fit: BoxFit.cover,
                          image:


                          NetworkImage(
                              imageList[index]["file"].toString()
                          )
                      ):
                      DecorationImage(
                          fit: BoxFit.cover,
                          image:FileImage(File(imageList[index]["imagePath"]))
                      ),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(width: 1, color: Colors.black),
                    ),

                  ),
                );
                // Item rendering
              },
            ),
            )

          ],
        ),
      ),
    );
  }



@override
  void initState() {
    // TODO: implement initState
    super.initState();
    if(widget.tempAuditID!="")
      {
        fetchArtifacts();
      }
    else
    {
      fetchLocalData();
    }

  }




  fetchArtifacts() async {
    setState(() {
      isLoading = true;
    });
    var requestModel = {
      "sheet_id": widget.sheetID,
      "parameter_id": widget.paramID,
      "sub_parameter_id": widget.subParamID,
      "audit_id":widget.tempAuditID
    };
    print(requestModel);
    ApiBaseHelper helper = ApiBaseHelper();
    var response =
    await helper.postAPIWithHeader('artifactsList', requestModel, context);
    setState(() {
      isLoading = false;
    });
    var responseJSON = json.decode(response.body);
    imageList = responseJSON["data"];
    print(responseJSON);
    setState(() {});
  }


  deleteArtifacts(String id,int pos) async {

    APIDialog.showAlertDialog(context, "Removing...");
    var requestModel = {
      "artifact_id": id
    };

    print(requestModel);

    ApiBaseHelper helper = ApiBaseHelper();
    var response =
    await helper.postAPIWithHeader('deleteArtifact', requestModel, context);

    Navigator.pop(context);

    var responseJSON = json.decode(response.body);
    if (responseJSON['status'] == 200) {
      Toast.show(responseJSON['message'],
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.green);

     imageList.removeAt(pos);
     setState(() {

     });
    } else {
      Toast.show(responseJSON['message'],
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.red);
    }

    print(responseJSON);
    setState(() {});
  }
  fetchLocalData(){

    List<dynamic> imageData=AppModel.rebuttalData;

    for(int i=0;i<imageData.length;i++)
      {
        if(imageData[i]["sheet_id"]==widget.sheetID && imageData[i]["parameter_id"]==widget.paramID && imageData[i]["sub_parameter_id"]==widget.subParamID)
          {
            imageList.add(imageData[i]);
          }
      }



  }
}*/
