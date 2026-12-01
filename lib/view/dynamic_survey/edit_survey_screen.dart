import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../network/constants.dart';
class EditDynamicSurveyScreen extends StatefulWidget {
  final String auditId;
  final Map<String, dynamic> audit;
  final Map<String, dynamic> account;

  const EditDynamicSurveyScreen({
    super.key,
    required this.auditId,
    required this.audit,
    required this.account,
  });

  @override
  State<EditDynamicSurveyScreen> createState() =>
      _EditDynamicSurveyScreenState();
}

class _EditDynamicSurveyScreenState
    extends State<EditDynamicSurveyScreen> {
  // ------------------------------------------------------------
  // DATA
  // ------------------------------------------------------------

  late List<dynamic> parameters;

  late String loanAccountNumber;

  String? geoTag;

  // ------------------------------------------------------------
  // CONTROLLERS
  // ------------------------------------------------------------

  final Map<String, TextEditingController> _controllers = {};

  final Map<String, TextEditingController>
  _feedbackControllers = {};

  // ------------------------------------------------------------
  // VALUES
  // ------------------------------------------------------------

  final Map<String, dynamic> _answers = {};

  final Map<String, File?> _artifacts = {};

  final Map<String, DateTime?> _dates = {};

  // Existing artifacts received from API
  final Map<String, List<dynamic>> _existingArtifacts = {};

  bool isSubmittingSurvey = false;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loanAccountNumber =
        widget.account["loan_account_number"]?.toString() ?? "";
    geoTag =
        widget.account["geo_tag"]?.toString();

    _prepareEditSurvey();
  }
  void _prepareEditSurvey() {
    final List<dynamic> questions =
    List<dynamic>.from(
      widget.account["questions"] ?? [],
    );

    debugPrint(
      "EDIT SURVEY QUESTIONS COUNT: ${questions.length}",
    );

    final Map<String, Map<String, dynamic>> groupedParameters = {};

    for (final item in questions) {
      final question =
      Map<String, dynamic>.from(item);

      final parameterId =
          question["parameter_id"]?.toString() ?? "";

      final parameterName =
          question["parameter_name"]?.toString() ?? "";

      final subParameterId =
          question["sub_parameter_id"]?.toString() ?? "";

      if (parameterId.isEmpty ||
          subParameterId.isEmpty) {
        continue;
      }

      // ---------------------------------------------------------
      // CREATE PARAMETER
      // ---------------------------------------------------------

      groupedParameters.putIfAbsent(
        parameterId,
            () => {
          "id": parameterId,
          "name": parameterName,
          "sub_parameters": <dynamic>[],
        },
      );

      // ---------------------------------------------------------
      // NORMALIZE QUESTION
      // ---------------------------------------------------------

      final String fieldType =
          question["field_type"]
              ?.toString()
              .trim()
              .toLowerCase() ??
              "";

      final String range =
          question["range"]
              ?.toString()
              .trim() ??
              "";

      final String response =
          question["customer_response"]
              ?.toString() ??
              "";

      final String feedback =
          question["customer_feedback"]
              ?.toString() ??
              "";

      final int file =
      question["file"] == 1 ? 1 : 0;



      // Existing filled survey API doesn't return
      // pass/fail/na. We infer radio availability
      // from the existing response.

      int pass = 0;
      int fail = 0;
      int na = 0;

      if (response.toLowerCase() == "yes" ||
          response.toLowerCase() == "no" ||
          response.toLowerCase() == "n/a") {
        pass = 1;
        fail = 1;
        na = 1;
      }

      final Map<String, dynamic> normalizedQuestion = {
        "id": subParameterId,
        "sub_parameter":
        question["sub_parameter"]?.toString() ?? "",
        "field_type": fieldType,
        "range": range,
        "file": file,

        // Needed by existing DynamicSurvey UI
        "pass": pass,
        "fail": fail,
        "na": na,

        // Original filled values
        "customer_response": response,
        "customer_feedback": feedback,

        // Existing artifact information
        "artifacts":
        List<dynamic>.from(
          question["artifacts"] ?? [],
        ),

        "survey_id":
        question["survey_id"],

        "parameter_id":
        question["parameter_id"],
      };

      final List<dynamic> subParameters =
      groupedParameters[parameterId]![
      "sub_parameters"];

      subParameters.add(
        normalizedQuestion,
      );

      // ---------------------------------------------------------
      // PREFILL CONTROLLERS
      // ---------------------------------------------------------

      final String id = subParameterId;

      if (fieldType == "text" ||
          fieldType == "number") {
        final controller =
        TextEditingController(
          text: response,
        );

        _controllers[id] = controller;
      }

      // ---------------------------------------------------------
      // PREFILL DATE
      // ---------------------------------------------------------

      if (fieldType == "date" &&
          response.isNotEmpty) {
        try {
          _dates[id] =
              DateTime.parse(response);
        } catch (e) {
          debugPrint(
            "Date parse failed for $id: $response",
          );
        }
      }

      // ---------------------------------------------------------
      // PREFILL RADIO / SELECT
      // ---------------------------------------------------------

      if ((pass == 1 ||
          fail == 1 ||
          na == 1) &&
          response.isNotEmpty) {
        _answers[id] = response;
      }

      if ((fieldType == "select" ||
          fieldType == "range" ||
          fieldType == "rating") &&
          response.isNotEmpty) {
        _answers[id] = response;
      }

      // ---------------------------------------------------------
      // PREFILL FEEDBACK
      // ---------------------------------------------------------

      _feedbackControllers[id] =
          TextEditingController(
            text: feedback,
          );

      // ---------------------------------------------------------
      // EXISTING ARTIFACT
      // ---------------------------------------------------------

      final artifacts =
      List<dynamic>.from(
        question["artifacts"] ?? [],
      );

      if (artifacts.isNotEmpty) {
        _existingArtifacts[id] =
            artifacts;
      }
    }

    // ---------------------------------------------------------
    // FINAL PARAMETERS
    // ---------------------------------------------------------

    parameters =
        groupedParameters.values.toList();

    debugPrint(
      "EDIT PARAMETERS COUNT: ${parameters.length}",
    );

    for (final parameter in parameters) {
      debugPrint(
        "PARAMETER: ${parameter["name"]} "
            "QUESTIONS: "
            "${(parameter["sub_parameters"] as List).length}",
      );
    }

    if (mounted) {
      setState(() {});
    }
  }
  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }

    for (final controller
    in _feedbackControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  // ------------------------------------------------------------
  // LOAD EXISTING DATA
  // ------------------------------------------------------------

  void _loadExistingSurvey() {
    loanAccountNumber =
        widget.account["loan_account_number"]
            ?.toString() ??
            "";

    geoTag =
        widget.account["geo_tag"]?.toString();

    parameters = List<dynamic>.from(
      widget.account["parameters"] ??
          widget.account["questions"] ??
          [],
    );

    /*
     * If your Filled Survey API returns:
     *
     * questions: [...]
     *
     * then parameters will contain questions directly.
     *
     * If it returns:
     *
     * parameters: [...]
     *
     * then we handle that too.
     */

    _initializeExistingValues();
  }

  // ------------------------------------------------------------
  // INITIALIZE VALUES
  // ------------------------------------------------------------

  void _initializeExistingValues() {
    for (final item in parameters) {
      final map = Map<String, dynamic>.from(item);
      // --------------------------------------------------------
      // CASE 1:
      // item itself is a question
      // --------------------------------------------------------
      if (map.containsKey("id")) {
        _initializeQuestion(map);
      }
      // --------------------------------------------------------
      // CASE 2:
      // parameter contains sub_parameters
      // --------------------------------------------------------
      final subParameters =
      List<dynamic>.from(
        map["sub_parameters"] ?? [],
      );
      for (final sub in subParameters) {
        final question =
        Map<String, dynamic>.from(sub);
        _initializeQuestion(question);
      }
    }

    setState(() {});
  }

  void _initializeQuestion(
      Map<String, dynamic> question,
      ) {
    final id = question["id"]?.toString();

    if (id == null || id.isEmpty) {
      return;
    }

    // ----------------------------------------------------------
    // Existing answer
    // ----------------------------------------------------------

    final response =
        question["customer_response"] ??
            question["response"] ??
            question["answer"];

    if (response != null) {
      _answers[id] = response;
    }

    // ----------------------------------------------------------
    // Text / Number controller
    // ----------------------------------------------------------

    final fieldType =
        question["field_type"]?.toString() ?? "";

    if (fieldType == "text" ||
        fieldType == "number" ||
        question["type"] == "text" ||
        question["type"] == "number") {
      _controllers.putIfAbsent(
        id,
            () => TextEditingController(
          text: response?.toString() ?? "",
        ),
      );
    }

    // ----------------------------------------------------------
    // Feedback
    // ----------------------------------------------------------

    final feedback =
        question["customer_feedback"]?.toString() ??
            "";

    _feedbackControllers.putIfAbsent(
      id,
          () => TextEditingController(
        text: feedback,
      ),
    );

    // ----------------------------------------------------------
    // Date
    // ----------------------------------------------------------

    if (fieldType == "date") {
      final dateString =
      response?.toString();

      if (dateString != null &&
          dateString.isNotEmpty) {
        _dates[id] =
            DateTime.tryParse(dateString);
      }
    }

    // ----------------------------------------------------------
    // Existing artifacts
    // ----------------------------------------------------------

    final artifacts =
        question["customer_artifact"] ??
            question["artifacts"] ??
            [];

    if (artifacts is List &&
        artifacts.isNotEmpty) {
      _existingArtifacts[id] =
      List<dynamic>.from(artifacts);
    }
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor:
        const Color(0xFF111827),
        title: const Text(
          "Edit Survey",
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: parameters.isEmpty
          ? const Center(
        child: Text(
          "No survey data found.",
        ),
      )
          : Column(
        children: [
          _buildAccountHeader(),

          Expanded(
            child: ListView.builder(
              padding:
              const EdgeInsets.fromLTRB(
                12,
                10,
                12,
                110,
              ),
              itemCount: parameters.length,
              itemBuilder:
                  (context, index) {
                return _buildParameter(
                  parameters[index],
                  index,
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar:
      _buildUpdateButton(),
    );
  }

  // ------------------------------------------------------------
  // ACCOUNT HEADER
  // ------------------------------------------------------------

  Widget _buildAccountHeader() {
    return Container(
      margin:
      const EdgeInsets.fromLTRB(
        12,
        12,
        12,
        0,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color:
                  const Color(0xFFEFF6FF),
                  borderRadius:
                  BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons
                      .account_balance_wallet_outlined,
                  color:
                  Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Loan Account Number",
                      style: TextStyle(
                        fontSize: 11,
                        color:
                        Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      loanAccountNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight:
                        FontWeight.w700,
                        color:
                        Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),

              // EDIT MODE
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color:
                  const Color(0xFFFFF7ED),
                  borderRadius:
                  BorderRadius.circular(8),
                ),
                child: const Text(
                  "EDIT MODE",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                    FontWeight.w800,
                    color:
                    Color(0xFFEA580C),
                  ),
                ),
              ),
            ],
          ),

          if (geoTag != null &&
              geoTag!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color:
                  Color(0xFF6B7280),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    geoTag!,
                    style:
                    const TextStyle(
                      fontSize: 12,
                      color:
                      Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PARAMETER
  // ------------------------------------------------------------

  Widget _buildParameter(
      dynamic parameter,
      int parameterIndex,
      ) {
    final map =
    Map<String, dynamic>.from(
      parameter,
    );

    final subParameters =
    List<dynamic>.from(
      map["sub_parameters"] ?? [],
    );

    // If this object itself is a question
    if (subParameters.isEmpty &&
        map.containsKey("id")) {
      return _buildQuestionCard(
        map,
        parameterIndex,
      );
    }

    return Container(
      margin:
      const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            map["name"]?.toString() ??
                map["parameter_name"]
                    ?.toString() ??
                "Survey",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),

          const SizedBox(height: 12),

          ...List.generate(
            subParameters.length,
                (index) {
              return _buildQuestionCard(
                Map<String, dynamic>.from(
                  subParameters[index],
                ),
                index,
              );
            },
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // QUESTION
  // ------------------------------------------------------------

  Widget _buildQuestionCard(
      Map<String, dynamic> question,
      int index,
      ) {
    final id =
        question["id"]?.toString() ?? "";

    final title =
        question["sub_parameter"]
            ?.toString() ??
            question["name"]?.toString() ??
            question["question"]?.toString() ??
            question["parameter_name"]
                ?.toString() ??
            "";

    final fieldType =
        question["field_type"]
            ?.toString()
            .trim()
            .toLowerCase() ??
            question["type"]
                ?.toString()
                .trim()
                .toLowerCase() ??
            "";

    return Container(
      margin:
      const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
        const Color(0xFFFAFAFA),
        borderRadius:
        BorderRadius.circular(12),
        border: Border.all(
          color:
          const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight:
              FontWeight.w600,
              color:
              Color(0xFF1F2937),
            ),
          ),

          const SizedBox(height: 12),

          _buildAnswerWidget(
            question,
            id,
            fieldType,
          ),

          _buildFeedback(id),

          _buildExistingArtifacts(id),

          _buildNewArtifactPicker(
            question,
            id,
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ANSWER WIDGET
  // ------------------------------------------------------------

  Widget _buildAnswerWidget(
      Map<String, dynamic> question,
      String id,
      String fieldType,
      ) {
    final normalizedFieldType =
    fieldType.trim().toLowerCase();

    // ----------------------------------------------------------
    // TEXT
    // ----------------------------------------------------------

    if (normalizedFieldType == "text") {
      final controller = _controllers.putIfAbsent(
        id,
            () => TextEditingController(
          text: _answers[id]?.toString() ?? "",
        ),
      );

      return TextField(
        controller: controller,
        keyboardType: TextInputType.text,
        onChanged: (value) {
          _answers[id] = value;
        },
        decoration: _inputDecoration("Enter value"),
      );
    }

    // ----------------------------------------------------------
    // NUMBER
    // ----------------------------------------------------------

    if (normalizedFieldType == "number") {
      final controller = _controllers.putIfAbsent(
        id,
            () => TextEditingController(
          text: _answers[id]?.toString() ?? "",
        ),
      );

      return TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        onChanged: (value) {
          _answers[id] = value;
        },
        decoration: _inputDecoration("Enter value"),
      );
    }

    // ----------------------------------------------------------
    // DATE
    // ----------------------------------------------------------

    if (normalizedFieldType == "date") {
      return _buildDateField(
        question,
        id,
      );
    }

    // ----------------------------------------------------------
    // RANGE / RATING
    // ----------------------------------------------------------

    // IMPORTANT:
    // In your actual API the rating questions are returned as:
    // field_type = "select"
    // range      = "0-5" / "0-10"
    //
    // Therefore select + non-empty range MUST be handled as range.

    final dynamic rangeValue = question["range"];
    final String range =
        rangeValue?.toString().trim() ?? "";

    if (normalizedFieldType == "range" ||
        normalizedFieldType == "rating" ||
        (normalizedFieldType == "select" &&
            range.isNotEmpty)) {
      return _buildRangeField(
        question,
        range,
      );
    }

    // ----------------------------------------------------------
    // YES / NO / N/A
    // ----------------------------------------------------------

    final values = <String>[];

    if (question["pass"] == 1) {
      values.add("Yes");
    }

    if (question["fail"] == 1) {
      values.add("No");
    }

    if (question["na"] == 1) {
      values.add("N/A");
    }

    if (values.isNotEmpty) {
      return _buildRadioOptions(
        id,
        values,
      );
    }

    // ----------------------------------------------------------
    // FALLBACK FOR NULL FIELD TYPE
    // ----------------------------------------------------------

    // Your Filled Survey API returns field_type = null for
    // Yes/No/N/A questions. The edit screen therefore infers
    // the options from the existing customer_response.
    final response =
        question["customer_response"]?.toString().trim() ?? "";

    if (response.isNotEmpty) {
      final lower = response.toLowerCase();

      if (lower == "yes" ||
          lower == "no" ||
          lower == "n/a" ||
          lower == "maybe") {
        final fallbackValues = <String>["Yes", "No"];

        if (question["na"] == 1 || lower == "n/a") {
          fallbackValues.add("N/A");
        }

        if (lower == "maybe") {
          fallbackValues.add("Maybe");
        }

        return _buildRadioOptions(
          id,
          fallbackValues,
        );
      }
    }

    return Text(
      _answers[id]?.toString() ?? "-",
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // ------------------------------------------------------------
  // RANGE
  // ------------------------------------------------------------

  Widget _buildRangeField(
      Map<String, dynamic> question,
      String range,
      ) {
    final id = question["id"].toString();

    final parts = range.split("-");

    if (parts.length != 2) {
      return const SizedBox.shrink();
    }

    final int? min =
    int.tryParse(parts[0].trim());

    final int? max =
    int.tryParse(parts[1].trim());

    if (min == null ||
        max == null ||
        max < min) {
      return const SizedBox.shrink();
    }

    // Filled Survey API returns customer_response as String.
    // Dynamic Survey stores a selected range as int.
    // Convert both to int here so the same UI works in Edit.
    final int? selected =
    int.tryParse(
      _answers[id]?.toString() ?? "",
    );

    final int total =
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
                final int value =
                    min + index;

                final bool isSelected =
                    selected == value;

                return Padding(
                  padding: EdgeInsets.only(
                    right:
                    value == max ? 0 : 8,
                  ),
                  child: _buildRangeBox(
                    value,
                    min,
                    max,
                    isSelected,
                        () {
                      setState(() {
                        _answers[id] = value;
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
    _getRangeColor(value, min, max);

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
              color.withOpacity(0.25),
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

    final ratio = total <= 1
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
      String label,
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
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // RADIO
  // ------------------------------------------------------------

  Widget _buildRadioOptions(
      String id,
      List<String> values,
      ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map(
            (value) {
          final selected =
              _answers[id]
                  ?.toString() ==
                  value;

          return GestureDetector(
            onTap: () {
              setState(() {
                _answers[id] = value;
              });
            },
            child: Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(
                    0xFFEFF6FF)
                    : Colors.white,
                borderRadius:
                BorderRadius.circular(
                  9,
                ),
                border: Border.all(
                  color: selected
                      ? const Color(
                      0xFF2563EB)
                      : const Color(
                      0xFFD1D5DB),
                  width:
                  selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  Icon(
                    selected
                        ? Icons
                        .radio_button_checked
                        : Icons
                        .radio_button_off,
                    size: 18,
                    color: selected
                        ? const Color(
                        0xFF2563EB)
                        : const Color(
                        0xFF9CA3AF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    value,
                    style:
                    TextStyle(
                      fontSize: 13,
                      fontWeight:
                      selected
                          ? FontWeight
                          .w700
                          : FontWeight
                          .w500,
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

  // ------------------------------------------------------------
  // DATE
  // ------------------------------------------------------------

  Widget _buildDateField(
      Map<String, dynamic> question,
      String id,
      ) {
    final selectedDate =
    _dates[id];

    return InkWell(
      onTap: () async {
        final date =
        await showDatePicker(
          context: context,
          initialDate:
          selectedDate ??
              DateTime.now(),
          firstDate:
          DateTime(2000),
          lastDate:
          DateTime(2100),
        );

        if (date != null) {
          setState(() {
            _dates[id] = date;

            _answers[id] =
            "${date.year.toString().padLeft(4, '0')}-"
                "${date.month.toString().padLeft(2, '0')}-"
                "${date.day.toString().padLeft(2, '0')}";
          });
        }
      },
      child: InputDecorator(
        decoration:
        _inputDecoration(
          "Select date",
        ),
        child: Text(
          selectedDate != null
              ? "${selectedDate.year}-"
              "${selectedDate.month.toString().padLeft(2, '0')}-"
              "${selectedDate.day.toString().padLeft(2, '0')}"
              : _answers[id]
              ?.toString() ??
              "Select date",
          style: TextStyle(
            color: selectedDate != null ||
                _answers[id] != null
                ? const Color(
                0xFF111827)
                : const Color(
                0xFF9CA3AF),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // FEEDBACK
  // ------------------------------------------------------------

  Widget _buildFeedback(
      String id,
      ) {
    final controller =
    _feedbackControllers[id];

    if (controller == null) {
      return const SizedBox();
    }

    return Padding(
      padding:
      const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            "Customer Survey (optional)",
            style: TextStyle(
              fontSize: 13,
              fontWeight:
              FontWeight.w600,
              color:
              Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: 3,
            minLines: 3,
            decoration:
            _inputDecoration(
              "Enter Feedback",
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // EXISTING ARTIFACTS
  // ------------------------------------------------------------

  Widget _buildExistingArtifacts(
      String id,
      ) {
    final artifacts =
    _existingArtifacts[id];

    if (artifacts == null ||
        artifacts.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding:
      const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            "Existing Artifact",
            style: TextStyle(
              fontSize: 12,
              fontWeight:
              FontWeight.w700,
              color:
              Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 85,
            child: ListView.separated(
              scrollDirection:
              Axis.horizontal,
              itemCount:
              artifacts.length,
              separatorBuilder:
                  (_, __) =>
              const SizedBox(
                width: 8,
              ),
              itemBuilder:
                  (context, index) {
                final artifact =
                artifacts[index];

                String url = "";

                if (artifact is String) {
                  url = artifact;
                } else if (artifact
                is Map) {
                  url =
                      artifact["url"]
                          ?.toString() ??
                          artifact["file"]
                              ?.toString() ??
                          "";
                }

                if (url.isEmpty) {
                  return const SizedBox();
                }

                return ClipRRect(
                  borderRadius:
                  BorderRadius.circular(
                    9,
                  ),
                  child:
                  Image.network(
                    url,
                    width: 85,
                    height: 85,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) {
                      return Container(
                        width: 85,
                        height: 85,
                        color:
                        const Color(
                          0xFFE5E7EB,
                        ),
                        child:
                        const Icon(
                          Icons
                              .broken_image_outlined,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // NEW ARTIFACT
  // ------------------------------------------------------------

  Widget _buildNewArtifactPicker(
      Map<String, dynamic> question,
      String id,
      ) {
    if (question["file"] != 1) {
      return const SizedBox();
    }

    return Padding(
      padding:
      const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        onPressed: () {
          _pickArtifact(id);
        },
        icon: const Icon(
          Icons.camera_alt_outlined,
          size: 18,
        ),
        label: Text(
          _artifacts[id] != null
              ? "Replace Artifact"
              : "Add Artifact",
        ),
      ),
    );
  }

  Future<void> _pickArtifact(
      String id,
      ) async {
    final picker =
    ImagePicker();

    final image =
    await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    setState(() {
      _artifacts[id] =
          File(image.path);
    });
  }

  // ------------------------------------------------------------
  // UPDATE BUTTON
  // ------------------------------------------------------------

  Widget _buildUpdateButton() {
    return SafeArea(
      child: Container(
        padding:
        const EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12,
        ),
        color:
        const Color(0xFFF5F7FA),
        child: SizedBox(
          height: 50,
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
            isSubmittingSurvey
                ? null
                : _updateSurvey,
            style:
            ElevatedButton.styleFrom(
              backgroundColor:
              const Color(
                0xFF2563EB,
              ),
              foregroundColor:
              Colors.white,
              elevation: 0,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  11,
                ),
              ),
            ),
            child:
            isSubmittingSurvey
                ? const SizedBox(
              width: 22,
              height: 22,
              child:
              CircularProgressIndicator(
                strokeWidth: 2,
                color:
                Colors.white,
              ),
            )
                : const Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .center,
              children: [
                Icon(
                  Icons
                      .save_outlined,
                  size: 19,
                ),
                SizedBox(
                  width: 8,
                ),
                Text(
                  "Update Survey",
                  style:
                  TextStyle(
                    fontSize:
                    14,
                    fontWeight:
                    FontWeight
                        .w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // UPDATE API
  // ------------------------------------------------------------

  Future<void> _updateSurvey() async {
    FocusScope.of(context).unfocus();

    setState(() {
      isSubmittingSurvey = true;
    });

    try {
      final response =
      await _submitSurveyMultipart();

      if (!mounted) return;

      debugPrint(
        "Update Survey Response: "
            "${response.body}",
      );

      final responseJSON =
      json.decode(response.body);

      if (responseJSON["status"] ==
          true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(
            behavior:
            SnackBarBehavior.floating,
            backgroundColor:
            Color(0xFF2E9B65),
            content: Text(
              "Survey updated successfully.",
            ),
            duration:
            Duration(milliseconds: 800),
          ),
        );

        await Future.delayed(
          const Duration(
            milliseconds: 800,
          ),
        );

        if (!mounted) return;

        Navigator.pop(
          context,
          true,
        );
      } else {
        _showError(
          responseJSON["message"]
              ?.toString() ??
              "Unable to update survey.",
        );
      }
    } catch (e) {
      debugPrint(
        "Update Survey Error: $e",
      );

      if (!mounted) return;

      _showError(
        "Unable to update survey. Please try again.",
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmittingSurvey = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // MULTIPART
  // ------------------------------------------------------------

  Future<http.Response>
  _submitSurveyMultipart() async {
    final uri = Uri.parse("${AppConstant.appBaseURL}customer-feedback/update",
    );

    final request =
    http.MultipartRequest(
      "POST",
      uri,
    );

    request.fields["audit_id"] =
        widget.auditId;

    request.fields[
    "loan_account_number"] =
        loanAccountNumber;

    request.fields["geo_tag"] =
        geoTag ?? "";

    // ----------------------------------------------------------
    // RESPONSES
    // ----------------------------------------------------------

    for (final entry
    in _answers.entries) {
      final value = entry.value;

      if (value != null) {
        request.fields[
        "customer_response[${entry.key}]"] =
            value.toString();
      }
    }

    // ----------------------------------------------------------
    // FEEDBACK
    // ----------------------------------------------------------

    for (final entry
    in _feedbackControllers.entries) {
      request.fields[
      "customer_feedback[${entry.key}]"] =
          entry.value.text.trim();
    }

    // ----------------------------------------------------------
    // NEW ARTIFACTS
    // ----------------------------------------------------------

    for (final entry
    in _artifacts.entries) {
      final file = entry.value;

      if (file == null) {
        continue;
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          "customer_artifact[${entry.key}][]",
          file.path,
        ),
      );
    }

    final streamedResponse =
    await request.send();

    return http.Response.fromStream(
      streamedResponse,
    );
  }

  // ------------------------------------------------------------
  // INPUT DECORATION
  // ------------------------------------------------------------

  InputDecoration _inputDecoration(
      String hint,
      ) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
      const TextStyle(
        color:
        Color(0xFF9CA3AF),
        fontSize: 14,
      ),
      filled: true,
      fillColor:
      const Color(0xFFF9FAFB),
      contentPadding:
      const EdgeInsets.all(14),
      border:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(10),
        borderSide:
        const BorderSide(
          color:
          Color(0xFFE5E7EB),
        ),
      ),
      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(10),
        borderSide:
        const BorderSide(
          color:
          Color(0xFFE5E7EB),
        ),
      ),
      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(10),
        borderSide:
        const BorderSide(
          color:
          Color(0xFF2563EB),
          width: 1.5,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // ERROR
  // ------------------------------------------------------------

  void _showError(
      String message,
      ) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        behavior:
        SnackBarBehavior.floating,
        backgroundColor:
        const Color(0xFFDC2626),
        content: Text(message),
      ),
    );
  }
}