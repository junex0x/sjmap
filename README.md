# SJMap — iReloc Việt hoá và tốc độ di chuyển thật

SJMap là bản phát triển tiếng Việt dựa trên ý tưởng, cấu trúc chuỗi giao diện và giấy phép của dự án mã nguồn mở [copymuse/iReloc](https://github.com/copymuse/iReloc). Dự án gốc cũng ghi nguồn từ Reukix/Reloc. Mã nguồn SJMap phát hành theo **AGPL-3.0**; xem `LICENSE-NOTICE.md`.

> Chỉ dùng để phát triển, kiểm thử và nghiên cứu trên thiết bị của chính bạn. Không dùng để gian lận chấm công, qua mặt ứng dụng chia sẻ vị trí, trò chơi hoặc bất kỳ dịch vụ nào.

## Đã có

- Việt hoá 100% giao diện SJMap: Vị trí, Đã lưu, Cài đặt, Chẩn đoán, thông báo, lỗi, quyền vị trí và Phím tắt.
- `Resources/vi.lproj/Localizable.strings`: bản dịch tiếng Việt cho toàn bộ khóa chuỗi của iReloc hiện tại, cộng khóa xe máy/tốc độ/phím tắt mới.
- Ba chế độ **Đi bộ**, **Xe máy**, **Ô tô**.
- Tốc độ hành trình và giới hạn riêng:
  - Đi bộ: mặc định 5 km/h, giới hạn 2–10 km/h.
  - Xe máy: mặc định 35 km/h, giới hạn 10–80 km/h.
  - Ô tô: mặc định 50 km/h, giới hạn 10–120 km/h.
- Tăng tốc, giảm tốc và độ giật có giới hạn vật lý, không nhảy tốc độ tức thời.
- Dao động tốc độ tự nhiên chậm.
- Giảm tốc trước cua theo góc cua và khoảng cách phanh.
- Dừng chờ giao thông/nghỉ ngắn ngẫu nhiên, có thể tắt.
- Hiển thị tốc độ hiện tại theo km/h và trạng thái tăng/giảm/dừng.
- Trang mô phỏng web tiếng Việt trong `simulator/index.html` để xem đồ thị tốc độ trước khi build iOS.

## Điểm quan trọng về MFi và IPA

Repo này **không chứa** chứng chỉ MFi, khóa riêng, thông tin xác thực phụ kiện, IPA chứa credential hay khóa ký Apple. Vì vậy mã SJMap trong repo là phần ứng dụng Việt hoá + bộ máy tốc độ + giao diện kiểm thử; muốn nối kênh phụ kiện ảo của iReloc cần tích hợp mã thượng nguồn hợp lệ và thông tin xác thực mà bạn có quyền sử dụng. Không tải IPA trôi nổi, không mua IPA từ người bán lại.

## Build bằng Xcode

1. Cài Xcode trên Mac.
2. Cài XcodeGen: `brew install xcodegen`.
3. Trong thư mục repo chạy `xcodegen generate`.
4. Mở `SJMap.xcodeproj`, chọn Team ký của bạn, đổi Bundle Identifier nếu trùng.
5. Chạy trên iPhone thật để kiểm thử giao diện và tốc độ.

Ký bằng Apple ID miễn phí thường hết hạn khoảng 7 ngày. Tài khoản Apple Developer trả phí cho thời hạn dài hơn và phân phối TestFlight/App Store theo quy định Apple.

## Cài tự ký

Build IPA chưa ký từ Xcode Archive hoặc dùng AltStore/SideStore/Sideloadly để ký bằng Apple ID của chính bạn. Chỉ nhập mật khẩu trong công cụ chính thức trên máy tính của bạn; không gửi mật khẩu, chứng chỉ hoặc khóa riêng cho người khác.

## Kiểm thử

```bash
python3 tests/test_speed_profile.py
```

Mở `simulator/index.html` để thử Đi bộ/Xe máy/Ô tô, xem tốc độ tăng giảm, dừng chờ và cua chậm.

## Giới hạn

- Chưa kiểm chứng trên iPhone thật trong môi trường tạo repo này.
- Chưa đóng IPA vì môi trường không có Xcode/macOS và repo không chứa credential MFi.
- Chuỗi cứng trong mã thượng nguồn cần thay bằng khóa trong `Localizable.strings`; danh sách khóa bổ sung đã nằm cuối tệp tiếng Việt.
- Apple có thể thay đổi hành vi vị trí phụ kiện/mô phỏng trong bản iOS mới.

## Nguồn và giấy phép

- Thượng nguồn: https://github.com/copymuse/iReloc
- Dự án gốc được thượng nguồn ghi nhận: Reukix/Reloc
- Giấy phép: AGPL-3.0
