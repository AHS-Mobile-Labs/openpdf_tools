import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:openpdf_tools/utils/platform_file_handler.dart';
import 'package:openpdf_tools/utils/web_file_saver.dart';
import '../config/premium_theme.dart';
import '../models/signing_models.dart';
import '../services/certificate_service.dart';
import '../services/secure_file_picker_service.dart';
import '../services/production_pdf_signing_service.dart';
import 'pdf_viewer_screen.dart';

class SignPdfScreenRefactored extends StatefulWidget {
  const SignPdfScreenRefactored({super.key});
  @override
  State<SignPdfScreenRefactored> createState() =>
      _SignPdfScreenRefactoredState();
}

class _SignPdfScreenRefactoredState extends State<SignPdfScreenRefactored> {
  static const int totalSteps = 5;
  int _currentStep = 0;
  File? _selectedPdfFile;
  Uint8List? _pdfBytes;
  String? _pdfFileName;
  File? _selectedCertificateFile;
  Uint8List? _certificateBytes;
  String? _certificateFileName;
  PdfMetadata? _pdfMetadata;
  CertificateInfo? _certificateInfo;
  final _nameController = TextEditingController();
  final _reasonController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isProcessing = false;
  final double _signingProgress = 0.0;
  String? _errorMessage;
  String? _successMessage;
  bool _showPassword = false;
  bool _useVisibleSignature = true;
  SignatureLocation _selectedLocation = SignatureLocation.bottomLeft;
  bool _pdfValidated = false;
  bool _certificateValidated = false;
  bool _passwordVerified = false;
  bool _nameEntered = false;
  CertificateValidationResult? _certificateValidation;
  @override
  void dispose() {
    _nameController.dispose();
    _reasonController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final dividerColor = PremiumColors.divider(isDark);

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark),
      appBar: AppBar(title: const Text('Fill & Sign')),
      body: SafeArea(
        child: _isProcessing
            ? _buildProcessingState()
            : SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: PremiumSpacing.maxFormWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildStepIndicator(isDark, dividerColor),
                        const SizedBox(height: 16),
                        if (_errorMessage != null) _buildErrorBanner(isDark),
                        if (_successMessage != null)
                          _buildSuccessBanner(isDark),
                        if (_currentStep == 0) _buildStep1SelectPdf(isDark),
                        if (_currentStep == 1)
                          _buildStep2SelectCertificate(isDark),
                        if (_currentStep == 2) _buildStep3EnterPassword(isDark),
                        if (_currentStep == 3)
                          _buildStep4EnterSignerInfo(isDark),
                        if (_currentStep == 4) _buildStep5Review(isDark),
                        const SizedBox(height: 16),
                        _buildNavigationButtons(isDark),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStepIndicator(bool isDark, Color dividerColor) {
    final successColor = PremiumColors.semanticSuccess(isDark);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: dividerColor),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(totalSteps, (index) {
              final isActive = index == _currentStep;
              final isCompleted = index < _currentStep;
              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 2,
                            color: isCompleted
                                ? successColor
                                : (isActive
                                      ? PremiumColors.brandRed
                                      : dividerColor),
                          ),
                        ),
                        if (index < totalSteps - 1) const SizedBox(width: 6),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted
                            ? successColor
                            : (isActive
                                  ? PremiumColors.brandRed
                                  : PremiumColors.surfaceSecondary(isDark)),
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 16,
                              )
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontFeatures: PremiumTypography.tabular,
                                  color: isActive
                                      ? Colors.white
                                      : PremiumColors.textSecondary(isDark),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Text(
            _getStepTitle(_currentStep),
            style: PremiumTypography.headlineSmall.copyWith(
              color: PremiumColors.textPrimary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle(int step) {
    const titles = [
      'Select PDF File',
      'Select Certificate',
      'Enter Password',
      'Signer Information',
      'Review & Sign',
    ];
    return titles[step];
  }

  Widget _buildStep1SelectPdf(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCard(
          isDark,
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PremiumColors.brandRed.withValues(
                    alpha: isDark ? 0.18 : 0.10,
                  ),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 22,
                  color: isDark
                      ? PremiumColors.brandRedDarkMode
                      : PremiumColors.brandRed,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Select PDF to Sign',
                style: PremiumTypography.headlineSmall.copyWith(
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _selectedPdfFile == null && _pdfBytes == null
                    ? 'No PDF file selected'
                    : (_pdfFileName ?? p.basename(_selectedPdfFile!.path)),
                style: PremiumTypography.bodySmall.copyWith(
                  color: PremiumColors.textSecondary(isDark),
                ),
                textAlign: TextAlign.center,
              ),
              if (_pdfMetadata != null) ...[
                const SizedBox(height: 12),
                _buildMetadataRow('Pages', _pdfMetadata!.pageCount.toString()),
                _buildMetadataRow('Size', _pdfMetadata!.fileSizeDisplay),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _selectPdfFile,
          icon: const Icon(Icons.folder_open_rounded, size: 17),
          label: const Text('Choose PDF File'),
        ),
      ],
    );
  }

  Widget _buildStep2SelectCertificate(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCard(
          isDark,
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PremiumColors.surfaceSecondary(isDark),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.verified_user_outlined,
                  size: 22,
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Select Certificate',
                style: PremiumTypography.headlineSmall.copyWith(
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _selectedCertificateFile == null && _certificateBytes == null
                    ? 'No certificate selected'
                    : (_certificateFileName ??
                          p.basename(_selectedCertificateFile!.path)),
                style: PremiumTypography.bodySmall.copyWith(
                  color: PremiumColors.textSecondary(isDark),
                ),
                textAlign: TextAlign.center,
              ),
              if (_certificateInfo != null) ...[
                const SizedBox(height: 12),
                _buildCertificateDetails(isDark),
              ],
              if (_certificateValidation != null &&
                  _certificateValidation!.warnings.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PremiumColors.semanticWarning(isDark).withValues(
                      alpha: 0.1,
                    ),
                    border: Border.all(
                      color: PremiumColors.semanticWarning(isDark).withValues(
                        alpha: 0.4,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(
                      PremiumSpacing.radiusSm,
                    ),
                  ),
                  child: Text(
                    _certificateValidation!.warnings.join('\n'),
                    style: TextStyle(
                      color: PremiumColors.semanticWarning(isDark),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _selectCertificate,
          icon: const Icon(Icons.folder_open_rounded, size: 17),
          label: const Text('Choose Certificate (.p12 / .pfx)'),
        ),
      ],
    );
  }

  Widget _buildStep3EnterPassword(bool isDark) {
    final successColor = PremiumColors.semanticSuccess(isDark);
    return _buildCard(
      isDark,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 22,
              color: PremiumColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Certificate Password',
            style: PremiumTypography.headlineSmall.copyWith(
              color: PremiumColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: !_showPassword,
            decoration: InputDecoration(
              hintText: 'Enter certificate password',
              prefixIcon: const Icon(Icons.lock_outline, size: 18),
              suffixIcon: IconButton(
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                ),
                onPressed: () {
                  setState(() => _showPassword = !_showPassword);
                },
              ),
            ),
            onChanged: (value) {
              setState(() => _passwordController.text = value);
            },
          ),
          const SizedBox(height: 12),
          if (_passwordVerified)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: successColor.withValues(alpha: 0.1),
                border: Border.all(color: successColor.withValues(alpha: 0.4)),
                borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: successColor, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Password verified',
                      style: TextStyle(color: successColor, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStep4EnterSignerInfo(bool isDark) {
    return _buildCard(
      isDark,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: PremiumColors.surfaceSecondary(isDark),
              borderRadius: BorderRadius.circular(PremiumSpacing.radiusMd),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 22,
              color: PremiumColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Signer Information',
            style: PremiumTypography.headlineSmall.copyWith(
              color: PremiumColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name *',
              hintText: 'Your full name',
              prefixIcon: Icon(Icons.person_outline, size: 18),
            ),
            onChanged: (value) {
              setState(() => _nameEntered = value.isNotEmpty);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Reason for Signing',
              hintText: 'Approved, Agreement',
              prefixIcon: Icon(Icons.edit_note, size: 18),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email (Optional)',
              hintText: 'name@example.com',
              prefixIcon: Icon(Icons.email_outlined, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep5Review(bool isDark) {
    final canSign =
        _pdfValidated &&
        _certificateValidated &&
        _passwordVerified &&
        _nameEntered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCard(
          isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Review Signing Details',
                style: PremiumTypography.headlineSmall.copyWith(
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 14),
              _buildReviewRow(
                'PDF File',
                _pdfFileName ??
                    (_selectedPdfFile != null
                        ? p.basename(_selectedPdfFile!.path)
                        : null),
              ),
              _buildReviewRow('Signer Name', _nameController.text),
              _buildReviewRow(
                'Reason',
                _reasonController.text.isEmpty ? 'N/A' : _reasonController.text,
              ),
              _buildReviewRow(
                'Certificate',
                _certificateFileName ??
                    (_selectedCertificateFile != null
                        ? p.basename(_selectedCertificateFile!.path)
                        : null),
              ),
              if (_certificateInfo != null)
                _buildReviewRow(
                  'Valid Until',
                  _certificateInfo!.validityPeriod,
                ),
              const SizedBox(height: 12),
              Text(
                'Signature Settings',
                style: PremiumTypography.labelLarge.copyWith(
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 4),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _useVisibleSignature,
                onChanged: (value) {
                  setState(() => _useVisibleSignature = value ?? true);
                },
                title: const Text('Visible Signature'),
                dense: true,
              ),
              if (_useVisibleSignature) ...[
                const SizedBox(height: 8),
                DropdownButton<SignatureLocation>(
                  value: _selectedLocation,
                  isExpanded: true,
                  items: SignatureLocation.values.map((location) {
                    return DropdownMenuItem(
                      value: location,
                      child: Text(location.toString().split('.').last),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedLocation = value);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: canSign ? _performSigning : null,
          child: const Text('Sign PDF'),
        ),
        if (!canSign)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Complete all previous steps to enable signing',
              style: PremiumTypography.bodySmall.copyWith(
                color: PremiumColors.semanticWarning(isDark),
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildCertificateDetails(bool isDark) {
    if (_certificateInfo == null) return const SizedBox.shrink();
    final isExpiring = CertificateService.shouldWarnAboutExpiry(
      _certificateInfo!,
    );
    return Column(
      children: [
        _buildMetadataRow('Subject:', _certificateInfo!.subject),
        _buildMetadataRow('Issuer:', _certificateInfo!.issuer),
        _buildMetadataRow('Valid Until:', _certificateInfo!.validityPeriod),
        if (isExpiring)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                border: Border.all(color: Colors.orange),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                CertificateService.getExpiryWarningMessage(_certificateInfo!),
                style: TextStyle(color: Colors.orange[700], fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNavigationButtons(bool isDark) {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() => _currentStep--);
                _clearErrorMessages();
              },
              child: const Text('Back'),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 12),
        if (_currentStep < totalSteps - 1)
          Expanded(
            child: ElevatedButton(
              onPressed: _canProceedToNextStep() ? _proceedToNextStep : null,
              child: const Text('Next'),
            ),
          ),
      ],
    );
  }

  Widget _buildCard(bool isDark, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PremiumColors.surface(isDark),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        border: Border.all(color: PremiumColors.divider(isDark)),
        boxShadow: PremiumShadows.subtleCard(isDark),
      ),
      child: child,
    );
  }

  Widget _buildMetadataRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(value ?? 'N/A', style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage ?? 'An error occurred',
              style: const TextStyle(color: Colors.red),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: _clearErrorMessages,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        border: Border.all(color: Colors.green),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _successMessage ?? 'Success',
              style: const TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text('Signing PDF...'),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _signingProgress,
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_signingProgress * 100).toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Future<void> _selectPdfFile() async {
    try {
      if (kIsWeb) {
        final picked = await PlatformFileHandler.pickPlatformFile(
          allowedExtensions: ['pdf'],
        );
        if (picked != null) {
          final metadata = PdfMetadata(
            pageCount: 1,
            title: picked.name.replaceAll('.pdf', ''),
            fileSizeBytes: picked.size,
            modifiedDate: DateTime.now(),
            isEncrypted: false,
            hasSignatures: false,
          );
          setState(() {
            _selectedPdfFile = null;
            _pdfBytes = picked.bytes;
            _pdfFileName = picked.name;
            _pdfMetadata = metadata;
            _pdfValidated = true;
            _errorMessage = null;
          });
        }
        return;
      }
      final file = await SecureFilePickerService.pickPdfFile();
      if (file != null) {
        final metadata = await SecureFilePickerService.getPdfMetadata(file);
        setState(() {
          _selectedPdfFile = file;
          _pdfBytes = null;
          _pdfFileName = p.basename(file.path);
          _pdfMetadata = metadata;
          _pdfValidated = true;
          _errorMessage = null;
        });
      }
    } catch (e) {
      _showError('Failed to select PDF: $e');
    }
  }

  Future<void> _selectCertificate() async {
    try {
      if (kIsWeb) {
        final picked = await PlatformFileHandler.pickPlatformFile(
          allowedExtensions: ['p12', 'pfx', 'pem'],
        );
        if (picked != null && picked.bytes != null) {
          setState(() => _isProcessing = true);
          _certificateValidation =
              await CertificateService.validateCertificateBytes(
            fileBytes: picked.bytes!,
            fileName: picked.name,
          );
          if (_certificateValidation!.isValid) {
            setState(() {
              _selectedCertificateFile = null;
              _certificateBytes = picked.bytes;
              _certificateFileName = picked.name;
              _certificateValidated = true;
              _errorMessage = null;
              _isProcessing = false;
            });
          } else {
            setState(() => _isProcessing = false);
            _showError(_certificateValidation!.errors.join('\n'));
          }
        }
        return;
      }
      final file = await SecureFilePickerService.pickCertificateFile();
      if (file != null) {
        setState(() => _isProcessing = true);
        _certificateValidation =
            await CertificateService.validateCertificateFile(file);
        if (_certificateValidation!.isValid) {
          setState(() {
            _selectedCertificateFile = file;
            _certificateBytes = null;
            _certificateFileName = p.basename(file.path);
            _certificateValidated = true;
            _errorMessage = null;
            _isProcessing = false;
          });
        } else {
          setState(() => _isProcessing = false);
          _showError(_certificateValidation!.errors.join('\n'));
        }
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showError('Failed to select certificate: $e');
    }
  }

  Future<void> _verifyPassword() async {
    if (_passwordController.text.isEmpty ||
        (_selectedCertificateFile == null && _certificateBytes == null)) {
      _showError('Please enter password and select certificate');
      return;
    }
    try {
      setState(() => _isProcessing = true);
      final bool isValid;
      final CertificateInfo? certInfo;
      if (_certificateBytes != null) {
        isValid = await CertificateService.verifyCertificatePasswordFromBytes(
          fileBytes: _certificateBytes!,
          password: _passwordController.text,
        );
        certInfo = await CertificateService.parseCertificateFromBytes(
          fileBytes: _certificateBytes!,
          fileName: _certificateFileName ?? 'certificate.p12',
          password: _passwordController.text,
        );
      } else {
        isValid = await CertificateService.verifyCertificatePassword(
          _selectedCertificateFile!,
          _passwordController.text,
        );
        certInfo = await CertificateService.parseCertificate(
          _selectedCertificateFile!,
          _passwordController.text,
        );
      }
      setState(() => _isProcessing = false);
      if (isValid) {
        setState(() {
          _passwordVerified = true;
          _errorMessage = null;
        });
      } else {
        _showError('Invalid certificate password');
      }
      _certificateInfo = certInfo;
    } catch (e) {
      setState(() => _isProcessing = false);
      _showError('Password verification failed: $e');
    }
  }

  bool _canProceedToNextStep() {
    switch (_currentStep) {
      case 0:
        return _pdfValidated;
      case 1:
        return _certificateValidated;
      case 2:
        return _passwordVerified;
      case 3:
        return _nameEntered;
      default:
        return true;
    }
  }

  void _proceedToNextStep() async {
    if (_currentStep == 2 && !_passwordVerified) {
      await _verifyPassword();
      if (_passwordVerified && mounted) {
        setState(() => _currentStep++);
      }
    } else if (_canProceedToNextStep()) {
      setState(() => _currentStep++);
    }
  }

  Future<void> _performSigning() async {
    try {
      setState(() => _isProcessing = true);

      if (kIsWeb) {
        final pdfBytes = _pdfBytes!;
        final signedPdfBytes = await ProductionPdfSigningService.signPdfBytes(
          pdfBytes: pdfBytes,
          nameOnSignature: _nameController.text,
          reason: _reasonController.text.isEmpty
              ? 'Approved'
              : _reasonController.text,
          email: _emailController.text.isEmpty ? null : _emailController.text,
          certificate: _certificateInfo!,
          certificatePassword: _passwordController.text,
          visibleSignature: _useVisibleSignature,
          location: _selectedLocation,
        );
        ProductionPdfSigningService.clearSensitiveData(
          password: _passwordController.text,
        );
        CertificateService.clearSensitiveData(_passwordController.text);

        final outputFileName = SecureFilePickerService.generateOutputFilename(
          _pdfFileName ?? 'document.pdf',
        );

        await WebFileSaver.saveFile(
          bytes: signedPdfBytes,
          fileName: outputFileName,
        );

        setState(() => _isProcessing = false);
        if (mounted) {
          _showSuccess('PDF signed and downloaded successfully!');
          _showSigningSuccessDialogWeb(signedPdfBytes, outputFileName);
        }
        return;
      }

      final outputDir = await SecureFilePickerService.getOutputDirectory();
      final outputFileName = SecureFilePickerService.generateOutputFilename(
        p.basename(_selectedPdfFile!.path),
      );
      final outputPath = '$outputDir/$outputFileName';
      if (!await SecureFilePickerService.validateOutputPath(outputPath)) {
        _showError('Cannot write to output directory');
        setState(() => _isProcessing = false);
        return;
      }
      final signingRequest = SigningRequest(
        pdfFilePath: _selectedPdfFile!.path,
        nameOnSignature: _nameController.text,
        reason: _reasonController.text.isEmpty
            ? 'Approved'
            : _reasonController.text,
        email: _emailController.text.isEmpty ? null : _emailController.text,
        certificate: _certificateInfo!,
        certificatePassword: _passwordController.text,
        outputPath: outputPath,
        visibleSignature: _useVisibleSignature,
        location: _selectedLocation,
      );
      final result = await ProductionPdfSigningService.signPdf(signingRequest);
      ProductionPdfSigningService.clearSensitiveData(
        password: _passwordController.text,
      );
      CertificateService.clearSensitiveData(_passwordController.text);
      setState(() => _isProcessing = false);
      if (result.success && mounted) {
        _showSuccess('PDF signed successfully!');
        if (mounted) {
          _showSigningSuccessDialog(result);
        }
      } else {
        _showError(result.errorMessage ?? 'Signing failed');
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showError('Signing error: $e');
    }
  }

  void _showSigningSuccessDialogWeb(Uint8List bytes, String fileName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('PDF Signed Successfully'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Signer: ${_nameController.text}'),
            const SizedBox(height: 8),
            Text('Reason: ${_reasonController.text}'),
            const SizedBox(height: 8),
            Text('File Size: ${bytes.length} bytes'),
            const SizedBox(height: 8),
            Text(
              'Downloaded to browser as\n$fileName',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => PdfViewerScreen(
                    externalBytes: bytes,
                    externalFileName: fileName,
                  ),
                ),
              );
            },
            child: const Text('View PDF'),
          ),
        ],
      ),
    );
  }

  void _showSigningSuccessDialog(SigningResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('PDF Signed Successfully'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Signer: ${_nameController.text}'),
            const SizedBox(height: 8),
            Text('Reason: ${_reasonController.text}'),
            const SizedBox(height: 8),
            Text('File Size: ${result.fileSize ?? 0} bytes'),
            const SizedBox(height: 8),
            Text(
              'Saved to\n${result.signedFilePath}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _openSignedPdf(result.signedFilePath);
            },
            child: const Text('View PDF'),
          ),
        ],
      ),
    );
  }

  void _openSignedPdf(String? filePath) {
    if (filePath != null && !kIsWeb) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) => PdfViewerScreen(externalFile: File(filePath)),
        ),
      );
    }
  }

  void _showError(String message) {
    setState(() => _errorMessage = message);
    Future.delayed(const Duration(seconds: 5), _clearErrorMessages);
  }

  void _showSuccess(String message) {
    setState(() => _successMessage = message);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _successMessage = null);
      }
    });
  }

  void _clearErrorMessages() {
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });
  }
}
