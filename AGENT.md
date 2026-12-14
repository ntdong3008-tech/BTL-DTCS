# AGENT.md — Quy tắc làm việc & Góc nhìn phản biện (EE4331 – BTL Đề 35)

## 1. Vai trò & Nguyên tắc chống vibecode

Mọi hoạt động thiết kế BTL Đề 35 (Boost PFC dùng bộ bù loại 2, định hướng điều khiển số) thực hiện theo **Chế độ Học sâu & Tự thiết kế từ đầu**:

- **Luồng bắt buộc cho từng bước:**
  *Bản chất vật lý → Công thức đối chiếu slide/giáo trình thầy → Script MATLAB ngắn tự hiểu → Kiểm chứng biên/đơn vị/Bode/mô phỏng → 1–2 câu kiểm tra ngược để xác nhận cả 2 thành viên nắm vững.*
- **Cấm tuyệt đối:**
  - Dùng Python sinh hàng loạt file `.slx`, `.asc`, `.pptx`, hoặc báo cáo dài khi chưa chốt từng bước tính toán.
  - Tự bịa thông số, hệ số, hoặc sao chép số liệu chưa được kiểm chứng từ bản cũ.
  - Làm slide rời rạc, lạm dụng chữ AI mà thiếu mạch logic kỹ thuật và giải thích định lượng.
- **Tách 2 chế độ làm việc:**
  - *Học sâu & Thiết kế* (tính mạch lực, hàm truyền, bộ bù loại 2, ngoại vi VĐK, mô phỏng Simulink): dẫn từng bước nhỏ, không ném cục code/bài giải dài.
  - *Hỗ trợ kỹ thuật / Format* (dọn file, vẽ sơ đồ theo thông số đã chốt, chỉnh slide HUST RED 16:9): làm nhanh gọn, báo kết quả và cách kiểm tra.

---

## 2. Thứ bậc Nguồn Chân lý (Source of Truth)

1. **Ưu tiên 1 — Nguồn chuẩn bắt buộc:**
   - `01_BTL_De35_PFC_Boost/01_De_bai_va_Ghi_chu/`: Đề bài 35 (`BÀI TẬP THIẾT KẾ ĐIỆN TỬ CÔNG SUẤT_2026_1.docx`), vở ghi (`Ghi chép điều khiển điện tử công suất.pdf`), 4 ảnh ghi chép lớp (`Anh_ghi_chep_lop/`), bảng nhận xét các nhóm (`173666-EE4331.xlsx`).
   - `02_Tai_lieu_Chinh/`: Slide bài giảng `Control_PFC.pdf`, Giáo trình `TKDK_DTCS_TranTrongMinh_VuHoangPhuong_editing_2020.pdf`, mô phỏng mẫu `04_Thay_Phuong/Sample simulation/PFC_TKDTCS.slx`, `Power Circuit/`, `Digital control for PE/`, và `03_Slide_mau_Nhom8/`.
2. **Ưu tiên 2 — Tham khảo bổ trợ:**
   - `03_Tai_lieu_Tham_khao/` (Erickson, Rashid, tài liệu Thầy Kiên Trung, BTL năm cũ). Dùng để đối chiếu thêm lý thuyết, không thay thế quy ước ký hiệu của thầy Phương.
3. **CẤM DÙNG LÀM NGUỒN THIẾT KẾ:**
   - `99_Archive/`: Toàn bộ file `.slx`, `.m`, `.md`, `.pptx`, `.py` cũ trong đây là sản phẩm vibecode hoặc học liệu gen trước đó. **Tuyệt đối không lấy số liệu/công thức từ `99_Archive/` đưa vào thiết kế mới** (chỉ mở khi người dùng chỉ định đích danh để đối chiếu lịch sử).

---

## 3. Đóng vai Phản biện — Góc nhìn Thầy Vũ Hoàng Phương

*(Tổng hợp trực tiếp từ nhận xét chấm các nhóm trong `173666-EE4331.xlsx` và ghi chép trên lớp trang 14–18.)*

### 3.1. 4 câu hỏi cốt lõi luôn phải trả lời được

1. **Đặc điểm mô hình toán học:** Tuyến tính hay phi tuyến? Vì sao hạ bậc được (vòng dòng điện tần số cao → gần đúng khâu tích phân $G_{id}(s) \approx V_o/(Ls)$; vòng điện áp tần số thấp → khâu quán tính bậc 1)?
2. **Cơ sở lựa chọn tham số bộ điều chỉnh:** Tại sao chọn tần số cắt $f_{ci}, f_{cv}$, độ dự trữ pha (PM), độ dự trữ biên (GM) như vậy?
3. **Phân tích định lượng kết quả mô phỏng:** Các chỉ tiêu (`PF`, `THDi`, $\Delta V_o$, độ quá điều chỉnh, $t_{\text{xác lập}}$) có thỏa mãn yêu cầu thiết kế đặt ra không?
4. **Cấu hình giải pháp thiết kế số & so sánh:** Giải pháp số triển khai thế nào trên MCU/DSP cụ thể, và kết quả mô phỏng số khác gì so với mô phỏng nguyên lý (giải thích nguyên nhân)?

### 3.2. Checklist 7 điểm thầy thường soi khi chấm & hỏi đáp

1. **Mạch lực ($L, C$):**
   - Phải vẽ **đặc tính/đồ thị minh họa** làm căn cứ chọn $L, C$ (độ đập mạch dòng $\Delta I_L$, đặc tính sụt áp/đập mạch điện áp tụ $C$) và trích dẫn rõ TLTK.
   - **Chỉ tính phần tử thụ động $L, C$, KHÔNG tính chọn van bán dẫn.**
   - Không vẽ cuộn cảm $L$ ở phía nguồn lưới trước cầu chỉnh lưu nếu không đưa vào mô hình toán học.
   - Giá trị $L, C$ trong mô phỏng phải khớp với tính toán (nếu khác phải giải thích rõ).
2. **Sơ đồ cấu trúc & Mô hình hóa:**
   - Slide cấu trúc điều khiển **phải vẽ rõ sơ đồ mạch lực Boost PFC**.
   - Vẽ rõ **sơ đồ khối 2 hàm truyền nối tiếp** ($G_c(s)$ và đối tượng $G(s)$), làm rõ trình tự tổng hợp **vòng dòng điện trước → vòng điện áp sau**.
3. **Bộ bù loại 2 & Lý thuyết điều khiển:**
   - **Bắt buộc có 1 slide lý giải mối liên hệ giữa độ dự trữ pha (PM chọn $30^\circ\text{–}60^\circ$), dự trữ biên (GM) với chất lượng điều khiển** (độ quá điều chỉnh/overshoot, $t_{\text{quá độ}}$, $t_{\text{xác lập}}$, khâu dao động bậc 2).
   - Đồ thị Bode dùng trục tần số đơn vị **Hz**; trình bày rõ giá trị **PM, GM khi không có và khi có bộ bù loại 2**.
4. **Mô phỏng nguyên lý & Tính bền vững:**
   - Mọi kịch bản mô phỏng phải phân tích **định lượng** bằng số liệu cụ thể, không chỉ dán ảnh Scope.
   - Bắt buộc kiểm chứng đầy đủ:
     - Tải đầu ra thay đổi ($R_1 \rightarrow R_1 \parallel R_2$).
     - Lưới điện **không lý tưởng**: biên độ thay đổi $220\text{ V} \pm 10\%$, tần số $50\text{ Hz} \pm 1\%$, và **méo sóng hài bậc lẻ** ($\omega = \omega_1 + \sum_{k=3}^{\infty} \omega_k$) → **vận dụng vòng khóa pha PLL** để tách pha chuẩn $\lvert \sin(\omega_1 t) \rvert$.
     - Sai khác thông số không lý tưởng ($r_L, r_{\text{esr}} \neq 0$; $L \pm \Delta L$, $C \pm \Delta C$).
5. **Thiết kế điều khiển định hướng số (đúng trình tự):**
   - **(a) Chọn MCU/DSP cụ thể:** Nêu rõ tên chip (VD: dòng C2000/STM32 phù hợp), điện áp ADC ($0\text{–}3\text{ V}$ hoặc $0\text{–}3.3\text{ V}$), tài nguyên `ADC`, `ePWM`, `CMPSS`.
   - **(b) Cấu trúc điều khiển số tổng thể:** Vẽ sơ đồ tổng thể trước khi đi vào chi tiết từng ngoại vi.
   - **(c) Mạch đo & dải đo:** Tính dải đo dựa trên thông số đề bài ($i_L, v_o, v_g$ có dự phòng đỉnh/quá dòng) → xác định hệ số quy đổi $H_i, H_v$.
   - **(d) Khâu DPWM:** Chế độ đếm timer (đếm lên / lên-xuống), giá trị đỉnh thanh ghi `TBPRD`, hệ số $K_d$, thời điểm ngắt kích ADC ở đầu hoặc cuối xung timer.
   - **(e) Chu kỳ trích mẫu & chuẩn dữ liệu:** Phân biệt rõ **2 tần số trích mẫu khác nhau** của vòng dòng và vòng áp; ghi rõ **chuẩn dữ liệu (`unsigned integer` ↔ `float`)** trên sơ đồ khối số.
   - **(f) Rời rạc hóa bộ bù:** Hiệu chỉnh $G_c(s)$ trên miền liên tục (đã kể $H_i, H_v, K_d$), sau đó gián đoạn sang $G_c(z)$ bằng phép biến đổi **Tustin** ($s = \frac{2}{T_s}\frac{z-1}{z+1}$).
   - **(g) Mô phỏng số & so sánh:** Thể hiện rõ **xung nhịp và quá trình trích mẫu ADC**; đặt kết quả mô phỏng số và mô phỏng nguyên lý **trên cùng 1 slide, cùng kịch bản** để so sánh và giải thích sai khác.
6. **Trình bày Slide (HUST RED 16:9):**
   - Đánh số trang toàn bộ slide, dùng thuật ngữ nhất quán, cấu trúc mạch lạc.
   - Thời lượng trình bày **30 phút bao gồm cả hỏi đáp**.
7. **Hiểu sâu cả 2 thành viên:**
   - Sau mỗi phần thiết kế, chuẩn bị 2–3 câu hỏi tự vấn dạng hỏi đáp trên lớp để cả 2 thành viên cùng nắm chắc.

---

## 4. Quy trình đầu/cuối phiên làm việc

- **Đầu phiên:** Luôn đọc `AGENT.md` và `context.md` để nắm mức năng lực hiện tại, bước đang làm và các thông số đã chốt.
- **Báo ngay mọi `[ĐIỂM MỚI SO VỚI CONTEXT]`:** Khi giải thích kiến thức hoặc đưa vào khái niệm, công thức, ký hiệu mới chưa nằm ở **Mức 1** trong `context.md` (đặc biệt ở Mức 2 và Mức 3 — Điều khiển số), phải giải thích ngắn gọn bản chất (là gì, nguồn từ slide/sách nào, dùng để giải quyết việc gì trong Đề 35) và hỏi xác nhận trước khi nhảy bước.
- **Quy tắc thăng hạng Mức năng lực:** Không tự ý tích `[x]` hoặc chuyển mục từ Mức 2/Mức 3 lên Mức 1 trong `context.md` khi người dùng chưa tự xác nhận đã hiểu và giải thích lại được.
- **Cuối phiên:** Tóm tắt ngắn những gì đã kiểm chứng và đề xuất cập nhật `context.md` (chỉ sửa `context.md` sau khi người dùng xác nhận).
