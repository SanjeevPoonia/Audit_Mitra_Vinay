
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:intl/intl.dart';
import 'package:qaudit_tata_flutter/utils/app_theme.dart';
import 'package:qaudit_tata_flutter/view/audit_form_screen.dart';
import 'package:qaudit_tata_flutter/view/audit_newform_screen.dart';
import 'package:qaudit_tata_flutter/view/edit_audit_form_screen.dart';
import 'package:qaudit_tata_flutter/view/tata_module/auditform_sheettype_screen.dart';
import 'package:qaudit_tata_flutter/view/zoom_scaffold.dart' as MEN;

import 'package:provider/provider.dart';
import 'package:toast/toast.dart';

import '../network/Utils.dart';
import '../network/api_dialog.dart';
import '../network/api_helper.dart';
import '../network/loader.dart';
import '../utils/app_modal.dart';
import 'dynamic_survey/dynamic_survey_screen.dart';
import 'dynamic_survey/filled_survey_screen.dart';
import 'menu_screen.dart';

class SavedAuditListScreen extends StatefulWidget
{
  SavedAuditState createState()=>SavedAuditState();
}

class SavedAuditState extends State<SavedAuditListScreen> with TickerProviderStateMixin
{
  int selectedIndex = 0;
  bool isLoading=false;
  List<dynamic> arrSavedAuditList=[];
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
                    Text("Saved Audits",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        )),
                    Container(width: 15)
                  ],
                ),
              ),
            ),
            Expanded(
                child:
                isLoading?

                Center(
                  child: Loader(),
                ):

                arrSavedAuditList.length==0?


                Center(
                  child: Text("No Audits found!"),
                ):

                RefreshIndicator(
                  onRefresh: _pullRefresh,
                  child: ListView.builder(
                      itemCount: arrSavedAuditList.length,
                      padding: EdgeInsets.only(top: 0),
                      /*itemBuilder: (BuildContext context,int pos) {
                        return Column(
                          children: [

                            Card(
                              color: Colors.white,
                              shadowColor: AppTheme.themeColor,
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              elevation: 2,
                              shape:RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(7)
                              ),
                              child: Container(

                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(7)
                                ),
                                padding: EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    arrSavedAuditList[pos]['agency_name']==null?Container():

                                    Row(
                                      children: [
                                        Text(arrSavedAuditList[pos]['agency_name']??"",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.grey,
                                            )),
                                        Spacer(),

                                        // Icon(Icons.edit,color: AppTheme.themeColor)
                                      ],
                                    ),

                                    SizedBox(height: 10),

                                    Row(
                                      children: [

                                        Text("Audit Type:",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                            )),

                                        SizedBox(width: 10),

                                        Text(arrSavedAuditList[pos]['audit_type'],
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            )),

                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    Row(
                                      children: [

                                        Text("Product Name:",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                            )),

                                        SizedBox(width: 10),

                                        Text(arrSavedAuditList[pos]['product'],
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            )),




                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    Row(
                                      children: [

                                        Text("Auditor Name:",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                            )),

                                        SizedBox(width: 10),

                                        Text(
                                            arrSavedAuditList[pos]['auditor_name']==""?"NA":

                                            arrSavedAuditList[pos]['auditor_name'],
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            )),




                                      ],
                                    ),
                                    SizedBox(height: 10),

                                    Row(
                                      children: [

                                        Text("Audit ID:",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                            )),

                                        SizedBox(width: 10),

                                        Text(


                                          "00"+
                                            arrSavedAuditList[pos]['audit_id'].toString(),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            )),




                                      ],
                                    ),
                                    SizedBox(height: 10),


                                    Row(
                                      children: [

                                        Text("Visited Date Time:",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                            )),

                                        SizedBox(width: 10),

                                        Text(parseServerFormatDate(arrSavedAuditList[pos]['audit_date'].toString()),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            )),




                                      ],
                                    ),



                                    SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(child: InkWell(
                                          onTap: () {
                                            //Audit Sheet RBL
                                           // Navigator.push(context,MaterialPageRoute(builder: (context)=>AuditFormScreen(arrSavedAuditList[pos]["qm_sheet_id"].toString(),{},"Collection | Agency",true,arrSavedAuditList[pos]["audit_id"].toString(),"")));

                                            // Audit Sheet Normal
                                            Navigator.push(context,MaterialPageRoute(builder: (context)=>AuditNewFormScreen(arrSavedAuditList[pos]["qm_sheet_id"].toString(),{},"Collection | Agency",true,arrSavedAuditList[pos]["audit_id"].toString(),""))).then((_){getDataFromServer();});
                                            // Sheet type for Tata
                                            // Navigator.push(context,MaterialPageRoute(builder: (context)=>AuditFormSheetTypeScreen(arrSavedAuditList[pos]["qm_sheet_id"].toString(),{},arrSavedAuditList[pos]['audit_type'],true,arrSavedAuditList[pos]["audit_id"].toString(),""))).then((_){getDataFromServer();});

                                          },
                                          child: Container(
                                              margin:
                                              const EdgeInsets.only(left: 0,right: 8,top: 8,bottom: 5),
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                  color: AppTheme.themeColor,
                                                  borderRadius: BorderRadius.circular(5)),
                                              height: 45,
                                              child: Center(
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Image.asset("assets/edit_icon.png",width: 20,height: 20),
                                                      SizedBox(width: 10),
                                                      Text('Edit',
                                                          style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight: FontWeight.w600,
                                                              color: Colors.white)),

                                                    ],
                                                  )
                                              )),
                                        ),),
                                        Expanded(child: Container()),
                                      ],
                                    ),



                                  ],
                                ),




                              ),
                            ),

                            SizedBox(height: 12)

                          ],
                        );
                      }*/
                    itemBuilder: (BuildContext context, int pos) {
                      final audit = arrSavedAuditList[pos];
                      final bool surveyRequired =
                          audit["is_survey_required"]?.toString() == "1";
                      final String agencyName =
                          audit["agency_name"]?.toString() ?? "";
                      final String auditType =
                          audit["audit_type"]?.toString() ?? "";
                      final String product =
                          audit["product"]?.toString() ?? "";
                      final String auditorName =
                          audit["auditor_name"]?.toString() ?? "";
                      final String auditId =
                          audit["audit_id"]?.toString() ?? "";
                      final String auditDate =
                          audit["audit_date"]?.toString() ?? "";
                      return Padding(
                        padding: const EdgeInsets.only(
                          left: 14,
                          right: 14,
                          bottom: 14,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.07),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.grey.shade200,
                            ),
                          ),
                          child: Column(
                            children: [

                              // ---------------------------------------------------
                              // HEADER
                              // ---------------------------------------------------
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.themeColor.withOpacity(0.06),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                ),
                                child: Row(
                                  children: [

                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: AppTheme.themeColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.fact_check_outlined,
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
                                            agencyName.isEmpty
                                                ? "Audit"
                                                : agencyName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black87,
                                            ),
                                          ),

                                          const SizedBox(height: 5),

                                          Row(
                                            children: [
                                              Icon(
                                                Icons.badge_outlined,
                                                size: 14,
                                                color: Colors.grey.shade600,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                "Audit ID: ${auditId.padLeft(5, '0')}",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    if (surveyRequired)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.assignment_outlined,
                                              size: 14,
                                              color: Colors.orange,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              "Survey",
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.orange,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // ---------------------------------------------------
                              // AUDIT INFORMATION
                              // ---------------------------------------------------
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  8,
                                ),
                                child: Column(
                                  children: [

                                    _infoRow(
                                      icon: Icons.category_outlined,
                                      label: "Audit Type",
                                      value: auditType,
                                    ),

                                    const SizedBox(height: 12),

                                    _infoRow(
                                      icon: Icons.inventory_2_outlined,
                                      label: "Product",
                                      value: product,
                                    ),

                                    const SizedBox(height: 12),

                                    _infoRow(
                                      icon: Icons.person_outline,
                                      label: "Auditor",
                                      value: auditorName,
                                    ),

                                    const SizedBox(height: 12),

                                    _infoRow(
                                      icon: Icons.calendar_today_outlined,
                                      label: "Visited Date",
                                      value: auditDate.isEmpty
                                          ? "-"
                                          : parseServerFormatDate(auditDate),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),

                              // ---------------------------------------------------
                              // ACTION BUTTONS
                              // ---------------------------------------------------
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  16,
                                ),
                                child: Column(
                                  children: [

                                    // VIEW AUDIT
                                    SizedBox(
                                      width: double.infinity,
                                      height: 44,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          // Audit Sheet Normal
                                          Navigator.push(context,MaterialPageRoute(builder: (context)=>AuditNewFormScreen(arrSavedAuditList[pos]["qm_sheet_id"].toString(),{},"Collection | Agency",true,arrSavedAuditList[pos]["audit_id"].toString(),""))).then((_){getDataFromServer();});
                                          // Sheet type for Tata
                                          // Navigator.push(context,MaterialPageRoute(builder: (context)=>AuditFormSheetTypeScreen(arrSavedAuditList[pos]["qm_sheet_id"].toString(),{},arrSavedAuditList[pos]['audit_type'],true,arrSavedAuditList[pos]["audit_id"].toString(),""))).then((_){getDataFromServer();});

                                        },
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 19,
                                        ),
                                        label: const Text(
                                          "Edit",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.themeColor,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // -------------------------------------------------
                                    // SURVEY BUTTONS
                                    // -------------------------------------------------
                                    if (surveyRequired) ...[

                                      const SizedBox(height: 10),

                                      Row(
                                        children: [

                                          // FILL SURVEY
                                          Expanded(
                                            child: SizedBox(
                                              height: 44,
                                              child: OutlinedButton.icon(
                                                onPressed: () {
                                                  fillSurvey(pos);
                                                },
                                                icon: const Icon(
                                                  Icons.edit_note_outlined,
                                                  size: 19,
                                                ),
                                                label: const Text(
                                                  "Fill Survey",
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                  AppTheme.themeColor,
                                                  side: BorderSide(
                                                    color: AppTheme.themeColor,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                    BorderRadius.circular(10),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 10),

                                          // VIEW SURVEY
                                          Expanded(
                                            child: SizedBox(
                                              height: 44,
                                              child: OutlinedButton.icon(
                                                onPressed: () {
                                                  filledSurvey(pos);
                                                },
                                                icon: const Icon(
                                                  Icons.assignment_outlined,
                                                  size: 18,
                                                ),
                                                label: const Text(
                                                  "View Survey",
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor: Colors.blueGrey,
                                                  side: BorderSide(
                                                    color: Colors.blueGrey.shade300,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                    BorderRadius.circular(10),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },


                  ),
                ))
          ],
        ),
      ),
    );
  }
  String parseServerFormatDate(String serverDate) {
    var date = DateTime.parse(serverDate);
    final dateformat = DateFormat.yMMMd();
    final timeformat = DateFormat('hh:mm a');
    final clockString = dateformat.format(date);
    final clockString2 = timeformat.format(date);
    return clockString.toString() + " "+ clockString2.toString();
  }
  @override
  void initState() {
    super.initState();
    getDataFromServer();
  }
  getDataFromServer(){
    savedAuditList(context);
  }
  savedAuditList(BuildContext context) async {
    setState(() {
      isLoading=true;
    });
    var data = {
    };
    print(data);

    ApiBaseHelper helper = ApiBaseHelper();
    var response = await helper.postAPIWithHeader('savedAuditList', data, context);
    var responseJSON = json.decode(response.body);
    if(responseJSON['data']!=null){
      arrSavedAuditList = responseJSON['data'];
    }else{
      Toast.show("Something went wrong! Please try again later",
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.red
      );
    }

    setState(() {
      isLoading=false;
    });
    print(responseJSON);
/*    if (responseJSON['status'] == 1) {
      Toast.show(responseJSON['message'],
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.green);

    } else {
      Toast.show(responseJSON['message'],
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.red);
    }*/


   // completedAuditList=responseJSON["data"];
    setState(() {

    });

  }
  Future<void> _pullRefresh() async {
    savedAuditList(context);

  }
  bool isSurveyRequired(dynamic value) {
    return value?.toString() == "1";
  }
  void fillSurvey(int pos) {
    final auditID = arrSavedAuditList[pos]["audit_id"]?.toString() ?? "";
    final agencyName= arrSavedAuditList[pos]["agency_name"]?.toString() ?? "";
    final visitDate = arrSavedAuditList[pos]["audit_date"]?.toString() ?? "";

    debugPrint("Fill Survey - Audit ID: $auditID");

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DynamicSurveyScreen(
          auditId: auditID,
          auditDate: visitDate,
          branch: agencyName,
        ),
      ),
    );
  }
  void filledSurvey(int pos) {
    final auditID = arrSavedAuditList[pos]["audit_id"]?.toString() ?? "";
    debugPrint("Fill Survey - Audit ID: $auditID");

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FilledSurveyScreen(
          auditId: auditID,
        ),
      ),
    );
  }
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 18,
            color: Colors.grey.shade700,
          ),
        ),

        const SizedBox(width: 10),

        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            value.isEmpty ? "-" : value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

