# Tích hợp vào iReloc thượng nguồn

1. Fork hoặc clone `copymuse/iReloc` theo AGPL-3.0, giữ nguyên thông báo giấy phép và nguồn Reukix/Reloc.
2. Chép `Resources/vi.lproj` vào thư mục tài nguyên của ứng dụng.
3. Thêm trường hợp `vi` vào `AppLanguage`, tiêu đề `Tiếng Việt`, locale `vi`, mã phân giải `vi`, ngôn ngữ tìm kiếm `vi,en`.
4. Đặt tiếng Việt làm mặc định cho bản SJMap hoặc chọn trong Cài đặt → Ngôn ngữ.
5. Thêm `motorbike` vào `RouteTransportPreset` với biểu tượng `motorcycle.fill` nếu iOS đích hỗ trợ, mặc định 35 km/h, giới hạn 10–80 km/h, tăng tốc 2,2 m/s², giảm tốc 3,2 m/s², dao động 6%, hệ số cua gắt 0,42.
6. Dùng `RealisticSpeedEngine` trong vòng cập nhật lộ trình/cần điều khiển, truyền góc cua sắp tới và khoảng cách tới cua.
7. Hiển thị `speedState.displaySpeed` và trạng thái Đang tăng tốc/Đang giảm tốc/Đang dừng chờ.
8. Thay mọi chuỗi cứng tiếng Trung/Anh trong giao diện bằng khóa `L10n.tr(...)`; khóa bổ sung nằm cuối `Localizable.strings`.
9. Không commit chứng chỉ MFi, khóa riêng, tệp `.p12`, provisioning profile cá nhân hoặc IPA chứa credential.
10. Build trên Mac/Xcode, tự ký bằng tài khoản của bạn và kiểm thử trên thiết bị của bạn.
