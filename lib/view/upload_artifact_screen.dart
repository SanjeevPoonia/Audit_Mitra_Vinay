

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qaudit_tata_flutter/network/api_dialog.dart';
import 'package:qaudit_tata_flutter/network/constants.dart';
import 'package:qaudit_tata_flutter/utils/app_modal.dart';
import 'package:qaudit_tata_flutter/utils/app_theme.dart';
import 'package:qaudit_tata_flutter/view/upload_artifact_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toast/toast.dart';

import 'MarkAttendanceScreen.dart';
import 'login_screen.dart';
import 'package:file_picker/file_picker.dart';

class UploadArtifactScreen extends StatefulWidget
{
  final String sheetID,paramID,subParamID,tempAuditID,auditID;
  UploadArtifactScreen(this.sheetID,this.paramID,this.subParamID,this.tempAuditID,this.auditID);
  ArtifactState createState()=>ArtifactState();
}

class ArtifactState extends State<UploadArtifactScreen>
{
  final ImagePicker _imagePicker = ImagePicker();
  List<XFile> imageList=[];
  List<PlatformFile> audioList = [];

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
                    Text("Upload Artifact",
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

            SizedBox(height: 16),
           /* Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [

                  SizedBox(width: 15),


                     Expanded(child: Card(
                            elevation: 2,
                            shadowColor:Colors.grey,
                            //  margin: EdgeInsets.symmetric(horizontal: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            child: Container(
                              height: 48,
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ButtonStyle(
                                    foregroundColor:
                                    MaterialStateProperty.all<Color>(
                                        Colors.white), // background
                                    backgroundColor:
                                    MaterialStateProperty.all<Color>(
                                        Color(0xFF708096)), // fore
                                    shape: MaterialStateProperty.all<
                                        RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(4.0),
                                        ))),
                                onPressed: () async {
                               *//*   final XFile? pickedFile = await _imagePicker.pickImage(
                                      source: ImageSource.camera);
                                  if (pickedFile != null) {
                                    imageList.add(pickedFile);
                                    // Process the picked image, for example, display it or upload it to a server
                                    print('Selected Image Path: ${pickedFile.path}');
                                    setState(() {

                                    });

                                  }*//*

                           final data = await Navigator.push(context, MaterialPageRoute(builder: (context)=>MarkAttendanceScreen()));

                           if(data!=null)
                             {
                               imageList.add(data);
                               // Process the picked image, for example, display it or upload it to a server
                               print('Selected Image Path: ${data.path}');
                               setState(() {

                               });
                             }


                                },
                                child: const Text(
                                  'Select Artifact',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),flex: 1),

                  SizedBox(width: 5),


                  Expanded(
                      child:

                      imageList.length==0?Container():

                      Card(
                        elevation: 2,
                        shadowColor: Colors.grey,
                        // margin: EdgeInsets.symmetric(horizontal: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Container(
                          height: 48,
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ButtonStyle(
                                foregroundColor:
                                MaterialStateProperty.all<
                                    Color>(
                                    Colors.white), // background
                                backgroundColor:
                                MaterialStateProperty
                                    .all<Color>(AppTheme
                                    .themeColor), // fore
                                shape: MaterialStateProperty.all<
                                    RoundedRectangleBorder>(
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(4.0),
                                    ))),
                            onPressed: () {

                              if(widget.auditID=="")
                                {
                                  saveImage();
                                }
                              else
                                {
                                  uploadImage();
                                }








                            },
                            child:  Text(
                              widget.auditID==""?"SAVE":


                              'UPLOAD',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      flex: 1),
                ],
              ),
            ),*/
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [

                  // IMAGE / ARTIFACT
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF708096),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () async {

                          final data = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MarkAttendanceScreen(),
                            ),
                          );

                          if (data != null) {

                            setState(() {
                              imageList.add(data);
                            });

                            print(
                              'Selected Image Path: ${data.path}',
                            );
                          }
                        },
                        icon: const Icon(
                          Icons.image_outlined,
                          size: 20,
                        ),
                        label: const Text(
                          "Capture Image",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // AUDIO
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.blueColor,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: pickAudio,
                        icon: const Icon(
                          Icons.audiotrack_rounded,
                          size: 20,
                        ),
                        label: const Text(
                          "Select Audio",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10,),

                  //Upload Button
                  Expanded(
                    child: imageList.isEmpty && audioList.isEmpty
                        ? Container()
                        : Card(
                      elevation: 2,
                      shadowColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.themeColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {

                            if (widget.auditID == "") {
                              saveAllArtifacts();
                            } else {
                              uploadAllArtifacts();
                            }

                          },
                          child: Text(
                            widget.auditID == ""
                                ? "SAVE"
                                : "UPLOAD",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),

           /* Expanded(child: ListView.builder(
                itemCount: imageList.length,
                itemBuilder: (BuildContext context,int pos)
            {
              return Column(
                children: [
                  Card(
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    elevation: 3,
                    child: Container(
                      child: Column(
                        children: [

                          SizedBox(height: 5),
                          SizedBox(
                              child: Image.file(File(imageList[pos].path.toString())),height: 200),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                            child: Row(
                              children: [

                                Expanded(child:  Text(imageList[pos].path.split('/').last,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.black,
                                    ))),

                                SizedBox(width: 5),

                                GestureDetector(
                                  onTap: (){
                                    imageList.removeAt(pos);
                                    setState(() {

                                    });
                                  },
                                  child: Text("Remove",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red,
                                      )),
                                )



                              ],
                            ),
                          ),















                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 10),
                ],
              );
            }


            ))*/
            Expanded(
              child: ListView(
                children: [

                  // IMAGE LIST
                  ...List.generate(
                    imageList.length,
                        (pos) {
                      return buildImageItem(pos);
                    },
                  ),

                  // AUDIO LIST
                  ...List.generate(
                    audioList.length,
                        (pos) {
                      return buildAudioItem(pos);
                    },
                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
  Widget buildAudioItem(int pos) {

    final audio = audioList[pos];

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [

            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color: AppTheme.themeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.audiotrack_rounded,
                color: AppTheme.themeColor,
                size: 25,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  Text(
                    audio.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    formatFileSize(audio.size),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            IconButton(
              onPressed: () {

                setState(() {
                  audioList.removeAt(pos);
                });

              },
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
  String formatFileSize(int bytes) {

    if (bytes <= 0) {
      return "0 KB";
    }

    if (bytes < 1024) {
      return "$bytes B";
    }

    if (bytes < 1024 * 1024) {
      return "${(bytes / 1024).toStringAsFixed(1)} KB";
    }

    return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }
  Widget buildImageItem(int pos) {

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      elevation: 3,
      child: Column(
        children: [

          const SizedBox(height: 5),

          SizedBox(
            height: 200,
            width: double.infinity,
            child: Image.file(
              File(imageList[pos].path),
              fit: BoxFit.cover,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            child: Row(
              children: [

                Expanded(
                  child: Text(
                    imageList[pos]
                        .path
                        .split('/')
                        .last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ),

                TextButton(
                  onPressed: () {

                    setState(() {
                      imageList.removeAt(pos);
                    });

                  },
                  child: const Text(
                    "Remove",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Future<void> pickAudio() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'mp3',
          'wav',
          'm4a',
          'aac',
          'ogg',
          'flac',
          'amr',
        ],
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      setState(() {
        audioList.addAll(
          result.files.where(
                (file) => file.path != null,
          ),
        );
      });

    } catch (e) {

      log("Audio picker error: $e");

      Toast.show(
        "Unable to select audio",
        duration: Toast.lengthLong,
        gravity: Toast.bottom,
        backgroundColor: Colors.red,
      );
    }
  }
  Future<void> _openImagePicker(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            bottom: 29.0,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0), // Set the corner radius here
              color: Colors.white, // Example color for the container
            ),
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: Icon(Icons.camera),
                  title: Text('Take a picture'),
                  onTap: () async {
                    Navigator.pop(context);
                    final XFile? pickedFile = await _imagePicker.pickImage(
                        source: ImageSource.camera);
                    if (pickedFile != null) {
                      imageList.add(pickedFile);
                      // Process the picked image, for example, display it or upload it to a server
                      print('Selected Image Path: ${pickedFile.path}');
                      setState(() {

                      });
                      Navigator.pop(context);
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo),
                  title: Text('Choose from gallery'),
                  onTap: () async {
                    Navigator.pop(context);
                    final XFile? pickedFile = await _imagePicker.pickImage(
                        source: ImageSource.gallery);
                    if (pickedFile != null) {
                      imageList.add(pickedFile);
                      // Process the picked image, for example, display it or upload it to a server
                      print('Selected Image Path: ${pickedFile.path}');
                      setState(() {

                      });
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        );

      },
    );
  }

  Future<bool> uploadImage() async {

    for (int i = 0; i < imageList.length; i++) {

      try {

        APIDialog.showAlertDialog(
          context,
          'Uploading image ${i + 1}/${imageList.length}...',
        );

        final file = imageList[i];

        FormData formData = FormData.fromMap({

          "sheet_id": widget.sheetID,

          "parameter_id": widget.paramID,

          "sub_parameter_id": widget.subParamID,

          "temp_audit_id": widget.tempAuditID,

          "audit_id": widget.auditID,

          "status": "1",

          "totalFile":
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        });

        Dio dio = Dio();

        dio.options.headers['Content-Type'] =
        'multipart/form-data';

        dio.options.headers['Authorizations'] =
            AppModel.token;

        final response = await dio.post(
          AppConstant.appBaseURL + "storeArtifact",
          data: formData,
        );

        log(
          "Image Upload Response: ${response.data}",
        );

        // Close ONLY upload dialog
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        if (response.data['status'] == 1) {

          // Save local information if required
          final savedData = {

            "sheet_id": widget.sheetID,

            "parameter_id": widget.paramID,

            "sub_parameter_id":
            widget.subParamID,

            "imagePath":
            file.path,
          };

          AppModel.setRebuttalData(
            savedData,
          );

        } else if (
        response.data['message']
            .toString() ==
            "User not found") {

          await _logOut(context);

          return false;

        } else {

          Toast.show(
            response.data['message']
                .toString(),
            duration: Toast.lengthLong,
            gravity: Toast.bottom,
            backgroundColor: Colors.red,
          );

          return false;
        }

      } catch (e) {

        // Close upload dialog
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        log(
          "Image upload error: $e",
        );

        Toast.show(
          "Unable to upload image",
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.red,
        );

        return false;
      }
    }

    return true;
  }
  Future<bool> uploadAudio() async {

    for (int i = 0; i < audioList.length; i++) {

      final audio = audioList[i];

      if (audio.path == null ||
          audio.path!.isEmpty) {
        continue;
      }

      try {

        APIDialog.showAlertDialog(
          context,
          'Uploading audio ${i + 1}/${audioList.length}...',
        );

        FormData formData = FormData.fromMap({

          "sheet_id":
          widget.sheetID,

          "parameter_id":
          widget.paramID,

          "sub_parameter_id":
          widget.subParamID,

          "temp_audit_id":
          widget.tempAuditID,

          "audit_id":
          widget.auditID,

          "status":
          "1",

          "totalFile":
          await MultipartFile.fromFile(
            audio.path!,
            filename: audio.name,
          ),
        });

        Dio dio = Dio();

        dio.options.headers['Content-Type'] =
        'multipart/form-data';

        dio.options.headers['Authorizations'] =
            AppModel.token;

        final response = await dio.post(
          AppConstant.appBaseURL +
              "storeArtifact",
          data: formData,
        );

        log(
          "Audio Upload Response: ${response.data}",
        );

        // Close ONLY upload dialog
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        if (response.data['status'] == 1) {

          Toast.show(
            "Audio uploaded successfully",
            duration: Toast.lengthLong,
            gravity: Toast.bottom,
            backgroundColor: Colors.green,
          );

        } else if (
        response.data['message']
            .toString() ==
            "User not found") {

          await _logOut(context);

          return false;

        } else {

          Toast.show(
            response.data['message']
                .toString(),
            duration: Toast.lengthLong,
            gravity: Toast.bottom,
            backgroundColor: Colors.red,
          );

          return false;
        }

      } catch (e) {

        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        log(
          "Audio upload error: $e",
        );

        Toast.show(
          "Unable to upload audio",
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.red,
        );

        return false;
      }
    }

    return true;
  }
  void saveAudio() {

    for (final audio in audioList) {

      if (audio.path == null) {
        continue;
      }

      final data = {

        "sheet_id":
        widget.sheetID,

        "parameter_id":
        widget.paramID,

        "sub_parameter_id":
        widget.subParamID,

        "filePath":
        audio.path!,

        "fileType":
        "audio",

        "fileName":
        audio.name,
      };

      AppModel.setRebuttalData(data);
    }
  }
  void saveAllArtifacts() {

    saveImage();

    saveAudio();

    Toast.show(
      "Artifacts saved successfully!",
      duration: Toast.lengthLong,
      gravity: Toast.bottom,
      backgroundColor: Colors.green,
    );

    Navigator.pop(context);
  }





  saveImage() async {

    for(int i=0;i<imageList.length;i++)
    {
      var formData = {
        "sheet_id": widget.sheetID,
        "parameter_id": widget.paramID,
        "sub_parameter_id": widget.subParamID,
        "imagePath":imageList[i].path.toString()

      };


      AppModel.setRebuttalData(formData);
      if(i==imageList.length-1)
      {
        Toast.show("Images saved successfully!",
            duration: Toast.lengthLong,
            gravity: Toast.bottom,
            backgroundColor: Colors.green);
        Navigator.pop(context);
      }
    }
  }

  _logOut(BuildContext context) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    Toast.show('Your session has expired, Please login to continue!',
        duration: Toast.lengthLong,
        gravity: Toast.bottom,
        backgroundColor: Colors.blue);

    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
            (Route<dynamic> route) => false);
  }

  Future<void> uploadAllArtifacts() async {

    if (imageList.isEmpty &&
        audioList.isEmpty) {

      Toast.show(
        "Please select at least one image or audio file",
        duration: Toast.lengthLong,
        gravity: Toast.bottom,
        backgroundColor: Colors.red,
      );

      return;
    }

    bool success = true;

    // ---------------------------------------------
    // UPLOAD IMAGES
    // ---------------------------------------------

    if (imageList.isNotEmpty) {

      success = await uploadImage();

      if (!success) {
        return;
      }
    }

    // ---------------------------------------------
    // UPLOAD AUDIO
    // ---------------------------------------------

    if (audioList.isNotEmpty) {

      success = await uploadAudio();

      if (!success) {
        return;
      }
    }

    // ---------------------------------------------
    // EVERYTHING UPLOADED
    // ---------------------------------------------

    if (!mounted) {
      return;
    }

    Toast.show(
      "All artifacts uploaded successfully",
      duration: Toast.lengthLong,
      gravity: Toast.bottom,
      backgroundColor: Colors.green,
    );

    Navigator.pop(context);
  }
}