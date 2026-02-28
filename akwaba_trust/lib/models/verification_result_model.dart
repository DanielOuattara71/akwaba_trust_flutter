class VerificationResultModel {
  final String productTitle;
  final String verifiedBy;
  final double confidenceScore;    // 0.0 - 1.0
  final String nftCertificateId;
  final String provenanceLabel;
  final String provenanceValue;
  final bool isVerified;

  const VerificationResultModel({
    required this.productTitle,
    required this.verifiedBy,
    required this.confidenceScore,
    required this.nftCertificateId,
    required this.provenanceLabel,
    required this.provenanceValue,
    required this.isVerified,
  });
}
