import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:qaudit_tata_flutter/network/api_helper.dart';
import 'package:qaudit_tata_flutter/network/constants.dart';
import 'package:qaudit_tata_flutter/network/loader.dart';
import 'package:http/http.dart' as http;

class DynamicSurveyScreen extends StatefulWidget {
  final String auditId;
  final String auditDate;
  final String branch;
  const DynamicSurveyScreen({
    super.key,
    required this.auditId,
    required this.auditDate,
    required this.branch,
  });

  @override
  State<DynamicSurveyScreen> createState() => _DynamicSurveyScreenState();
}

class _DynamicSurveyScreenState extends State<DynamicSurveyScreen> {

  // ---------------------------------------------------------
  // LOCATION
  // ---------------------------------------------------------


  double? latitude;
  double? longitude;

  bool isLocationLoading = true;

  // ---------------------------------------------------------
  // LOAN ACCOUNT
  // ---------------------------------------------------------

  final TextEditingController loanAccountController =
  TextEditingController();

  String? loanAccountError;

  bool isCheckingLoanAccount = false;

  bool surveyVerified = false;

  bool isSurveyLoading = false;
  // ---------------------------------------------------------
  // SURVEY
  // ---------------------------------------------------------

  Map<String, dynamic> surveyResponse = {};

  bool showSurveyForm = false;

  final ImagePicker _imagePicker = ImagePicker();
  late Map<String, dynamic> audit;
  late List<dynamic> parameters;

  /// Text/number/date answers
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, TextEditingController> _feedbackControllers = {};

  /// Radio/range answers
  final Map<String, dynamic> _answers = {};

  /// Selected artifact images
  final Map<String, File?> _artifacts = {};

  /// Date values
  final Map<String, DateTime?> _dates = {};

  @override
  void initState() {
    super.initState();

    audit = {
      "id": widget.auditId,
      "audit_date": widget.auditDate,
      "branch": widget.branch,
    };

    parameters = [];

    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            isLocationLoading = false;
          });
        }
        _showError("Please enable location services.");
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission =
        await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            isLocationLoading = false;
          });
        }
        _showError("Location permission is required.");
        return;
      }
      if (permission ==
          LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            isLocationLoading = false;
          });
        }
        _showError(
          "Location permission is permanently denied. "
              "Please enable it from app settings.",
        );
        return;
      }

      final Position position =
      await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        isLocationLoading = false;
      });
    } catch (e) {
      debugPrint(
        "Location Error: $e",
      );
      if (!mounted) return;
      setState(() {
        isLocationLoading = false;
      });
      _showError(
        "Unable to fetch current location.",
      );
    }
  }

  void _initializeControllers() {
    for (final parameter in parameters) {
      final subParameters =
      List<dynamic>.from(parameter["sub_parameters"] ?? []);

      for (final question in subParameters) {
        final id = question["id"].toString();
        final fieldType =
        question["field_type"]?.toString().toLowerCase();

        if (fieldType == "text" ||
            fieldType == "number") {
          _controllers[id] = TextEditingController();
        }

        _feedbackControllers.putIfAbsent(
          id,
              () => TextEditingController(),
        );
      }
    }
  }

  @override
  void dispose() {
    loanAccountController.dispose();

    for (final controller
    in _controllers.values) {
      controller.dispose();
    }

    for (final controller in _feedbackControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }
  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        behavior:
        SnackBarBehavior.floating,
        backgroundColor:
        const Color(0xFFE53935),
        content: Text(message),
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF1D2433),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          "Customer Feedback Survey",
          style: TextStyle(
            color: Color(0xFF1D2433),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            110,
          ),
          children: [

            // ---------------------------------------------------
            // AUDIT DETAILS
            // ---------------------------------------------------

            _buildAuditDetails(),

            const SizedBox(height: 16),

            // ---------------------------------------------------
            // LOCATION
            // ---------------------------------------------------

            _buildLocationCard(),

            const SizedBox(height: 16),

            // ---------------------------------------------------
            // LOAN ACCOUNT NUMBER
            // ---------------------------------------------------

            _buildLoanAccountSection(),

            // ---------------------------------------------------
            // SURVEY LOADING
            // ---------------------------------------------------

            if (isSurveyLoading) ...[
              const SizedBox(height: 30),

              const Center(
                child: CircularProgressIndicator(),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  "Loading survey...",
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8A91A3),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],

            // ---------------------------------------------------
            // SURVEY FORM
            // ---------------------------------------------------

            if (showSurveyForm &&
                !isSurveyLoading) ...[

              const SizedBox(height: 24),

              _buildSurveyHeader(),

              const SizedBox(height: 16),

              ...parameters.map(
                    (parameter) {
                  return _buildParameterSection(
                    Map<String, dynamic>.from(
                      parameter,
                    ),
                  );
                },
              ),
            ],

            if (showSurveyForm && !isSurveyLoading && parameters.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildSubmitSurveyButton(),
              const SizedBox(height: 20),
            ]
          ],
        ),
      ),

     /* bottomNavigationBar: _buildSubmitButton(),*/
    );
  }
  Widget _buildSubmitSurveyButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isSubmittingSurvey
            ? null
            : _submitSurvey,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor:
          const Color(0xFF2563EB),
          disabledBackgroundColor:
          const Color(0xFF9CA3AF),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(12),
          ),
        ),
        child:  isSubmittingSurvey
          ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                totalUploadFiles > 0
                    ? "Uploading ${(uploadProgress * 100).toInt()}%"
                    : "Submitting...",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          if (totalUploadFiles > 0) ...[
            const SizedBox(height: 7),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: uploadProgress,
                  minHeight: 5,
                  backgroundColor:
                  Colors.white.withOpacity(0.25),
                  valueColor:
                  const AlwaysStoppedAnimation<Color>(
                    Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      )
          : const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Submit Survey",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: 8),
        Icon(
          Icons.arrow_forward_rounded,
          size: 20,
        ),
      ],
    ),
      ),
    );
  }
  Widget _buildCustomerFeedback(String key) {

    final controller = _feedbackControllers[key];

    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),

        const Text(
          "Customer Survey (optional)",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          maxLines: 3,
          minLines: 3,
          textInputAction: TextInputAction.newline,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: "Enter Feedback",
            hintStyle: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 14,
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF2563EB),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
  // ---------------------------------------------------------
  // AUDIT DETAILS
  // ---------------------------------------------------------
  Widget _buildLocationValue(
      String title,
      String value,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7ED),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF8A91A3),
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF1D2433),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [

              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F0),
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF2E9B65),
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Current Location",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D2433),
                      ),
                    ),

                    SizedBox(height: 2),

                    Text(
                      "Automatically detected location",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A91A3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          if (isLocationLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            )
          else if (latitude != null &&
              longitude != null)
            Row(
              children: [

                Expanded(
                  child: _buildLocationValue(
                    "Latitude",
                    latitude!.toStringAsFixed(6),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _buildLocationValue(
                    "Longitude",
                    longitude!.toStringAsFixed(6),
                  ),
                ),
              ],
            )
          else
            const Text(
              "Location unavailable",
              style: TextStyle(
                color: Color(0xFFE53935),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildAuditDetails() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [

              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0FF),
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: Color(0xFF5B5FEF),
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Audit Details",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D2433),
                      ),
                    ),

                    SizedBox(height: 2),

                    Text(
                      "Audit information",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A91A3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _buildAuditInfo(
            "Audit ID",
            widget.auditId,
          ),

          _buildDivider(),

          _buildAuditInfo(
            "Audit Date",
            _formatDate(widget.auditDate),
          ),

          _buildDivider(),

          _buildAuditInfo(
            "Branch",
            widget.branch,
          ),
        ],
      ),
    );
  }
  Widget _buildAuditInfo(
      String title,
      dynamic value,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF8A91A3),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          flex: 6,
          child: Text(
            value?.toString().isNotEmpty == true
                ? value.toString()
                : "—",
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF1D2433),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(
        height: 1,
        color: Color(0xFFF0F1F5),
      ),
    );
  }
  Widget _buildLoanAccountSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          const Text(
            "Loan Account Number",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF252B3A),
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: loanAccountController,
            enabled: !surveyVerified,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: "Enter Loan Account Number",
              hintStyle: const TextStyle(
                color: Color(0xFF9CA3B2),
                fontSize: 13,
              ),
              filled: true,
              fillColor: surveyVerified
                  ? const Color(0xFFF1F3F6)
                  : const Color(0xFFF8F9FC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              prefixIcon: const Icon(
                Icons.account_balance_outlined,
                size: 20,
                color: Color(0xFF5B5FEF),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: loanAccountError != null
                      ? const Color(0xFFE53935)
                      : const Color(0xFFE5E7ED),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF5B5FEF),
                  width: 1.5,
                ),
              ),
            ),
          ),

          if (loanAccountError != null &&
              loanAccountError!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),

            Padding(
              padding: const EdgeInsets.only(left: 4, right: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.error_outline,
                      size: 15,
                      color: Color(0xFFE53935),
                    ),
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      loanAccountError!,
                      softWrap: true,
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: surveyVerified ||
                  isCheckingLoanAccount
                  ? null
                  : _checkLoanAccount,

              style: ElevatedButton.styleFrom(
                backgroundColor:
                const Color(0xFF5B5FEF),
                disabledBackgroundColor:
                const Color(0xFFBFC3D4),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),

              child: isCheckingLoanAccount
                  ? const SizedBox(
                width: 21,
                height: 21,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [

                  Icon(
                    surveyVerified
                        ? Icons.check_circle_outline
                        : Icons.verified_outlined,
                    size: 20,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    surveyVerified
                        ? "Verified"
                        : "Check",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Future<void> _checkLoanAccount() async {
    FocusScope.of(context).unfocus();
    final loanAccount = loanAccountController.text.trim();
    if (loanAccount.isEmpty) {
      setState(() {
        loanAccountError =
        "Loan Account Number is required";
      });
      return;
    }
    setState(() {
      loanAccountError = null;
      isCheckingLoanAccount = true;
    });
    try {
      final Map<String, dynamic> request = {
        "audit_id": widget.auditId,
        "loan_account_number": loanAccount,
        "latitude": latitude,
        "longitude": longitude,
      };
      debugPrint(
        "Check Survey API Request: $request",
      );

      final ApiBaseHelper helper = ApiBaseHelper();

      final response =
      await helper.postAPIWithHeader(
        "customer-feedback/check-loan-account",
        request,
        context,
      );

      final responseJSON = json.decode(response.body);

      debugPrint(
        "Check Survey API Response: "
            "$responseJSON",
      );

      /*
     * Replace this according to your actual API response.
     *
     * Example expected:
     *
     * {
     *   "status": true,
     *   "data": {
     *      "show_survey": 1
     *   }
     * }
     */

      var data = responseJSON["data"]??{};
      bool shouldShowSurvey=data['already_submitted']??true;
      print("data object : $data");

      print("Should Show : $shouldShowSurvey");
      if (shouldShowSurvey) {
        setState(() {
          loanAccountError =
              responseJSON["message"]
                  ?.toString() ??
                  "Survey is not available for this Loan Account Number.";

          isCheckingLoanAccount = false;
        });

        return;
      }

      // Survey is available.
      setState(() {
        surveyVerified = true;
        isCheckingLoanAccount = false;
      });

      await _fetchSurveyForm();

    } catch (e) {
      debugPrint(
        "Check Loan Account Error: $e",
      );

      if (!mounted) return;

      setState(() {
        isCheckingLoanAccount = false;
        loanAccountError =
        "Unable to verify Loan Account Number. Please try again.";
      });
    }
  }
  Future<void> _fetchSurveyForm() async {
    setState(() {
      isSurveyLoading = true;
    });

    try {
      final Map<String, dynamic> request = {
        "audit_id": widget.auditId,
        "loan_account_number": loanAccountController.text.trim(),
        "latitude": latitude,
        "longitude": longitude,
      };

      debugPrint(
        "Survey Form API Request: $request",
      );

      final ApiBaseHelper helper =
      ApiBaseHelper();

      final response =
      await helper.postAPIWithHeader(
        "customer-feedback/form",
        request,
        context,
      );

      final responseJSON =
      json.decode(response.body);

      if (!mounted) return;

      if (responseJSON["status"] == true) {
        final data =
        Map<String, dynamic>.from(
          responseJSON["data"] ?? {},
        );

        setState(() {
          surveyResponse = responseJSON;

          audit =
          Map<String, dynamic>.from(
            data["audit"] ?? {},
          );

          parameters =
          List<dynamic>.from(
            data["parameters"] ?? [],
          );

          showSurveyForm = true;
          isSurveyLoading = false;
        });

        _initializeControllers();
      } else {
        setState(() {
          isSurveyLoading = false;
          loanAccountError =
              responseJSON["message"]
                  ?.toString() ??
                  "Unable to load survey.";
        });
      }

    } catch (e) {
      debugPrint(
        "Survey API Error: $e",
      );

      if (!mounted) return;

      setState(() {
        isSurveyLoading = false;
        loanAccountError =
        "Unable to load survey. Please try again.";
      });
    }
  }
  Widget _buildSurveyHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFC8E8D7),
        ),
      ),
      child: Row(
        children: [

          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF2E9B65),
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  "Survey Available",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF216D48),
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  "Loan account verified successfully. "
                      "Please complete the survey below.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4C7A63),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // ---------------------------------------------------------
  // PARAMETER
  // ---------------------------------------------------------

  Widget _buildParameterSection(
      Map<String, dynamic> parameter,
      ) {
    final parameterName =
        parameter["name"]?.toString() ?? "";

    final subParameters =
    List<dynamic>.from(
      parameter["sub_parameters"] ?? [],
    );

    return Container(
      margin: const EdgeInsets.only(
        bottom: 18,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: const Color(0xFFE8EAF0),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                Container(
                  width: 5,
                  height: 25,

                  decoration: BoxDecoration(
                    color: const Color(0xFF5B5FEF),
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    parameterName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D2433),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            ...List.generate(
              subParameters.length,
                  (index) {
                final question =
                Map<String, dynamic>.from(
                  subParameters[index],
                );

                return Column(
                  children: [
                    _buildQuestion(question),

                    if (index !=
                        subParameters.length - 1)
                      const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // QUESTION
  // ---------------------------------------------------------

  Widget _buildQuestion(
      Map<String, dynamic> question,
      ) {

    String key = question["id"].toString();

    final questionText =
        question["sub_parameter"]?.toString() ?? "";

    final fieldType =
    question["field_type"]?.toString().toLowerCase();

    final range =
    question["range"]?.toString();

    final file =
        question["file"] == 1;

    final hasRadio =
        question["pass"] == 1 ||
            question["fail"] == 1 ||
            question["na"] == 1;

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        Text(
          questionText,
          style: const TextStyle(
            fontSize: 14,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: Color(0xFF252B3A),
          ),
        ),

        const SizedBox(height: 12),

        if (fieldType == "text")
          _buildTextField(
            question,
            keyboardType: TextInputType.text,
          )

        else if (fieldType == "number")
          _buildTextField(
            question,
            keyboardType:
            const TextInputType.numberWithOptions(
              decimal: true,
            ),
          )

        else if (fieldType == "date")
            _buildDateField(
              question,
            )

          else if (fieldType == "select" &&
                range != null &&
                range.isNotEmpty)
              _buildRangeField(
                question,
                range,
              )

            else if (hasRadio)
                _buildRadioField(
                  question,
                ),

        if (file)
          Padding(
            padding: const EdgeInsets.only(
              top: 14,
            ),
            child: _buildArtifactPicker(
              question,
            ),
          ),

        _buildCustomerFeedback(key),
      ],
    );
  }

  // ---------------------------------------------------------
  // TEXT / NUMBER
  // ---------------------------------------------------------

  Widget _buildTextField(
      Map<String, dynamic> question, {
        required TextInputType keyboardType,
      }) {
    final id = question["id"].toString();

    return TextField(
      controller: _controllers[id],
      keyboardType: keyboardType,

      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF1D2433),
      ),

      decoration: InputDecoration(
        hintText: keyboardType == TextInputType.text
            ? "Enter ${question["sub_parameter"]}"
            : "Enter value",

        hintStyle: const TextStyle(
          color: Color(0xFF9CA3B2),
          fontSize: 13,
        ),

        filled: true,
        fillColor: const Color(0xFFF8F9FC),

        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFE5E7ED),
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF5B5FEF),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // DATE
  // ---------------------------------------------------------

  Widget _buildDateField(
      Map<String, dynamic> question,
      ) {
    final id = question["id"].toString();

    final selectedDate = _dates[id];

    return InkWell(
      borderRadius: BorderRadius.circular(12),

      onTap: () async {
        final today = DateTime.now();

        final picked = await showDatePicker(
          context: context,

          initialDate:
          selectedDate ?? today,

          firstDate: DateTime(
            2000,
            1,
            1,
          ),

          lastDate: DateTime(
            2100,
            12,
            31,
          ),
        );

        if (picked != null) {
          setState(() {
            _dates[id] = picked;
          });
        }
      },

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FC),
          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: const Color(0xFFE5E7ED),
          ),
        ),

        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: Color(0xFF5B5FEF),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                selectedDate == null
                    ? "Select Date"
                    : DateFormat(
                  "dd MMM yyyy",
                ).format(selectedDate),

                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                  selectedDate == null
                      ? FontWeight.w400
                      : FontWeight.w600,
                  color:
                  selectedDate == null
                      ? const Color(0xFF9CA3B2)
                      : const Color(0xFF1D2433),
                ),
              ),
            ),

            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF8A91A3),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // RADIO
  // ---------------------------------------------------------

  Widget _buildRadioField(
      Map<String, dynamic> question,
      ) {
    final id = question["id"].toString();

    final List<String> options = [];

    if (question["pass"] == 1) {
      options.add("Yes");
    }

    if (question["fail"] == 1) {
      options.add("No");
    }

    if (question["na"] == 1) {
      options.add("Maybe");
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,

      children: options.map(
            (option) {
          final selected =
              _answers[id] == option;

          return InkWell(
            borderRadius:
            BorderRadius.circular(12),

            onTap: () {
              setState(() {
                _answers[id] = option;
              });
            },

            child: AnimatedContainer(
              duration:
              const Duration(milliseconds: 180),

              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),

              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFEEF0FF)
                    : const Color(0xFFF8F9FC),

                borderRadius:
                BorderRadius.circular(12),

                border: Border.all(
                  color: selected
                      ? const Color(0xFF5B5FEF)
                      : const Color(0xFFE5E7ED),
                  width: selected ? 1.5 : 1,
                ),
              ),

              child: Row(
                mainAxisSize:
                MainAxisSize.min,

                children: [
                  Container(
                    width: 18,
                    height: 18,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: selected
                            ? const Color(0xFF5B5FEF)
                            : const Color(0xFF9CA3B2),
                        width: 2,
                      ),
                    ),

                    child: selected
                        ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration:
                        const BoxDecoration(
                          color:
                          Color(0xFF5B5FEF),
                          shape:
                          BoxShape.circle,
                        ),
                      ),
                    )
                        : null,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    option,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                      selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color:
                      selected
                          ? const Color(
                        0xFF4B4FCF,
                      )
                          : const Color(
                        0xFF4B5563,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ).toList(),
    );
  }

  // ---------------------------------------------------------
  // RANGE
  // ---------------------------------------------------------

  Widget _buildRangeField(
      Map<String, dynamic> question,
      String range,
      ) {
    final id = question["id"].toString();

    final parts = range.split("-");

    if (parts.length != 2) {
      return const SizedBox();
    }

    final min =
        int.tryParse(parts[0].trim()) ?? 0;

    final max =
        int.tryParse(parts[1].trim()) ?? 0;

    if (max < min) {
      return const SizedBox();
    }

    final selected =
    _answers[id] as int?;

    final total =
        max - min + 1;

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          child: Row(
            children: List.generate(
              total,
                  (index) {
                final value =
                    min + index;

                final isSelected =
                    selected == value;

                return Padding(
                  padding:
                  EdgeInsets.only(
                    right:
                    value == max
                        ? 0
                        : 8,
                  ),

                  child:
                  _buildRangeBox(
                    value,
                    min,
                    max,
                    isSelected,
                        () {
                      setState(() {
                        _answers[id] =
                            value;
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 12),

        _buildRangeLegend(),
      ],
    );
  }

  Widget _buildRangeBox(
      int value,
      int min,
      int max,
      bool selected,
      VoidCallback onTap,
      ) {
    final color =
    _getRangeColor(
      value,
      min,
      max,
    );

    return InkWell(
      onTap: onTap,
      borderRadius:
      BorderRadius.circular(12),

      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 180),

        width: 48,
        height: 48,

        decoration: BoxDecoration(
          color: selected
              ? color
              : color.withOpacity(0.08),

          borderRadius:
          BorderRadius.circular(12),

          border: Border.all(
            color: color,
            width: selected ? 2 : 1,
          ),

          boxShadow: selected
              ? [
            BoxShadow(
              color:
              color.withOpacity(
                0.25,
              ),
              blurRadius: 8,
              offset:
              const Offset(0, 3),
            ),
          ]
              : null,
        ),

        child: Center(
          child: Text(
            value.toString(),

            style: TextStyle(
              fontSize: 15,
              fontWeight:
              FontWeight.w800,
              color: selected
                  ? Colors.white
                  : color,
            ),
          ),
        ),
      ),
    );
  }

  Color _getRangeColor(
      int value,
      int min,
      int max,
      ) {
    final total =
        max - min + 1;

    final position =
        value - min;

    final ratio =
    total <= 1
        ? 1.0
        : position / (total - 1);

    if (ratio <= 0.33) {
      return const Color(0xFFE53935);
    }

    if (ratio <= 0.66) {
      return const Color(0xFFF9A825);
    }

    return const Color(0xFF43A047);
  }

  Widget _buildRangeLegend() {
    return Row(
      children: [
        _buildLegendItem(
          const Color(0xFFE53935),
          "Low",
        ),

        const SizedBox(width: 18),

        _buildLegendItem(
          const Color(0xFFF9A825),
          "Medium",
        ),

        const SizedBox(width: 18),

        _buildLegendItem(
          const Color(0xFF43A047),
          "High",
        ),
      ],
    );
  }

  Widget _buildLegendItem(
      Color color,
      String title,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 5),

        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF8A91A3),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // ARTIFACT
  // ---------------------------------------------------------

  Widget _buildArtifactPicker(
      Map<String, dynamic> question,
      ) {
    final id = question["id"].toString();

    final file = _artifacts[id];

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        if (file == null)
          InkWell(
            borderRadius:
            BorderRadius.circular(12),

            onTap: () {
              _pickArtifact(
                question,
              );
            },

            child: Container(
              width: double.infinity,
              padding:
              const EdgeInsets.symmetric(
                vertical: 14,
              ),

              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FC),

                borderRadius:
                BorderRadius.circular(12),

                border: Border.all(
                  color:
                  const Color(0xFFD8DAE5),
                ),
              ),

              child: const Row(
                mainAxisAlignment:
                MainAxisAlignment.center,

                children: [
                  Icon(
                    Icons
                        .add_photo_alternate_outlined,
                    color:
                    Color(0xFF5B5FEF),
                    size: 20,
                  ),

                  SizedBox(width: 8),

                  Text(
                    "Browse Artifact",
                    style: TextStyle(
                      color:
                      Color(0xFF5B5FEF),
                      fontSize: 13,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                BorderRadius.circular(14),

                child: Image.file(
                  file,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                top: 8,
                right: 8,

                child: InkWell(
                  onTap: () {
                    setState(() {
                      _artifacts[id] = null;
                    });
                  },

                  child: Container(
                    width: 34,
                    height: 34,

                    decoration:
                    const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFFE53935),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _pickArtifact(
      Map<String, dynamic> question,
      ) async {
    final source =
    await showModalBottomSheet<ImageSource>(
      context: context,

      backgroundColor: Colors.white,

      shape:
      const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding:
            const EdgeInsets.all(20),

            child: Column(
              mainAxisSize:
              MainAxisSize.min,

              children: [
                const Text(
                  "Select Artifact",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 20),

                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color:
                    Color(0xFF5B5FEF),
                  ),
                  title: const Text(
                    "Take Photo",
                  ),
                  onTap: () {
                    Navigator.pop(
                      context,
                      ImageSource.camera,
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color:
                    Color(0xFF5B5FEF),
                  ),
                  title: const Text(
                    "Choose from Gallery",
                  ),
                  onTap: () {
                    Navigator.pop(
                      context,
                      ImageSource.gallery,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) {
      return;
    }

    final image =
    await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2000,
    );

    if (image == null) {
      return;
    }

    final id =
    question["id"].toString();

    setState(() {
      _artifacts[id] =
          File(image.path);
    });
  }

  // ---------------------------------------------------------
  // SUBMIT
  // ---------------------------------------------------------

  Widget _buildSubmitButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        16,
        10,
        16,
        16,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset:
            const Offset(0, -4),
          ),
        ],
      ),

      child: SizedBox(
        height: 54,
        width: double.infinity,

        child: ElevatedButton(
          onPressed: _submitSurvey,

          style:
          ElevatedButton.styleFrom(
            backgroundColor:
            const Color(0xFF5B5FEF),

            foregroundColor:
            Colors.white,

            elevation: 0,

            shape:
            RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(16),
            ),
          ),

          child: const Row(
            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [
              Text(
                "Submit Survey",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              SizedBox(width: 8),

              Icon(
                Icons
                    .arrow_forward_rounded,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // VALIDATION + PAYLOAD
  // ---------------------------------------------------------

  bool isSubmittingSurvey = false;
  double uploadProgress = 0.0;
  int totalUploadFiles = 0;

  Future<void> _submitSurvey() async {
    FocusScope.of(context).unfocus();

    // ---------------------------------------------------------
    // VALIDATION
    // ---------------------------------------------------------

    for (final parameter in parameters) {
      final parameterName =
          parameter["name"]?.toString() ?? "";

      final subParameters =
      List<dynamic>.from(
        parameter["sub_parameters"] ?? [],
      );

      for (final question in subParameters) {
        final id = question["id"].toString();

        final questionText =
            question["sub_parameter"]?.toString() ?? "";

        final fieldType =
        question["field_type"]
            ?.toString()
            .toLowerCase();

        final fileRequired =
            question["file"] == 1;

        // -----------------------------------------------------
        // TEXT / NUMBER
        // -----------------------------------------------------

        if (fieldType == "text" ||
            fieldType == "number") {
          final value =
              _controllers[id]?.text.trim() ?? "";

          if (value.isEmpty) {
            _showValidation(
              parameterName,
              questionText,
            );
            return;
          }
        }

        // -----------------------------------------------------
        // DATE
        // -----------------------------------------------------

        if (fieldType == "date") {
          if (_dates[id] == null) {
            _showValidation(
              parameterName,
              questionText,
            );
            return;
          }
        }

        // -----------------------------------------------------
        // RADIO
        // -----------------------------------------------------

        final hasRadio =
            question["pass"] == 1 ||
                question["fail"] == 1 ||
                question["na"] == 1;

        if (hasRadio) {
          if (!_answers.containsKey(id)) {
            _showValidation(
              parameterName,
              questionText,
            );
            return;
          }
        }

        // -----------------------------------------------------
        // RANGE
        // -----------------------------------------------------

        if (fieldType == "select") {
          if (!_answers.containsKey(id)) {
            _showValidation(
              parameterName,
              questionText,
            );
            return;
          }
        }

        // -----------------------------------------------------
        // ARTIFACT
        // -----------------------------------------------------

        if (fileRequired) {
          if (_artifacts[id] == null) {
            _showValidation(
              parameterName,
              "$questionText - Artifact",
            );
            return;
          }
        }
      }
    }

    // ---------------------------------------------------------
    // LOCATION VALIDATION
    // ---------------------------------------------------------

    if (latitude == null || longitude == null) {
      _showError(
        "Unable to get current location. Please try again.",
      );
      return;
    }

    // ---------------------------------------------------------
    // SUBMIT
    // ---------------------------------------------------------

    setState(() {
      isSubmittingSurvey = true;
    });

    try {
      final response = await _submitSurveyMultipart();

      if (!mounted) return;

      debugPrint(
        "Submit Survey Response: ${response.body}",
      );

      final responseJSON =
      json.decode(response.body);

      if (responseJSON["status"] == true) {
        if (!mounted) return;

        String msg = responseJSON['message']?.toString()??"Survey submitted successfully.";

        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF2E9B65),
            content: Text(
              msg,
            ),
            duration: Duration(seconds: 1),
          ),
        );

        // Close survey screen and return success result
        await Future.delayed(const Duration(milliseconds: 800));

        if (!mounted) return;

        Navigator.pop(context, true);
      } else {
        _showError(
          responseJSON["message"]?.toString() ??
              "Unable to submit survey.",
        );
      }
    } catch (e) {
      debugPrint(
        "Submit Survey Error: $e",
      );

      if (!mounted) return;

      _showError(
        "Unable to submit survey. Please try again.",
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmittingSurvey = false;
        });
      }
    }
  }
  Future<http.Response> _submitSurveyMultipart() async {
    final uri = Uri.parse(
      "${AppConstant.appBaseURL}customer-feedback/save",
    );

    final request = http.MultipartRequest(
      "POST",
      uri,
    );

    // ---------------------------------------------------------
    // BASIC PARAMETERS
    // ---------------------------------------------------------

    request.fields["audit_id"] = widget.auditId;

    request.fields["loan_account_number"] =
        loanAccountController.text.trim();

    request.fields["geo_tag"] =
    "${latitude!},${longitude!}";

    // ---------------------------------------------------------
    // CUSTOMER RESPONSE
    // ---------------------------------------------------------

    for (final parameter in parameters) {
      final subParameters =
      List<dynamic>.from(
        parameter["sub_parameters"] ?? [],
      );

      for (final question in subParameters) {
        final id = question["id"].toString();

        final answer = _getQuestionAnswer(question);

        if (answer != null) {
          request.fields[
          "customer_response[$id]"
          ] = answer.toString();
        }
      }
    }

    // ---------------------------------------------------------
    // CUSTOMER FEEDBACK
    // ---------------------------------------------------------

    for (final parameter in parameters) {
      final subParameters =
      List<dynamic>.from(
        parameter["sub_parameters"] ?? [],
      );

      for (final question in subParameters) {
        final id = question["id"].toString();

        final feedback =
            _feedbackControllers[id]
                ?.text
                .trim() ??
                "";

        request.fields[
        "customer_feedback[$id]"
        ] = feedback;
      }
    }

    // ---------------------------------------------------------
    // CUSTOMER ARTIFACT
    // ---------------------------------------------------------

    totalUploadFiles = 0;

    for (final parameter in parameters) {
      final subParameters =
      List<dynamic>.from(
        parameter["sub_parameters"] ?? [],
      );

      for (final question in subParameters) {
        final id = question["id"].toString();

        final file = _artifacts[id];

        if (file != null) {
          totalUploadFiles++;
        }
      }
    }

    for (final parameter in parameters) {
      final subParameters =
      List<dynamic>.from(
        parameter["sub_parameters"] ?? [],
      );

      for (final question in subParameters) {
        final id = question["id"].toString();

        final file = _artifacts[id];

        if (file != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              "customer_artifact[$id][]",
              file.path,
            ),
          );
        }
      }
    }

    debugPrint(
      "Submit Survey Fields: ${request.fields}",
    );

    debugPrint(
      "Submit Survey Files: "
          "${request.files.map((e) => e.filename).toList()}",
    );

    // ---------------------------------------------------------
    // UPLOAD WITH PROGRESS
    // ---------------------------------------------------------

    final streamedResponse =
    await _sendMultipartRequestWithProgress(request);

    return await http.Response.fromStream(
      streamedResponse,
    );
  }
  Future<http.StreamedResponse>
  _sendMultipartRequestWithProgress(
      http.MultipartRequest request,
      ) async {
    final client = http.Client();

    try {
      final totalBytes = await request.contentLength;

      int uploadedBytes = 0;

      final originalStream = request.finalize();

      final progressStream =
      originalStream.transform(
        StreamTransformer<List<int>, List<int>>.fromHandlers(
          handleData: (
              List<int> data,
              EventSink<List<int>> sink,
              ) {
            uploadedBytes += data.length;

            if (totalBytes > 0 && mounted) {
              setState(() {
                uploadProgress =
                    (uploadedBytes / totalBytes)
                        .clamp(0.0, 1.0);
              });
            }

            sink.add(data);
          },
        ),
      );

      final newRequest = http.StreamedRequest(
        request.method,
        request.url,
      );

      newRequest.headers.addAll(
        request.headers,
      );

      newRequest.contentLength =
          request.contentLength;

      progressStream.listen(
        newRequest.sink.add,
        onError: newRequest.sink.addError,
        onDone: newRequest.sink.close,
        cancelOnError: true,
      );

      return await client.send(newRequest);
    } catch (e) {
      client.close();
      rethrow;
    }
  }

  dynamic _getQuestionAnswer(Map<String, dynamic> question) {
    final id = question["id"].toString();

    final fieldType =
    question["field_type"]
        ?.toString()
        .toLowerCase();

    // Text / Number
    if (fieldType == "text" ||
        fieldType == "number") {
      return _controllers[id]?.text.trim() ?? "";
    }

    // Date
    if (fieldType == "date") {
      final date = _dates[id];

      if (date == null) {
        return "";
      }

      return DateFormat(
        "yyyy-MM-dd",
      ).format(date);
    }

    // Radio / Range
    return _answers[id];
  }

  void _showValidation(
      String parameter,
      String question,
      ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        behavior:
        SnackBarBehavior.floating,

        backgroundColor:
        const Color(0xFFE53935),

        shape:
        RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(12),
        ),

        content: Text(
          "$parameter: Please answer \"$question\"",
          maxLines: 2,
          overflow:
          TextOverflow.ellipsis,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // PAYLOAD
  // ---------------------------------------------------------
  Map<String, dynamic> _createPayload() {
    final List<Map<String, dynamic>>
    answers = [];

    for (final parameter in parameters) {
      final subParameters =
      List<dynamic>.from(
        parameter["sub_parameters"] ?? [],
      );

      for (final question in subParameters) {
        final id =
        question["id"].toString();

        final fieldType =
        question["field_type"]
            ?.toString()
            .toLowerCase();

        dynamic answer;

        if (fieldType == "text" ||
            fieldType == "number") {
          answer =
              _controllers[id]?.text
                  .trim();
        } else if (fieldType == "date") {
          final date =
          _dates[id];

          answer = date == null
              ? null
              : DateFormat(
            "yyyy-MM-dd",
          ).format(date);
        } else {
          answer = _answers[id];
        }

        answers.add({
          "sub_parameter_id": question["id"],
          "answer": answer,
          "artifact": _artifacts[id]?.path,
          "customer_survey":_feedbackControllers[id]?.text.trim() ?? "",
        });
      }
    }

    return {
      "audit_id": audit["id"],
      "answers": answers,
    };
  }
  String _formatDate(dynamic value) {
    if (value == null ||
        value.toString().isEmpty) {
      return "—";
    }

    try {
      final date =
      DateTime.parse(
        value.toString(),
      );

      return DateFormat(
        "dd MMM yyyy",
      ).format(date);
    } catch (_) {
      return value.toString();
    }
  }
}