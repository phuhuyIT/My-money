// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'MyMoney';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get navStats => 'Thống kê';

  @override
  String get navAccounts => 'Tài khoản';

  @override
  String get navBudgets => 'Ngân sách';

  @override
  String get actionSave => 'Lưu';

  @override
  String get actionCancel => 'Hủy';

  @override
  String get actionDelete => 'Xóa';

  @override
  String get actionEdit => 'Sửa';

  @override
  String get actionAdd => 'Thêm';

  @override
  String get actionClose => 'Đóng';

  @override
  String get actionClear => 'Xóa hết';

  @override
  String get actionReset => 'Đặt lại';

  @override
  String get actionArchive => 'Lưu trữ';

  @override
  String get actionRestore => 'Khôi phục';

  @override
  String get actionConfirm => 'Xác nhận';

  @override
  String get commonAll => 'Tất cả';

  @override
  String get commonToday => 'Hôm nay';

  @override
  String get commonUnknown => 'Không rõ';

  @override
  String get commonNotes => 'Ghi chú';

  @override
  String get commonDate => 'Ngày';

  @override
  String get commonTime => 'Giờ';

  @override
  String get commonAmount => 'Số tiền';

  @override
  String commonErrorGeneric(String error) {
    return 'Đã xảy ra lỗi: $error';
  }

  @override
  String get txTypeExpense => 'Chi tiêu';

  @override
  String get txTypeIncome => 'Thu nhập';

  @override
  String get txTypeTransfer => 'Chuyển khoản';

  @override
  String get txTypeAdjustment => 'Điều chỉnh số dư';

  @override
  String get txSummaryIncome => 'Thu nhập';

  @override
  String get txSummaryExpense => 'Chi tiêu';

  @override
  String get txSummaryNet => 'Chênh lệch';

  @override
  String get txViewDaily => 'Danh sách';

  @override
  String get txViewCalendar => 'Lịch';

  @override
  String get txSearchHint => 'Tìm ghi chú, danh mục, tài khoản...';

  @override
  String get txFilterAccount => 'Tài khoản';

  @override
  String get txFilterCategory => 'Danh mục';

  @override
  String get txFilterAllAccounts => 'Tất cả tài khoản';

  @override
  String get txFilterAllCategories => 'Tất cả danh mục';

  @override
  String get txEmptyTitle => 'Chưa có giao dịch trong kỳ này';

  @override
  String get txEmptySubtitle =>
      'Nhấn + để ghi chép chi tiêu, thu nhập hoặc chuyển khoản.';

  @override
  String get txDayEmpty => 'Không có giao dịch trong ngày này';

  @override
  String get txCyclePrevious => 'Kỳ trước';

  @override
  String get txCycleNext => 'Kỳ sau';

  @override
  String get txCycleJumpCurrent => 'Về kỳ hiện tại';

  @override
  String get txDeleteConfirmTitle => 'Xóa giao dịch?';

  @override
  String get txDeleteConfirmBody =>
      'Giao dịch sẽ bị xóa vĩnh viễn và số dư tài khoản sẽ được tính lại.';

  @override
  String get fastEntryNewTitle => 'Giao dịch mới';

  @override
  String get fastEntryEditTitle => 'Sửa giao dịch';

  @override
  String get fastEntryAccount => 'Tài khoản';

  @override
  String get fastEntryFromAccount => 'Từ tài khoản';

  @override
  String get fastEntryToAccount => 'Đến tài khoản';

  @override
  String get fastEntryCategory => 'Danh mục';

  @override
  String get fastEntrySelectCategory => 'Chọn danh mục';

  @override
  String get fastEntryNoteHint => 'Thêm ghi chú (tùy chọn)';

  @override
  String get fastEntryReceipt => 'Hóa đơn';

  @override
  String get fastEntryAttachReceipt => 'Đính kèm ảnh';

  @override
  String get fastEntryCamera => 'Chụp ảnh';

  @override
  String get fastEntryGallery => 'Chọn từ thư viện';

  @override
  String get fastEntryRemoveReceipt => 'Gỡ bỏ';

  @override
  String get fastEntryViewReceipt => 'Xem ảnh hóa đơn';

  @override
  String get fastEntryReceiptLoadError => 'Không thể hiển thị ảnh hóa đơn.';

  @override
  String get fastEntryValidationAmount => 'Vui lòng nhập số tiền lớn hơn 0.';

  @override
  String get fastEntryValidationAccounts => 'Vui lòng chọn tài khoản.';

  @override
  String get fastEntryValidationTransferSame =>
      'Tài khoản nguồn và đích phải khác nhau.';

  @override
  String get fastEntryValidationCategory => 'Vui lòng chọn danh mục.';

  @override
  String get fastEntryAdjustmentReadonlyNotice =>
      'Không thể đổi giao dịch điều chỉnh sang loại khác. Bạn có thể xóa hoặc đối soát lại số dư.';

  @override
  String get fastEntrySaved => 'Đã lưu giao dịch';

  @override
  String get fastEntryDeleted => 'Đã xóa giao dịch';

  @override
  String get categoryPickerTitle => 'Chọn danh mục';

  @override
  String categoryUseParent(String name) {
    return 'Dùng trực tiếp \"$name\"';
  }

  @override
  String get accountsNetWorth => 'Tổng tài sản ròng';

  @override
  String get accountsAssets => 'Tài sản';

  @override
  String get accountsLiabilities => 'Nợ';

  @override
  String get accountsQuickTransfer => 'Chuyển khoản nhanh';

  @override
  String get accountsAddAccount => 'Thêm tài khoản';

  @override
  String get accountsEditAccount => 'Sửa tài khoản';

  @override
  String get accountsGroupCash => 'Tiền mặt';

  @override
  String get accountsGroupBank => 'Ngân hàng';

  @override
  String get accountsGroupEwallet => 'Ví điện tử';

  @override
  String get accountsGroupSavings => 'Tiết kiệm';

  @override
  String accountsArchivedSection(int count) {
    return 'Tài khoản đã lưu trữ ($count)';
  }

  @override
  String get accountsEmpty =>
      'Chưa có tài khoản hoạt động. Hãy thêm tài khoản mới.';

  @override
  String get accountFormName => 'Tên tài khoản';

  @override
  String get accountFormNameHint => 'VD: Vietcombank, MoMo, Ví tiền mặt';

  @override
  String get accountFormNameRequired => 'Vui lòng nhập tên tài khoản.';

  @override
  String get accountFormGroup => 'Nhóm tài khoản';

  @override
  String get accountFormInitialBalance => 'Số dư ban đầu (VND)';

  @override
  String get accountFormInitialBalanceInvalid =>
      'Vui lòng nhập số tiền VND nguyên hợp lệ.';

  @override
  String get accountFormIncludeNetWorth => 'Tính vào tổng tài sản ròng';

  @override
  String get accountFormIncludeNetWorthSubtitle =>
      'Bao gồm tài khoản này trong tổng Net Worth';

  @override
  String get accountFormColor => 'Màu sắc';

  @override
  String get accountFormIcon => 'Biểu tượng';

  @override
  String get accountDetailNotFound => 'Không tìm thấy tài khoản';

  @override
  String get accountDetailInitialBalance => 'Số dư ban đầu';

  @override
  String get accountDetailCurrentBalance => 'Số dư hiện tại';

  @override
  String get accountDetailExcludedNetWorth => 'Không tính vào tài sản ròng';

  @override
  String get accountDetailReconcile => 'Đối soát số dư';

  @override
  String get accountDetailTransactions => 'Sổ cái tài khoản';

  @override
  String get accountDetailNoTransactions =>
      'Tài khoản này chưa có giao dịch nào.';

  @override
  String get reconcileTitle => 'Đối soát số dư';

  @override
  String get reconcileCurrentBalance => 'Số dư đang ghi nhận';

  @override
  String get reconcileTargetBalance => 'Số dư thực tế (VND)';

  @override
  String reconcileDeltaPreview(String delta) {
    return 'Bút toán điều chỉnh: $delta';
  }

  @override
  String get reconcileNoChange => 'Số dư hiện tại đã khớp với số dư thực tế.';

  @override
  String get reconcileNoteHint => 'Lý do (VD: Kiểm kê tiền mặt, lãi ngân hàng)';

  @override
  String get reconcileDefaultNote => 'Đối soát số dư';

  @override
  String get reconcileSuccess => 'Đã đối soát số dư';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsGeneralSection => 'Chung';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystem => 'Theo hệ thống';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get settingsThemeSystem => 'Theo hệ thống';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsMonthStartDay => 'Ngày bắt đầu chu kỳ tháng';

  @override
  String settingsMonthStartDaySubtitle(int day) {
    return 'Chu kỳ bắt đầu vào ngày $day hàng tháng';
  }

  @override
  String get settingsLedgerSection => 'Sổ cái & Danh mục';

  @override
  String get settingsManageCategories => 'Quản lý danh mục';

  @override
  String get settingsManageCategoriesSubtitle =>
      'Danh mục chính & danh mục con';

  @override
  String get settingsUpcomingSection => 'Công cụ & Tích hợp';

  @override
  String get settingsImportExport => 'Nhập Realbyte & Xuất Excel/CSV';

  @override
  String get settingsImportExportSubtitle =>
      'Nhập tệp .xlsx/.csv & xuất sổ cái';

  @override
  String get settingsNotificationParser => 'Tự động đọc thông báo ngân hàng';

  @override
  String get settingsNotificationParserSubtitle =>
      'Quy tắc regex & thử nghiệm trực tiếp (Android)';

  @override
  String get settingsCloudBackup => 'Sao lưu Google Drive mã hóa';

  @override
  String get settingsCloudBackupSubtitle =>
      'Tự động sao lưu AES-256-GCM & khôi phục 1 chạm';

  @override
  String get categoriesTitle => 'Danh mục';

  @override
  String get categoriesAddMain => 'Thêm danh mục chính';

  @override
  String get categoriesAddSub => 'Thêm danh mục con';

  @override
  String get categoriesEdit => 'Sửa danh mục';

  @override
  String get categoriesNameEn => 'Tên (Tiếng Anh)';

  @override
  String get categoriesNameVi => 'Tên (Tiếng Việt)';

  @override
  String get categoriesNameRequired =>
      'Vui lòng nhập đầy đủ tên tiếng Anh và tiếng Việt.';

  @override
  String categoriesParentLabel(String name) {
    return 'Danh mục cha: $name';
  }

  @override
  String get categoriesEmpty => 'Chưa có danh mục nào.';

  @override
  String get inboxTitle => 'Hộp thư duyệt giao dịch';

  @override
  String inboxPendingCount(int count) {
    return '$count bản nháp chờ duyệt';
  }

  @override
  String get inboxPlaceholderBody =>
      'Tự động đọc thông báo Android & Hộp thư duyệt sẽ được bật ở Milestone 4.';

  @override
  String get statsPlaceholderBody =>
      'Biểu đồ tròn theo danh mục & biểu đồ dòng tiền 6/12 tháng sẽ được xây dựng ở Milestone 2.';

  @override
  String get budgetsPlaceholderBody =>
      'Ngân sách tổng & theo danh mục (gộp danh mục con) sẽ được xây dựng ở Milestone 2.';

  @override
  String get quickAddTooltip => 'Thêm giao dịch';

  @override
  String get statsPeriodCycle => 'Chu kỳ';

  @override
  String get statsPeriodYear => 'Năm';

  @override
  String get statsPeriodCustom => 'Tùy chọn';

  @override
  String get statsPickDateRange => 'Chọn khoảng ngày';

  @override
  String get statsPreviousYear => 'Năm trước';

  @override
  String get statsNextYear => 'Năm sau';

  @override
  String get statsCategoryBreakdown => 'Cơ cấu danh mục';

  @override
  String get statsCashFlow => 'Dòng tiền';

  @override
  String get statsCashFlow6M => '6T';

  @override
  String get statsCashFlow12M => '12T';

  @override
  String get statsUncategorized => 'Chưa phân loại';

  @override
  String get statsDirectCategory => 'Trực tiếp';

  @override
  String statsTxCount(int count) {
    return '$count giao dịch';
  }

  @override
  String get statsEmptyExpense => 'Chưa có chi tiêu trong kỳ này.';

  @override
  String get statsEmptyIncome => 'Chưa có thu nhập trong kỳ này.';

  @override
  String get statsDrilldownHint =>
      'Chạm danh mục để xem danh mục con và giao dịch';

  @override
  String get statsSubcategories => 'Danh mục con';

  @override
  String get statsAllInCategory => 'Tất cả trong danh mục';

  @override
  String get budgetsOverallTitle => 'Ngân sách tổng tháng';

  @override
  String get budgetsCategorySection => 'Ngân sách theo danh mục';

  @override
  String get budgetsAddBudget => 'Thêm ngân sách';

  @override
  String get budgetsEditBudget => 'Sửa ngân sách';

  @override
  String get budgetsSetOverall => 'Đặt ngân sách tổng';

  @override
  String get budgetsTargetLabel => 'Đối tượng ngân sách';

  @override
  String get budgetsOverallOption => 'Tổng chi tiêu (Tất cả)';

  @override
  String get budgetsMonthlyLimit => 'Hạn mức tháng (VND)';

  @override
  String get budgetsSpent => 'Đã chi';

  @override
  String get budgetsRemaining => 'Còn lại';

  @override
  String budgetsLeftAmount(String amount) {
    return 'Còn $amount';
  }

  @override
  String budgetsOverByAmount(String amount) {
    return 'Vượt $amount';
  }

  @override
  String get budgetsIncludesSubcategories => 'Bao gồm danh mục con';

  @override
  String get budgetsStatusSafe => 'Trong hạn mức';

  @override
  String get budgetsStatusWarning => 'Sắp chạm ngưỡng';

  @override
  String get budgetsStatusExceeded => 'Vượt ngân sách';

  @override
  String get budgetsNoOverall => 'Chưa đặt ngân sách tổng hàng tháng.';

  @override
  String get budgetsEmptyTitle => 'Chưa có ngân sách danh mục';

  @override
  String get budgetsEmptySubtitle =>
      'Thêm ngân sách tháng để theo dõi hạn mức cho từng danh mục chính.';

  @override
  String get budgetsDeleteConfirmTitle => 'Xóa ngân sách?';

  @override
  String get budgetsDeleteConfirmBody =>
      'Thao tác này chỉ xóa hạn mức ngân sách, không ảnh hưởng đến giao dịch.';

  @override
  String get budgetsValidationLimit => 'Vui lòng nhập hạn mức lớn hơn 0.';

  @override
  String get budgetsSaved => 'Đã lưu ngân sách';

  @override
  String get budgetsDeleted => 'Đã xóa ngân sách';

  @override
  String get importExportTitle => 'Nhập & Xuất dữ liệu';

  @override
  String get importSectionTitle => 'Nhập từ Realbyte Money Manager';

  @override
  String get importSectionSubtitle =>
      'Hỗ trợ tệp .xlsx và .csv. Dòng Transfer-Out tự động ánh xạ tài khoản nguồn/đích; các dòng trùng lặp được bỏ qua bằng mã SHA-256.';

  @override
  String get importPickFile => 'Chọn tệp .xlsx / .csv';

  @override
  String importPreviewTitle(String fileName) {
    return 'Xem trước: $fileName';
  }

  @override
  String get importStatReady => 'Sẵn sàng';

  @override
  String get importStatDuplicates => 'Trùng lặp';

  @override
  String get importStatErrors => 'Lỗi';

  @override
  String get importStatSkippedTransferIn => 'Bỏ qua Transfer-In';

  @override
  String get importNewAccounts => 'Tài khoản sẽ tạo mới';

  @override
  String get importNewCategories => 'Danh mục sẽ tạo mới';

  @override
  String importRowErrors(int count) {
    return 'Các dòng bị lỗi ($count)';
  }

  @override
  String get importSampleRows => 'Xem trước các dòng sẽ nhập';

  @override
  String importCommitButton(int count) {
    return 'Xác nhận nhập ($count)';
  }

  @override
  String get importNothingToImport => 'Không có dòng mới nào để nhập.';

  @override
  String importSuccessSummary(
    int imported,
    int duplicates,
    int accounts,
    int categories,
  ) {
    return 'Đã nhập $imported giao dịch (bỏ qua $duplicates trùng, tạo $accounts tài khoản, $categories danh mục).';
  }

  @override
  String get exportSectionTitle => 'Xuất sổ cái';

  @override
  String get exportSectionSubtitle =>
      'Xuất giao dịch ra Excel (.xlsx) hoặc CSV có UTF-8 BOM để mở tiếng Việt chuẩn trên Microsoft Excel.';

  @override
  String get exportScopeAll => 'Tất cả thời gian';

  @override
  String get exportScopeCycle => 'Chu kỳ hiện tại';

  @override
  String get exportXlsxButton => 'Xuất Excel (.xlsx)';

  @override
  String get exportCsvButton => 'Xuất CSV (UTF-8 BOM)';

  @override
  String get exportShareSubject => 'Bản xuất sổ cái MyMoney';

  @override
  String importErrorPrefix(int row, String message) {
    return 'Dòng $row: $message';
  }

  @override
  String get inboxRulesButton => 'Quy tắc';

  @override
  String get inboxDismissAll => 'Bỏ qua tất cả';

  @override
  String get inboxDismissAllConfirmTitle => 'Bỏ qua tất cả bản nháp?';

  @override
  String get inboxDismissAllConfirmBody =>
      'Các bản nháp chờ duyệt sẽ bị ẩn khỏi hộp thư mà không thay đổi sổ cái.';

  @override
  String get inboxPermissionGranted => 'Đã bật quyền đọc thông báo.';

  @override
  String get inboxPermissionMissing =>
      'Hãy cấp quyền đọc thông báo để MyMoney tự động bắt biến động số dư ngân hàng & ví.';

  @override
  String get inboxGrantAccess => 'Cấp quyền';

  @override
  String get inboxSyncNow => 'Đồng bộ ngay';

  @override
  String inboxSyncedCount(int count) {
    return 'Đã lấy thêm $count bản nháp thông báo mới.';
  }

  @override
  String get inboxNonAndroidNotice =>
      'Tính năng tự động đọc thông báo chỉ hoạt động trên Android. Bạn vẫn có thể quản lý và thử nghiệm quy tắc regex tại đây.';

  @override
  String get inboxEmptyTitle => 'Không có bản nháp chờ duyệt';

  @override
  String get inboxEmptySubtitle =>
      'Thông báo ngân hàng khớp quy tắc sẽ xuất hiện tại đây để bạn duyệt trước khi ghi sổ.';

  @override
  String get inboxApprove => 'Duyệt ghi sổ';

  @override
  String get inboxDismiss => 'Bỏ qua';

  @override
  String get inboxApproveSheetTitle => 'Duyệt bản nháp';

  @override
  String get inboxApprovedSuccess => 'Đã duyệt và thêm giao dịch vào sổ cái.';

  @override
  String get rulesTitle => 'Quy tắc phân tích';

  @override
  String get rulesAddRule => 'Thêm quy tắc';

  @override
  String get rulesEditRule => 'Sửa quy tắc';

  @override
  String get rulesPresetsTitle => 'Mẫu ngân hàng phổ biến';

  @override
  String get rulesLiveTesterTitle => 'Thử nghiệm Regex trực tiếp';

  @override
  String get rulesSamplePackage => 'Tên gói ứng dụng mẫu';

  @override
  String get rulesSampleText => 'Nội dung thông báo mẫu';

  @override
  String get rulesTestNoMatch =>
      'Không có quy tắc đang bật nào khớp với thông báo này.';

  @override
  String rulesTestMatched(String ruleName) {
    return 'Khớp: $ruleName';
  }

  @override
  String rulesTestDedupHash(String hash) {
    return 'Mã chống trùng 60s: $hash';
  }

  @override
  String get rulesEmptyTitle => 'Chưa có quy tắc nào';

  @override
  String get rulesEmptySubtitle =>
      'Chọn mẫu ngân hàng ở trên hoặc nhấn + để tạo quy tắc regex.';

  @override
  String get rulesFormName => 'Tên quy tắc';

  @override
  String get rulesFormPackage => 'Tên gói Android (hoặc *)';

  @override
  String get rulesFormRegex => 'Biểu thức Regex';

  @override
  String get rulesFormAmountGroup => 'Nhóm bắt số tiền';

  @override
  String get rulesFormNoteGroup => 'Nhóm bắt ghi chú (tùy chọn)';

  @override
  String get rulesFormDirectionMode => 'Chế độ xác định thu/chi';

  @override
  String get rulesDirKeyword => 'Từ khóa';

  @override
  String get rulesDirSign => 'Dấu (+/-)';

  @override
  String get rulesDirFixedExpense => 'Luôn là Chi tiêu';

  @override
  String get rulesDirFixedIncome => 'Luôn là Thu nhập';

  @override
  String get rulesFormIncomeKeywords => 'Từ khóa thu nhập (phân cách dấu phẩy)';

  @override
  String get rulesFormExpenseKeywords =>
      'Từ khóa chi tiêu (phân cách dấu phẩy)';

  @override
  String get rulesFormDefaultAccount => 'Tài khoản mặc định (tùy chọn)';

  @override
  String get rulesFormDefaultCategory => 'Danh mục mặc định (tùy chọn)';

  @override
  String get rulesFormValidationRequired =>
      'Vui lòng nhập tên quy tắc, gói ứng dụng và regex hợp lệ.';

  @override
  String rulesFormValidationRegex(String error) {
    return 'Regex không hợp lệ: $error';
  }

  @override
  String get rulesDeleteConfirmTitle => 'Xóa quy tắc?';

  @override
  String get rulesDeleteConfirmBody =>
      'Các bản nháp và giao dịch đã lưu không bị ảnh hưởng.';

  @override
  String get rulesSaved => 'Đã lưu quy tắc phân tích';

  @override
  String get widgetExpenseBtn => '+ Chi tiêu';

  @override
  String get widgetIncomeBtn => '+ Thu nhập';

  @override
  String get backupTitle => 'Sao lưu đám mây';

  @override
  String get backupAccountSection => 'Tài khoản Google Drive';

  @override
  String get backupSignedOut => 'Chưa đăng nhập Google Drive';

  @override
  String backupSignedInAs(String email) {
    return 'Đang đăng nhập: $email';
  }

  @override
  String get backupSignInButton => 'Đăng nhập Google';

  @override
  String get backupSignOutButton => 'Đăng xuất';

  @override
  String get backupOAuthHint =>
      'Lưu riêng trong Google Drive appDataFolder. Cần cấu hình Android OAuth Client ID cho com.mymoney.app + SHA-1 (xem docs/google-drive-setup.md).';

  @override
  String get backupEncryptionSection => 'Mã hóa & Lịch tự động';

  @override
  String get backupPassphraseLabel => 'Mật khẩu mã hóa';

  @override
  String get backupPassphraseHint =>
      'Dùng cho AES-256-GCM + PBKDF2 (100.000 vòng)';

  @override
  String get backupPassphraseWarning =>
      'Mã hóa đầu-cuối: nếu quên mật khẩu này, bản sao lưu sẽ không thể giải mã.';

  @override
  String get backupPassphraseRequired => 'Vui lòng nhập mật khẩu mã hóa.';

  @override
  String get backupAutoToggleTitle => 'Tự động sao lưu hàng ngày';

  @override
  String get backupAutoToggleSubtitle =>
      'Chạy nền trên Android khi có kết nối mạng';

  @override
  String get backupAutoNonAndroid =>
      'Lịch sao lưu nền chỉ hỗ trợ Android. Sao lưu & khôi phục thủ công vẫn hoạt động tại đây.';

  @override
  String get backupActionsSection => 'Sao lưu & Khôi phục 1 chạm';

  @override
  String backupLastLocal(String time) {
    return 'Lần sao lưu gần nhất: $time';
  }

  @override
  String get backupNever => 'Chưa từng';

  @override
  String get backupRemoteNone => 'Chưa có bản sao lưu trên Google Drive.';

  @override
  String backupRemoteAvailable(String time) {
    return 'Đã có bản sao lưu đám mây ($time)';
  }

  @override
  String get backupRefreshStatus => 'Làm mới trạng thái';

  @override
  String get backupNowButton => 'Sao lưu ngay';

  @override
  String get backupRestoreButton => 'Khôi phục 1 chạm';

  @override
  String get backupRestoreConfirmTitle => 'Khôi phục từ Google Drive?';

  @override
  String get backupRestoreConfirmBody =>
      'Dữ liệu hiện tại sẽ được thay thế bằng bản sao lưu mã hóa trên Drive. Bản sao an toàn .bak được giữ lại cho đến khi kiểm tra toàn vẹn thành công.';

  @override
  String backupSuccessMessage(int receipts) {
    return 'Sao lưu thành công (đã tải lên $receipts hóa đơn mới).';
  }

  @override
  String backupRestoreSuccessMessage(int transactions, int receipts) {
    return 'Khôi phục thành công ($transactions giao dịch, $receipts hóa đơn).';
  }
}
