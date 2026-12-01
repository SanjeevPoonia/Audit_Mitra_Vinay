
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:intl/intl.dart';
import 'package:qaudit_tata_flutter/utils/app_theme.dart';
import 'package:qaudit_tata_flutter/view/audit_form_screen.dart';
import 'package:qaudit_tata_flutter/view/dynamic_survey/filled_survey_screen.dart';
import 'package:qaudit_tata_flutter/view/edit_audit_form_screen.dart';
import 'package:qaudit_tata_flutter/view/zoom_scaffold.dart' as MEN;

import 'package:provider/provider.dart';
import 'package:toast/toast.dart';

import '../network/api_helper.dart';
import '../network/loader.dart';
import '../utils/app_modal.dart';
import 'audit_details_screen.dart';
import 'dynamic_survey/dynamic_survey_screen.dart';
import 'menu_screen.dart';

class SubmitAuditListScreen extends StatefulWidget
{
  SubmitAuditState createState()=>SubmitAuditState();
}

class SubmitAuditState extends State<SubmitAuditListScreen> with TickerProviderStateMixin
{
  int selectedIndex = 0;
  MEN.MenuController? menuController;
  final ZoomDrawerController controller = ZoomDrawerController();
  bool isLoading=false;
  List<dynamic> arrSubmitAuditList=[];
  @override
  Widget build(BuildContext context) {
    ToastContext().init(context);
    return SafeArea(
      child: Scaffold(
        body:  Column(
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
                    Text("Submitted Audits",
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

                arrSubmitAuditList.length==0?


                Center(
                  child: Text("No Audits found!"),
                ):

                RefreshIndicator(
                  onRefresh: _pullRefresh,
                  child: ListView.builder(
                      itemCount: arrSubmitAuditList.length,
                      padding: EdgeInsets.only(top: 0),

                    itemBuilder: (BuildContext context, int pos) {
                      final audit = arrSubmitAuditList[pos];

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
                                          openAuditDetails(pos);
                                        },
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          size: 19,
                                        ),
                                        label: const Text(
                                          "View Audit",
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


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    submitAuditList(context);
    menuController = MEN.MenuController(
      vsync: this,
    )..addListener(() => setState(() {}));
  }
  submitAuditList(BuildContext context) async {
    setState(() {
      isLoading=true;
    });
    var data = {
      "user_id":AppModel.userID
    };
    print(data);

    ApiBaseHelper helper = ApiBaseHelper();
    var response = await helper.postAPIWithHeader('submittedAuditList', data, context);
    var responseJSON = json.decode(response.body);
    if(responseJSON['data']!=null){
      arrSubmitAuditList = responseJSON['data'];
    }else{
      Toast.show("Something went wrong! Please try again later",
          duration: Toast.lengthLong,
          gravity: Toast.bottom,
          backgroundColor: Colors.red
      );
    }

    print(responseJSON);

    setState(() {
      isLoading=false;
    });
    setState(() {

    });

  }
  String parseServerFormatDate(String serverDate) {
    var date = DateTime.parse(serverDate);
    final dateformat = DateFormat.yMMMd();
    final timeformat = DateFormat('hh:mm a');
    final clockString = dateformat.format(date);
    final clockString2 = timeformat.format(date);
    return clockString.toString() + " "+ clockString2.toString();
  }
  Future<void> _pullRefresh() async {

   submitAuditList(context);

  }
  bool isSurveyRequired(dynamic value) {
    return value?.toString() == "1";
  }
  void openAuditDetails(int pos) {
    final auditID =
        arrSubmitAuditList[pos]["audit_id"]?.toString() ?? "";

    final sheetType =
        arrSubmitAuditList[pos]["audit_type"]?.toString() ?? "";

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AuditDetailsScreen(
          auditID,
          sheetType,
        ),
      ),
    );
  }
  void fillSurvey(int pos) {
    final auditID = arrSubmitAuditList[pos]["audit_id"]?.toString() ?? "";
    final agencyName= arrSubmitAuditList[pos]["agency_name"]?.toString() ?? "";
    final visitDate = arrSubmitAuditList[pos]["audit_date"]?.toString() ?? "";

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
    final auditID = arrSubmitAuditList[pos]["audit_id"]?.toString() ?? "";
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


}

