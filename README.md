# Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp

> **Nhóm chuyên môn:** Bán lẻ, POS, Kho vận & Chuỗi cung ứng | **Kho độc lập:** `vbc-official/rtl-drop-shipping-fulfillment-sla` | **Giấy phép:** MIT

Thiết lập quy trình vận hành mô hình Dropshipping (bán hàng không qua kho trung gian, NCC giao thẳng cho khách), quản lý luồng đơn hàng, đồng bộ tồn kho ảo và kiểm soát SLA đóng gói/giao hàng của nhà cung cấp.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp bán lẻ muốn mở rộng danh mục hàng hóa (Long-tail SKU, hàng cồng kềnh, giá trị cao) mà không muốn bỏ vốn ôm tồn kho.
- Triển khai mô hình cộng tác viên hoặc liên kết trực tiếp với kho của nhà sản xuất/nhà phân phối để họ tự đóng gói và giao vận.
- Cần kiểm soát chặt chẽ tiến độ giao hàng (SLA) của đối tác Dropship để không làm ảnh hưởng đến uy tín thương hiệu hoặc chỉ số sao quả tạ trên sàn TMĐT.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `rtl-drop-shipping-fulfillment-sla` để thực hiện: Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Thương mại 2005 về mua bán hàng hóa, đại lý và trách nhiệm bảo vệ quyền lợi người tiêu dùng khi giao hàng qua bên thứ ba.
- Quy định về Thời gian chuẩn bị hàng (DTS - Days to Ship) và Tỷ lệ giao hàng trễ (LSR - Late Shipment Rate) của các sàn TMĐT.
- Quy định về xuất hóa đơn GTGT trong giao dịch mua bán qua trung gian (NCC xuất cho doanh nghiệp bán lẻ, doanh nghiệp bán lẻ xuất cho khách hàng cuối).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Danh sách NCC Dropship** | Năng lực đóng gói hàng ngày, giờ cắt đơn (Cut-off time), kho xuất phát hàng và chính sách bảo hành/đổi trả. |
| **Dữ liệu đơn hàng & Mã vận đơn** | Luồng chuyển tiếp thông tin đơn hàng (đơn vị vận chuyển, mã vận đơn PDF nếu là đơn sàn TMĐT) cho NCC. |
| **Cam kết mức dịch vụ (SLA)** | Thời gian tối đa từ lúc nhận đơn đến lúc bàn giao bưu cục (ví dụ trong 24h), tỷ lệ hủy đơn tối đa và quy định đóng gói thương hiệu (Blind Shipping). |
| **Cơ chế đối soát công nợ** | Chu kỳ đối soát đơn thành công/hoàn hàng và phương thức thanh toán giữa doanh nghiệp và NCC Dropship. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Danh sách NCC Dropship": "<Năng lực đóng gói hàng ngày, giờ cắt đơn (Cut-of>",
  "Dữ liệu đơn hàng & Mã vận đơn": "<Luồng chuyển tiếp thông tin đơn hàng (đơn vị vận>",
  "Cam kết mức dịch vụ (SLA)": "<Thời gian tối đa từ lúc nhận đơn đến lúc bàn gia>",
  "Cơ chế đối soát công nợ": "<Chu kỳ đối soát đơn thành công/hoàn hàng và phươ>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Ký thỏa thuận SLA và quy chuẩn đóng gói (Blind Shipping)
  - Ký hợp đồng Dropship quy định rõ: Cut-off time nhận đơn trong ngày (ví dụ 14h00), thời gian bàn giao vận chuyển tối đa (SLA 24h), và mức phạt nếu trễ SLA hoặc hết hàng đột xuất.
  - Yêu cầu NCC thực hiện Blind Shipping: sử dụng bao bì trung tính hoặc bao bì của doanh nghiệp, tuyệt đối không chèn tờ rơi, hotline hoặc bảng giá gốc của NCC vào gói hàng.

### Bước 2: Thiết lập luồng đồng bộ tồn kho ảo và đẩy đơn tự động
  - Nhận file cập nhật tồn kho hàng ngày (hoặc qua API/Google Sheets chia sẻ) từ NCC và cài đặt Buffer Stock cao hơn hàng kho nhà (ví dụ >= 5-10 sản phẩm) để phòng NCC bán hết cho khách khác.
  - Tự động đẩy thông tin đơn hàng (SKU, số lượng, phiếu in vận đơn) sang cổng thông tin hoặc nhóm xử lý của NCC ngay khi đơn được xác nhận.

### Bước 3: Giám sát SLA bàn giao vận chuyển hàng ngày
  - Theo dõi trạng thái 'Đã bàn giao cho ĐVVC' (Picked up) trên hệ thống trước giờ Cut-off hoặc mốc SLA 24h.
  - Gửi cảnh báo tự động cho NCC đối với các đơn quá 12-18h chưa có trạng thái lấy hàng để kịp thời xử lý trước khi bị sàn TMĐT hủy tự động.

### Bước 4: Quản lý hàng hoàn, khiếu nại và bảo hành
  - Quy định rõ địa chỉ nhận hàng hoàn (về thẳng kho NCC hay về kho doanh nghiệp) và quy trình NCC quay video mở hàng hoàn để đối soát.
  - Xác định trách nhiệm chi phí ship 2 chiều: nếu hoàn do lỗi NCC (giao sai, thiếu, hàng lỗi) thì NCC chịu 100% cước phí và phạt hợp đồng.

### Bước 5: Đối soát đơn giao thành công và thanh toán công nợ Dropship
  - Cuối kỳ (tuần/tháng), xuất danh sách các đơn đã ở trạng thái 'Giao thành công' (và hết hạn đổi trả) để tính tiền hàng phải trả cho NCC.
  - Cấn trừ các khoản phạt vi phạm SLA, phí hoàn do lỗi NCC (nếu có), nhận hóa đơn GTGT đầu vào từ NCC và thực hiện thanh toán.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Tỷ lệ giao hàng đúng SLA (On-time Dispatch Rate) = (Số đơn NCC bàn giao ĐVVC trong khung SLA cam kết / Tổng số đơn chuyển cho NCC) * 100%. Ngưỡng yêu cầu >= 98%.
- Tỷ lệ hủy đơn do hết hàng NCC (Dropship Stockout Rate) = (Số đơn phải hủy do NCC báo hết hàng / Tổng số đơn chuyển cho NCC) * 100%. Ngưỡng tối đa <= 1%.
- Quy tắc Chống lộ nguồn (Blind Shipping Rule): 0% tài liệu quảng cáo, tem nhãn giá gốc hoặc thông tin liên hệ của NCC được phép xuất hiện trong kiện hàng gửi khách.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Không đồng bộ tồn kho kịp thời với NCC dẫn đến khách đặt hàng xong nhưng NCC báo hết hàng, làm tăng tỷ lệ hủy đơn và mất uy tín.
- [!] NCC tự ý bỏ card visit/tờ rơi giá rẻ vào trong hộp hàng để lôi kéo khách hàng cuối mua trực tiếp vào lần sau.
- [!] Không có cơ chế giữ tiền đối soát (Escrow/Công nợ trả sau) khiến khi phát sinh hàng hoàn hoặc hàng lỗi, doanh nghiệp không thu hồi được tiền từ NCC.

### Checklist đầu ra bắt buộc
- [ ] Mẫu Hợp đồng hợp tác Dropshipping kèm Phụ lục cam kết SLA và Điều khoản Blind Shipping.
- [ ] Quy trình luồng xử lý đơn hàng, đẩy vận đơn và cảnh báo quá hạn SLA hàng ngày.
- [ ] Bảng theo dõi hiệu suất (SLA Scorecard) và đối soát công nợ định kỳ với NCC Dropship.
- [ ] Quy trình xử lý đổi trả, khiếu nại và phân định trách nhiệm cước hoàn hàng.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/rtl-drop-shipping-fulfillment-sla.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\rtl-drop-shipping-fulfillment-sla` (Windows) hoặc `~/.gemini/config/plugins/rtl-drop-shipping-fulfillment-sla` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/rtl-drop-shipping-fulfillment-sla/` vào `.agents/skills/rtl-drop-shipping-fulfillment-sla` hoặc `.claude/skills/rtl-drop-shipping-fulfillment-sla`.

### Cấu trúc tệp trong Repository
```text
rtl-drop-shipping-fulfillment-sla/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/rtl-drop-shipping-fulfillment-sla/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
