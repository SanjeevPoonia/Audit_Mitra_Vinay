import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../network/api_helper.dart';
import 'edit_survey_screen.dart';
class FilledSurveyScreen extends StatefulWidget {
  final String auditId;
  const FilledSurveyScreen({
    super.key,
    required this.auditId,
  });

  @override
  State<FilledSurveyScreen> createState() => _FilledSurveyScreenState();
}

class _FilledSurveyScreenState extends State<FilledSurveyScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  bool isError = false;

  String errorMessage = "";

  Map<String, dynamic> audit = {};
  List<dynamic> loanAccounts = [];

  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _fetchFilledSurvey();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // API
  // ------------------------------------------------------------

  Future<void> _fetchFilledSurvey() async {
    setState(() {
      isLoading = true;
      isError = false;
    });

    try {
      final ApiBaseHelper helper = ApiBaseHelper();
      final Map<String, dynamic> request = {
        "audit_id": widget.auditId,
      };

      final response = await helper.postAPIWithHeader(
        "customer-feedback/view",
        request,
        context,
      );

      if (!mounted) return;

      final responseJSON = json.decode(response.body);

      if (responseJSON["status"] == true) {
        final data = Map<String, dynamic>.from(
          responseJSON["data"] ?? {},
        );

        final accounts = List<dynamic>.from(
          data["loan_accounts"] ?? [],
        );

        setState(() {
          audit = Map<String, dynamic>.from(
            data["audit"] ?? {},
          );

          loanAccounts = accounts;

          isLoading = false;
        });

        if (loanAccounts.isNotEmpty) {
          _tabController = TabController(
            length: loanAccounts.length,
            vsync: this,
          );

          setState(() {});
        }
      } else {
        setState(() {
          isLoading = false;
          isError = true;
          errorMessage =
              responseJSON["message"]?.toString() ??
                  "Unable to fetch filled survey.";
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        isError = true;
        errorMessage = "Something went wrong. Please try again.";
      });

      debugPrint("Filled Survey Error: $e");
    }
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        centerTitle: false,
        title: const Text(
          "Filled Survey",
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (isError) {
      return _buildError();
    }

    if (loanAccounts.isEmpty) {
      return _buildEmpty();
    }

    if (_tabController == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        _buildAuditHeader(),

        const SizedBox(height: 8),

        _buildAccountTabs(),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: loanAccounts.map((account) {
              return _buildSurveyForAccount(
                Map<String, dynamic>.from(account),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // AUDIT HEADER
  // ------------------------------------------------------------

  Widget _buildAuditHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.assignment_outlined,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Audit ID",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.auditId,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
          if (audit["audit_date"] != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  "Audit Date",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  audit["audit_date"].toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ACCOUNT TABS
  // ------------------------------------------------------------



  Widget _buildAccountTabs() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: const Color(0xFF2563EB),
              width: 3,
            ),
          ),
        ),
        labelColor: const Color(0xFF2563EB),
        unselectedLabelColor: const Color(0xFF6B7280),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        tabs: loanAccounts.map((account) {
          final accountNumber =
              account["loan_account_number"]?.toString() ?? "-";

          return Tab(
            text: accountNumber,
          );
        }).toList(),
      ),
    );
  }

  // ------------------------------------------------------------
  // SELECTED ACCOUNT SURVEY
  // ------------------------------------------------------------

  Widget _buildSurveyForAccount(
      Map<String, dynamic> account,
      ) {
    final questions = List<dynamic>.from(
      account["questions"] ?? [],
    );

    final accountNumber =
        account["loan_account_number"]?.toString() ?? "-";

    final geoTag =
    account["geo_tag"]?.toString();

    return Column(
      children: [
        // Account information
        Container(
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Color(0xFF2563EB),
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Loan Account Number",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      accountNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),
              if (geoTag != null &&
                  geoTag.trim().isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      "Geo Tag",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      geoTag,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Survey
        Expanded(
          child: questions.isEmpty
              ? const Center(
            child: Text("No survey data found."),
          )
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              100,
            ),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final question =
              Map<String, dynamic>.from(
                questions[index],
              );

              return _buildQuestionCard(
                question,
                index,
              );
            },
          ),
        ),

        // Edit button
        _buildEditButton(account),
      ],
    );
  }

  // ------------------------------------------------------------
  // QUESTION CARD
  // ------------------------------------------------------------

  Widget _buildQuestionCard(
      Map<String, dynamic> question,
      int index,
      ) {
    final parameterName =
        question["parameter_name"]?.toString() ?? "";

    final subParameter =
        question["sub_parameter"]?.toString() ?? "";

    final response =
        question["customer_response"]?.toString() ?? "";

    final feedback =
    question["customer_feedback"]?.toString();

    final artifacts =
    List<dynamic>.from(question["artifacts"] ?? []);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Parameter
          Text(
            parameterName,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2563EB),
            ),
          ),

          const SizedBox(height: 7),

          // Question
          Text(
            "${index + 1}. $subParameter",
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),

          const SizedBox(height: 12),

          // Response
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Response: ",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B5563),
                  ),
                ),
                Expanded(
                  child: Text(
                    response.isEmpty ? "-" : response,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Feedback
          if (feedback != null &&
              feedback.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              "Customer Feedback",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              feedback,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF6B7280),
              ),
            ),
          ],

          // Artifacts
          if (artifacts.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildArtifacts(artifacts),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ARTIFACTS
  // ------------------------------------------------------------

  Widget _buildArtifacts(List<dynamic> artifacts) {
    return SizedBox(
      height: 85,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: artifacts.length,
        separatorBuilder: (_, __) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final artifact =
          Map<String, dynamic>.from(
            artifacts[index],
          );

          final url =
              artifact["url"]?.toString() ?? "";

          if (url.isEmpty) {
            return const SizedBox.shrink();
          }

          return GestureDetector(
            onTap: () {
              _showImagePreview(url);
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                url,
                width: 85,
                height: 85,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    width: 85,
                    height: 85,
                    color: const Color(0xFFF3F4F6),
                    child: const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------
  // EDIT BUTTON
  // ------------------------------------------------------------

  Widget _buildEditButton(
      Map<String, dynamic> account,
      ) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12,
        ),
        color: const Color(0xFFF5F7FA),
        child: SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () {
              _editSurvey(account);
            },
            icon: const Icon(
              Icons.edit_outlined,
              size: 19,
            ),
            label: const Text(
              "Edit Survey",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // EDIT
  // ------------------------------------------------------------
  void _editSurvey(Map<String, dynamic> account) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EditDynamicSurveyScreen(
          auditId: widget.auditId,
          audit: audit,
          account: account,
        ),
      ),
    ).then((result) {
      if (result == true) {
        _fetchFilledSurvey();
      }
    });
  }

  // ------------------------------------------------------------
  // IMAGE PREVIEW
  // ------------------------------------------------------------

  void _showImagePreview(String url) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(15),
          child: Stack(
            children: [
              InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // ERROR
  // ------------------------------------------------------------

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 50,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _fetchFilledSurvey,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Text(
        "No filled survey found.",
        style: TextStyle(
          fontSize: 14,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }
}