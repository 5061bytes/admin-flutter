import 'package:karrgo_core/core/enum/lan.dart' show Lan;

import 'package:karrgo_admin_f/core/lan/lan_en.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/lan/lan_ta.dart';

/// Admin copy belongs to this app. The shared package supplies only the locale enum.
final class AppStrings {
  AppStrings._(this.language, Map<String, String>? overrides)
    : _overrides = overrides == null ? null : Map.unmodifiable(overrides);

  static AppStrings _instance = AppStrings._(Lan.en, null);
  static AppStrings get instance => _instance;

  static AppStrings initialize({
    Lan lan = Lan.en,
    Map<String, String>? languageMap,
  }) => _instance = AppStrings._(lan, languageMap);

  final Lan language;
  final Map<String, String>? _overrides;

  /// Resolve stable keys for menu options, records and status badges.
  String resolve(String key) =>
      _overrides?[key] ??
      (language == Lan.ta ? kLanTa[key] : null) ??
      kLanEn[key] ??
      '~$key';

  String _format(String key, Map<String, Object> values) => resolve(key)
      .replaceAllMapped(
        RegExp(r'\{(\w+)\}'),
        (match) => values[match[1]]?.toString() ?? match[0]!,
      );

  String timestamp(String value) => value
      .replaceAll('Dec', december)
      .replaceAll('AM', am)
      .replaceAll('PM', pm);

  late final String overview = resolve(LanKeys.overview);
  late final String home = resolve(LanKeys.home);
  late final String liveRides = resolve(LanKeys.liveRides);
  late final String rides = resolve(LanKeys.rides);
  late final String drivers = resolve(LanKeys.drivers);
  late final String customers = resolve(LanKeys.customers);
  late final String fixedPrices = resolve(LanKeys.fixedPrices);
  late final String prices = resolve(LanKeys.prices);
  late final String payments = resolve(LanKeys.payments);
  late final String reports = resolve(LanKeys.reports);
  late final String appThemes = resolve(LanKeys.appThemes);
  late final String themes = resolve(LanKeys.themes);
  late final String adminConsole = resolve(LanKeys.adminConsole);
  late final String admin = resolve(LanKeys.admin);
  late final String signOut = resolve(LanKeys.signOut);
  late final String signIn = resolve(LanKeys.signIn);
  late final String emailAddress = resolve(LanKeys.emailAddress);
  late final String password = resolve(LanKeys.password);
  late final String adminSignIn = resolve(LanKeys.adminSignIn);
  late final String overviewIntro = resolve(LanKeys.overviewIntro);
  late final String ridesToday = resolve(LanKeys.ridesToday);
  late final String driversOnline = resolve(LanKeys.driversOnline);
  late final String grossFares = resolve(LanKeys.grossFares);
  late final String totalBookings = resolve(LanKeys.totalBookings);
  late final String currentlyActive = resolve(LanKeys.currentlyActive);
  late final String onDutyNow = resolve(LanKeys.onDutyNow);
  late final String completedRidesToday = resolve(LanKeys.completedRidesToday);
  late final String liveServiceMap = resolve(LanKeys.liveServiceMap);
  late final String activeRideQueue = resolve(LanKeys.activeRideQueue);
  late final String latestBookings = resolve(LanKeys.latestBookings);
  late final String dispatchSnapshot = resolve(LanKeys.dispatchSnapshot);
  late final String openLiveRides = resolve(LanKeys.openLiveRides);
  late final String approved = resolve(LanKeys.approved);
  late final String pending = resolve(LanKeys.pending);
  late final String approve = resolve(LanKeys.approve);
  late final String license = resolve(LanKeys.license);
  late final String block = resolve(LanKeys.block);
  late final String unblock = resolve(LanKeys.unblock);
  late final String onDuty = resolve(LanKeys.onDuty);
  late final String offDuty = resolve(LanKeys.offDuty);
  late final String blocked = resolve(LanKeys.blocked);
  late final String inProgress = resolve(LanKeys.inProgress);
  late final String toPickup = resolve(LanKeys.toPickup);
  late final String awaitingDriver = resolve(LanKeys.awaitingDriver);
  late final String edit = resolve(LanKeys.edit);
  late final String editPrices = resolve(LanKeys.editPrices);
  late final String savePrices = resolve(LanKeys.savePrices);
  late final String cancel = resolve(LanKeys.cancel);
  late final String editFixedFare = resolve(LanKeys.editFixedFare);
  late final String driverDirectory = resolve(LanKeys.driverDirectory);
  late final String customerDirectory = resolve(LanKeys.customerDirectory);
  late final String rideActivity = resolve(LanKeys.rideActivity);
  late final String customer = resolve(LanKeys.customer);
  late final String driver = resolve(LanKeys.driver);
  late final String vehicle = resolve(LanKeys.vehicle);
  late final String fare = resolve(LanKeys.fare);
  late final String route = resolve(LanKeys.route);
  late final String rideId = resolve(LanKeys.rideId);
  late final String captured = resolve(LanKeys.captured);
  late final String awaiting = resolve(LanKeys.awaiting);
  late final String failed = resolve(LanKeys.failed);
  late final String refunded = resolve(LanKeys.refunded);
  late final String succeeded = resolve(LanKeys.succeeded);
  late final String gatewayTransactions = resolve(LanKeys.gatewayTransactions);
  late final String paymentDetails = resolve(LanKeys.paymentDetails);
  late final String startRefund = resolve(LanKeys.startRefund);
  late final String reviewRefund = resolve(LanKeys.reviewRefund);
  late final String approveRefund = resolve(LanKeys.approveRefund);
  late final String disputeCase = resolve(LanKeys.disputeCase);
  late final String financialReports = resolve(LanKeys.financialReports);
  late final String gatewayLedger = resolve(LanKeys.gatewayLedger);
  late final String settlements = resolve(LanKeys.settlements);
  late final String paymentPerformance = resolve(LanKeys.paymentPerformance);
  late final String currentThemes = resolve(LanKeys.currentThemes);
  late final String availableThemes = resolve(LanKeys.availableThemes);
  late final String riderApp = resolve(LanKeys.riderApp);
  late final String driverApp = resolve(LanKeys.driverApp);
  late final String appName = resolve(LanKeys.appName);
  late final String brand = resolve(LanKeys.brand);
  late final String console = resolve(LanKeys.console);
  late final String workspace = resolve(LanKeys.workspace);
  late final String english = resolve(LanKeys.english);
  late final String tamil = resolve(LanKeys.tamil);
  late final String chooseLanguage = resolve(LanKeys.chooseLanguage);
  late final String region = resolve(LanKeys.region);
  late final String sampleRegion = resolve(LanKeys.sampleRegion);
  late final String allSections = resolve(LanKeys.allSections);
  late final String back = resolve(LanKeys.back);
  late final String close = resolve(LanKeys.close);
  late final String signingIn = resolve(LanKeys.signingIn);
  late final String signInRegion = resolve(LanKeys.signInRegion);
  late final String signInHeadline = resolve(LanKeys.signInHeadline);
  late final String signInIntro = resolve(LanKeys.signInIntro);
  late final String authorizedStaff = resolve(LanKeys.authorizedStaff);
  late final String demoCredentials = resolve(LanKeys.demoCredentials);
  late final String credentialsHint = resolve(LanKeys.credentialsHint);
  late final String emailExample = resolve(LanKeys.emailExample);
  late final String invalidEmail = resolve(LanKeys.invalidEmail);
  late final String passwordHint = resolve(LanKeys.passwordHint);
  late final String secureService = resolve(LanKeys.secureService);
  late final String useDemo = resolve(LanKeys.useDemo);
  late final String invalidCredentials = resolve(LanKeys.invalidCredentials);
  late final String loginFailed = resolve(LanKeys.loginFailed);
  late final String incompleteSession = resolve(LanKeys.incompleteSession);
  late final String serviceUnavailable = resolve(LanKeys.serviceUnavailable);
  late final String expired = resolve(LanKeys.expired);
  late final String noMatches = resolve(LanKeys.noMatches);
  late final String exportCsv = resolve(LanKeys.exportCsv);
  String savedTo(String path) => _format(LanKeys.savedTo, {'path': path});
  String downloadRequested(String name) =>
      _format(LanKeys.downloadRequested, {'name': name});
  late final String saveFileError = resolve(LanKeys.saveFileError);
  late final String operationsSection = resolve(LanKeys.operationsSection);
  late final String mapCaption = resolve(LanKeys.mapCaption);
  late final String activeRideCounts = resolve(LanKeys.activeRideCounts);
  late final String latestServiceAreaBookings = resolve(
    LanKeys.latestServiceAreaBookings,
  );
  late final String dispatchSection = resolve(LanKeys.dispatchSection);
  late final String liveRidesIntro = resolve(LanKeys.liveRidesIntro);
  late final String searchRide = resolve(LanKeys.searchRide);
  late final String allRideStatuses = resolve(LanKeys.allRideStatuses);
  late final String allVehicles = resolve(LanKeys.allVehicles);
  late final String serviceAreaActivity = resolve(LanKeys.serviceAreaActivity);
  late final String illustrativeMap = resolve(LanKeys.illustrativeMap);
  String rideCount(int count) => _format(LanKeys.rideCount, {'count': count});
  late final String rideStatus = resolve(LanKeys.rideStatus);
  late final String updated = resolve(LanKeys.updated);
  late final String zoneA = resolve(LanKeys.zoneA);
  late final String zoneB = resolve(LanKeys.zoneB);
  late final String zoneC = resolve(LanKeys.zoneC);
  late final String zoneAToB = resolve(LanKeys.zoneAToB);
  late final String zoneBToC = resolve(LanKeys.zoneBToC);
  late final String zoneAToC = resolve(LanKeys.zoneAToC);
  late final String zoneCToB = resolve(LanKeys.zoneCToB);
  late final String fullDay = resolve(LanKeys.fullDay);
  late final String unassigned = resolve(LanKeys.unassigned);
  late final String mini = resolve(LanKeys.mini);
  late final String suv = resolve(LanKeys.suv);
  late final String driverSection = resolve(LanKeys.driverSection);
  late final String driversIntro = resolve(LanKeys.driversIntro);
  late final String registeredDrivers = resolve(LanKeys.registeredDrivers);
  late final String partnerAccounts = resolve(LanKeys.partnerAccounts);
  late final String availableOrRiding = resolve(LanKeys.availableOrRiding);
  late final String pendingReview = resolve(LanKeys.pendingReview);
  late final String checkLicenses = resolve(LanKeys.checkLicenses);
  late final String accessDisabled = resolve(LanKeys.accessDisabled);
  late final String allStatuses = resolve(LanKeys.allStatuses);
  late final String allApprovals = resolve(LanKeys.allApprovals);
  late final String allDuties = resolve(LanKeys.allDuties);
  late final String searchDrivers = resolve(LanKeys.searchDrivers);
  late final String searchNameVehicle = resolve(LanKeys.searchNameVehicle);
  String driverCount(int count) =>
      _format(LanKeys.driverCount, {'count': count});
  late final String vehicleNumber = resolve(LanKeys.vehicleNumber);
  late final String type = resolve(LanKeys.type);
  late final String approval = resolve(LanKeys.approval);
  late final String dutyStatus = resolve(LanKeys.dutyStatus);
  late final String actions = resolve(LanKeys.actions);
  late final String licenseReview = resolve(LanKeys.licenseReview);
  late final String licenseNotAttached = resolve(LanKeys.licenseNotAttached);
  late final String customerSection = resolve(LanKeys.customerSection);
  late final String customersIntro = resolve(LanKeys.customersIntro);
  late final String registeredRiders = resolve(LanKeys.registeredRiders);
  late final String joinedToday = resolve(LanKeys.joinedToday);
  late final String newAccounts = resolve(LanKeys.newAccounts);
  late final String rodeThisWeek = resolve(LanKeys.rodeThisWeek);
  late final String uniqueCustomers = resolve(LanKeys.uniqueCustomers);
  late final String repeatRiders = resolve(LanKeys.repeatRiders);
  late final String twoOrMoreRides = resolve(LanKeys.twoOrMoreRides);
  late final String searchCustomers = resolve(LanKeys.searchCustomers);
  late final String searchNameCustomerPhone = resolve(
    LanKeys.searchNameCustomerPhone,
  );
  late final String allCustomers = resolve(LanKeys.allCustomers);
  late final String oneRide = resolve(LanKeys.oneRide);
  String customerCount(int count) =>
      _format(LanKeys.customerCount, {'count': count});
  late final String customerId = resolve(LanKeys.customerId);
  late final String mobileNumber = resolve(LanKeys.mobileNumber);
  late final String joined = resolve(LanKeys.joined);
  late final String account = resolve(LanKeys.account);
  late final String active = resolve(LanKeys.active);
  String customerActivity(String phone, int rides) =>
      _format(LanKeys.customerActivity, {'phone': phone, 'rides': rides});
  String joinedOn(String date) => _format(LanKeys.joinedOn, {'date': date});
  late final String pricingSection = resolve(LanKeys.pricingSection);
  late final String pricingIntro = resolve(LanKeys.pricingIntro);
  late final String tariffCard = resolve(LanKeys.tariffCard);
  late final String publishedFares = resolve(LanKeys.publishedFares);
  late final String routeOrPackage = resolve(LanKeys.routeOrPackage);
  late final String tripType = resolve(LanKeys.tripType);
  late final String action = resolve(LanKeys.action);
  late final String oneWay = resolve(LanKeys.oneWay);
  late final String packageLimit = resolve(LanKeys.packageLimit);
  late final String standardTariffs = resolve(LanKeys.standardTariffs);
  late final String standardTariffsHint = resolve(LanKeys.standardTariffsHint);
  late final String miniTariff = resolve(LanKeys.miniTariff);
  late final String suvTariff = resolve(LanKeys.suvTariff);
  late final String vehicleFares = resolve(LanKeys.vehicleFares);
  late final String faresInRupees = resolve(LanKeys.faresInRupees);
  late final String miniFare = resolve(LanKeys.miniFare);
  late final String suvFare = resolve(LanKeys.suvFare);
  late final String invalidFare = resolve(LanKeys.invalidFare);
  late final String pricesSaved = resolve(LanKeys.pricesSaved);
  late final String pricesFailed = resolve(LanKeys.pricesFailed);
  late final String whatChanges = resolve(LanKeys.whatChanges);
  late final String futurePrices = resolve(LanKeys.futurePrices);
  late final String upfront = resolve(LanKeys.upfront);
  late final String paymentSection = resolve(LanKeys.paymentSection);
  late final String paymentIntro = resolve(LanKeys.paymentIntro);
  late final String allMethods = resolve(LanKeys.allMethods);
  late final String allGateways = resolve(LanKeys.allGateways);
  late final String disputed = resolve(LanKeys.disputed);
  late final String reviewOneDispute = resolve(LanKeys.reviewOneDispute);
  late final String responseSubmitted = resolve(LanKeys.responseSubmitted);
  late final String payment = resolve(LanKeys.payment);
  late final String gatewayId = resolve(LanKeys.gatewayId);
  late final String order = resolve(LanKeys.order);
  late final String ride = resolve(LanKeys.ride);
  late final String rider = resolve(LanKeys.rider);
  late final String gateway = resolve(LanKeys.gateway);
  late final String method = resolve(LanKeys.method);
  late final String amountInr = resolve(LanKeys.amountInr);
  late final String status = resolve(LanKeys.status);
  late final String refundedInr = resolve(LanKeys.refundedInr);
  late final String timeIst = resolve(LanKeys.timeIst);
  late final String capturedCount = resolve(LanKeys.capturedCount);
  late final String awaitingCount = resolve(LanKeys.awaitingCount);
  late final String uncollected = resolve(LanKeys.uncollected);
  late final String oneRefund = resolve(LanKeys.oneRefund);
  String refundCount(int count) =>
      _format(LanKeys.refundCount, {'count': count});
  late final String lastEvent = resolve(LanKeys.lastEvent);
  late final String reviewDispute = resolve(LanKeys.reviewDispute);
  late final String sampleDate = resolve(LanKeys.sampleDate);
  late final String gatewayScope = resolve(LanKeys.gatewayScope);
  late final String searchPayment = resolve(LanKeys.searchPayment);
  late final String searchTransaction = resolve(LanKeys.searchTransaction);
  late final String card = resolve(LanKeys.card);
  late final String upi = resolve(LanKeys.upi);
  late final String razorpay = resolve(LanKeys.razorpay);
  late final String all = resolve(LanKeys.all);
  late final String paymentGatewayId = resolve(LanKeys.paymentGatewayId);
  late final String rideRider = resolve(LanKeys.rideRider);
  late final String gatewayMethod = resolve(LanKeys.gatewayMethod);
  late final String amount = resolve(LanKeys.amount);
  late final String time = resolve(LanKeys.time);
  late final String view = resolve(LanKeys.view);
  String showingPage({
    required int first,
    required int last,
    required int total,
  }) => _format(LanKeys.showingPage, {
    'first': first,
    'last': last,
    'total': total,
  });
  String showingTransactions({
    required int first,
    required int last,
    required int total,
  }) => _format(LanKeys.showingTransactions, {
    'first': first,
    'last': last,
    'total': total,
  });
  late final String prev = resolve(LanKeys.prev);
  late final String previousPage = resolve(LanKeys.previousPage);
  late final String next = resolve(LanKeys.next);
  late final String nextPage = resolve(LanKeys.nextPage);
  late final String partiallyRefunded = resolve(LanKeys.partiallyRefunded);
  late final String paymentIntroDetails = resolve(LanKeys.paymentIntroDetails);
  String paymentReference(String id) =>
      _format(LanKeys.paymentReference, {'id': id});
  late final String identifiers = resolve(LanKeys.identifiers);
  late final String identifierHint = resolve(LanKeys.identifierHint);
  late final String gatewayPaymentId = resolve(LanKeys.gatewayPaymentId);
  late final String gatewayOrderId = resolve(LanKeys.gatewayOrderId);
  late final String amountBreakdown = resolve(LanKeys.amountBreakdown);
  late final String gatewayAmounts = resolve(LanKeys.gatewayAmounts);
  late final String capturedAmount = resolve(LanKeys.capturedAmount);
  late final String gatewayFee = resolve(LanKeys.gatewayFee);
  late final String netSettlement = resolve(LanKeys.netSettlement);
  late final String settlementRefunds = resolve(LanKeys.settlementRefunds);
  late final String settlementStatus = resolve(LanKeys.settlementStatus);
  late final String notCaptured = resolve(LanKeys.notCaptured);
  late final String queued = resolve(LanKeys.queued);
  late final String expectedBatch = resolve(LanKeys.expectedBatch);
  late final String refundableAmount = resolve(LanKeys.refundableAmount);
  late final String uncapturedPayment = resolve(LanKeys.uncapturedPayment);
  late final String disputeFirst = resolve(LanKeys.disputeFirst);
  late final String refundAvailable = resolve(LanKeys.refundAvailable);
  late final String partialRefundNote = resolve(LanKeys.partialRefundNote);
  late final String fullRefundNote = resolve(LanKeys.fullRefundNote);
  late final String refundProcessed = resolve(LanKeys.refundProcessed);
  late final String fullReturned = resolve(LanKeys.fullReturned);
  late final String paymentCaptured = resolve(LanKeys.paymentCaptured);
  late final String captureConfirmed = resolve(LanKeys.captureConfirmed);
  late final String paymentAuthorized = resolve(LanKeys.paymentAuthorized);
  String methodAuthorized(String method) =>
      _format(LanKeys.methodAuthorized, {'method': method});
  late final String paymentFailed = resolve(LanKeys.paymentFailed);
  late final String bankDeclined = resolve(LanKeys.bankDeclined);
  late final String authTimeout = resolve(LanKeys.authTimeout);
  late final String awaitingConfirmation = resolve(
    LanKeys.awaitingConfirmation,
  );
  late final String gatewayWait = resolve(LanKeys.gatewayWait);
  late final String orderCreated = resolve(LanKeys.orderCreated);
  String checkoutStarted(String ride) =>
      _format(LanKeys.checkoutStarted, {'ride': ride});
  late final String timeline = resolve(LanKeys.timeline);
  late final String timelineHint = resolve(LanKeys.timelineHint);
  late final String refunds = resolve(LanKeys.refunds);
  late final String fareAdjustment = resolve(LanKeys.fareAdjustment);
  late final String duplicatePayment = resolve(LanKeys.duplicatePayment);
  late final String cancelledRide = resolve(LanKeys.cancelledRide);
  late final String serviceIssue = resolve(LanKeys.serviceIssue);
  late final String other = resolve(LanKeys.other);
  late final String refundConfirmation = resolve(LanKeys.refundConfirmation);
  late final String reviewIntro = resolve(LanKeys.reviewIntro);
  late final String approvalIntro = resolve(LanKeys.approvalIntro);
  late final String confirmationIntro = resolve(LanKeys.confirmationIntro);
  late final String balanceChanged = resolve(LanKeys.balanceChanged);
  late final String fullSection = resolve(LanKeys.fullSection);
  late final String partialSection = resolve(LanKeys.partialSection);
  late final String noBalance = resolve(LanKeys.noBalance);
  late final String backToPayment = resolve(LanKeys.backToPayment);
  late final String processedHeading = resolve(LanKeys.processedHeading);
  late final String refundSummary = resolve(LanKeys.refundSummary);
  late final String fullInr = resolve(LanKeys.fullInr);
  late final String partialInr = resolve(LanKeys.partialInr);
  late final String originalPayment = resolve(LanKeys.originalPayment);
  late final String previouslyRefunded = resolve(LanKeys.previouslyRefunded);
  late final String thisRefund = resolve(LanKeys.thisRefund);
  late final String requestedRefund = resolve(LanKeys.requestedRefund);
  late final String remainingRefundable = resolve(LanKeys.remainingRefundable);
  late final String remainingAfter = resolve(LanKeys.remainingAfter);
  late final String paymentId = resolve(LanKeys.paymentId);
  late final String returnMethod = resolve(LanKeys.returnMethod);
  late final String originalUpi = resolve(LanKeys.originalUpi);
  late final String originalCard = resolve(LanKeys.originalCard);
  late final String sampleGateway = resolve(LanKeys.sampleGateway);
  late final String fullRefund = resolve(LanKeys.fullRefund);
  late final String partialRefund = resolve(LanKeys.partialRefund);
  String returnFull(String amount) =>
      _format(LanKeys.returnFull, {'amount': amount});
  late final String returnCustom = resolve(LanKeys.returnCustom);
  late final String refundRequest = resolve(LanKeys.refundRequest);
  late final String requiredHint = resolve(LanKeys.requiredHint);
  late final String refundType = resolve(LanKeys.refundType);
  late final String refundAmount = resolve(LanKeys.refundAmount);
  late final String matchesBalance = resolve(LanKeys.matchesBalance);
  String refundRange(String maximum) =>
      _format(LanKeys.refundRange, {'maximum': maximum});
  late final String invalidRefund = resolve(LanKeys.invalidRefund);
  late final String chooseFull = resolve(LanKeys.chooseFull);
  late final String requiredReason = resolve(LanKeys.requiredReason);
  late final String reasonHint = resolve(LanKeys.reasonHint);
  late final String internalNote = resolve(LanKeys.internalNote);
  late final String addContext = resolve(LanKeys.addContext);
  late final String financeRequired = resolve(LanKeys.financeRequired);
  late final String approvalNotice = resolve(LanKeys.approvalNotice);
  late final String sendForApproval = resolve(LanKeys.sendForApproval);
  late final String awaitingApprovalTitle = resolve(
    LanKeys.awaitingApprovalTitle,
  );
  late final String verifyRefund = resolve(LanKeys.verifyRefund);
  late final String awaitingApproval = resolve(LanKeys.awaitingApproval);
  late final String requestId = resolve(LanKeys.requestId);
  late final String preparedBy = resolve(LanKeys.preparedBy);
  late final String supportAgent = resolve(LanKeys.supportAgent);
  late final String requestedAt = resolve(LanKeys.requestedAt);
  late final String reason = resolve(LanKeys.reason);
  String approvalAmount(String amount) =>
      _format(LanKeys.approvalAmount, {'amount': amount});
  late final String demoApproval = resolve(LanKeys.demoApproval);
  late final String returnForEdits = resolve(LanKeys.returnForEdits);
  late final String approveSubmit = resolve(LanKeys.approveSubmit);
  String processedAmount(String amount) =>
      _format(LanKeys.processedAmount, {'amount': amount});
  late final String confirmedRefund = resolve(LanKeys.confirmedRefund);
  late final String processed = resolve(LanKeys.processed);
  late final String refundRequestId = resolve(LanKeys.refundRequestId);
  late final String gatewayRefundId = resolve(LanKeys.gatewayRefundId);
  late final String processedAt = resolve(LanKeys.processedAt);
  late final String paymentStatus = resolve(LanKeys.paymentStatus);
  late final String fullyRefunded = resolve(LanKeys.fullyRefunded);
  late final String refundHistory = resolve(LanKeys.refundHistory);
  late final String requestedBy = resolve(LanKeys.requestedBy);
  late final String approvedBy = resolve(LanKeys.approvedBy);
  late final String processedBy = resolve(LanKeys.processedBy);
  late final String downloadReceipt = resolve(LanKeys.downloadReceipt);
  String receiptText({
    required String date,
    required String payment,
    required String ride,
    required String refund,
    required String reference,
    required String amount,
    required String reason,
    required String balance,
  }) => _format(LanKeys.receiptText, {
    'date': date,
    'payment': payment,
    'ride': ride,
    'refund': refund,
    'reference': reference,
    'amount': amount,
    'reason': reason,
    'balance': balance,
  });
  late final String reviewRequest = resolve(LanKeys.reviewRequest);
  late final String financeApproval = resolve(LanKeys.financeApproval);
  late final String confirmation = resolve(LanKeys.confirmation);
  late final String emptyFile = resolve(LanKeys.emptyFile);
  late final String attachedLocally = resolve(LanKeys.attachedLocally);
  late final String filePickerError = resolve(LanKeys.filePickerError);
  late final String sampleEvidence = resolve(LanKeys.sampleEvidence);
  late final String rideReceipt = resolve(LanKeys.rideReceipt);
  late final String receiptAdded = resolve(LanKeys.receiptAdded);
  late final String receiptDetails = resolve(LanKeys.receiptDetails);
  late final String tripLog = resolve(LanKeys.tripLog);
  late final String logAdded = resolve(LanKeys.logAdded);
  late final String logDetails = resolve(LanKeys.logDetails);
  late final String communication = resolve(LanKeys.communication);
  late final String redactHint = resolve(LanKeys.redactHint);
  String attachmentSize(int size) =>
      _format(LanKeys.attachmentSize, {'size': size});
  late final String disputeIntro = resolve(LanKeys.disputeIntro);
  late final String disputeSection = resolve(LanKeys.disputeSection);
  late final String deadline = resolve(LanKeys.deadline);
  late final String deadlineDate = resolve(LanKeys.deadlineDate);
  late final String demoSubmitted = resolve(LanKeys.demoSubmitted);
  late final String evidenceReady = resolve(LanKeys.evidenceReady);
  late final String evidenceIncomplete = resolve(LanKeys.evidenceIncomplete);
  late final String submitted = resolve(LanKeys.submitted);
  late final String notSubmitted = resolve(LanKeys.notSubmitted);
  late final String draftSaved = resolve(LanKeys.draftSaved);
  late final String actionRequired = resolve(LanKeys.actionRequired);
  late final String checklist = resolve(LanKeys.checklist);
  late final String checklistHint = resolve(LanKeys.checklistHint);
  late final String threeReady = resolve(LanKeys.threeReady);
  late final String twoReady = resolve(LanKeys.twoReady);
  late final String missing = resolve(LanKeys.missing);
  late final String ready = resolve(LanKeys.ready);
  late final String upload = resolve(LanKeys.upload);
  late final String privacyHint = resolve(LanKeys.privacyHint);
  late final String response = resolve(LanKeys.response);
  late final String submittedHint = resolve(LanKeys.submittedHint);
  late final String reviewEvidence = resolve(LanKeys.reviewEvidence);
  late final String completeChecklist = resolve(LanKeys.completeChecklist);
  late final String saveDraft = resolve(LanKeys.saveDraft);
  late final String sessionDraft = resolve(LanKeys.sessionDraft);
  late final String submitResponse = resolve(LanKeys.submitResponse);
  late final String disputedAmount = resolve(LanKeys.disputedAmount);
  late final String noService = resolve(LanKeys.noService);
  late final String caseId = resolve(LanKeys.caseId);
  late final String opened = resolve(LanKeys.opened);
  late final String gatewayReference = resolve(LanKeys.gatewayReference);
  late final String gatewayCard = resolve(LanKeys.gatewayCard);
  late final String caseActivity = resolve(LanKeys.caseActivity);
  late final String sampleCase = resolve(LanKeys.sampleCase);
  late final String demoGateway = resolve(LanKeys.demoGateway);
  late final String evidenceAttached = resolve(LanKeys.evidenceAttached);
  late final String evidenceAdded = resolve(LanKeys.evidenceAdded);
  late final String logReady = resolve(LanKeys.logReady);
  late final String caseOpened = resolve(LanKeys.caseOpened);
  late final String gatewayAlert = resolve(LanKeys.gatewayAlert);
  late final String analyticsSection = resolve(LanKeys.analyticsSection);
  late final String financeSection = resolve(LanKeys.financeSection);
  late final String rideOperations = resolve(LanKeys.rideOperations);
  late final String reportIntro = resolve(LanKeys.reportIntro);
  late final String ledgerIntro = resolve(LanKeys.ledgerIntro);
  late final String ledgerHint = resolve(LanKeys.ledgerHint);
  late final String reconciliation = resolve(LanKeys.reconciliation);
  late final String settlementIntro = resolve(LanKeys.settlementIntro);
  late final String settlementHint = resolve(LanKeys.settlementHint);
  late final String performanceIntro = resolve(LanKeys.performanceIntro);
  late final String performanceHint = resolve(LanKeys.performanceHint);
  late final String completedToday = resolve(LanKeys.completedToday);
  late final String excludeLive = resolve(LanKeys.excludeLive);
  late final String earnings = resolve(LanKeys.earnings);
  late final String commissionToday = resolve(LanKeys.commissionToday);
  late final String ridesByDay = resolve(LanKeys.ridesByDay);
  late final String weekScope = resolve(LanKeys.weekScope);
  String dayCount(int day, int count) =>
      _format(LanKeys.dayCount, {'day': day, 'count': count});
  String dayLabel(int day) => _format(LanKeys.dayLabel, {'day': day});
  late final String commissionSchedule = resolve(LanKeys.commissionSchedule);
  late final String perRide = resolve(LanKeys.perRide);
  late final String firstMonth = resolve(LanKeys.firstMonth);
  late final String flatCommission = resolve(LanKeys.flatCommission);
  late final String afterMonth = resolve(LanKeys.afterMonth);
  late final String commissionPercent = resolve(LanKeys.commissionPercent);
  late final String breakdown = resolve(LanKeys.breakdown);
  late final String completed = resolve(LanKeys.completed);
  late final String live = resolve(LanKeys.live);
  late final String cancelled = resolve(LanKeys.cancelled);
  late final String openingBalance = resolve(LanKeys.openingBalance);
  late final String opening = resolve(LanKeys.opening);
  late final String otherPayments = resolve(LanKeys.otherPayments);
  late final String capture = resolve(LanKeys.capture);
  String riderRefund(String ride) =>
      _format(LanKeys.riderRefund, {'ride': ride});
  late final String refund = resolve(LanKeys.refund);
  late final String ridePayment = resolve(LanKeys.ridePayment);
  late final String gatewayFees = resolve(LanKeys.gatewayFees);
  late final String fee = resolve(LanKeys.fee);
  late final String bankTransfer = resolve(LanKeys.bankTransfer);
  late final String settlement = resolve(LanKeys.settlement);
  late final String closingBalance = resolve(LanKeys.closingBalance);
  late final String uncleared = resolve(LanKeys.uncleared);
  late final String dayStart = resolve(LanKeys.dayStart);
  late final String moneyIn = resolve(LanKeys.moneyIn);
  late final String gatewayCaptures = resolve(LanKeys.gatewayCaptures);
  late final String moneyOut = resolve(LanKeys.moneyOut);
  late final String outgoingHint = resolve(LanKeys.outgoingHint);
  late final String awaitingTransfer = resolve(LanKeys.awaitingTransfer);
  late final String expectedTransfer = resolve(LanKeys.expectedTransfer);
  late final String matchedReceipt = resolve(LanKeys.matchedReceipt);
  late final String utrMatched = resolve(LanKeys.utrMatched);
  late final String unresolved = resolve(LanKeys.unresolved);
  late final String priorBatch = resolve(LanKeys.priorBatch);
  late final String matched = resolve(LanKeys.matched);
  late final String mismatch = resolve(LanKeys.mismatch);
  late final String differenceTitle = resolve(LanKeys.differenceTitle);
  late final String differenceHint = resolve(LanKeys.differenceHint);
  late final String reviewMismatch = resolve(LanKeys.reviewMismatch);
  late final String batchMismatch = resolve(LanKeys.batchMismatch);
  late final String gatewayStatement = resolve(LanKeys.gatewayStatement);
  late final String bankReceipt = resolve(LanKeys.bankReceipt);
  late final String difference = resolve(LanKeys.difference);
  late final String adjustmentHint = resolve(LanKeys.adjustmentHint);
  late final String receiptUtr = resolve(LanKeys.receiptUtr);
  late final String nextStep = resolve(LanKeys.nextStep);
  late final String checkAdjustments = resolve(LanKeys.checkAdjustments);
  late final String captureRate = resolve(LanKeys.captureRate);
  late final String attemptCount = resolve(LanKeys.attemptCount);
  late final String grossCaptured = resolve(LanKeys.grossCaptured);
  late final String beforeFees = resolve(LanKeys.beforeFees);
  late final String attemptRate = resolve(LanKeys.attemptRate);
  late final String paymentMethods = resolve(LanKeys.paymentMethods);
  late final String methodRate = resolve(LanKeys.methodRate);
  String capturedAttempts(int captured, int attempts) => _format(
    LanKeys.capturedAttempts,
    {'captured': captured, 'attempts': attempts},
  );
  late final String captureNote = resolve(LanKeys.captureNote);
  late final String failureReasons = resolve(LanKeys.failureReasons);
  late final String failureTotal = resolve(LanKeys.failureTotal);
  late final String retryHint = resolve(LanKeys.retryHint);
  late final String reportScope = resolve(LanKeys.reportScope);
  late final String sampleReport = resolve(LanKeys.sampleReport);
  late final String attempts = resolve(LanKeys.attempts);
  late final String totalInr = resolve(LanKeys.totalInr);
  late final String posted = resolve(LanKeys.posted);
  late final String description = resolve(LanKeys.description);
  late final String reference = resolve(LanKeys.reference);
  late final String entryType = resolve(LanKeys.entryType);
  late final String balance = resolve(LanKeys.balance);
  late final String batchId = resolve(LanKeys.batchId);
  late final String expectedDate = resolve(LanKeys.expectedDate);
  late final String expected = resolve(LanKeys.expected);
  late final String received = resolve(LanKeys.received);
  late final String allEntries = resolve(LanKeys.allEntries);
  late final String ledgerEntries = resolve(LanKeys.ledgerEntries);
  late final String settlementBatches = resolve(LanKeys.settlementBatches);
  late final String settlementScope = resolve(LanKeys.settlementScope);
  late final String searchReference = resolve(LanKeys.searchReference);
  late final String searchBatch = resolve(LanKeys.searchBatch);
  late final String clearingNote = resolve(LanKeys.clearingNote);
  late final String classic = resolve(LanKeys.classic);
  late final String classicIntro = resolve(LanKeys.classicIntro);
  late final String royal = resolve(LanKeys.royal);
  late final String royalIntro = resolve(LanKeys.royalIntro);
  late final String night = resolve(LanKeys.night);
  late final String nightIntro = resolve(LanKeys.nightIntro);
  late final String themeSaved = resolve(LanKeys.themeSaved);
  late final String themeFailed = resolve(LanKeys.themeFailed);
  late final String pendingChange = resolve(LanKeys.pendingChange);
  late final String currentTheme = resolve(LanKeys.currentTheme);
  String replaceTheme(String current, String selected) =>
      _format(LanKeys.replaceTheme, {'current': current, 'selected': selected});
  late final String onlyDriver = resolve(LanKeys.onlyDriver);
  late final String onlyRider = resolve(LanKeys.onlyRider);
  late final String activeDriver = resolve(LanKeys.activeDriver);
  late final String activeRider = resolve(LanKeys.activeRider);
  late final String applyDriver = resolve(LanKeys.applyDriver);
  late final String applyRider = resolve(LanKeys.applyRider);
  late final String themeIntro = resolve(LanKeys.themeIntro);
  late final String appearanceSection = resolve(LanKeys.appearanceSection);
  late final String themeHint = resolve(LanKeys.themeHint);
  late final String current = resolve(LanKeys.current);
  late final String darkAppearance = resolve(LanKeys.darkAppearance);
  late final String lightAppearance = resolve(LanKeys.lightAppearance);
  late final String usedByDriver = resolve(LanKeys.usedByDriver);
  late final String usedByRider = resolve(LanKeys.usedByRider);
  late final String selected = resolve(LanKeys.selected);
  late final String selectTheme = resolve(LanKeys.selectTheme);
  late final String driverTag = resolve(LanKeys.driverTag);
  late final String riderTag = resolve(LanKeys.riderTag);
  late final String pickupRequest = resolve(LanKeys.pickupRequest);
  late final String rideEstimate = resolve(LanKeys.rideEstimate);
  late final String sampleRoute = resolve(LanKeys.sampleRoute);
  late final String acceptRide = resolve(LanKeys.acceptRide);
  late final String bookRide = resolve(LanKeys.bookRide);
  late final String snapshotDate = resolve(LanKeys.snapshotDate);
  late final String settlementPeriod = resolve(LanKeys.settlementPeriod);
  late final String december = resolve(LanKeys.december);
  late final String am = resolve(LanKeys.am);
  late final String pm = resolve(LanKeys.pm);
  late final String navRides = resolve(LanKeys.navRides);
  late final String navDrivers = resolve(LanKeys.navDrivers);
  late final String navReports = resolve(LanKeys.navReports);
  late final String settings = resolve(LanKeys.settings);
  late final String vehicleMaster = resolve(LanKeys.vehicleMaster);
  late final String legalContent = resolve(LanKeys.legalContent);
  late final String poweredBy = resolve(LanKeys.poweredBy);
  late final String addDriver = resolve(LanKeys.addDriver);
  late final String driverDocuments = resolve(LanKeys.driverDocuments);
  late final String driverPhoto = resolve(LanKeys.driverPhoto);
  late final String vehiclePhoto = resolve(LanKeys.vehiclePhoto);
  late final String drivingLicense = resolve(LanKeys.drivingLicense);
  late final String identityProof = resolve(LanKeys.identityProof);
  late final String vehicleRegistration = resolve(LanKeys.vehicleRegistration);
  late final String uploadDocument = resolve(LanKeys.uploadDocument);
  late final String openDocument = resolve(LanKeys.openDocument);
  late final String fullName = resolve(LanKeys.fullName);
  late final String phoneNumber = resolve(LanKeys.phoneNumber);
  late final String licenseNumber = resolve(LanKeys.licenseNumber);
  late final String bankAccount = resolve(LanKeys.bankAccount);
  late final String ifscCode = resolve(LanKeys.ifscCode);
  late final String saveDriver = resolve(LanKeys.saveDriver);
  late final String driverCreated = resolve(LanKeys.driverCreated);
  late final String assignDriver = resolve(LanKeys.assignDriver);
  late final String rideDetails = resolve(LanKeys.rideDetails);
  late final String passengerName = resolve(LanKeys.passengerName);
  late final String pickupLocation = resolve(LanKeys.pickupLocation);
  late final String dropLocation = resolve(LanKeys.dropLocation);
  late final String distance = resolve(LanKeys.distance);
  late final String preferredVehicle = resolve(LanKeys.preferredVehicle);
  late final String availableDrivers = resolve(LanKeys.availableDrivers);
  late final String noAvailableDrivers = resolve(LanKeys.noAvailableDrivers);
  late final String notificationPending = resolve(LanKeys.notificationPending);
  late final String rideAssigned = resolve(LanKeys.rideAssigned);
  late final String selectDriver = resolve(LanKeys.selectDriver);
  late final String addFixedPrice = resolve(LanKeys.addFixedPrice);
  late final String allPriceStatuses = resolve(LanKeys.allPriceStatuses);
  late final String disable = resolve(LanKeys.disable);
  late final String enable = resolve(LanKeys.enable);
  late final String priceRevision = resolve(LanKeys.priceRevision);
  late final String addVehicle = resolve(LanKeys.addVehicle);
  late final String vehicleName = resolve(LanKeys.vehicleName);
  late final String vehicleImage = resolve(LanKeys.vehicleImage);
  late final String vehicleSaved = resolve(LanKeys.vehicleSaved);
  late final String vehicleInUse = resolve(LanKeys.vehicleInUse);
  late final String lightBackground = resolve(LanKeys.lightBackground);
  late final String darkBackground = resolve(LanKeys.darkBackground);
  late final String appearance = resolve(LanKeys.appearance);
  late final String termsConditions = resolve(LanKeys.termsConditions);
  late final String privacyPolicy = resolve(LanKeys.privacyPolicy);
  late final String editContent = resolve(LanKeys.editContent);
  late final String htmlContent = resolve(LanKeys.htmlContent);
  late final String saveContent = resolve(LanKeys.saveContent);
  late final String contentHint = resolve(LanKeys.contentHint);
  late final String contentSaved = resolve(LanKeys.contentSaved);
  late final String userName = resolve(LanKeys.userName);
  late final String requiredField = resolve(LanKeys.requiredField);
  late final String inactive = resolve(LanKeys.inactive);
}
